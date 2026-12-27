---
name: outline
description: Recall, record, and organize long-term agent memory, wiki documentation, and compounding LLM Wiki workflows (`ingest`, `query`, `lint`, `bootstrap`) in Outline (https://docs.nyxiz.xyz) via the native `outline` MCP server. Use only when the user explicitly requests Outline/memory/wiki access or the task clearly implies recalling or updating cross-session memory, documentation, or LLM Wiki pages—never access Outline proactively on routine tasks.
---

# Outline Long-Term Memory & LLM Wiki Workflow

Use the native Streamable HTTP `outline` MCP server (`https://docs.nyxiz.xyz/mcp`) as the user's persistent knowledge base, cross-session agent memory, and compounding LLM Wiki.

> **On-demand only:** Do not read from or write to Outline on your own. Only invoke Outline MCP tools when the user explicitly asks or when the task clearly implies consulting or updating cross-session memory/documentation.

## Native MCP Tools

### Read / Recall (auto-approved)
- `list_collections`: List all collections and their exact `id` values.
- `list_collection_documents`: Return the hierarchical tree of published documents in a collection (including nested sub-documents).
- `list_documents`: Full-text search when `query` is provided, or recent documents when `query` is omitted.
- `fetch`: Fetch full content of a `document`, `collection`, `user`, `attachment`, or `template` by `type` and `id` (fetching a collection returns its full document tree).
- `get_document_changes`: Inspect revision history/changes of a document.
- `list_comments`, `list_templates`, `list_users`, `list_notifications`: Read supporting context.

### Write / Maintain (auto-approved)
- `create_document`: Create a new document in a `collectionId` or nested under `parentDocumentId`.
- `update_document`: Update an existing document. **Always prefer `editMode: "patch"` with `findText` and `replaceText`** for targeted edits instead of replacing the entire document body.
- `create_comment`, `update_comment`: Leave or edit contextual notes on a document.
- `restore_document`: Restore an archived or trashed document.
- `create_attachment`: Upload an attachment.

### Confirm Required (destructive / structural)
Always ask the user for explicit confirmation before calling:
- `delete_document` (moves to trash; also archives when `archive: true`).
- `move_document` (relocates or reorders in the hierarchy).
- `create_collection`, `update_collection`, `delete_collection`.
- `delete_comment`, `update_notifications`.

## Collection Structure

- **Topic collections** (`infra`, `nnless.cc`, etc.): System, host, network, service, architecture, audit, and project documentation. Keep updates with the system they describe.
- **`memory` collection**: Cross-project living topic pages (e.g., user preferences & working style, cross-repo decisions & rationale, lessons learned & gotchas, environment notes). Prefer updating living topic pages over creating fragmented dated scratch logs.
- **`wiki` collection**: Dedicated **LLM Wiki** (do not impose `Sources`/`Index`/`Log` structure onto topic collections or `memory`).

## LLM Wiki Architecture (`wiki` collection)

The `wiki` collection implements a three-layer compounding knowledge base inside Outline:

1. **`Sources` (immutable raw layer):** Root parent document `Sources`. Raw articles, transcripts, papers, notes, and clipped excerpts live here. **Never edit or rewrite a document in `Sources` once created.** Upload important images or diagrams via `create_attachment` so they remain durable.
2. **Compiled wiki pages (LLM-owned layer):**
   - `Overview`: High-level synthesis and evolving thesis/map of the wiki.
   - `Summaries`: One compiled summary per ingested source, linking back to its immutable `Sources` page.
   - `Entities`: Living pages for people, systems, tools, organizations, or projects.
   - `Concepts`: Living pages for ideas, patterns, methods, and theories.
   - `Syntheses`: Comparisons, deep analyses, and valuable answers filed back from `Query`.
3. **Schema layer:** Global rules in `AGENTS.md` + `SKILL.md`, plus an optional root document `Schema` inside `wiki` for collection-specific taxonomy, templates, or naming conventions co-evolved with the user.

### Special Root Documents

#### `Index` (semantic catalog)
A content-oriented map of `wiki`, grouped by category (`Overview`, `Sources`, `Summaries`, `Entities`, `Concepts`, `Syntheses`). Each line uses a real Outline URL returned by MCP:

```markdown
## Entities
- [Page Title](/doc/<slug-id>) — One-line summary of what this page covers (updated YYYY-MM-DD)
```

Read `Index` first when answering queries or planning ingests so you can navigate the wiki in a single `fetch`.

#### `Log` (chronological ledger, newest-first)
An audit trail of cross-page operations. Keep a `## Entries` heading and **prepend new entries directly below `## Entries`** using `update_document` (`editMode: "patch"`):

```markdown
## Entries

### [YYYY-MM-DD] <ingest|query|lint|init> | <Title>
- Source / Scope: ...
- Created: [Title](/doc/<slug-id>) (or none)
- Updated: [Title](/doc/<slug-id>) (or none)
- Notes / contradictions: ...
```

#### Compiled Page Metadata
Do **not** use YAML frontmatter (Outline renders `---` as a horizontal rule). Put a compact `:::info` callout at the top of compiled pages instead:

```markdown
:::info
**Type:** summary | entity | concept | synthesis | **Updated:** YYYY-MM-DD | **Sources:** [Source Title](/doc/<slug-id>)
:::
```

## LLM Wiki Operations (`wiki` collection)

### 1. Bootstrap (`init`)
1. Call `list_collections` and look for `wiki`.
2. If `wiki` does not exist, **ask explicit user confirmation** before calling `create_collection` (Confirm-Required rule).
3. Call `list_collection_documents` on `wiki` and create only the missing scaffold root documents: `Index`, `Log` (with `## Entries`), `Sources`, `Summaries`, `Entities`, `Concepts`, `Syntheses`, and optionally `Overview` / `Schema` (if requested). Do not modify existing pages.
4. Populate `Index` from any documents already present in `wiki`.
5. Prepend `### [YYYY-MM-DD] init | Bootstrap LLM Wiki` directly below `## Entries` in `Log`.

### 2. Ingest
1. Call `list_collection_documents` on `wiki`, then `fetch` `Index` (and `Schema`, if present).
2. Read the raw source:
   - If the source is already inside `Sources`, `fetch` it (never modify it).
   - If the source comes from chat, a URL, or a local file, save an immutable snapshot once as a child document under `Sources` (and upload key images/diagrams via `create_attachment`).
   - If no source was specified, list documents under `Sources` that are missing from `Summaries` / `Index`.
3. **Balanced interactivity:** For a single source, briefly present key takeaways, potential contradictions, and the list of pages you plan to create/update before modifying compiled pages. Skip the pause when the user explicitly asks to proceed immediately or run a batch ingest.
4. Create or update the source's page under `Summaries` with a `:::info` metadata block and a link to the raw `Sources` document.
5. Patch affected `Entities`, `Concepts`, `Syntheses`, and `Overview` pages (`editMode: "patch"`). Date time-sensitive facts (`YYYY-MM-DD`), note conflicts explicitly with `:::warning`, and add real Outline cross-links (`[Title](/doc/<slug-id>)`) so Outline maintains native backlinks.
6. Update `Index` for all created/updated pages and prepend an `ingest` entry directly below `## Entries` in `Log`.

### 3. Query
1. Read `wiki`'s `Index` first (plus `list_documents` with `query` for cross-collection or keyword discovery), then `fetch` the relevant compiled pages. Check `Sources` only when verifying primary-source details.
2. Synthesize a clear answer citing real Outline links (`[Title](/doc/<slug-id>)`).
3. **Query-to-Wiki:** When the answer produces a durable synthesis, comparison, diagram, or new connection, propose filing it as a new page under `Syntheses` (do not silently create pages for trivial questions). If the user confirms or asks to save it, create the page with its `:::info` block, add cross-links from related pages, update `Index`, and prepend a `query` entry below `## Entries` in `Log`.

### 4. Lint
1. Call `list_collection_documents` on `wiki` and `fetch` `Index` and `Log`.
2. Audit pages in scope for:
   - `Index` drift (pages missing from `Index`, stale summaries, broken links).
   - Un-ingested documents under `Sources` with no matching `Summaries` entry.
   - Contradictions or stale claims superseded by newer sources.
   - Orphan pages with no inbound cross-links.
   - Recurring concepts/entities mentioned across pages that lack their own page.
   - Open questions or knowledge gaps worth investigating.
3. **Safe vs confirm actions:**
   - Auto-apply safe patches (`editMode: "patch"`): `Index` synchronization, missing cross-links, and `:::warning` contradiction callouts.
   - Report and **ask explicit user confirmation** before any structural or destructive action (`move_document`, `delete_document`, merging/splitting pages).
4. Prepend a `lint` entry directly below `## Entries` in `Log` summarizing findings, fixes applied, and items awaiting confirmation.

## General Recall & Update Workflow (`infra`, `nnless.cc`, `memory`)

1. **Discover collections first:** Call `list_collections` to confirm exact `collectionId` values instead of guessing names or IDs.
2. **Search before creating:** Run `list_documents` (with `query`) or `list_collection_documents` to check whether a page on the topic already exists and inspect parent pages if nesting under `parentDocumentId`.
3. **Read full context before updating:** Call `fetch` (with `type: "document"` and `id`) before editing so existing sections, links, and formatting are preserved.
4. **Patch carefully:** Use `update_document` with `editMode: "patch"` for edits; update or prune superseded facts rather than appending contradictions.
5. **Conventions:** Date time-sensitive facts (`YYYY-MM-DD`) and match the existing document language (Russian or English).

## Outline Markdown Conventions

- **Do not duplicate the title:** Outline renders the document `title` field as the page heading. Start `text` directly with the introductory paragraph, `:::info` metadata block, or `##` sections — do not put a leading `# Title` heading at the top of the body.
- **No YAML frontmatter:** Do not start document bodies with `---` frontmatter blocks (Outline renders `---` as a horizontal rule). Use the `:::info` metadata callout instead.
- **Real Outline internal links:** Always use `[Title](/doc/<slug-id>)` or `https://docs.nyxiz.xyz/doc/<slug-id>` copied from MCP tool responses (`list_collection_documents`, `create_document`, `fetch`) so Outline generates native Backlinks and hover cards. Never write Obsidian `[[wikilinks]]` or invent URLs.
- **Native callouts:** Use Outline's container syntax:
  - `:::info` ... `:::`
  - `:::tip` ... `:::`
  - `:::warning` ... `:::`
  - `:::success` ... `:::`
- **Mermaid diagrams:** Use fenced ` ```mermaid ` blocks for relationship maps, flows, architectures, and timelines.
- **Cross-references:** Preserve existing Outline document URLs/IDs when refactoring pages.

## Security & OAuth Troubleshooting

- **Never store secrets:** Do not write API keys, tokens, passwords, private keys, cookies, or session strings into Outline. Reference secret file paths (e.g. `/vault/secrets/...`) or Bitwarden entry names instead.
- **If authentication fails (401 / unauthenticated):**
  - Antigravity App: **Plugins -> Installed -> MCP Servers -> `outline` -> Authenticate** (complete OAuth 2.1 login in the browser).
  - Antigravity CLI: run `/mcp`, select `outline`, and choose **Authenticate**.
  - Codex: run `codex mcp login outline` in a terminal.
  - Pi: run `pi mcp login outline` in a terminal, or `/mcp login outline` inside a session.
