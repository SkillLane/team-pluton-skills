# Write the SDD spec, plan and tasks for the Helix sync

Type: `wayfinder:task` (AFK) · Status: closed 2026-11-13 · Assignee: Claude (owner session) · Blocked by: none

## Question

Turn tickets 01–08 into `docs/sdd/helix-sync/spec.md` (numbered rules with sources, Done-when lines),
`plan.md` (files touched: import-upstream.sh, resolve_links.py, rewrite-map.tsv, overlay retirement, manifest +
generators, drift check, procedures check, sync workflow, docs; risks) and `tasks.md` (each task names its rule,
a test that fails first, and done criteria). Merge to main as docs. Also write SPEC.md in this folder linking them.

## Resolution (2026-11-13)

Written: [spec.md](../../../sdd/helix-sync/spec.md) (R1–R19), [plan.md](../../../sdd/helix-sync/plan.md), [tasks.md](../../../sdd/helix-sync/tasks.md) (T1–T9), and [SPEC.md](../SPEC.md). New finding while writing: merges by `GITHUB_TOKEN` skip `auto-changelog.yml` and the bump workflows, so the sync writes the changelog and version bumps itself (R13).
