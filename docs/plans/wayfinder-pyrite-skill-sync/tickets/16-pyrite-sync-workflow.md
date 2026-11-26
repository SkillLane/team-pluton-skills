# Pyrite sync workflow (T8)

Type: `wayfinder:task` (AFK) · Status: open · Assignee: — · Blocked by: [Pyrite apply step: lock, local-edit check, removals (T6)](14-pyrite-apply-and-lock.md), [Re-check Pyrite Actions PR setting (T7)](15-recheck-pyrite-actions-pr-setting.md)

## Question

Implement task T8 of [tasks.md](../../../sdd/pyrite-sync/tasks.md) in Pyrite-monorepo, exactly as its row says (rules, test that
fails first, done when). Own branch/worktree, one PR, commits cite `Spec: pyrite-sync R<n>`; merge after review and
green tests (ADLC gate 6, main thread only). Pyrite files carry no Helix attribution (R19).
