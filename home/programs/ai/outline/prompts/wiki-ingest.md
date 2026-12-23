---
description: Ingest a source into the Outline `wiki` collection and update related pages
argument-hint: "[source URL, text, or document]"
---
Follow the `outline` skill (`SKILL.md`) to run the **Ingest** workflow on the dedicated `wiki` collection in Outline.

Target source: ${@:-check `wiki/Sources` for documents that do not yet have a corresponding page in `Summaries` / `Index`}

Requirements:
- Keep `wiki/Sources` strictly immutable after saving a new snapshot (do not edit existing source documents).
- Read `Index` (and `Schema`, if present) first.
- For a single source, briefly present key takeaways, potential contradictions, and planned page updates before writing (unless I asked to proceed immediately or batch-ingest).
- Compile a `Summaries` page, patch affected `Entities`/`Concepts`/`Syntheses`/`Overview` pages with `editMode: "patch"`, use real Outline links (`[Title](/doc/<slug-id>)`), flag contradictions with `:::warning`, update `Index`, and prepend an `ingest` entry below `## Entries` in `Log`.
