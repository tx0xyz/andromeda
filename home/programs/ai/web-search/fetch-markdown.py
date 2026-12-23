#!/usr/bin/env python3
"""Fetch a URL and extract clean Markdown or plain text capped to max_chars."""

from __future__ import annotations

import html as html_lib
import re
import sys
import urllib.error
import urllib.parse
import urllib.request
from html.parser import HTMLParser

USER_AGENT = (
    "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 "
    "(KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"
)
TIMEOUT_SECONDS = 15
MAX_RAW_BYTES = 5 * 1024 * 1024
MIN_CHARS = 1000
MAX_CHARS = 30000
DEFAULT_CHARS = 12000


class _PlainTextFallbackParser(HTMLParser):
    _SKIP_TAGS = {"script", "style", "noscript", "svg", "head"}
    _BLOCK_TAGS = {
        "p",
        "div",
        "br",
        "li",
        "tr",
        "h1",
        "h2",
        "h3",
        "h4",
        "h5",
        "h6",
        "section",
        "article",
        "header",
        "footer",
        "pre",
        "blockquote",
    }

    def __init__(self) -> None:
        super().__init__(convert_charrefs=True)
        self._skip_depth = 0
        self._in_title = False
        self.title_parts: list[str] = []
        self.parts: list[str] = []

    def handle_starttag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        t = tag.lower()
        if t == "title":
            self._in_title = True
        if t in self._SKIP_TAGS:
            self._skip_depth += 1
            return
        if self._skip_depth == 0 and t in self._BLOCK_TAGS:
            self.parts.append("\n")

    def handle_endtag(self, tag: str) -> None:
        t = tag.lower()
        if t == "title":
            self._in_title = False
        if t in self._SKIP_TAGS and self._skip_depth > 0:
            self._skip_depth -= 1
            return
        if self._skip_depth == 0 and t in self._BLOCK_TAGS:
            self.parts.append("\n")

    def handle_data(self, data: str) -> None:
        if self._in_title:
            self.title_parts.append(data)
        if self._skip_depth == 0:
            self.parts.append(data)


def _collapse_whitespace(text: str) -> str:
    text = text.replace("\r\n", "\n").replace("\r", "\n")
    lines = [line.rstrip() for line in text.split("\n")]
    collapsed = "\n".join(lines)
    return re.sub(r"\n{3,}", "\n\n", collapsed).strip()


def _fallback_html_to_text(raw_html: str) -> tuple[str | None, str]:
    parser = _PlainTextFallbackParser()
    parser.feed(raw_html)
    title = _collapse_whitespace("".join(parser.title_parts)) or None
    text = _collapse_whitespace(html_lib.unescape("".join(parser.parts)))
    return title, text


def _extract_html(raw_html: str, final_url: str) -> tuple[str | None, str]:
    title: str | None = None
    body: str | None = None
    try:
        import trafilatura

        metadata = trafilatura.extract_metadata(raw_html)
        if metadata and metadata.title:
            title = metadata.title.strip() or None
        body = trafilatura.extract(
            raw_html,
            url=final_url,
            output_format="markdown",
            include_links=True,
            include_tables=True,
            include_formatting=True,
            favor_recall=True,
        )
    except Exception:
        body = None

    if body and body.strip():
        return title, _collapse_whitespace(body)

    fb_title, fb_body = _fallback_html_to_text(raw_html)
    return title or fb_title, fb_body


def _decode_bytes(data: bytes, content_type_header: str) -> str:
    charset = "utf-8"
    match = re.search(r"charset=([A-Za-z0-9._-]+)", content_type_header, re.IGNORECASE)
    if match:
        charset = match.group(1).strip().strip('"').strip("'")
    try:
        return data.decode(charset, errors="replace")
    except LookupError:
        return data.decode("utf-8", errors="replace")


def main(argv: list[str]) -> int:
    if len(argv) < 2:
        print("Usage: fetch-markdown <url> [max_chars]", file=sys.stderr)
        return 2

    url = argv[1].strip()
    max_chars = DEFAULT_CHARS
    if len(argv) >= 3:
        try:
            max_chars = int(argv[2])
        except ValueError:
            print(f"Invalid max_chars: {argv[2]!r}", file=sys.stderr)
            return 2
    max_chars = max(MIN_CHARS, min(MAX_CHARS, max_chars))

    parsed = urllib.parse.urlparse(url)
    if parsed.scheme not in ("http", "https") or not parsed.netloc:
        print(f"Unsupported URL (only http/https allowed): {url}", file=sys.stderr)
        return 2

    req = urllib.request.Request(
        url,
        headers={
            "User-Agent": USER_AGENT,
            "Accept": "text/markdown, text/html, text/plain, application/json;q=0.9",
            "Accept-Language": "en-US,en;q=0.8,ru;q=0.7",
        },
        method="GET",
    )

    try:
        with urllib.request.urlopen(req, timeout=TIMEOUT_SECONDS) as resp:
            final_url = resp.geturl() or url
            content_type = resp.headers.get("Content-Type", "")
            raw_bytes = resp.read(MAX_RAW_BYTES + 1)
    except urllib.error.HTTPError as exc:
        print(f"HTTP error {exc.code} fetching {url}: {exc.reason}", file=sys.stderr)
        return 1
    except urllib.error.URLError as exc:
        print(f"Network error fetching {url}: {exc.reason}", file=sys.stderr)
        return 1
    except TimeoutError:
        print(f"Timed out after {TIMEOUT_SECONDS}s fetching {url}", file=sys.stderr)
        return 1
    except Exception as exc:
        print(f"Failed to fetch {url}: {exc}", file=sys.stderr)
        return 1

    raw_truncated = len(raw_bytes) > MAX_RAW_BYTES
    if raw_truncated:
        raw_bytes = raw_bytes[:MAX_RAW_BYTES]

    decoded = _decode_bytes(raw_bytes, content_type)
    mime = content_type.split(";", 1)[0].strip().lower()

    title: str | None = None
    if mime in ("text/plain", "text/markdown", "application/json") or mime.endswith(
        "+json"
    ):
        body = _collapse_whitespace(decoded)
    else:
        title, body = _extract_html(decoded, final_url)

    header_lines: list[str] = []
    if title:
        header_lines.append(f"Title: {title}")
    header_lines.append(f"URL: {final_url}")
    header = "\n".join(header_lines) + "\n\n"

    full_text = header + (body or "(no readable content extracted)")
    original_len = len(full_text)
    if original_len > max_chars:
        footer = (
            f"\n\n[Truncated: showing {max_chars} of {original_len} chars"
            + (" (raw response capped at 5 MiB)" if raw_truncated else "")
            + "]"
        )
        keep = max(0, max_chars - len(footer))
        output = full_text[:keep].rstrip() + footer
    elif raw_truncated:
        output = full_text + "\n\n[Note: raw response capped at 5 MiB]"
    else:
        output = full_text

    sys.stdout.write(output)
    if not output.endswith("\n"):
        sys.stdout.write("\n")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
