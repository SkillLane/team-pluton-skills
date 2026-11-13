# Dry-run the current import against the latest Helix release

Type: `wayfinder:research` (AFK) · Status: closed 2026-11-13 · Assignee: Claude · Blocked by: none

## Question

If `scripts/import/import-upstream.sh` runs today with the latest Helix release tag (keeping the
currently pinned ols-qa and manual-maker SHAs), what breaks and what drifts?

Report with evidence (`path:line`, real command output):

- Does it run to completion? Which step fails (layout change to `skills/procedures/*-workflow/`,
  missing skills, `rewrite-map.tsv`, `overlays/*.patch`, `resolve_links.py`, `validate-skills.sh`)?
- Skills/commands Helix has now that `HELIX_SKILLS` / `HELIX_COMMANDS` lack (e.g. tc-change-format,
  test-data-prep, review-result) and skills that now exist in **both** Helix and ols-qa.
- Which docs in this repo would be stale after the import (README tables, ONBOARDING, packs/*.txt,
  e2e command list, changelog).
- Can the script take a Helix-only update (reuse the last ols-qa / manual-maker SHAs) without code changes?

Run in a throwaway worktree; do not commit to main.

## Resolution (2026-11-13)

Full findings: [01-dry-run-findings.md](https://github.com/SkillLane/team-pluton-skills/blob/research/helix-sync-dry-run/docs/plans/wayfinder-helix-sync/research/01-dry-run-findings.md) (branch `research/helix-sync-dry-run`, ce9fc5b).

- Import at Helix v1.5.196 (d9d9a8c; previous pin e419bbd = v1.5.93) **fails** at `overlays/01-eng-qa-menu-ols.patch`
  (all hunks rejected; Helix moved the menu into `references/menu-text.md` / `skill-routing.md`), after deleting
  the old import-owned paths, so a failed run leaves a half-imported tree.
- Helix moved procedures from `skills/deprecated/` to `skills/procedures/<skill>/WORKFLOW.md`; the script still
  copies `deprecated/` only (`import-upstream.sh:53,64`, verified), so procedures are dropped silently and
  `resolve_links.py` rewires their links to GitHub URLs. `validate-skills.sh` does not catch it.
- Helix skills not in the import lists: tc-change-format, test-data-prep, review-result (+ maintainer commands
  helix-check, helix-release). test-data-prep and review-result also exist in ols-qa and differ; OLS copy runs second and wins silently.
- Stale docs: README.md:62-73,83 · docs/ONBOARDING.md:46,66,150 · docs/skill-sources.md:13-15 · changelog
  e419bbd citations · scripts/packs/qa.txt · scripts/e2e/run-e2e.sh cases · validate_skills.py menu check.
- Helix-only update is possible by argument (reuse other SHAs) but needs script changes to work.
- `scripts/e2e/run-e2e.sh` not run: it calls `claude -p` for 26 commands (metered model usage, needs owner approval).
