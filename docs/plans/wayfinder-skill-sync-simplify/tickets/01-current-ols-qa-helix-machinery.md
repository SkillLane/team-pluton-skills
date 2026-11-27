# What runs the ols-qa ↔ Helix sync today

Type: `wayfinder:research` (AFK) · Status: open · Assignee: — · Blocked by: none

## Question

List every piece that moves skill files between ols-qa and Helix today, in either direction, and where each runs:
git hooks in ols-qa (post-commit → `scripts/sync-skills-to-helix.sh`, PR mode), Helix workflows, the pluton-ai-agent
VM timer route (`docs/sdd/helix-auto-sync`, `scripts/ols/vm/helix-sync.mjs`?), launchd or cron jobs, and any manual
procedure (memory: new Helix skills are vendored into ols-qa by hand via `helix-parity.sh`). For each: repo, file,
trigger, credentials it uses, and whether it is active (last run or last commit it produced). Cite paths and commits.
