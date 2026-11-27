# Pyrite apply step: lock, local-edit check, removals (T6)

Type: `wayfinder:task` (AFK) · Status: closed 2026-11-27 · Assignee: Claude (owner session) · Blocked by: [Export script: temp dir, rules, gates (T5)](13-export-script.md)

## Question

Implement task T6 of [tasks.md](../../../sdd/pyrite-sync/tasks.md) in Pyrite-monorepo, exactly as its row says (rules, test that
fails first, done when). Own branch/worktree, one PR, commits cite `Spec: pyrite-sync R<n>`; merge after review and
green tests (ADLC gate 6, main thread only). Pyrite files carry no Helix attribution (R19).

## Resolution (2026-11-27)

Merged [SkillLane/Pyrite-monorepo#6](https://github.com/SkillLane/Pyrite-monorepo/pull/6) after an independent review (1 bug, 6 risks, all fixed with tests). `scripts/skill-sync/apply.py` + 25 tests; refuses local edits/deletes, unowned files, bad lock lines, symlinks; staged writes; no-op writes nothing. Pyrite has no CI yet: the suite ran locally (25 passed) and T8's workflow runs it before every apply.
