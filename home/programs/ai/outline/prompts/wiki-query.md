---
description: Query the Outline `wiki` collection with Index-first navigation
argument-hint: "<question>"
---
Follow the `outline` skill (`SKILL.md`) to run the **Query** workflow on the dedicated `wiki` collection in Outline.

Question: $ARGUMENTS

Requirements:
- Start from `wiki`'s `Index` (plus `list_documents` if helpful), then `fetch` relevant pages. Check `Sources` only to verify primary-source details.
- Cite real Outline links (`[Title](/doc/<slug-id>)`).
- If the answer produces a durable synthesis, comparison, diagram, or new connection, propose filing it back under `wiki/Syntheses` (and wait for approval before creating it unless I explicitly asked to save it).
