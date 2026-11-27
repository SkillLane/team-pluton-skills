# ols-qa guard on sync-owned paths (T3)

Type: `wayfinder:task` (AFK) · Status: closed 2026-11-27 · Assignee: Claude (owner session) · Blocked by: [ols-qa apply step with keep-list and lock (T2)](09-ols-qa-apply-lock.md)

## Question

Implement task T3 of [tasks.md](../../../sdd/skill-sync-simplify/tasks.md) in ols-qa, exactly as its row says. Own branch, one PR per repo, commits cite `Spec: skill-sync-simplify R<n>`; merge after review and green tests (main thread only).

## Resolution (2026-11-27)

`tools/helix-sync-pull/guard.js` runs as the `Helix sync guard` step in ols-qa `tests.yml` (Thitic9203/ols-qa#310); `guard.test.js` shows red on a planted owned-path change and green otherwise.
