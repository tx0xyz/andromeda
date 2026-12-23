---
name: web-search
description: Search the web via the self-hosted SearXNG instance and fetch clean Markdown pages efficiently with small context usage.
---

# Web Search & Fetch

Two direct tools are available:

- `web_search`: Query the self-hosted SearXNG instance (`https://search.nyxiz.xyz`) for up-to-date facts, docs, releases, or troubleshooting steps.
- `web_fetch`: Download a single `http`/`https` page and extract clean Markdown (or plain text/JSON) capped to `max_chars` (default `12000`).

## Best Practices

1. **Use short keyword queries** (3–7 words). Avoid full sentences or pasting code blocks into `query`.
2. **Keep `limit` small** (default `5`). Read the returned snippets and URLs before fetching any full page.
3. **Fetch selectively**: call `web_fetch` on only **1–2** most relevant URLs (prefer official documentation, release notes, or primary GitHub issues/docs).
4. **Use `time_range`** (`day`, `week`, `month`, `year`) for recent releases, CVEs, or breaking changes.
5. **Control context size**: lower `max_chars` (e.g. `6000`) when skimming, and avoid fetching multiple long pages at once.
6. **Cite sources**: include the exact URLs of pages you relied on in your final answer.
