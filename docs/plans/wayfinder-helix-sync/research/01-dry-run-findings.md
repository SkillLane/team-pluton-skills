# 01 Dry-run: import-upstream.sh against latest Helix (findings)

Date 2026-11-13 · worktree branch `research/helix-sync-dry-run` (from main 0a82c2e) · nothing pushed, upstream repos untouched.

## Inputs
| Repo | SHA used | Source of pin |
|------|----------|---------------|
| helix | `d9d9a8cb3832541fd6f0e1635b26bc1a6828985d` = tag `v1.5.196` (VERSION 1.5.196) | `git fetch --tags` then `git rev-list -n1 v1.5.196` |
| ols-qa | `94a9882d8f46cc8f5bcfa6a682ee28c250fb23e4` (was 1.46.33; sibling main is now v1.55.188, 901 commits ahead) | `docs/skill-sources.md:14`, changelogs |
| manual-maker | `ed9f3111c1d2a6590aef25df29fbdded06f4d1af` | `docs/skill-sources.md:15`, `docs/changelog/20260927_manual_maker.md:19` |

Previous helix pin was `e419bbd` (VERSION 1.5.93): `docs/skill-sources.md:13`. So the gap is 1.5.93 to 1.5.196.
Discrepancy to fix: `docs/plans/2026-09-27-qa-manual-skills-import.md:119` says manual-maker `bb175c4`, but skill-sources and changelogs say `ed9f311`. Both commits exist in the sibling; I used `ed9f311` (the recorded import pin). The old Helix branch the script reads must be given as a SHA: the script has no "latest tag" resolver.

Command (cwd = worktree):
`HELIX_REPO=... OLS_QA_REPO=... MANUAL_MAKER_REPO=... bash scripts/import/import-upstream.sh d9d9a8c... 94a9882... ed9f311...`

## Q1. Does it run to completion?
No. exit 1. Everything up to the overlay step runs; the first failure is the overlay.
- extract, clean, copy, `resolve_links.py` (`resolve_links: copied 6 linked file(s), rewired 120 link(s) to upstream URLs`), `rewrite.py` (rewrite-map.tsv) all succeed.
- FAIL at `scripts/import/overlays/01-eng-qa-menu-ols.patch` (script line `patch -p1 --forward`):
  `No such line 27 in input file`, `1 out of 1 hunks failed ... .claude/commands/eng-qa.md.rej`, `.claude/references/menu-text.md.rej` (1 of 1), `.claude/skills/helix/SKILL.md.rej` (2 of 2), then `error: overlay 01-eng-qa-menu-ols.patch no longer applies`.
  Cause: Helix rewrote the menu/router text (menu now lives in `references/menu-text.md` + `references/skill-routing.md`, `commands/helix.md` is a thin entry). The patch (which changes "1-8" to "1-12" and lists 4 ols-qa workflows) has no matching context.
- Script is not atomic: it deletes the old import-owned paths first, so a failed run leaves the tree half-imported (112 files changed, +1755/-6935 in the worktree). Only safe in a throwaway worktree or with a clean `git checkout` after.
- No missing-skill failure: all 8 HELIX_SKILLS and all 8 commands still exist at v1.5.196 (`git ls-tree`).
- `scripts/validate-skills.sh` on the post-failure tree: `64 passed, 1 failed`; the one fail is `/eng-qa menu misses workflows` (direct result of the overlay not applying). Log run took more than 2 minutes.
- `scripts/e2e/run-e2e.sh`: NOT run. It needs a logged-in `claude` CLI and runs `claude -p` for 26 commands (`run-e2e.sh:9,14`, `:3-4`), which is metered model usage, so it needs owner approval (global rule 3). It would also fail on this tree (menu check expects `Smoke Test,Content Takedown` in menu-text).

## Q2. Layout change, new skills, overlaps
Silent layout break (the important one): Helix moved the full procedures from `skills/deprecated/<skill>/` to `skills/procedures/<skill>/` (65 files, with `WORKFLOW.md`). Helix `skills/deprecated` no longer exists at v1.5.196.
- `import-upstream.sh` still copies only `skills/deprecated/$s` (`[ -d ... ] && cp`), which is a silent no-op when absent. It also deletes `.claude/skills/deprecated` first. Result in worktree: 41 files under `.claude/skills/deprecated/{create-bug,retest-bug,tc-api-prep,tc-fe-prep,testing-ticket}-workflow` deleted, nothing replaces them, no `.claude/skills/procedures`.
- Each thin `SKILL.md` now says "Full procedure: WORKFLOW.md" with a link to `skills/procedures/...`. `resolve_links.py` does not vendor it; it rewires it to a GitHub URL, e.g. `.claude/skills/tc-fe-prep-workflow/SKILL.md:20` -> `https://github.com/Thitic9203/helix/blob/d9d9a8c.../skills/procedures/tc-fe-prep-workflow/WORKFLOW.md`. So the import "succeeds" while the shipped QA skills point at the network. No step fails; `validate-skills` does not catch it.
- Also `if find .claude/skills/deprecated -name SKILL.md` guard (line ~74) and qa.txt entry `.claude/skills/deprecated/` become dead.
- New Helix skills missing from `HELIX_SKILLS` / `HELIX_COMMANDS`: `tc-change-format-workflow` (command `tc-change-format.md`), `test-data-prep-workflow` (`test-data-prep.md`), `review-result-workflow` (`review-result.md`). Helix also has new commands `helix-check.md`, `helix-release.md` (maintainer tools, probably not for import) and `skills/in-progress/`.
- Now in both Helix and ols-qa: `test-data-prep-workflow` and `review-result-workflow`. The script imports them from ols-qa (`OLS_SKILLS`) and Helix versions would differ: `SKILL.md` diff vs ols-qa@94a9882 is 87 and 68 lines. Needs an owner decision on which source wins; if both are listed, the later `cp -R` (OLS) overwrites the Helix copy silently.
- Helix `references/` grew 53 -> 65 files; new ones were copied in (untracked: dependencies.md, no-wait-decision-gate.md, output-templates/, parallel-test-lanes.md, qa-evidence-*.md, result-quality-gate.md, round-time-contract.md, session-*.md, skill-reference-index.md). `.claude/docs/DOC-MAP.md` and `new-skill-template.md` are no longer pulled in (deleted in the tree).
- ols-qa pin is stale: 901 commits behind sibling main (v1.55.188). A Helix-only update does not refresh the OLS skills.

## Q3. Docs stale after the import
- `README.md:62-73,83` (command table, "11 eng-qa-*", "12 skills", "skills/deprecated/")
- `docs/ONBOARDING.md:46,66,150` (menu of 12 items, command list, OLS commands)
- `docs/skill-sources.md:13-15` (SHAs and versions 1.5.93 / 1.46.33 / 0.35.x)
- `docs/changelog/20260927_*.md:19` for helix, tc_fe, tc_api, tc_review, testing_ticket, retest_bug, create_bug, catch_ai (all cite `e419bbd`); no changelog exists for tc-change-format. `auto-changelog.yml` only adds per-PR entries.
- `scripts/packs/qa.txt` (needs new skills/commands, procedures path instead of `skills/deprecated/`)
- `scripts/e2e/run-e2e.sh` CASES list (no cases for new commands; menu text assertions)
- `docs/plans/2026-09-27-qa-manual-skills-import.md:119` (manual-maker sha mismatch), `scripts/import/overlays/01-eng-qa-menu-ols.patch`, `scripts/lib/validate_skills.py` check "/eng-qa menu misses workflows".
- Version fields: `.github/workflows/bump-*.yml` handle bumps; not checked here.

## Q4. Can a Helix-only update run without code changes?
Mechanically yes (args are plain SHAs, other two can be reused), but not usefully. Needed code changes:
1. Copy `skills/procedures/<skill>` (and fix the `skills/deprecated` assumptions in clean/copy/guard/qa.txt/validate).
2. Make `resolve_links.py` vendor `WORKFLOW.md` links instead of rewiring them to GitHub.
3. Regenerate the overlay `01-eng-qa-menu-ols.patch` against the new menu-text / skill-routing / eng-qa layout.
4. Decide the new-skill list (`tc-change-format`, plus which source for `test-data-prep` and `review-result`) and extend `HELIX_SKILLS`, `HELIX_COMMANDS`, `qa.txt`, `run-e2e.sh`.
5. Resolve the manual-maker SHA discrepancy; add a "tag -> SHA" helper and a pre-run clean-tree guard (script deletes before it can fail).

Reproduce: create worktree `git worktree add -b research/helix-sync-dry-run <path> main`, run the command above, `git status --short`, `find .claude -name '*.rej'`, `bash scripts/validate-skills.sh`.
