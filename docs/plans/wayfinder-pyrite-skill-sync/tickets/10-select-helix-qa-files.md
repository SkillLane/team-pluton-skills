# Derive the Helix QA file set from the manifest (T2)

Type: `wayfinder:task` (AFK) · Status: closed 2026-11-27 · Assignee: Claude (owner session) · Blocked by: [Export fixtures and tests (T1)](09-export-fixtures-and-tests.md)

## Question

Implement task T2 of [tasks.md](../../../sdd/pyrite-sync/tasks.md) in team-pluton-skills, exactly as its row says (rules, test that
fails first, done when). Own branch/worktree, one PR, commits cite `Spec: pyrite-sync R<n>`; merge after review and
green tests (ADLC gate 6, main thread only). Pyrite files carry no Helix attribution (R19).

## Resolution (2026-11-27)

Merged [SkillLane/team-pluton-skills#56](https://github.com/SkillLane/team-pluton-skills/pull/56) after an independent review (every finding fixed or answered in the PR) and green CI. `scripts/export/select_files.py`: manifest + Helix tree listing at the pin; real repo gives 162 files, identical to the research list, 0 ols-qa files; refuses on missing SKILL.md/command, bad entry, ols-extra-refs clash.
