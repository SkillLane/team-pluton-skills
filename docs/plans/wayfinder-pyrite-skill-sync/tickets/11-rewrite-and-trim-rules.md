# Attribution rewrite and trim rules (T3)

Type: `wayfinder:task` (AFK) · Status: closed 2026-11-27 · Assignee: Claude (owner session) · Blocked by: [Derive the Helix QA file set from the manifest (T2)](10-select-helix-qa-files.md)

## Question

Implement task T3 of [tasks.md](../../../sdd/pyrite-sync/tasks.md) in team-pluton-skills, exactly as its row says (rules, test that
fails first, done when). Own branch/worktree, one PR, commits cite `Spec: pyrite-sync R<n>`; merge after review and
green tests (ADLC gate 6, main thread only). Pyrite files carry no Helix attribution (R19).

## Resolution (2026-11-27)

Merged [SkillLane/team-pluton-skills#57](https://github.com/SkillLane/team-pluton-skills/pull/57) after an independent review (every finding fixed or answered in the PR) and green CI. `scripts/export/pyrite-rewrite.tsv` + `rewrite_pyrite.py`; real set: 21 files rewritten, 0 Helix repo URLs, identifier counts unchanged, idempotent; atomic writes; real `.claude/` checked in CI.
