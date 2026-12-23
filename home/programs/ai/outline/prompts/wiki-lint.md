---
description: Run a Lint health-check on the Outline `wiki` collection
argument-hint: "[focus]"
---
Follow the `outline` skill (`SKILL.md`) to run the **Lint** workflow on the dedicated `wiki` collection in Outline.

Focus: ${@:-full collection health}

Requirements:
- Compare `list_collection_documents` against `Index` and inspect `Log`.
- Check for `Index` drift, un-ingested `Sources` docs, contradictions/stale claims, orphan pages, recurring concepts/entities lacking their own page, and knowledge gaps.
- Auto-apply safe patches (`editMode: "patch"`): `Index` sync, missing cross-links, and `:::warning` contradiction notes.
- Ask explicit confirmation before any structural or destructive change (`move_document`, `delete_document`, merging/splitting pages).
- Prepend a `lint` entry directly below `## Entries` in `Log`.
