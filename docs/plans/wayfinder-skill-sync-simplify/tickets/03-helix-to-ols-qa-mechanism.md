# How Helix reaches ols-qa, and what guards the shared files

Type: `wayfinder:grilling` (HITL) · Status: closed 2026-11-27 · Assignee: Claude (owner session) · Blocked by: [What runs the ols-qa ↔ Helix sync today](01-current-ols-qa-helix-machinery.md), [Which files in ols-qa are shared with Helix, and which are OLS-only](02-shared-vs-ols-only-files.md)

## Question

What carries a Helix release into ols-qa (an ols-qa workflow that pulls on a schedule, like `helix-sync.yml`, or
something else), which files it may write (shared only; OLS-only files never touched), which gates it runs, and what
happens when a shared file was edited in ols-qa (fail the run, or overwrite)?

## Resolution (2026-11-27, decided from precedent: helix-sync map tickets 03/05/08 and pyrite-sync R14/R17/R18; no extra question)

1. **Carrier:** a new `helix-sync.yml` workflow in **ols-qa** pulls the latest Helix `v*` release daily (02:17 UTC, the
   same slot as team-pluton-skills) plus `workflow_dispatch(tag)`, with `GITHUB_TOKEN` only. Helix and ols-qa are
   both public, so no secret is needed. It opens one PR on `bot/helix-sync` and squash-merges it when every gate passes.
2. **Scope it may write:** `skills/`, `references/`, `commands/` paths that exist in Helix at the release tag, minus a
   keep-list stored in ols-qa (today: `commands/test-data-prep.md`, ticket 02). New Helix files are added and files
   Helix removed are deleted, but only paths the sync wrote before (tracked in a lock, like Pyrite's). OLS-only files
   (`references/ols-*.md`, `qa-capture-tooling.md`, smoke-test, content-takedown, `retest-usage`, `sync-tc-result`)
   and everything outside the three folders (`docs/`, `scripts/`, secret guard, hooks) are never touched.
3. **Gates, inside the job:** ols-qa's own suite (`scripts/run-test-suites.sh` / the `tests.yml` steps: tool tests,
   `check-no-secrets.sh`, sdd-gate) on the synced tree. All green: merge. Any red: the run fails red, the PR stays
   open with the reason (helix-sync R17 as amended 27 Nov), and nothing merges.
4. **A shared file edited in ols-qa:** the run **fails red** naming the file, and never overwrites it (same as Pyrite
   R14). To stop it happening at all, an ols-qa CI check fails any human PR that changes a sync-owned path (the lock
   lists them). This answers the "guard" fog patch on the ols-qa side.
5. **Owner step needed (task):** ols-qa Actions are read-only today (`default_workflow_permissions: read`,
   `can_approve_pull_request_reviews: false`, measured). The owner must allow Actions to create PRs and give them
   write permission before the first run, the same one-time setting team-pluton-skills has.
