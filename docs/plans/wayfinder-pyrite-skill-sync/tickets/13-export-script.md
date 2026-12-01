# Export script: temp dir, rules, gates (T5)

Type: `wayfinder:task` (AFK) · Status: closed 2026-11-27 · Assignee: Claude (owner session) · Blocked by: [Attribution rewrite and trim rules (T3)](11-rewrite-and-trim-rules.md), [Leak, broken-link and skill-shape gates (T4)](12-export-gates.md)

## Question

Implement task T5 of [tasks.md](../../../sdd/pyrite-sync/tasks.md) in team-pluton-skills, exactly as its row says (rules, test that
fails first, done when). Own branch/worktree, one PR, commits cite `Spec: pyrite-sync R<n>`; merge after review and
green tests (ADLC gate 6, main thread only). Pyrite files carry no Helix attribution (R19).

## Resolution (2026-11-27)

Merged [SkillLane/team-pluton-skills#59](https://github.com/SkillLane/team-pluton-skills/pull/59) after an independent review (every finding fixed or answered in the PR) and green CI. `scripts/export/export-pyrite.sh`; real run fetches the Helix listing with no credential, 162 files, gates green, meta with source commit, plugin version, Helix pin.
