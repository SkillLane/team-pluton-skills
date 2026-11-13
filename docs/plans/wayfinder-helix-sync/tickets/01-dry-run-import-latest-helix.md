# Dry-run the current import against the latest Helix release

Type: `wayfinder:research` (AFK) · Status: open · Assignee: — · Blocked by: none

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
