# QA & Doc Skill Evaluation (skill-creator · yao-meta-skill · SkillsBench) — Master Plan

> Owner: @Thitic9203 · Updated: 2026-09-28 · Scope: measure the quality of the **QA pack** (12 skills) and **Doc pack** (3 skills) in this repo with a numeric score, a scale, and written feedback per skill, using three external evaluation tools. Local machine only — no Modal / cloud GPU, no writes to Jira / Confluence / GitHub issues during evaluation.

> Format: skilllane-merit `docs/md_template.md`. Doc changes merge to `main` directly (global rule 4); eval harness code and fixtures go through a PR.

---

## Implementation Progress

| No. | Topic | Status | PR/Commit |
| :---: | :--- | :---: | :--- |
| 1 | Plan doc → `docs/plans/` on main | ✅ | <a href="https://github.com/SkillLane/team-pluton-skills/commit/381c828" target="_blank" rel="noopener noreferrer">381c828 ↗</a> (2026-09-28) |
| 2 | Phase 0 — cost gate: pilot 1 skill × 3 cases, measure real tokens, extrapolate, get written approval (rule 3) | ⬜ | — |
| 3 | Phase 0 — tool vetting: security review of `yao-meta-skill`, `skillsbench`/BenchFlow; confirm the local (non-Modal) sandbox path | ⬜ | — |
| 4 | Phase 1 — static score for all 15 skills with `yao-meta-skill` (lint + Review Studio HTML) | ⬜ | — |
| 5 | Phase 2 — eval sets (`evals/evals.json`) + fixtures per skill, assertions sourced from each SKILL.md and confirmed by the user | ⬜ | — |
| 6 | Phase 2 — with-skill vs. baseline runs with `skill-creator` → `benchmark.json` + viewer + `feedback.json` | ⬜ | — |
| 7 | Phase 3 — 2–3 skills packaged as SkillsBench-format tasks and run with `bench eval run` locally | ⬜ | — |
| 8 | Phase 4 — scorecard `docs/evals/SCORECARD.md` (score, scale, feedback per skill) + improvement list | ⬜ | — |
| 9 | Phase 5 — `/catch-ai` review of scorecard, then close plan → `docs/plans/done/` | ⬜ | — |

> **Status legend:** ✅ Done · 🟡 In progress · ⬜ To Do · ❌ Failed · 🚫 Blocked
>
> **Updated:** 28/09/2026, 18:31 (Bangkok)

**สถานะสรุป:** 🟡 1/9 — แผนอยู่บน main แล้ว รอผ่าน cost gate (ข้อ 2) ก่อนรันจริง — ยังไม่มีการเรียก model API หรือใช้เครดิตใดๆ

---

## Goal / Objectives

- **Primary:** every skill in scope gets a scorecard row with (a) a static quality score, (b) with-skill vs. baseline pass-rate delta with mean ± stddev, (c) written feedback from a human reviewer.
- **Secondary:** a reusable eval harness (`evals/` per skill + fixtures) so any future change to a QA/Doc skill can be re-measured with one command.
- **Stretch:** 2–3 skills published as SkillsBench-format tasks so results are comparable with external agents/models.

**Skills in scope (15)**

| Pack | Skills |
| :--- | :--- |
| QA (12) | `helix`, `catch-ai-workflow`, `create-bug-workflow`, `retest-bug-workflow`, `review-result-workflow`, `smoke-test-workflow`, `tc-api-prep-workflow`, `tc-fe-prep-workflow`, `tc-review-workflow`, `test-data-prep-workflow`, `testing-ticket-workflow`, `content-takedown-workflow` |
| Doc (3) | `manual-maker`, `screen-record`, `confluence-docs` |

> **Out of scope:** `eng-*` skills · `pm-*` skills, including the doc-producing `pm-prd` and `pm-issue` (user decision 2026-09-28: "doc skill" = Manual pack only; `pm-*` may get a separate plan later) · any cloud sandbox (Modal) or GPU · live writes to Jira / Confluence / GitHub / Qase · editing the skills themselves (improvements found here become `[Improvement]` items, fixed in separate PRs).

---

## Architecture & Tech Stack

| Tool | Stars (2026-09-28) | Measures | Output used in scorecard |
| :--- | :---: | :--- | :--- |
| <a href="https://github.com/anthropics/skills/tree/main/skills/skill-creator" target="_blank" rel="noopener noreferrer">anthropics/skills — skill-creator ↗</a> | 178,737 | Behavior: with-skill vs. baseline on the same prompts; assertions graded by `agents/grader.md` | `benchmark.json` (pass_rate, time, tokens, mean ± stddev, delta) · viewer `--static` HTML · `feedback.json` |
| <a href="https://github.com/yaojingang/yao-meta-skill" target="_blank" rel="noopener noreferrer">yaojingang/yao-meta-skill ↗</a> | 2,679 | Static package quality: triggers, output contract, context cost, governance gates | weighted quality benchmark score · Review Studio HTML gate page |
| <a href="https://github.com/benchflow-ai/skillsbench" target="_blank" rel="noopener noreferrer">benchflow-ai/skillsbench ↗</a> | 1,819 | Standardized task with verifier, `--skill-mode with-skill` vs. without | task reward per mode, comparable across agents/models |

- **Runner:** Claude Code headless (`claude -p`) for skill-creator runs; BenchFlow CLI (`uv tool install benchflow`) for SkillsBench tasks.
- **Environments:** local only. SkillsBench sandbox = local/Docker option **if BenchFlow supports it** (to confirm in item 3); `--sandbox modal` is **not** allowed without a separate approval.
- **Auth / Access:** model API key only. Which credit pays for it (the free Claude credit, Console API vs. claude.ai) is confirmed in item 2 before any run.
- **Tool install location:** `yao-meta-skill` and `skill-creator` installed into a scratch project's `.claude/skills/`, **not** `~/.claude/skills` (global rule 23).
- **Storage / State:**
  - `evals/<skill>/evals.json` + `evals/<skill>/fixtures/` → committed (via PR).
  - Run workspaces, transcripts, raw outputs → `evals/<skill>/runs/` gitignored.
  - Scorecard + summary → `docs/evals/SCORECARD.md` committed to main.
- **Fixtures, not live systems:** QA skills that read Jira / Figma / Swagger / staging get recorded fixtures (ticket JSON, Swagger file, screenshots) so runs are repeatable and cause no side effects. Skills whose final step writes externally (`create-bug`, `retest-bug`, `tc-fe-prep` publish, `confluence-docs` publish, `content-takedown`) are graded **up to the approval gate**: the assertion is that the skill stops and asks before writing.
- **Assertion source (rule 10):** every expected result comes from the skill's own SKILL.md / REFERENCE (its stated outputs, gates, formats), listed per case with the file:line it came from, and confirmed by the user before grading. No assertion invented by the grader.
- **Stability (rule 21):** each configuration runs ≥ 3 times; a case whose result flips between runs is recorded as flaky = fail and root-caused, never re-run until green.

### Scoring scale

| Layer | Source | Scale |
| :--- | :--- | :--- |
| Static | yao-meta-skill | tool's weighted score, reported as-is (0–100 if that is the tool's range — confirm in Phase 1) |
| Behavioral | skill-creator | with-skill pass rate (%) and delta vs. baseline (pp), mean ± stddev over ≥ 3 runs |
| Standardized | SkillsBench | task reward with-skill vs. without (subset only) |
| Human | skill-creator viewer | per-case comment + per-skill verdict: **Keep** / **Improve** / **Rework** |

> A skill's overall grade is not averaged across layers. The scorecard shows all layers side by side; the verdict comes from the human reviewer, with the numbers as evidence.

---

## Phases

### Phase 0 — Gates (items 2–3)

1. **Cost pilot:** run `skill-creator` on `tc-fe-prep-workflow` × 3 cases × with/without × 1 run. Record actual input/output tokens and wall time from `benchmark.json`.
2. Extrapolate: 15 skills × 3–5 cases × 2 configs (with-skill, baseline) × 3 runs = **270–450 agent runs**, plus one grader call per run (270–450 grader calls). Put the number (tokens and USD at current list price) in this plan and ask for written approval. **No full run before approval.**
3. **Vetting:** read `yao-meta-skill` scripts and BenchFlow install steps; check for network calls, telemetry, writes outside the workspace. Record findings here.
4. Confirm the SkillsBench local sandbox option. If only Modal exists → item 7 🚫 Blocked and asked separately.

### Phase 1 — Static (item 4)

- Run yao-meta-skill's evaluation on each of the 15 skill folders (exact command confirmed from its README in Phase 0).
- Save Review Studio HTML per skill under `evals/<skill>/runs/static/`; copy the score into the scorecard.

### Phase 2 — Behavioral (items 5–6)

- Per skill: 3–5 cases in `evals.json` (normal, edge, and a "must stop and ask" case), each with assertions + source file:line.
- Run with-skill and baseline, grade, `scripts.aggregate_benchmark`, generate viewer with `--static`.
- Reviewer (QA owner) fills the viewer; `feedback.json` goes into the scorecard.
- Order: QA pack first (highest usage), Doc pack after.

### Phase 3 — Standardized (item 7)

- Pick 2–3 skills with deterministic outputs (candidates: `tc-api-prep-workflow` → CSV, `tc-fe-prep-workflow` → CSV, `manual-maker` → doc structure).
- Package each as a SkillsBench task following its `CONTRIBUTING.md` (instruction, environment, verifier script); run with-skill vs. without locally.

### Phase 4–5 — Report & review (items 8–9)

- `docs/evals/SCORECARD.md`: one row per skill, all layers + verdict + link to viewer/report.
- Each "Improve"/"Rework" skill gets a drafted `[Improvement]` item shown in chat first; nothing is filed without approval (rule 23, rule 24).
- `/catch-ai` review of the scorecard before closing.

---

## Risks & Decisions

| # | Risk / Decision | Handling |
| :---: | :--- | :--- |
| R1 | Model API cost across 270–450 agent runs + the same number of grader calls | Phase 0 pilot + numeric estimate + written approval (rule 3); record approval here and in `RISK_REGISTER.md` |
| R2 | Free Claude credit may not be usable as API credit | Confirm in item 2; if not usable → ask before any paid key |
| R3 | SkillsBench example uses Modal (paid GPU) | Local sandbox only; Modal needs separate approval |
| R4 | Third-party eval code runs on the user's machine | Vet in item 3; install in scratch project only |
| R5 | QA skills depend on live Jira/Figma/staging | Recorded fixtures; grade up to the approval gate |
| R6 | Grader invents expected results | Assertions only from SKILL.md with file:line + user confirmation (rule 10) |
| R7 | LLM grading varies between runs | ≥ 3 runs, mean ± stddev; flips = flaky = fail (rule 21) |

**Does this add new cost?** YES — model API usage; blocked until item 2 is approved.
**Does this touch another repo?** NO — external tools are only read/installed into a scratch project.

---

## Success Criteria

- [ ] Cost estimate approved in writing before the full run
- [ ] 15/15 skills have a static score (Phase 1)
- [ ] 15/15 skills have `benchmark.json` with ≥ 3 runs per configuration and a stable (non-flaky) result
- [ ] 15/15 skills have human feedback and a Keep / Improve / Rework verdict
- [ ] 2–3 SkillsBench-format tasks run locally with-skill vs. without
- [ ] `docs/evals/SCORECARD.md` on main, reviewed with `/catch-ai`
- [ ] Zero writes to Jira / Confluence / GitHub / Qase during evaluation

---

## References

- <a href="https://github.com/anthropics/skills/blob/main/skills/skill-creator/SKILL.md" target="_blank" rel="noopener noreferrer">skill-creator SKILL.md (eval, grader, benchmark, viewer) ↗</a>
- <a href="https://agentskills.io/skill-creation/evaluating-skills" target="_blank" rel="noopener noreferrer">Agent Skills — evaluating skills guide ↗</a>
- <a href="https://github.com/yaojingang/yao-meta-skill" target="_blank" rel="noopener noreferrer">yao-meta-skill README (weighted quality benchmark, Review Studio) ↗</a>
- <a href="https://github.com/benchflow-ai/skillsbench" target="_blank" rel="noopener noreferrer">SkillsBench README + CONTRIBUTING (task format) ↗</a>
- <a href="https://github.com/SkillLane/team-pluton-skills/blob/main/docs/plans/2026-09-27-qa-manual-skills-import.md" target="_blank" rel="noopener noreferrer">Related plan — QA & Manual skills import ↗</a>
- <a href="https://github.com/SkillLane/skilllane-merit/blob/main/docs/md_template.md" target="_blank" rel="noopener noreferrer">Doc template ↗</a>
