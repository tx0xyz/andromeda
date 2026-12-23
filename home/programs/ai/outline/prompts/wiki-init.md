---
description: Bootstrap the dedicated Outline `wiki` collection with LLM Wiki structure
argument-hint: "[schema/taxonomy notes]"
---
Follow the `outline` skill (`SKILL.md`) to run the **Bootstrap (`init`)** workflow on the dedicated `wiki` collection in Outline.

1. Call `list_collections` to find `wiki`. If it does not exist, ask for my explicit confirmation before calling `create_collection`.
2. Create any missing scaffold root documents (`Index`, `Log` with `## Entries`, `Sources`, `Summaries`, `Entities`, `Concepts`, `Syntheses`, and optionally `Overview`/`Schema`) without modifying existing pages.
3. Populate `Index` from any existing documents in `wiki` and prepend an `init` entry directly below `## Entries` in `Log`.

Optional schema/taxonomy notes: ${@:-use the default LLM Wiki schema from SKILL.md}
