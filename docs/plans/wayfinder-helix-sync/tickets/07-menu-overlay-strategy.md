# How the eng-qa menu customisation survives each sync

Type: `wayfinder:grilling` (HITL) · Status: closed 2026-11-13 · Assignee: Claude (owner session) · Blocked by: none

## Question

The overlay patch `overlays/01-eng-qa-menu-ols.patch` no longer applies (Helix moved the menu into
`references/menu-text.md` / `references/skill-routing.md`, ticket 01). For automated syncs, is the
menu customisation a regenerated patch, a scripted rewrite rule in `rewrite-map.tsv`, a menu generated
from this repo's own list, or dropped in favour of Helix's menu?

## Resolution (2026-11-13, owner via AskUserQuestion)

Generate the eng-qa menu from this repo's own skill list (the manifest from ticket 06), so Helix moving
its menu files cannot break the sync. Retire `overlays/01-eng-qa-menu-ols.patch`.
