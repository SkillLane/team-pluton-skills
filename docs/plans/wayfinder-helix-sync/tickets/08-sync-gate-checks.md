# Which checks gate a sync PR

Type: `wayfinder:grilling` (HITL) · Status: closed 2026-11-13 · Assignee: Claude (owner session) · Blocked by: none

## Question

Which checks must pass before a sync PR can merge: `validate-skills.sh` (in-job or via App/PAT token),
a new check that procedures are vendored (not rewired to GitHub URLs), a doc drift check, and whether
`scripts/e2e/run-e2e.sh` (metered `claude -p`, 26 commands) runs per sync, per N syncs, or never?

## Resolution (2026-11-13, owner via AskUserQuestion)

The sync job auto-merges only if **all four** pass, run inside the job (a `GITHUB_TOKEN` PR runs no other workflow):

1. **Clean import** — the import finishes without error on a fresh checkout; any failure stops the job before a PR
   is opened (ticket 01: a failed run leaves a half-imported tree).
2. **`scripts/validate-skills.sh`** — the existing validator.
3. **Procedures vendored** — new check: every imported skill's procedure (`WORKFLOW.md`) exists in this repo and no
   relative skill/procedure link was rewired to a GitHub URL (ticket 01: the validator misses this).
4. **Doc drift** — every file naming a skill or command matches the manifest (ticket 06).

A failing check leaves the PR open (not merged) with the failure in its body. `scripts/e2e/run-e2e.sh` is **not**
run by the sync: it calls `claude -p` 26 times (metered cost, global rule 3); the owner runs it by hand when wanted.
