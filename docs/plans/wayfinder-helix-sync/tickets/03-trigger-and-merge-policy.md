# Trigger and merge policy

Type: `wayfinder:grilling` (HITL) · Status: closed 2026-11-13 · Assignee: Claude (owner session) · Blocked by: [Trigger options, Actions cost and auth](02-trigger-options-cost-auth.md)

## Question

Which trigger does the sync use (pull / push / agent-run), how often, and does a sync PR merge on its
own after checks pass or wait for the owner's approval (ADLC gate 6)?

## Resolution (2026-11-13, owner via AskUserQuestion)

- **Trigger: push from Helix.** Helix's release `publish` job sends `repository_dispatch` to this repo;
  a workflow here runs the import for that tag and opens the sync PR. Polling frequency: not applicable.
- **Merge: auto-merge when checks are green.** No human approval step on sync PRs.

Recorded risks (owner chose these over the recommended pull + review; global rules 7 and 25 — logged, not overridden):

1. A write-capable credential for this private repo must be stored as a secret in the **public** Helix repo
   (ticket 02: highest-risk option). Mitigation to decide in
   [Credential for the Helix → this-repo dispatch and sync PR](09-dispatch-credential.md).
2. Auto-merge skips ADLC gate 6 (PR approval before merge). Safe only if the gate checks are strong:
   a PR opened with `GITHUB_TOKEN` runs **no** workflows (ticket 02), so auto-merge must not be enabled
   until the PR is opened with a token that triggers `validate-skills.yml` and those checks are
   **required** on `main` — otherwise a broken import (ticket 01) would merge unchecked.
   Gate content: [Which checks gate a sync PR](08-sync-gate-checks.md).
3. Requires editing Helix's `.github/workflows/version.yml` (Helix CLAUDE.md: CI changes need the owner's go-ahead
   at implementation time) and Helix files must not name this private repo (use a secret/variable for the target).

## Amendment (2026-11-13, owner: "only paths we can do ourselves")

Push needs a credential only an org owner can create (ticket 09), so the owner switched the trigger to **pull**:
a workflow in this repo checks Helix's latest release **daily** (schedule) and on `workflow_dispatch`, using
`GITHUB_TOKEN` only. No secret anywhere, no change to Helix. Merge stays **automatic when green**: because a
`GITHUB_TOKEN` PR runs no other workflows (ticket 02), the sync job itself runs `scripts/validate-skills.sh` and the
doc drift check, opens the PR, and merges it only if they pass. Risks 1 and 3 above no longer apply; risk 2
(no human gate) remains, covered by ticket 08.
