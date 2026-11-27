# Write the SDD spec, plan and tasks for the simplified sync

Type: `wayfinder:task` (AFK) · Status: closed 2026-11-27 · Assignee: Claude (owner session) · Blocked by: [How Helix reaches ols-qa, and what guards the shared files](03-helix-to-ols-qa-mechanism.md), [Retire the ols-qa → Helix leg](04-retire-ols-qa-to-helix.md), [Drop the OLS skills from team-pluton-skills](05-drop-ols-skills-from-team-repo.md)

## Question

Write spec, plan and tasks from the decisions above; decide where the SDD folder lives (the code lands in ols-qa,
Helix or pluton-ai-agent, and this repo); merge them to main as docs before code.

## Resolution (2026-11-27)

Written to this repo: [`docs/sdd/skill-sync-simplify/`](../../../sdd/skill-sync-simplify/spec.md) (R1-R11, T1-T8). The folder lives here, beside helix-sync and pyrite-sync, because the effort spans four repos and the earlier sync specs are here.
