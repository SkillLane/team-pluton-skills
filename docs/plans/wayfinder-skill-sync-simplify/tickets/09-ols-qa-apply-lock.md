# ols-qa apply step with keep-list and lock (T2)

Type: `wayfinder:task` (AFK) · Status: closed 2026-11-27 · Assignee: Claude (owner session) · Blocked by: none

## Question

Implement task T2 of [tasks.md](../../../sdd/skill-sync-simplify/tasks.md) in ols-qa, exactly as its row says. Own branch, one PR per repo, commits cite `Spec: skill-sync-simplify R<n>`; merge after review and green tests (main thread only).

## Resolution (2026-11-27)

`scripts/helix-sync/apply.py`, `helix-keep.txt` and `.helix-sync.lock` landed in Thitic9203/ols-qa#310 (merged 2026-11-27, `119ccf3`), each rule covered by `tools/helix-sync-pull/apply.test.js` (CI node-tests green).
