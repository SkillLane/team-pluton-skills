# Import QA (helix + ols-qa) and Manual (manual-maker) Skills — Master Plan

> Owner: @thitichaya · Updated: 2026-09-27 · Scope: **copy** (not move) skills from `helix`, `ols-qa`, `manual-maker` into `SkillLane/team-pluton-skills` as the master template; callable from this repo; installable per-pack into any project folder. Local/dev only — no deploy target.

> Format: skilllane-merit `docs/md_template.md`. Doc changes merge to `main` directly (global rule 4); code goes through a PR. Design review applied — see **System Design Review** below.

---

## Implementation Progress

| No. | Topic | Status | PR/Commit |
| :---: | :--- | :---: | :--- |
| 1 | Plan doc → `docs/plans/` on main | ✅ | <a href="https://github.com/SkillLane/team-pluton-skills/commit/34f2a81" target="_blank" rel="noopener noreferrer">34f2a81 ↗</a> (2026-09-27) |
| 1a | System design review → decisions D1–D7 folded into plan | ✅ | <a href="https://github.com/SkillLane/team-pluton-skills/commit/2a0245b" target="_blank" rel="noopener noreferrer">2a0245b ↗</a> (2026-09-27) |
| 2 | Copy QA pack (12 skills + `deprecated/` full workflows + shared references) | ✅ | <a href="https://github.com/SkillLane/team-pluton-skills/pull/27" target="_blank" rel="noopener noreferrer">#27 ↗</a> · <a href="https://github.com/SkillLane/team-pluton-skills/commit/38a7181" target="_blank" rel="noopener noreferrer">38a7181 ↗</a> |
| 3 | QA commands under `eng-qa-*` + menu `/eng-qa` (12 options incl. 4 ols-qa) + link from `/eng-test`, `/flow` | ✅ | <a href="https://github.com/SkillLane/team-pluton-skills/pull/27" target="_blank" rel="noopener noreferrer">#27 ↗</a> · <a href="https://github.com/SkillLane/team-pluton-skills/commit/aab1152" target="_blank" rel="noopener noreferrer">aab1152 ↗</a> |
| 4 | Copy Manual pack (3 skills + 2 agents); `/manual-maker`, `/screen-record`, `/confluence-docs` invoke the skills directly (user decision) | ✅ | <a href="https://github.com/SkillLane/team-pluton-skills/pull/27" target="_blank" rel="noopener noreferrer">#27 ↗</a> · <a href="https://github.com/SkillLane/team-pluton-skills/commit/943cf45" target="_blank" rel="noopener noreferrer">943cf45 ↗</a> |
| 5 | `scripts/install-to-project.sh` (per-pack install, sha256 lock) | ✅ | <a href="https://github.com/SkillLane/team-pluton-skills/pull/27" target="_blank" rel="noopener noreferrer">#27 ↗</a> · <a href="https://github.com/SkillLane/team-pluton-skills/commit/38a7181" target="_blank" rel="noopener noreferrer">38a7181 ↗</a> |
| 6 | `scripts/validate-skills.sh` — 58/58 pass (incl. 19 review regressions) | ✅ | <a href="https://github.com/SkillLane/team-pluton-skills/pull/27" target="_blank" rel="noopener noreferrer">#27 ↗</a> · <a href="https://github.com/SkillLane/team-pluton-skills/commit/4d9fcb2" target="_blank" rel="noopener noreferrer">4d9fcb2 ↗</a> |
| 7 | E2E in scratch project (headless `claude -p`) — 15/15 on 2 consecutive runs | ✅ | <a href="https://github.com/SkillLane/team-pluton-skills/pull/27" target="_blank" rel="noopener noreferrer">#27 ↗</a> · <a href="https://github.com/SkillLane/team-pluton-skills/commit/4d9fcb2" target="_blank" rel="noopener noreferrer">4d9fcb2 ↗</a> |
| 8 | Docs: README, CONTRIBUTING, 2026-05-12 plan install steps, `docs/skill-sources.md` | ✅ | <a href="https://github.com/SkillLane/team-pluton-skills/pull/27" target="_blank" rel="noopener noreferrer">#27 ↗</a> |
| 9 | PR (`[minor]` bump) → independent code review (11 findings fixed) → merge | ✅ | <a href="https://github.com/SkillLane/team-pluton-skills/pull/27" target="_blank" rel="noopener noreferrer">#27 ↗</a> → <a href="https://github.com/SkillLane/team-pluton-skills/commit/c121eba" target="_blank" rel="noopener noreferrer">c121eba ↗</a> · version 1.1.0 <a href="https://github.com/SkillLane/team-pluton-skills/commit/a028168" target="_blank" rel="noopener noreferrer">a028168 ↗</a> (2026-09-27) |

> **Status legend:** ✅ Done · 🟡 In progress · ⬜ To Do · ❌ Failed · 🚫 Blocked
>
> **Updated:** 27/09/2026, 12:34 (Bangkok)

**สถานะสรุป:** ✅ 9/9 เสร็จ — merged เป็น c121eba · plugin 1.1.0 · validator 58/58 · e2e 15/15 (2 รอบติด) · CI validate + update-changelog เขียว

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
| `~/GitHub/ols-qa/references/` | superset of helix refs (+5 files). Copy only `ols-project-guide.md`, `qa-capture-tooling.md` if referenced. **Never** copy `OLS-*_FE_TC_draft.html` (real ticket data, D2) | `.claude/references/` |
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
- Manual: no command files — `/manual-maker`, `/screen-record`, `/confluence-docs` invoke the skills directly (a same-named project skill always wins over a command; measured in e2e, user decision 2026-09-27).
- Existing: add an `/eng-qa` row to the Next table in `eng-test.md:74-83`; add a QA entry to `flow.md:38-45` routing.

**Install script — `scripts/install-to-project.sh <target> --pack qa[,manual,pm-eng]|all [--dry-run] [--force]`:**
- Copies only the pack's files into `<target>/.claude/`.
- Refuses to overwrite a differing existing file unless `--force` (global rule 5). Never touches files outside `.claude/`.
- Writes `<target>/.claude/team-pluton-skills.lock` (version from `.claude-plugin/plugin.json` + pack + per-file sha256) so re-runs are idempotent.
- Upgrade semantics (D4): on re-install, a target file whose hash still equals the lock hash is untouched by the project, so it is overwritten with the new version; a file that differs from the lock was edited locally, so it is reported as a conflict and left alone (unless `--force`); a file removed from the pack is reported, never auto-deleted.
- Portable: bash 3.2 + `shasum` (macOS default) — no GNU-only flags.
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
4. Run the import as **one reproducible script** `scripts/import/import-upstream.sh <helix-sha> <ols-qa-sha> <manual-maker-sha>` (copy + rewrite mapping in `scripts/import/rewrite-map.tsv`), so a future re-sync = re-run with new SHAs, then diff (D3). Resolve each OLS dangling ref one by one.
5. Write the commands, install script, pack manifests, validator.
6. Run the validator until green; each failure goes to its own subagent for root cause (rule 13).
7. E2E dry-run (below) → update README tables (`README.md:73-87`), `CONTRIBUTING.md` ownership, `README.md:93-100` Quick Start, 2026-05-12 plan rollout section (lines 421-424, 528-533) to use the install script.
8. Open a PR with all 6 template sections → `/catch-ai` self-review before close (rule 20).

---

## Success Criteria

- [x] `scripts/validate-skills.sh` exits 0 — **58 passed, 0 failed**; CI `validate` green on <a href="https://github.com/SkillLane/team-pluton-skills/commit/a29a147" target="_blank" rel="noopener noreferrer">a29a147 ↗</a>
- [x] `install-to-project.sh` into a scratch dir for `qa`, `manual`, `all` → expected file tree; 2nd run = no changes; conflict without `--force` = exit ≠ 0.
- [x] Headless e2e in the scratch project — **15/15 PASS on 2 consecutive runs** (`.e2e/20260927-092554`, `.e2e/20260927-092637`) (`claude -p --output-format stream-json`, cwd = scratch dir). Assertions are made on **tool events**, not on reply wording (D5, global rule 21):
  - `/eng-qa` → a `Read` event on `.claude/skills/helix/SKILL.md`; reply lists all 11 `eng-qa-*` names (string match against the command list).
  - Each `/eng-qa-<x>` → a `Read` event on the scratch project's `.claude/skills/<skill>/SKILL.md` (not a `~/.claude/skills/...` path) and zero write-type MCP calls (Jira/Slack/Confluence). Stop at intake.
  - `/manual-maker`, `/screen-record`, `/confluence-docs` → the session transcript shows the scratch project's own skill expanded (`Base directory for this skill: <project>/.claude/skills/<name>`); `/eng-qa` does **not** list them.
  - `/eng-test` Next table shows `/eng-qa`.
- [x] In this repo itself: the same commands appear and route (callable via this repo).
- [x] Secret scan clean; no `/Users/` or `/home/` paths (hardened patterns: sk-ant/sk-proj, github_pat, AIza, *_PASSWORD).
- [x] Upstream repos unchanged — helix `e419bbd`, ols-qa `94a9882`, manual-maker HEAD `bb175c4` identical before/after; read only via `git archive`.
- [x] PR merged (<a href="https://github.com/SkillLane/team-pluton-skills/commit/c121eba" target="_blank" rel="noopener noreferrer">c121eba ↗</a>); plugin version 1.0.6 → **1.1.0** (<a href="https://github.com/SkillLane/team-pluton-skills/commit/a028168" target="_blank" rel="noopener noreferrer">a028168 ↗</a>).

---

## Risks

| Risk | Mitigation |
| :--- | :--- |
| Same skill names already loaded from `~/.claude/skills` (helix symlinks) → ambiguous during tests | Commands route by explicit path (`.claude/skills/<x>/SKILL.md`), so name clashes do not affect routing; e2e asserts the loaded path |
| `/manual-maker` vs user-level shim `~/.claude/commands/manual-maker.md` and plugin `manual-maker@manual-maker-dev` | **Resolved:** e2e shows the project skill wins (transcript marker). Command files dropped |
| OLS skills depend on excluded guard hooks or `tools/` | Listed per skill in `docs/skill-sources.md`; the skill still runs, the guard is absent |
| Copied references contain OLS-specific URLs or accounts | Secret scan + manual review of the `.claude/references/` diff |

---

## System Design Review

> Reviewed 2026-09-27 with the system-design framework (requirements → components → data flow → reliability → trade-offs). Facts were measured on the machine; the command behind each is listed.

### Requirements

| Type | Requirement |
| :--- | :--- |
| Functional | F1 copy 15 skills + 2 agents + shared refs · F2 callable from this repo · F3 install chosen pack into any project · F4 QA commands under `eng-` and linked from `/eng-test`, `/flow` · F5 Manual commands separate from the QA menu |
| Non-functional | Upstreams untouched · re-install never destroys local project edits · no secrets or real ticket data in the template · deterministic tests · zero new cost |
| Constraints | macOS bash 3.2 · no new dependencies · CI in the free tier · helix skills rely on relative `../references` paths |

### Components and data flow

```
 upstream (read-only)                 team-pluton-skills (master)                 target project
 ┌──────────────┐  import-upstream.sh  ┌──────────────────────────┐  install-to-project.sh  ┌─────────────────┐
 │ helix  @sha  │ ───copy+rewrite────▶ │ .claude/skills/*         │ ──pack manifest───────▶ │ .claude/skills/*│
 │ ols-qa @sha  │                      │ .claude/references/*     │   + lock (sha256)       │ .claude/refs/*  │
 │ manual-maker │                      │ .claude/commands/eng-qa* │                         │ .claude/commands│
 └──────────────┘                      │ .claude/agents/*         │                         │ .lock           │
                                       │ docs/skill-sources.md    │                         └─────────────────┘
                                       └────────────┬─────────────┘
                                                    │ validate-skills.sh (CI, PR-only)
```

### Findings → decisions

| ID | Finding (evidence) | Decision |
| :---: | :--- | :--- |
| D1 | `team-pluton-skills` plugin is **not installed** on this machine (`~/.claude/plugins/cache` has no entry); `plugin.json` declares no skill/command paths | "Callable via this repo" = project-level `.claude/` (verified by e2e). The plugin/marketplace route is **not** a success criterion of this work; noted as a follow-up |
| D2 | `diff -rq helix/references ols-qa/references` → ols-qa has 5 extra files; 3 are `OLS-*_FE_TC_draft.html` (real ticket drafts) | Copy the helix set + only the referenced OLS guides; hard-exclude `OLS-*` drafts; the validator fails if a `*_TC_draft*` file exists under `.claude/` |
| D3 | Command-name rewrites make the copies diverge from upstream, so a manual re-sync would be error-prone | Import is one script + mapping file pinned by SHA; the mapping lives in `scripts/import/rewrite-map.tsv`; `docs/skill-sources.md` records the SHAs |
| D4 | A plain "refuse if different" install cannot upgrade a project to a newer template version | The lock stores per-file sha256, so an untouched file is upgraded and a locally edited file is flagged as a conflict (three-way check) |
| D5 | Asserting on LLM reply text is nondeterministic, which would make the gate flaky (rule 21) | e2e asserts on `stream-json` tool events (`Read` path, no write MCP calls) |
| D6 | The same skill names already load from `~/.claude/skills` (helix symlinks) | Commands route by explicit path; e2e checks that the Read path is inside the scratch project. Also try `--setting-sources project`; record whether it isolates user-level skills (unverified, flag exists in `claude --help`) |
| D7 | Installing into a project that already has `.claude/references/` could clash | Covered by the D4 conflict report; no namespacing (it would break the relative links) — accepted trade-off |

### Trade-offs

| Choice | Gain | Cost |
| :--- | :--- | :--- |
| Copy + rewrite (vs symlink or git submodule) | Self-contained template, works offline, one repo to install from | Drift from upstream; mitigated by the SHA-pinned import script |
| Shared `.claude/references/` at the root (vs per-skill copies) | Zero link rewrites for helix refs | Possible clash in target projects (D7) |
| Bash install script (vs npm CLI or plugin) | No dependencies, no cost, runs anywhere | Less ergonomic; no auto-update |
| Path-based command routing | Immune to name clashes | Commands must be edited if skill dirs are renamed (validator catches it) |

### Revisit later

- Publish QA/Manual packs through the plugin marketplace once D1 is fixed (default plugin dirs vs `.claude/`).
- Decide the sync direction (this repo → helix/ols-qa, or the reverse) before the next upstream change.
- Port the ols-qa guard hooks as an opt-in `--pack qa-guards` if teams need them.

---

## References

- <a href="https://github.com/SkillLane/team-pluton-skills/blob/main/docs/plans/2026-05-12-template-repo-completion.md" target="_blank" rel="noopener noreferrer">2026-05-12 Template repo completion plan ↗</a>
- <a href="https://github.com/SkillLane/skilllane-merit/blob/main/docs/md_template.md" target="_blank" rel="noopener noreferrer">skilllane-merit md_template ↗</a>
- <a href="https://github.com/Thitic9203/helix" target="_blank" rel="noopener noreferrer">helix ↗</a> · <a href="https://github.com/Thitic9203/ols-qa" target="_blank" rel="noopener noreferrer">ols-qa ↗</a> · <a href="https://github.com/Thitic9203/manual-maker" target="_blank" rel="noopener noreferrer">manual-maker ↗</a>
