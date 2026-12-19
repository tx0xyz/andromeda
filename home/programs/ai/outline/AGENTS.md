# Outline Long-Term Memory

Outline (`https://docs.nyxiz.xyz`, MCP server `outline`) is the user's shared long-term memory and knowledge base across sessions and agents.

## Proactive Recall

- Before answering questions or making changes involving the user's infrastructure, homelab, projects (`infra`, `nnless.cc`, etc.), preferences, prior decisions, or recurring workflows, check Outline (`list_collections`, `list_documents`, `fetch`) for existing context.

## Proactive Recording

- After completing meaningful work or discovering durable facts, update Outline without waiting to be asked:
  - **Domain & system documentation** (hosts, network, services, architecture, runbooks, audits) -> update or add documents in the matching topic collection (`infra`, `nnless.cc`, etc.).
  - **Cross-project agent memory** (user preferences, working style, environment quirks, cross-repo decisions, lessons learned) -> maintain living topic pages in the `memory` collection.

## Quality & Hygiene

- Record only durable, reusable knowledge—never transient debugging logs, raw command output, or facts trivial to read from the current repository.
- Search before creating and prefer `update_document` with `editMode: "patch"` over rewriting entire pages or creating duplicates.
- Update or prune superseded facts instead of appending contradictions; date time-sensitive entries (`YYYY-MM-DD`).

## Hard Safety Rules

- Never store secrets (API keys, tokens, passwords, private keys, cookies, session strings) in Outline; reference secret file paths or Bitwarden entries instead.
- Always ask explicit user confirmation before deleting/archiving documents (`delete_document`), moving documents (`move_document`), or creating/updating/deleting collections.

Refer to the `outline` skill (`SKILL.md`) for detailed native MCP tool usage, memory page conventions, and Outline Markdown formatting.
