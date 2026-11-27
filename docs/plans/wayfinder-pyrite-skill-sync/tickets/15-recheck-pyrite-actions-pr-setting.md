# Re-check Pyrite Actions PR setting (T7)

Type: `wayfinder:task` (AFK) · Status: closed 2026-11-27 · Assignee: Claude (owner session) · Blocked by: none

## Question

Implement task T7 of [tasks.md](../../../sdd/pyrite-sync/tasks.md) in Pyrite-monorepo, exactly as its row says (rules, test that
fails first, done when). Own branch/worktree, one PR, commits cite `Spec: pyrite-sync R<n>`; merge after review and
green tests (ADLC gate 6, main thread only). Pyrite files carry no Helix attribution (R19).

## Resolution (2026-11-27)

Re-checked before T8: `can_approve_pull_request_reviews: true`, `default_workflow_permissions: write`, Actions enabled.
