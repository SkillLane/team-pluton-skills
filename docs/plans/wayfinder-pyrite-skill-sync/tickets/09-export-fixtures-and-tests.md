# Export fixtures and tests (T1)

Type: `wayfinder:task` (AFK) · Status: closed 2026-11-27 · Assignee: Claude (owner session) · Blocked by: none

## Question

Implement task T1 of [tasks.md](../../../sdd/pyrite-sync/tasks.md) in team-pluton-skills, exactly as its row says (rules, test that
fails first, done when). Own branch/worktree, one PR, commits cite `Spec: pyrite-sync R<n>`; merge after review and
green tests (ADLC gate 6, main thread only). Pyrite files carry no Helix attribution (R19).

## Resolution (2026-11-27)

Merged [SkillLane/team-pluton-skills#55](https://github.com/SkillLane/team-pluton-skills/pull/55) (`bbf8b8a`):
`scripts/tests/export-lib.sh` (8 variants), `export-lib-links.py`, `export-fixtures.test.sh` (45 checks); CI `validate`
green on `df6659d`. Two review rounds, every finding fixed; `lib.sh` `t_tmp` no longer leaks temp dirs; spec R11
now states the `github.com/Thitic9203/helix` catch-all.
