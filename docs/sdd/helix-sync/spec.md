# Spec: automatic Helix sync with doc updates

Status: draft for owner approval (ADLC gate 3, map ticket 12) · 2026-11-13
Source of every rule: [wayfinder map](../../plans/wayfinder-helix-sync/MAP.md) tickets 01–08 (owner decisions 2026-11-13).
Amended 2026-11-27 by [skill-sync-simplify R11](../skill-sync-simplify/spec.md): ols-qa is no longer an upstream of
this repo (R7 retired, R8 and R10 narrowed).

## Scope

- In: importing **Helix** releases into `.claude/` and updating every file here that names a skill or command.
- Out: automatic sync of manual-maker (it stays on the hand-run import with its pinned SHA); importing anything
  from ols-qa (skill-sync-simplify R11);
  any credential, GitHub App, or change to the Helix repo; running `scripts/e2e/run-e2e.sh` in the sync.
- Roles: the sync workflow (bot, `GITHUB_TOKEN` only); the repo admin (runs it by hand, reads failed PRs).

## Rules

**Trigger** (ticket 03 amendment)
- R1. When the daily schedule fires, or an admin runs the workflow by hand, the sync must read Helix's latest
  `v*` release and compare it with the Helix pin recorded here; when equal it must stop without opening a PR.
- R2. The sync must use only `GITHUB_TOKEN`; it must not need any secret or any change in Helix.
- R3. A manual run must accept an optional Helix tag, so an admin can re-sync or pin an older release.

**Import** (tickets 01, 04, 05)
- R4. The import must copy each Helix skill's procedure from `skills/procedures/<skill>/` into this repo.
- R5. The list of Helix skills and commands must be derived from the Helix release itself, not from a hand-kept
  list; maintainer-only commands (`helix-check`, `helix-release`) must be excluded.
- R6. Each Helix command must be exposed as `eng-qa-<name>` (the router as `eng-qa`), and each skill must be in
  the qa pack (`scripts/packs/qa.txt`).
- R7. Retired 2026-11-27 (skill-sync-simplify R11): the import must not read ols-qa at all, so there is no overlap
  to resolve. (Was: when a skill exists in both Helix and ols-qa, the Helix copy must win.)
- R8. A Helix-only sync must reuse the manual-maker pin already recorded here, unchanged.
- R9. Links from imported skills to their procedures must stay relative and resolve inside this repo; the import
  must not rewire them to GitHub URLs.
- R10. The `eng-qa` menu must be generated from this repo's manifest; `overlays/01-eng-qa-menu-ols.patch` is retired.
  An option Helix marks "(workspace only)" whose skill this repo does not ship must stay exactly as Helix wrote it,
  so the menu numbers keep matching Helix's `skill-routing.md` rows (skill-sync-simplify R11).

**Manifest and docs** (ticket 06)
- R11. Each import must write one manifest (skills, commands, `eng-qa-*` names, source upstream, pins).
- R12. Skill/command tables and lists in README.md, docs/ONBOARDING.md, docs/skill-sources.md,
  scripts/packs/qa.txt and the scripts/e2e case list must be generated from the manifest.
- R12b. (17/Nov/2026) Every imported skill must have an Ownership Table row in CONTRIBUTING.md: when the manifest names a
  skill with no `` `<name>/SKILL.md` `` row, gen-docs adds one (owner QA, "แก้ที่ต้นทาง (<source>)", the `/eng-qa-*` command)
  inside the table, after the rows of the same source. Existing rows are never changed. The drift check fails while a
  manifest skill has no row. Why: helix #59 added `taskfolio-log-workflow`, and sync PR #51 stopped on validate-skills 2b
  ("skills with no owner row") until a person added the row; owner 17/Nov/2026 asked for this to be automatic.
- R13. Each sync PR must add a changelog entry and bump the plugin version, because merges by `GITHUB_TOKEN`
  do not start `auto-changelog.yml` or `bump-plugin-version.yml`.

**Gate and merge** (tickets 03, 08)
- R14. If the import fails at any step, the sync must stop before opening a PR and must leave `main` untouched.
- R15. The sync must merge its PR automatically only when all of these pass inside the job: clean import (R14),
  `scripts/validate-skills.sh`, the procedures-vendored check (R9, R4), and the doc drift check (R16).
- R16. A drift check must fail when any file names a skill or command that the manifest does not list, or when a
  manifest entry is missing from a generated section. It must also run on every human PR (validate-skills.yml).
- R17. When a gate check fails, the PR must stay open, unmerged, with the failing check and its output in the body,
  and the workflow run must fail red so the failure is never silent (owner 27 Nov 2026, after PR #54 sat unmerged
  behind a green run for a week).
- R18. The sync must not run `scripts/e2e/run-e2e.sh` (metered `claude -p`, global rule 3).
- R19. At most one sync PR may be open at a time; a newer release must update that PR instead of opening another.

## Edge cases

- Helix renames or removes a skill: the derived list (R5) drops it; generated docs and the pack follow (R12).
- Helix moves its layout again: R4/R9 checks fail, so the PR stays open (R17) instead of merging a broken tree.
- A human edits a generated section by hand: the drift check (R16) fails on their PR.

## Done when

- The sync workflow runs on schedule and by hand, using no secret.
- A dry run against the latest Helix release produces a PR that passes all four checks.
- One real Helix release flows to a merged change here with docs, changelog and plugin version updated.
- A deliberately broken import (fixture) leaves `main` untouched and the PR, if any, unmerged with the failure shown.
- The drift check fails a human PR that hand-edits a generated table.
