# First real sync into Pyrite (T9)

Type: `wayfinder:task` (AFK) · Status: open (waiting for the first scheduled run) · Assignee: Claude (owner session) · Blocked by: [Pyrite sync workflow (T8)](16-pyrite-sync-workflow.md)

## Question

Implement task T9 of [tasks.md](../../../sdd/pyrite-sync/tasks.md) in both, exactly as its row says (rules, test that
fails first, done when). Own branch/worktree, one PR, commits cite `Spec: pyrite-sync R<n>`; merge after review and
green tests (ADLC gate 6, main thread only). Pyrite files carry no Helix attribution (R19).

## Progress (2026-11-27)

- First real sync done: [run 45920386180](https://github.com/SkillLane/Pyrite-monorepo/actions/runs/45920386180) merged
  [Pyrite #8](https://github.com/SkillLane/Pyrite-monorepo/pull/8) with no human step: 162 files + lock, source `ec83699`,
  version 1.1.16, lock hashes match, 0 ols-qa files, 0 Helix repo links in tracked files.
- README section added in Pyrite #9.
- Left: see one **scheduled** run (03:17 UTC) pick up a `helix-sync.yml` merge here and merge it in Pyrite. Close this
  ticket with that run's link.
- 2026-11-27: the whole chain ran on a real upstream change. The Helix sync had been stuck since 20 Nov: PR #54
  failed `validate-skills` on `manual-maker:screen-record` left in QA files. Root cause: the prefix rule was
  manual-scope only. Fixed in #60 with a test. A re-run merged #54 (Helix v1.5.226), and the Pyrite sync then merged
  [Pyrite #10](https://github.com/SkillLane/Pyrite-monorepo/pull/10) (plugin version 1.1.17, 162 files, 0 Helix
  repo links). Only the scheduled-run observation is left.
