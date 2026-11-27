# Owner enables Actions PR write in ols-qa (T4)

Type: `wayfinder:task` (HITL) · Status: closed 2026-11-27 · Assignee: Claude (owner session) · Blocked by: none

## Question

Implement task T4 of [tasks.md](../../../sdd/skill-sync-simplify/tasks.md) in ols-qa, exactly as its row says. Own branch, one PR per repo, commits cite `Spec: skill-sync-simplify R<n>`; merge after review and green tests (main thread only).

## Resolution (2026-11-27)

The owner ran `gh api -X PUT repos/Thitic9203/ols-qa/actions/permissions/workflow -f default_workflow_permissions=write -F can_approve_pull_request_reviews=true`. Re-checked: `{"default_workflow_permissions":"write","can_approve_pull_request_reviews":true}`.
