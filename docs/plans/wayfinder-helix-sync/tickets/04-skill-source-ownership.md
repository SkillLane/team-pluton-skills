# Source of truth for skills that exist in both Helix and ols-qa

Type: `wayfinder:grilling` (HITL) · Status: closed 2026-11-13 · Assignee: Claude (owner session) · Blocked by: none

## Question

For each skill present in both Helix and ols-qa (list from ticket 01), which upstream does this repo
take it from once Helix syncs automatically and ols-qa stays manual?

## Resolution (2026-11-13, owner via AskUserQuestion)

Take test-data-prep and review-result **from Helix** (matches the Helix-only scope). Remove them from
`OLS_SKILLS` / `OLS_COMMANDS` so the ols-qa copy no longer overwrites the Helix one. OLS-only content
in the ols-qa versions is accepted as lost here.
