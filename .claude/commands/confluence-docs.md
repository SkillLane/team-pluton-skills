---
description: Replace mock content in a Confluence doc-space with real data — intake, source every value, preserve page structure, 5-layer review, then publish via Atlassian MCP.
argument-hint: อัปเดต confluence <doc-type>  |  populate the doc space
---

# /confluence-docs — replace mock Confluence content with real data

The user's request:

> $ARGUMENTS

**Read and follow [the `confluence-docs` skill](../skills/confluence-docs/SKILL.md)** — this project's copy
under `.claude/skills/confluence-docs/` — end to end: its write-capability preflight, its intake, its
mandatory confirmation gate, and its 5-layer review before any publish. Do not re-plan the workflow here.

If `$ARGUMENTS` is empty, start the skill anyway and let its intake ask which doc-type to work on.

Publishing to Confluence is outward-facing: never publish before the user has confirmed the intake summary
and the review verdict is 5/5. If the Atlassian MCP is not connected, stop and tell the user — do not
improvise edits by another route.

Part of the **Manual** pack (with `/manual-maker` and `/screen-record`), separate from the `/eng-qa` menu.
