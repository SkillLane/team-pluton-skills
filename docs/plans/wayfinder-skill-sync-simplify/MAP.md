# Map: Simplify the skill sync so Helix is the only source

Label: `wayfinder:map` · Tracker: local markdown (tickets in [tickets/](tickets/)) · Charted 2026-11-27

## Destination

Three one-way legs, all automatic, and nothing else:

1. **Helix → ols-qa.** Shared skills come from Helix. OLS-specific files stay in ols-qa and never reach Helix.
2. **Helix → team-pluton-skills**, in team-pluton-skills format. No return leg.
3. **team-pluton-skills → Pyrite-monorepo.** No return leg.

The map ends with a decided spec (SDD docs, approved at ADLC gate 3) and the change **implemented and running**: the
ols-qa → Helix machinery retired, Helix → ols-qa live, and the OLS skills gone from team-pluton-skills. Proof is one
Helix release reaching ols-qa, team-pluton-skills and Pyrite with no human step. (Owner, 27 Nov 2026: "เรียบง่ายกว่านี้".)

## Notes

- Owner decisions at charting (AskUserQuestion, 2026-11-27):
  - Shared skills (files present in both Helix and ols-qa) are edited **in Helix only**. The ols-qa → Helix return leg
    is retired.
  - team-pluton-skills **stops importing** `smoke-test-workflow` and `content-takedown-workflow` from ols-qa and
    removes them.
- Legs 2 and 3 already exist and run one-way: `helix-sync.yml` (daily 02:17 UTC, auto-merge, red on a failed gate) and
  Pyrite `team-skills-sync.yml` (daily 03:17 UTC). Leg 2 already converts to team format (`eng-qa-*` commands,
  `rewrite-map.tsv`). See [the Helix sync map](../wayfinder-helix-sync/MAP.md) and
  [the Pyrite sync map](../wayfinder-pyrite-skill-sync/MAP.md).
- The ols-qa → Helix leg today: `ols-qa/scripts/sync-skills-to-helix.sh` (post-commit hook, PR mode against
  protected Helix main), `helix-parity.sh`, `helix-owned-files.txt`. There is also a spec for a VM timer route in
  pluton-ai-agent (`docs/sdd/helix-auto-sync`). Research ticket 01 confirms what actually runs.
- Repos: Thitic9203/helix, Thitic9203/ols-qa and Thitic9203/pluton-ai-agent are owner-created (allowlist
  `Thitic9203/*`); SkillLane/team-pluton-skills and SkillLane/Pyrite-monorepo are allowlisted too.
- Free only (global rule 3). SDD (rule 26) and ADLC (rule 27) apply: spec, plan and tasks before code; gate 3 approval.
- Owner feedback: decide sourced defaults without asking (ask only at ADLC gates); when the work is done, say so and
  stop.
- No grilling/research skill installed: HITL tickets use AskUserQuestion; research tickets go to subagents.

## Decisions so far

<!-- one line per closed ticket -->

- [How Helix reaches ols-qa, and what guards the shared files](tickets/03-helix-to-ols-qa-mechanism.md): ols-qa helix-sync.yml pulls daily with GITHUB_TOKEN; writes skills/references/commands minus a keep-list, lock-owned; ols-qa test suite gates; edited shared file = red run + CI guard on human PRs; owner must enable Actions PR write in ols-qa.

- [Which files in ols-qa are shared with Helix, and which are OLS-only](tickets/02-shared-vs-ols-only-files.md): 79 skills + 65 references identical; only drift is `commands/test-data-prep.md` (intended); scope = skills/references/commands minus a keep-list (test-data-prep command, secret-guard scripts).

- [What runs the ols-qa ↔ Helix sync today](tickets/01-current-ols-qa-helix-machinery.md): ols-qa → Helix = VM timer on skl-vm (every 10 min) running sync-skills-to-helix.sh in PR mode (+ an inert post-commit hook); Helix → ols-qa is manual only; Helix AGENTS.md says edit ols-qa first.

- [Drop the OLS skills from team-pluton-skills](tickets/05-drop-ols-skills-from-team-repo.md): 6 `.claude/` paths removed; importer drops the ols-qa upstream; rows 8/10 keep Helix's own text; specs, tests and docs follow.
- [Retire the ols-qa → Helix leg](tickets/04-retire-ols-qa-to-helix.md): remove the VM timer + scripts + hook call + Helix AGENTS.md rule; cutover = parity first, old leg off, new leg on, same window.
- [Write the SDD spec, plan and tasks for the simplified sync](tickets/06-sdd-docs.md): docs/sdd/skill-sync-simplify (R1-R11, T1-T8) in this repo.
- [Owner approves the simplified sync plan (ADLC gate 3)](tickets/07-plan-approval.md): approved as written; tickets 08-15 = T1-T8.
- [Owner enables Actions PR write in ols-qa (T4)](tickets/11-ols-qa-actions-permission.md): done; write + PR creation on (checked).
- [ols-qa apply step with keep-list and lock (T2)](tickets/09-ols-qa-apply-lock.md): done in ols-qa#310.
- [ols-qa guard on sync-owned paths (T3)](tickets/10-ols-qa-owned-path-guard.md): done in ols-qa#310.
- [ols-qa helix-sync workflow (T5)](tickets/12-ols-qa-helix-sync-workflow.md): done in ols-qa#310; first live run merged ols-qa#311.
- [Cutover (T6)](tickets/13-cutover.md): parity clean, VM timer off and removed, pluton-ai-agent#990, ols-qa#312, helix#71 merged.
- [team-pluton-skills drops the ols-qa upstream (T1)](tickets/08-team-drops-ols-upstream.md): team-pluton-skills#62 merged.
- [Remove Helix helix-owned-files.txt (T7)](tickets/14-remove-helix-owned-files.md): helix#72 merged; released v1.5.227.
- [End-to-end (T8)](tickets/15-end-to-end.md): v1.5.227 reached ols-qa#313, team-pluton-skills#63, Pyrite-monorepo#12; board Sync tab updated (ols-qa-evidence#156).

## Not yet specified

- ols-qa's own tests and gates that read shared skill files or call `helix-parity.sh`: what replaces them once
  Helix owns those files.
- The board's Sync tab and the docs that describe the old direction (team-pluton-skills `docs/skill-sources.md`,
  ols-qa README, Helix docs that name ols-qa as the edit point).
- ols-qa-only tooling that shared skills depend on (e.g. `tools/retest-guard/` renderer and template test for
  retest-bug-workflow): where it runs once the skill is edited in Helix only.

## Out of scope

- Moving smoke-test or content-takedown into Helix. They stay OLS-only skills in ols-qa.
- Any change to the Pyrite leg beyond what removing the OLS skills from team-pluton-skills implies.
