# Import QA (helix + ols-qa) and Manual (manual-maker) Skills — Master Plan

> Owner: @thitichaya · Updated: 2026-09-27 · Scope: **copy** (not move) skills from `helix`, `ols-qa`, `manual-maker` into `SkillLane/team-pluton-skills` as the master template; callable from this repo; installable per-pack into any project folder. Local/dev only — no deploy target.

> **File destination:** on approval, this plan is saved as `docs/plans/2026-09-27-qa-manual-skills-import.md` (format: skilllane-merit `docs/md_template.md`) and merged to `main` right away (global rule 4). Code goes through a PR.

---

## Implementation Progress

| No. | Topic | Status | PR/Commit |
| :---: | :--- | :---: | :--- |
| 1 | Plan doc → `docs/plans/` on main | ⬜ | — |
| 2 | Copy QA pack (12 skills + shared references) | ⬜ | — |
| 3 | QA commands under `eng-qa-*` + menu `/eng-qa` + link from `/eng-test`, `/flow` | ⬜ | — |
| 4 | Copy Manual pack (3 skills + 2 agents) + `/manual-maker`, `/screen-record`, `/confluence-docs` | ⬜ | — |
| 5 | `scripts/install-to-project.sh` (per-pack install) | ⬜ | — |
| 6 | `scripts/validate-skills.sh` (structure + link + secret + install tests) | ⬜ | — |
| 7 | End-to-end dry-run in scratch project (headless `claude -p`) | ⬜ | — |
| 8 | Docs: README, CONTRIBUTING, 2026-05-12 plan rollout section, provenance | ⬜ | — |
| 9 | PR (`[minor]` bump) → review → merge | ⬜ | — |

> **Status legend:** ✅ Done · 🟡 In progress · ⬜ To Do · ❌ Failed · 🚫 Blocked
>
> **Updated:** 27/09/2026 (Bangkok)

**สถานะสรุป:** ⬜ ยังไม่เริ่ม — รอ approve แพลน

---

## Goal / Objectives

- **Copy** skills into this repo; upstream repos (`~/GitHub/helix`, `~/GitHub/ols-qa`, `~/GitHub/manual-maker`) stay untouched.
- This repo becomes the **master template**: opening Claude Code in this repo exposes the new commands.
- `scripts/install-to-project.sh <project> --pack qa|manual|pm-eng|all` copies the chosen pack into `<project>/.claude/`.
- **QA pack** (helix + ols-qa) lives under the `eng-` prefix (user decision): menu `/eng-qa` + `/eng-qa-<workflow>`, cross-linked from `/eng-test` and `/flow`.
- **Manual pack** gets its own commands, **not** part of the QA menu.
- Done = automated validation passes + e2e dry-run in a scratch project shows every command routes to its skill.

**Out of scope:** ols-qa guard hooks (13 scripts in `.claude/hooks/`) + `tools/` guard modules; helix maintainer commands `helix-check`, `helix-release`; ols-qa `sync-tc-result`; manual-maker hooks (`self-update.sh`, SessionStart — would be a persistent machine change, global rule 23); fixing upstream drift (stale `~/.helix/tc-fe-prep`, dangling `test-data-prep` symlink) — reported separately.

---

## Architecture & Tech Stack

**Source → target mapping (pin source commit SHAs at copy time):**

| Source | Items | Target |
| :--- | :--- | :--- |
| `~/GitHub/helix` @ `main` (v1.5.93) | skills: `helix`, `tc-fe-prep-workflow`, `tc-api-prep-workflow`, `retest-bug-workflow`, `testing-ticket-workflow`, `create-bug-workflow`, `catch-ai-workflow`, `tc-review-workflow` | `.claude/skills/<same-name>/` |
| `~/GitHub/helix/references/` | 53 shared refs | `.claude/references/` |
| `~/GitHub/ols-qa` @ `main` (v1.46.33) | skills: `smoke-test-workflow`, `test-data-prep-workflow`, `review-result-workflow`, `content-takedown-workflow` | `.claude/skills/<same-name>/` |
| `~/GitHub/ols-qa/references/` | only files the 4 OLS skills reference (e.g. `ols-data-prep.md`) | `.claude/references/` |
| `~/GitHub/manual-maker` @ `main` (not the current `docs/slim-claude-md` branch) | skills `manual-maker`, `screen-record`, `confluence-docs` (incl. `references/`, `scripts/`) | `.claude/skills/<same-name>/` |
| `~/GitHub/manual-maker/agents/` | `manual-section-writer`, `manual-section-reviewer` | `.claude/agents/` |

**Why `.claude/references/`:** helix skills link with `../../references`, `../../../references` etc. relative to the repo root. `.claude/` plays the repo-root role for `.claude/skills/`, so the relative links resolve **unchanged**. The validator proves it.

**Required rewrites in the copies (scripted, test-enforced):**
- helix/ols-qa command names in skill text: `/tc-fe-prep` → `/eng-qa-tc-fe-prep`, `/helix` → `/eng-qa`, etc. (one mapping table in the script).
- manual-maker plugin-prefixed names: `manual-maker:manual-section-writer` → `manual-section-writer` (no plugin namespace after copy).
- OLS skills' dangling refs to ols-qa `docs/`, `tools/name-guard`, `scripts/`: per file, either copy the doc into `.claude/references/ols/` or mark it "project-provided (optional)". Zero unresolved links is required.
- Secrets: `~/.ols-qa-secrets/ols-secrets.md` stays a per-user local file (never committed). The skill text keeps the path and gets a "create this file locally" note in the README.

**Commands (`.claude/commands/*.md`, same pattern as `eng-test.md:3` — "MUST read `.claude/skills/<x>/SKILL.md`"):**
- QA: `eng-qa` (menu = helix skill), `eng-qa-tc-fe-prep`, `eng-qa-tc-api-prep`, `eng-qa-tc-review`, `eng-qa-testing-ticket`, `eng-qa-retest-bug`, `eng-qa-create-bug`, `eng-qa-catch-ai`, `eng-qa-smoke-test`, `eng-qa-test-data-prep`, `eng-qa-review-result`, `eng-qa-content-takedown`.
- Manual: `manual-maker`, `screen-record`, `confluence-docs`.
- Existing: add an `/eng-qa` row to the Next table in `eng-test.md:74-83`; add a QA entry to `flow.md:38-45` routing.

**Install script — `scripts/install-to-project.sh <target> --pack qa[,manual,pm-eng]|all [--dry-run] [--force]`:**
- Copies only the pack's files into `<target>/.claude/`.
- Refuses to overwrite a differing existing file unless `--force` (global rule 5). Never touches files outside `.claude/`.
- Writes `<target>/.claude/team-pluton-skills.lock` (version from `.claude-plugin/plugin.json` + pack + file list) so re-runs are idempotent.
- Pack manifest: `scripts/packs/<pack>.txt` (path list). The validator checks that each manifest covers every file of its pack.

**Validator — `scripts/validate-skills.sh` (bash + python3, no new deps):**
1. Every `SKILL.md` has frontmatter with `name` equal to the dir name, plus a `description`.
2. Every relative markdown link or path in `.claude/skills/**` and `.claude/commands/**` resolves.
3. Every command file points to an existing `SKILL.md`.
4. No leftover old command names (`/tc-fe-prep` without `eng-qa-`, etc.) and no `manual-maker:` prefixes.
5. Secret scan: reuse the patterns of helix `scripts/check-no-secrets.sh` (copied into `scripts/`) + no `/Users/` absolute paths.
6. Install test: run the install script into `mktemp -d` for each pack, then re-run checks 2–3 inside the target; re-run is a no-op; a conflicting file without `--force` exits non-zero.

**CI:** add a `validate` step as `.github/workflows/validate-skills.yml`, PR-only with a path filter. Bash-only, ~30 s/PR, within the GitHub free-minute quota. **New cost: NO. Touches other repos: NO** (upstreams are read-only).

**Versioning:** new skills = minor (`CONTRIBUTING.md:172-195`). The merge commit message carries `[minor]` so `bump-plugin-version.yml` bumps 1.0.6 → 1.1.0.

**Provenance:** `docs/skill-sources.md` lists each copied item → source repo + commit SHA + copy date. This repo is master from now on; the upstream-sync direction is decided later (not in scope).

---

## Execution Steps

1. `git checkout main && git pull origin main` (local is 1 behind) → branch `feat/import-qa-manual-skills`.
2. Save this plan to `docs/plans/2026-09-27-qa-manual-skills-import.md` → commit to main directly (rule 4).
3. Verify upstream heads (`git -C <src> rev-parse main`), then copy with `rsync` from `main` of each source (manual-maker via `git archive main` because its checkout is on another branch — no checkout switch in the user's repo).
4. Apply the rewrites (step script `scripts/import/rewrite-refs.py`, kept for the audit trail) → resolve each OLS dangling ref one by one.
5. Write the commands, install script, pack manifests, validator.
6. Run the validator until green; each failure goes to its own subagent for root cause (rule 13).
7. E2E dry-run (below) → update README tables (`README.md:73-87`), `CONTRIBUTING.md` ownership, `README.md:93-100` Quick Start, 2026-05-12 plan rollout section (lines 421-424, 528-533) to use the install script.
8. Open a PR with all 6 template sections → `/catch-ai` self-review before close (rule 20).

---

## Success Criteria

- [ ] `scripts/validate-skills.sh` exits 0 (all 6 checks) — output pasted in the PR.
- [ ] `install-to-project.sh` into a scratch dir for `qa`, `manual`, `all` → expected file tree; 2nd run = no changes; conflict without `--force` = exit ≠ 0.
- [ ] Headless e2e in the scratch project (`claude -p` with cwd = scratch dir, answers captured):
  - `/eng-qa` → shows the menu listing all 11 QA workflows by their `eng-qa-*` names.
  - Each `/eng-qa-<x>` → the first reply states it loaded `.claude/skills/<skill>/SKILL.md` and starts intake (stop at intake; no Jira/Slack writes).
  - `/manual-maker`, `/screen-record`, `/confluence-docs` → intake starts; `/eng-qa` does **not** list them.
  - `/eng-test` Next table shows `/eng-qa`.
- [ ] In this repo itself: the same commands appear and route (callable via this repo).
- [ ] Secret scan clean; no `/Users/` paths.
- [ ] Upstream repos unchanged: `git -C <src> status` + HEAD identical before and after.
- [ ] PR merged; plugin version bumped to minor.

---

## Risks

| Risk | Mitigation |
| :--- | :--- |
| Same skill names already loaded from `~/.claude/skills` (helix symlinks) → ambiguous during tests | Commands route by explicit path (`.claude/skills/<x>/SKILL.md`), so name clashes do not affect routing; e2e asserts the loaded path |
| `/manual-maker` project command vs existing user-level shim `~/.claude/commands/manual-maker.md` | e2e checks which one runs; if the user-level one wins, record it and ask the user (no silent rename) |
| OLS skills depend on excluded guard hooks or `tools/` | Listed per skill in `docs/skill-sources.md`; the skill still runs, the guard is absent |
| Copied references contain OLS-specific URLs or accounts | Secret scan + manual review of the `.claude/references/` diff |

---

## References

- <a href="https://github.com/SkillLane/team-pluton-skills/blob/main/docs/plans/2026-05-12-template-repo-completion.md" target="_blank" rel="noopener noreferrer">2026-05-12 Template repo completion plan ↗</a>
- <a href="https://github.com/SkillLane/skilllane-merit/blob/main/docs/md_template.md" target="_blank" rel="noopener noreferrer">skilllane-merit md_template ↗</a>
- <a href="https://github.com/Thitic9203/helix" target="_blank" rel="noopener noreferrer">helix ↗</a> · <a href="https://github.com/Thitic9203/ols-qa" target="_blank" rel="noopener noreferrer">ols-qa ↗</a> · <a href="https://github.com/Thitic9203/manual-maker" target="_blank" rel="noopener noreferrer">manual-maker ↗</a>
