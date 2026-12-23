import { execFile } from "node:child_process";
import { readFileSync } from "node:fs";
import { promisify } from "node:util";
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { Type } from "typebox";

const execFileAsync = promisify(execFile);

const FETCH_MARKDOWN_BIN = "@fetchMarkdownBin@";
const DEFAULT_ENV_FILE = "@defaultEnvFile@";
const DEFAULT_SEARXNG_URL = "https://search.nyxiz.xyz";
const SEARCH_TIMEOUT_MS = 15_000;
const FETCH_TIMEOUT_MS = 20_000;
const FETCH_MAX_BUFFER = 2 * 1024 * 1024;
const MAX_SNIPPET_CHARS = 320;

interface SearxConfig {
  baseUrl: string;
  apiToken: string;
}

interface SearxResult {
  title?: string;
  url?: string;
  content?: string;
  engine?: string;
  engines?: string[];
  publishedDate?: string;
}

interface SearxInfobox {
  infobox?: string;
  content?: string;
  urls?: Array<{ title?: string; url?: string }>;
}

interface SearxResponse {
  results?: SearxResult[];
  infoboxes?: SearxInfobox[];
  unresponsive_engines?: Array<[string, string] | string>;
}

function parseEnvFile(filePath: string): Record<string, string> {
  const vars: Record<string, string> = {};
  let raw: string;
  try {
    raw = readFileSync(filePath, "utf8");
  } catch {
    return vars;
  }

  for (const rawLine of raw.split(/\r?\n/)) {
    const line = rawLine.trim();
    if (!line || line.startsWith("#")) continue;
    const match = line.match(/^([A-Za-z_][A-Za-z0-9_]*)=(.*)$/);
    if (!match) continue;
    const key = match[1];
    let val = match[2].trim();
    if (
      (val.startsWith('"') && val.endsWith('"')) ||
      (val.startsWith("'") && val.endsWith("'"))
    ) {
      val = val.slice(1, -1);
    }
    vars[key] = val;
  }
  return vars;
}

function loadConfig(): SearxConfig {
  const envFile = process.env.SEARXNG_ENV_FILE || DEFAULT_ENV_FILE;
  const fileVars = parseEnvFile(envFile);
  const rawUrl =
    process.env.SEARXNG_URL || fileVars.SEARXNG_URL || DEFAULT_SEARXNG_URL;
  const apiToken =
    process.env.SEARXNG_API_TOKEN || fileVars.SEARXNG_API_TOKEN || "";

  return {
    baseUrl: rawUrl.trim().replace(/\/+$/, ""),
    apiToken: apiToken.trim(),
  };
}

function combineSignals(
  timeoutMs: number,
  callerSignal?: AbortSignal,
): AbortSignal {
  const timeoutSignal = AbortSignal.timeout(timeoutMs);
  if (!callerSignal) return timeoutSignal;
  if (typeof AbortSignal.any === "function") {
    return AbortSignal.any([callerSignal, timeoutSignal]);
  }
  const controller = new AbortController();
  const onAbort = () => controller.abort();
  callerSignal.addEventListener("abort", onAbort, { once: true });
  timeoutSignal.addEventListener("abort", onAbort, { once: true });
  return controller.signal;
}

function compactText(input: string, maxChars: number): string {
  const cleaned = input.replace(/\s+/g, " ").trim();
  if (cleaned.length <= maxChars) return cleaned;
  return `${cleaned.slice(0, maxChars - 1).trimEnd()}…`;
}

function formatSearchResponse(
  query: string,
  data: SearxResponse,
  limit: number,
): string {
  const lines: string[] = [];

  const infoboxes = Array.isArray(data.infoboxes) ? data.infoboxes : [];
  for (const box of infoboxes.slice(0, 1)) {
    const title = box.infobox?.trim();
    const content = box.content ? compactText(box.content, 360) : "";
    if (title || content) {
      lines.push(`Summary${title ? ` (${title})` : ""}: ${content}`);
      const firstUrl = box.urls?.[0]?.url;
      if (firstUrl) lines.push(`  URL: ${firstUrl}`);
      lines.push("");
    }
  }

  const results = Array.isArray(data.results) ? data.results.slice(0, limit) : [];
  if (results.length === 0) {
    lines.push(`No results found for "${query}".`);
    return lines.join("\n").trim();
  }

  results.forEach((item, index) => {
    const title = item.title ? compactText(item.title, 180) : "(untitled)";
    const url = item.url?.trim() || "";
    const snippet = item.content
      ? compactText(item.content, MAX_SNIPPET_CHARS)
      : "";
    lines.push(`${index + 1}. ${title}`);
    if (url) lines.push(`   URL: ${url}`);
    if (snippet) lines.push(`   ${snippet}`);
    lines.push("");
  });

  if (
    Array.isArray(data.unresponsive_engines) &&
    data.unresponsive_engines.length > 0 &&
    results.length < Math.min(2, limit)
  ) {
    const names = data.unresponsive_engines
      .map((entry) => (Array.isArray(entry) ? entry[0] : String(entry)))
      .slice(0, 4)
      .join(", ");
    lines.push(`Note: unresponsive engines: ${names}`);
  }

  return lines.join("\n").trim();
}

export default function (pi: ExtensionAPI) {
  pi.registerTool({
    name: "web_search",
    label: "Web Search",
    description:
      "Search the web via self-hosted SearXNG. Returns a compact numbered list of titles, URLs, and short snippets.",
    parameters: Type.Object({
      query: Type.String({
        description: "Short keyword search query (3-7 words works best).",
      }),
      limit: Type.Optional(
        Type.Integer({
          minimum: 1,
          maximum: 10,
          default: 5,
          description: "Maximum number of results to return (1-10, default 5).",
        }),
      ),
      categories: Type.Optional(
        Type.String({
          default: "general",
          description:
            'SearXNG category filter, e.g. "general", "it", "news", "science".',
        }),
      ),
      time_range: Type.Optional(
        Type.Union(
          [
            Type.Literal("day"),
            Type.Literal("week"),
            Type.Literal("month"),
            Type.Literal("year"),
          ],
          {
            description: "Optional freshness filter for search results.",
          },
        ),
      ),
    }),
    async execute(_toolCallId, params, signal) {
      const query = params.query.trim();
      if (!query) {
        return {
          content: [{ type: "text", text: "Error: query must not be empty." }],
          details: {},
          isError: true,
        };
      }

      const limit = Math.max(1, Math.min(10, Math.trunc(params.limit ?? 5)));
      const categories = (params.categories || "general").trim();
      const { baseUrl, apiToken } = loadConfig();

      const searchUrl = new URL(`${baseUrl}/search`);
      searchUrl.searchParams.set("q", query);
      searchUrl.searchParams.set("format", "json");
      if (categories) searchUrl.searchParams.set("categories", categories);
      if (params.time_range) {
        searchUrl.searchParams.set("time_range", params.time_range);
      }

      const headers: Record<string, string> = {
        Accept: "application/json",
      };
      if (apiToken) {
        const encoded = Buffer.from(`pi:${apiToken}`, "utf8").toString(
          "base64",
        );
        headers.Authorization = `Basic ${encoded}`;
      }

      try {
        const response = await fetch(searchUrl.toString(), {
          method: "GET",
          headers,
          signal: combineSignals(SEARCH_TIMEOUT_MS, signal),
        });

        if (!response.ok) {
          const hint =
            response.status === 401 || response.status === 403
              ? " (check SEARXNG_API_TOKEN in env file)"
              : response.status === 429
                ? " (rate limited; wait briefly before retrying)"
                : "";
          return {
            content: [
              {
                type: "text",
                text: `Web search failed: HTTP ${response.status} ${response.statusText}${hint}`,
              },
            ],
            details: { status: response.status, url: baseUrl },
            isError: true,
          };
        }

        const data = (await response.json()) as SearxResponse;
        const formatted = formatSearchResponse(query, data, limit);
        return {
          content: [{ type: "text", text: formatted }],
          details: {
            query,
            count: Math.min(
              limit,
              Array.isArray(data.results) ? data.results.length : 0,
            ),
          },
        };
      } catch (err) {
        const message = err instanceof Error ? err.message : String(err);
        return {
          content: [{ type: "text", text: `Web search error: ${message}` }],
          details: { query },
          isError: true,
        };
      }
    },
  });

  pi.registerTool({
    name: "web_fetch",
    label: "Web Fetch",
    description:
      "Fetch a single http/https URL and extract clean Markdown (or plain text/JSON), truncated to max_chars.",
    parameters: Type.Object({
      url: Type.String({
        description: "Full http:// or https:// URL to fetch.",
      }),
      max_chars: Type.Optional(
        Type.Integer({
          minimum: 1000,
          maximum: 30000,
          default: 12000,
          description:
            "Maximum characters of extracted text to return (1000-30000, default 12000).",
        }),
      ),
    }),
    async execute(_toolCallId, params, signal) {
      const url = params.url.trim();
      const maxChars = Math.max(
        1000,
        Math.min(30000, Math.trunc(params.max_chars ?? 12000)),
      );

      if (!/^https?:\/\//i.test(url)) {
        return {
          content: [
            {
              type: "text",
              text: `Error: only http:// and https:// URLs are supported (got: ${url}).`,
            },
          ],
          details: { url },
          isError: true,
        };
      }

      try {
        const { stdout } = await execFileAsync(
          FETCH_MARKDOWN_BIN,
          [url, String(maxChars)],
          {
            timeout: FETCH_TIMEOUT_MS,
            maxBuffer: FETCH_MAX_BUFFER,
            signal,
          },
        );
        return {
          content: [{ type: "text", text: stdout.trim() }],
          details: { url, maxChars },
        };
      } catch (err) {
        const execErr = err as {
          stderr?: string;
          message?: string;
          killed?: boolean;
        };
        const stderr = execErr.stderr?.trim();
        const reason =
          stderr ||
          (execErr.killed
            ? `Timed out after ${FETCH_TIMEOUT_MS / 1000}s`
            : execErr.message || String(err));
        return {
          content: [{ type: "text", text: `Web fetch failed: ${reason}` }],
          details: { url },
          isError: true,
        };
      }
    },
  });
}
