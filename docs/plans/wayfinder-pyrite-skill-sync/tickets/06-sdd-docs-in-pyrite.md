# Write the SDD spec, plan and tasks for the Pyrite skill sync

Type: `wayfinder:task` (AFK) · Status: open · Assignee: — · Blocked by: [Rewrite rules for Helix wording in the Pyrite copy](03-helix-wording-rewrite-rules.md), [Schedule and gate checks for the Pyrite sync job](04-pyrite-sync-schedule-and-gates.md), [Owner creates the read credential and stores it in Pyrite](05-owner-adds-read-credential.md)

## Question

Write the SDD spec, plan and tasks from the decisions above and merge them to main as docs before any code.
Code now lands in two repos (export step + gates in team-pluton-skills, scheduled job in Pyrite-monorepo), so
decide where the SDD folder lives; anything written into Pyrite carries no Helix attribution.
