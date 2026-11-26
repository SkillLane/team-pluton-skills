# Write the SDD spec, plan and tasks for the Pyrite skill sync

Type: `wayfinder:task` (AFK) · Status: closed 2026-11-26 · Assignee: Claude (owner session) · Blocked by: [Rewrite rules for Helix wording in the Pyrite copy](03-helix-wording-rewrite-rules.md), [Schedule and gate checks for the Pyrite sync job](04-pyrite-sync-schedule-and-gates.md), [Owner creates the read credential and stores it in Pyrite](05-owner-adds-read-credential.md)

## Question

Write the SDD spec, plan and tasks from the decisions above and merge them to main as docs before any code.
Code now lands in two repos (export step + gates in team-pluton-skills, scheduled job in Pyrite-monorepo), so
decide where the SDD folder lives; anything written into Pyrite carries no Helix attribution.

## Resolution (2026-11-26)

Written to **this repo**: [`docs/sdd/pyrite-sync/`](../../../sdd/pyrite-sync/spec.md) (spec R1-R19, plan, tasks T1-T9).
Location decided from precedent (`docs/sdd/helix-sync/`): most of the code (export step, rules, gates) lands here, and
the rules must name Helix, which Pyrite files must not (R9, R19). Pyrite gets the workflow and `apply.py`; their
header and PR text cite "SkillLane/team-pluton-skills `docs/sdd/pyrite-sync` R<n>" without Helix.
Measured while writing: Pyrite already allows Actions to create and approve PRs
(`can_approve_pull_request_reviews: true`, `default_workflow_permissions: write`), so T7 is only a re-check.
