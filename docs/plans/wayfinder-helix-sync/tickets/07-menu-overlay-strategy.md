# How the eng-qa menu customisation survives each sync

Type: `wayfinder:grilling` (HITL) · Status: open · Assignee: — · Blocked by: none

## Question

The overlay patch `overlays/01-eng-qa-menu-ols.patch` no longer applies (Helix moved the menu into
`references/menu-text.md` / `references/skill-routing.md`, ticket 01). For automated syncs, is the
menu customisation a regenerated patch, a scripted rewrite rule in `rewrite-map.tsv`, a menu generated
from this repo's own list, or dropped in favour of Helix's menu?
