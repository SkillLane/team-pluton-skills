# Map: Keep Pyrite-monorepo in sync with the Helix QA skills in this repo, automatically

Label: `wayfinder:map` · Tracker: local markdown (tickets in [tickets/](tickets/)) · Charted 2026-11-26

## Destination

Every time the QA skills that came from Helix change in this repo (the daily `helix-sync.yml` merge),
SkillLane/Pyrite-monorepo receives the same skills **without anyone running a command**, and the copy in
Pyrite names only team-pluton-skills as its source. The map ends with:

1. a decided spec (SDD `spec.md` / `plan.md` / `tasks.md` in Pyrite-monorepo), approved at ADLC gate 3, and
2. the sync **implemented and running**, proven by one real change flowing from this repo into a merged
   change in Pyrite-monorepo. ("โดยอัตโนมัติเสมอ ไม่ใช่แค่ครั้งนี้", owner 2026-11-26.)

The first leg (Helix → this repo) already runs daily and auto-merges; see
[the Helix sync map](../wayfinder-helix-sync/MAP.md). This map is only the second leg.

## Notes

- Decided at charting (owner via AskUserQuestion, 2026-11-26):
  - **Pyrite pulls** on its own schedule. It writes with its own `GITHUB_TOKEN`; it only needs a read
    credential for this repo, because this repo is **private**.
  - **Rewrite Helix attribution** to team-pluton-skills during the sync, plus a gate that fails if a Helix
    attribution leaks into Pyrite. (Owner rule, 18 Nov 2026: files in Pyrite-monorepo must not name Helix as
    the source of a skill.)
- Decided from precedent, not asked: auto-merge when every gate passes, failing PR stays open with the reason
  (same as [Trigger and merge policy](../wayfinder-helix-sync/tickets/03-trigger-and-merge-policy.md) and
  the sync PR #50). Scope = QA skills whose source is Helix (`docs/skill-sources.md`); not ols-qa,
  manual-maker, pm-*/eng-*.
- Pyrite QA (Team C) has no custom QA skills; it uses these skills as they are. Project data (links,
  guides, recipes) stays in Pyrite-monorepo (`references/pyrite-data-prep.md`). Pyrite deploys to dev only.
- Existing tool: `scripts/install-to-project.sh <dir> --pack qa` copies into `<dir>/.claude/`, writes a
  sha256 lock, never deletes, exits 3 on local conflicts. The qa pack also carries ols-qa files.
- Owner's org role is `member` (measured 2026-11-13). The owner wants only paths they can do without an org
  owner, so the GitHub App route was dropped last time. Owner is ADMIN on both repos.
- **Free only** (global rule 3): Actions minutes on private repos count against the org quota.
- ADLC (rule 27) gate 3 before implementation; SDD (rule 26) docs on Pyrite main before code.
  SDD docs in Pyrite must also follow the no-Helix-attribution rule.
- No grilling/domain-modeling/research skill installed: HITL tickets go through AskUserQuestion; research
  tickets go to subagents.

## Decisions so far

<!-- one line per closed ticket -->

- [Exact file set of the Helix QA skills, and does the installer fit](tickets/02-helix-qa-file-set-and-installer-fit.md): 162 files from the manifest; installer is whole-pack only and the subset links to ols-qa skills; conflicts exit 3 after partial writes; 263 "helix" hits, about 37 attribution, 116 functional, 110 prose.
- [Read credential for Pyrite to pull this private repo, without an org owner](tickets/01-read-credential-without-org-owner.md): read-only deploy key on this repo, private key as Pyrite secret `TEAM_PLUTON_SKILLS_DEPLOY_KEY`; free, no org owner (deploy keys enabled, measured).
- [Ship only the Helix subset, or the whole qa pack, to Pyrite](tickets/08-helix-subset-or-whole-qa-pack.md): Helix subset only; the sync trims menu/routing rows and links for skills it does not ship, with a broken-link gate.
- [Rewrite rules for Helix wording in the Pyrite copy](tickets/03-helix-wording-rewrite-rules.md): rewrite source attribution only, keep identifiers and product name; rules + export step live in this repo; leak gate and broken-link gate on the exported tree.
- [Schedule and gate checks for the Pyrite sync job](tickets/04-pyrite-sync-schedule-and-gates.md): daily 03:17 UTC + manual; diff-based, sync owns its set (removals deleted); local edits fail; five gates inline; about 45 min/month.
- [Owner creates the read credential and stores it in Pyrite](tickets/05-owner-adds-read-credential.md): deploy key `Pyrite CI read-only` (read-only, verified with `git ls-remote`) + Pyrite secret `TEAM_PLUTON_SKILLS_DEPLOY_KEY`; checkout-in-Actions proof deferred to first run.
- [Write the SDD spec, plan and tasks for the Pyrite skill sync](tickets/06-sdd-docs-in-pyrite.md): `docs/sdd/pyrite-sync/` in this repo, R1-R19, T1-T9; Pyrite files cite it without Helix.
- [Owner approves the Pyrite skill sync plan (ADLC gate 3)](tickets/07-plan-approval.md): approved as written (2026-11-27); tickets 09-17 = T1-T9.
- [Export fixtures and tests (T1)](tickets/09-export-fixtures-and-tests.md): merged #55; 8 fixture variants + link helper + 45 checks.
- [Derive the Helix QA file set from the manifest (T2)](tickets/10-select-helix-qa-files.md): merged #56; `scripts/export/select_files.py`: manifest + Helix tree listing at the pin.
- [Attribution rewrite and trim rules (T3)](tickets/11-rewrite-and-trim-rules.md): merged #57; `scripts/export/pyrite-rewrite.tsv` + `rewrite_pyrite.py`.
- [Leak, broken-link and skill-shape gates (T4)](tickets/12-export-gates.md): merged #58; `check_leak.py`, `check_links.py`, `check_shape.py`, `mdlinks.py`.
- [Export script: temp dir, rules, gates (T5)](tickets/13-export-script.md): merged #59; `scripts/export/export-pyrite.sh`.
- [Pyrite apply step: lock, local-edit check, removals (T6)](tickets/14-pyrite-apply-and-lock.md): merged Pyrite #6; apply.py with lock, refusals, staged writes.
- [Re-check Pyrite Actions PR setting (T7)](tickets/15-recheck-pyrite-actions-pr-setting.md): still on.
- [Pyrite sync workflow (T8)](tickets/16-pyrite-sync-workflow.md): Pyrite #7 + #9; key in main-only environment; three manual runs behaved as specified; daily at 03:17 UTC.

## Not yet specified

- Whether the Pyrite branch `chore/gitlab-sync-folders` means Pyrite is mirrored to GitLab, and whether the
  synced `.claude/` has to reach that mirror too.
- How Pyrite docs (README, `docs/pyrite-skill-flow.md`, CLAUDE.md, the Pyrite board) show the synced skill
  list and version, and whether they are generated.
- Deploy key rotation cadence (the key never expires) and who removes it when unused.

## Out of scope

- Any change to Helix itself, and to the first leg (`helix-sync.yml`).
- Skills not sourced from Helix (ols-qa, manual-maker, pm-*, eng-*), and other Pyrite teams' custom skills.
