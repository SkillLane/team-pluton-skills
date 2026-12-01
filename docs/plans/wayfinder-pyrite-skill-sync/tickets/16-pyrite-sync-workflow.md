# Pyrite sync workflow (T8)

Type: `wayfinder:task` (AFK) · Status: closed 2026-11-27 · Assignee: Claude (owner session) · Blocked by: [Pyrite apply step: lock, local-edit check, removals (T6)](14-pyrite-apply-and-lock.md), [Re-check Pyrite Actions PR setting (T7)](15-recheck-pyrite-actions-pr-setting.md)

## Question

Implement task T8 of [tasks.md](../../../sdd/pyrite-sync/tasks.md) in Pyrite-monorepo, exactly as its row says (rules, test that
fails first, done when). Own branch/worktree, one PR, commits cite `Spec: pyrite-sync R<n>`; merge after review and
green tests (ADLC gate 6, main thread only). Pyrite files carry no Helix attribution (R19).

## Resolution (2026-11-27)

Merged [Pyrite #7](https://github.com/SkillLane/Pyrite-monorepo/pull/7) (manual) and [Pyrite #9](https://github.com/SkillLane/Pyrite-monorepo/pull/9) (daily `17 3 * * *`). Review: 2 bugs, 4 risks fixed; the owner chose to move the deploy key into environment `team-skills-sync` (main only): new key `171268626`, old key `171230799` and the repo-level secret removed. Spec R18 amended by the owner (failed export = red run, no PR). Manual runs: planted leak failed red at `check_leak` with no PR ([run](https://github.com/SkillLane/Pyrite-monorepo/actions/runs/45920294563)); main merged the first sync; unchanged source opened no PR ([run](https://github.com/SkillLane/Pyrite-monorepo/actions/runs/45920602232)). `actions/checkout` with `ssh-key` proven in Actions.
