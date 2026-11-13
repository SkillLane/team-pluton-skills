# Which checks gate a sync PR

Type: `wayfinder:grilling` (HITL) · Status: open · Assignee: — · Blocked by: [Trigger and merge policy](03-trigger-and-merge-policy.md)

## Question

Which checks must pass before a sync PR can merge: `validate-skills.sh` (in-job or via App/PAT token),
a new check that procedures are vendored (not rewired to GitHub URLs), a doc drift check, and whether
`scripts/e2e/run-e2e.sh` (metered `claude -p`, 26 commands) runs per sync, per N syncs, or never?
