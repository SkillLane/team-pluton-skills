# team-pluton-skills drops the ols-qa upstream (T1)

Type: `wayfinder:task` (AFK) · Status: closed 2026-11-27 · Assignee: Claude (owner session) · Blocked by: none

## Question

Implement task T1 of [tasks.md](../../../sdd/skill-sync-simplify/tasks.md) in team-pluton-skills, exactly as its row says. Own branch, one PR per repo, commits cite `Spec: skill-sync-simplify R<n>`; merge after review and green tests (main thread only).

## Resolution (2026-11-27)

Merged as SkillLane/team-pluton-skills#62 (`53b79b1`): importer and generators take Helix and manual-maker only; the 6 `.claude/` paths, the rows-8/10 rules and the Pyrite trim rules are gone; specs helix-sync and pyrite-sync amended. Review fixes in the same PR: menu keeps options marked "(workspace only)" or "(ols-qa workspace only)", eng-test routes OLS smoke to `/eng-qa` option 10, validator check `[dropped]`, Helix-only export fixture manifest. CI `validate` green; local suite `test files: 13, failed: 0`.
