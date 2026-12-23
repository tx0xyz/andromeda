---
name: outline
description: Recall, record, and organize long-term agent memory and wiki documentation in Outline (https://docs.nyxiz.xyz) via the native `outline` MCP server. Use both for explicit Outline/wiki requests and whenever recalling or saving durable facts, preferences, decisions, or infrastructure/project notes across sessions.
---

# Outline Long-Term Memory & Wiki Workflow

Use the native Streamable HTTP `outline` MCP server (`https://docs.nyxiz.xyz/mcp`) as the user's persistent knowledge base and cross-session agent memory.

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

## Hybrid Memory Structure

- **Topic collections** (`infra`, `nnless.cc`, etc.): System, host, network, service, architecture, audit, and project documentation. Keep updates with the system they describe.
- **`memory` collection**: Cross-project living topic pages (e.g., user preferences & working style, cross-repo decisions & rationale, lessons learned & gotchas, environment notes). Prefer updating living topic pages over creating fragmented dated scratch logs.

## Recall & Update Workflow

1. **Discover collections first:** Call `list_collections` to confirm exact `collectionId` values instead of guessing names or IDs.
2. **Search before creating:** Run `list_documents` (with `query`) or `list_collection_documents` to check whether a page on the topic already exists and inspect parent pages if nesting under `parentDocumentId`.
3. **Read full context before updating:** Call `fetch` (with `type: "document"` and `id`) before editing so existing sections, links, and formatting are preserved.
4. **Patch carefully:** Use `update_document` with `editMode: "patch"` for edits; update or prune superseded facts rather than appending contradictions.
5. **Conventions:** Date time-sensitive facts (`YYYY-MM-DD`) and match the existing document language (Russian or English).

## Outline Markdown Conventions

- **Do not duplicate the title:** Outline renders the document `title` field as the page heading. Start `text` directly with the introductory paragraph or `##` sections — do not put a leading `# Title` heading at the top of the body.
- **Native callouts:** Use Outline's container syntax:
  - `:::info` ... `:::`
  - `:::tip` ... `:::`
  - `:::warning` ... `:::`
- **Cross-references:** Preserve existing Outline document URLs/IDs when refactoring pages.

## Security & OAuth Troubleshooting

- **Never store secrets:** Do not write API keys, tokens, passwords, private keys, cookies, or session strings into Outline. Reference secret file paths (e.g. `/vault/secrets/...`) or Bitwarden entry names instead.
- **If authentication fails (401 / unauthenticated):**
  - Antigravity App: **Plugins -> Installed -> MCP Servers -> `outline` -> Authenticate** (complete OAuth 2.1 login in the browser).
  - Antigravity CLI: run `/mcp`, select `outline`, and choose **Authenticate**.
  - Codex: run `codex mcp login outline` in a terminal.
  - Pi: run `pi mcp login outline` in a terminal, or `/mcp login outline` inside a session.
