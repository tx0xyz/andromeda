# Outline Long-Term Memory

Outline (`https://docs.nyxiz.xyz`, MCP server `outline`) is the user's shared long-term memory and knowledge base across sessions and agents.

## On-Demand Access Only

- **Do not access Outline proactively.** Never query, search, read, or write to Outline (`list_collections`, `list_documents`, `list_collection_documents`, `fetch`, `create_document`, `update_document`, etc.) on your own unless the user explicitly asks or the task clearly implies using external memory/documentation.
- For self-contained work that can be answered or completed from the current workspace and conversation, skip Outline completely—do not run background recall before starting and do not record notes afterward unprompted.

## Recall & Recording (When Requested or Implied)

- **Recall:** When asked to recall context—or when a task explicitly depends on prior decisions, preferences, or documentation outside the current repo (e.g., homelab, `infra`, `nnless.cc`)—check Outline (`list_collections`, `list_documents`, `fetch`).
- **Recording:** When asked to save/document findings—or when updating documentation is an explicit part of the task—place updates in the matching collection:
  - **Domain & system documentation** (hosts, network, services, architecture, runbooks, audits) -> update or add documents in the matching topic collection (`infra`, `nnless.cc`, etc.).
  - **Cross-project agent memory** (user preferences, working style, environment quirks, cross-repo decisions, lessons learned) -> maintain living topic pages in the `memory` collection.

## LLM Wiki (`wiki` collection)

The dedicated `wiki` collection is a compounding LLM Wiki (separate from topic collections like `infra`/`nnless.cc` and `memory`). It is organized into an immutable `Sources` subtree, compiled wiki pages (`Overview`, `Summaries`, `Entities`, `Concepts`, `Syntheses`), `Index`, `Log`, and an optional `Schema` page.

- **Immutable `Sources`:** Never edit or rewrite documents inside `wiki`'s `Sources` subtree—only read them, or create a new raw snapshot once during ingest when the source comes from chat, a URL, or a local file.
- **Index-first navigation:** Check `wiki`'s `Index` (and `Schema`, if present) alongside `list_collections`, `list_collection_documents`, and `list_documents` before reading or editing `wiki`.
- **Compounding updates & balanced interactivity:**
  - **Ingest:** For a single source, briefly share key takeaways and planned page updates before writing (unless told to proceed immediately or batch-ingest). Compile a `Summaries` page, patch affected pages (`editMode: "patch"`), cross-link with real Outline URLs (`[Title](/doc/<slug-id>)`), flag contradictions with `:::warning`, and update `Index` and `Log` (newest-first directly below `## Entries`).
  - **Query:** Answer with citations from `wiki`, and propose filing durable syntheses or comparisons back into `Syntheses`.
  - **Lint:** Auto-apply safe patches (`Index` sync, missing cross-links, `:::warning` contradiction notes); ask explicit confirmation before structural or destructive changes (`move_document`, `delete_document`, merging pages).

## Quality & Hygiene

- Record only durable, reusable knowledge—never transient debugging logs, raw command output, or facts trivial to read from the current repository.
- Search before creating and prefer `update_document` with `editMode: "patch"` over rewriting entire pages or creating duplicates.
- Update or prune superseded facts instead of appending contradictions; date time-sensitive entries (`YYYY-MM-DD`).

## Hard Safety Rules

- Never store secrets (API keys, tokens, passwords, private keys, cookies, session strings) in Outline; reference secret file paths or Bitwarden entries instead.
- Always ask explicit user confirmation before deleting/archiving documents (`delete_document`), moving documents (`move_document`), or creating/updating/deleting collections.

Refer to the `outline` skill (`SKILL.md`) for detailed native MCP tool usage, LLM Wiki workflows (`Ingest`, `Query`, `Lint`, `Bootstrap`), memory page conventions, and Outline Markdown formatting.
