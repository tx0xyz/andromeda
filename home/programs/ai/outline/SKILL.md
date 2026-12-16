---
name: outline
description: Search, read, create, update, comment on, and organize Outline Wiki documents and collections via the `outline` MCP server. Use whenever the user asks about team wiki docs, knowledge base pages, or Outline notes.
---

# Outline Wiki Workflow

Use the `outline` MCP server tools (`list_collections`, `search_documents`, `list_documents`, `get_document`, `create_document`, `update_document`, `move_document`, `archive_document`, `delete_document`, `ask_ai`, etc.) to work with the user's Outline knowledge base.

## Before Creating or Editing Documents

1. **Discover collections first:** Call `list_collections` (or `get_collection`) to confirm exact `collectionId` values instead of guessing collection names or IDs.
2. **Search before creating:** Run `search_documents` or `list_documents` to check whether a page on the topic already exists, and inspect parent pages if nesting under `parentDocumentId`.
3. **Read full context before updating:** Fetch existing documents with `get_document` before applying edits so existing sections, links, and formatting are preserved.

## Outline Markdown Conventions

- **Do not duplicate the title:** Outline renders the document `title` field as the page heading. Start the document `text` directly with the introductory paragraph or `##` sections — do not put a leading `# Title` heading at the top of the body.
- **Native callouts:** Use Outline's container syntax for callouts:
  - `:::info` ... `:::`
  - `:::tip` ... `:::`
  - `:::warning` ... `:::`
- **Cross-references:** Preserve existing Outline document URLs/IDs when refactoring pages.

## Safety Guardrails

- Always ask the user for explicit confirmation before calling `delete_document`, `archive_document`, or performing destructive bulk overwrites across multiple documents.
- If the MCP server fails to start due to missing credentials, instruct the user to populate `/vault/secrets/outline.env` (or `~/.config/outline-mcp/env` when vault is disabled) with `OUTLINE_API_KEY` and `OUTLINE_API_URL`.
