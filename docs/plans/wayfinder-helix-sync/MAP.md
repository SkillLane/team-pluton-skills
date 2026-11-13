# Map: Keep this repo in sync with every Helix release, docs included

Label: `wayfinder:map` · Tracker: local markdown (tickets in [tickets/](tickets/)) · Charted 2026-11-13

## Destination

Every new Helix release reaches this repo without a hand-run import, and the docs that name skills
(README, docs/ONBOARDING.md, docs/changelog, scripts/packs/*.txt, scripts/e2e, and any other file that
lists a skill or command) are updated in the same change. The map ends with:

1. a decided spec (SPEC.md in this folder, written with SDD `spec.md` / `plan.md` / `tasks.md`), and
2. the sync **implemented and running** (owner chose "spec + build inside the map", 2026-11-13),
   proven by one real Helix release flowing through to a merged change here.

Scope: **Helix only** (owner, 2026-11-13). ols-qa and manual-maker stay on the existing hand-run
`scripts/import/import-upstream.sh` path.

## Notes

- Existing mechanism: `scripts/import/import-upstream.sh <helix-sha> <ols-qa-sha> <manual-maker-sha>`
  copies pinned upstreams with `git archive`, applies `rewrite-map.tsv`, `overlays/*.patch`,
  `resolve_links.py`, renames commands to `eng-qa-*`. Last import: 2026-09-27/28. Helix is now at
  v1.5.19x and has moved procedures to `skills/procedures/<name>-workflow/WORKFLOW.md`.
- Helix is a **public** repo; this repo is private. No secret that can write here may live in Helix,
  and nothing private (repo name, company name) may be written into Helix files.
- **Free only** (owner global rule 3): Actions minutes on this private repo count against the org
  quota. Any option that costs money goes to the owner with a number first.
- ADLC (rule 27): plan approval gate before implementation tickets start; PR approval gate before merge.
- SDD (rule 26): implementation starts only after `docs/sdd/helix-sync/` spec, plan, tasks exist on main.
- No grilling/domain-modeling skill installed: HITL tickets are worked through AskUserQuestion with the owner.
- "Recommended" options must cite a source that was opened (docs, measured fact) — never a guess.

## Decisions so far

<!-- one line per closed ticket -->

- [Dry-run the current import against the latest Helix release](tickets/01-dry-run-import-latest-helix.md): import at v1.5.196 fails at the menu overlay and silently drops procedures (moved to `skills/procedures/`); 3 Helix skills missing, 2 overlap ols-qa; stale-doc list recorded.
- [Trigger options, Actions cost and auth](tickets/02-trigger-options-cost-auth.md): GITHUB_TOKEN PRs don't run Validate; pull with no secret is cheapest (daily ≈ 30 min/mo); push needs a write token in public Helix (highest risk); org quota unmeasured.
- [Trigger and merge policy](tickets/03-trigger-and-merge-policy.md): pull — daily schedule + manual run in this repo with `GITHUB_TOKEN`, no secret, no Helix change; the sync job validates inline and auto-merges when green (amended same day from push).
- [Source of truth for skills that exist in both Helix and ols-qa](tickets/04-skill-source-ownership.md): take test-data-prep and review-result from Helix; drop them from the OLS lists.
- [What happens when Helix adds, renames or removes a skill](tickets/05-new-and-removed-skill-policy.md): derive the list from Helix each sync, auto-add as `eng-qa-<name>` in the qa pack; maintainer commands excluded.
- [How related docs are kept current](tickets/06-doc-update-method.md): generate tables/lists from one manifest + CI drift check + changelog entry per sync.
- [How the eng-qa menu customisation survives each sync](tickets/07-menu-overlay-strategy.md): generate the menu from this repo's manifest; retire the overlay patch.
- [Which checks gate a sync PR](tickets/08-sync-gate-checks.md): clean import + validate-skills.sh + procedures-vendored check + doc drift, all in the sync job; no e2e (metered).
- [Write the SDD spec, plan and tasks for the Helix sync](tickets/11-sdd-docs.md): `docs/sdd/helix-sync/` written — R1–R19, T1–T9; sync must write its own changelog + version bumps (R13).
- [Owner approves the Helix sync plan (ADLC gate 3)](tickets/12-plan-approval.md): approved as written (fd754c8); implementation tickets 13–21 = T1–T9.
- Implementation tickets 13–21 (T1–T9): merged [#34](https://github.com/SkillLane/team-pluton-skills/pull/34) (8dccc48, import T1–T5) and [#35](https://github.com/SkillLane/team-pluton-skills/pull/35) (f0af7ac, docs/drift/changelog/workflow T6–T8 + first sync to Helix v1.5.196). Manual run 43373853184 of `helix-sync.yml`: pinned = latest, no PR (R1). Owner shortcut: 2 PRs instead of 9, merged without a separate owner diff review (owner, 2026-11-13).
- Rollback (graduated from fog, decided by the session under the owner's "ทำมาให้ครบ", 2026-11-13): disable `helix-sync.yml`, revert the sync PR, re-enable and run with the fixed tag — documented in docs/ONBOARDING.md "Helix sync".
- Team notice (graduated from fog): drafted in [notice-draft.md](notice-draft.md); not sent — the owner sends it.
- First automatic release: v1.5.197 synced by the bot, [#38](https://github.com/SkillLane/team-pluton-skills/pull/38) merged with all 4 gates green — **destination reached**.

## Not yet specified

(none — destination reached 2026-11-13)

## Out of scope

- Syncing ols-qa and manual-maker automatically (owner, 2026-11-13: Helix only).
- [Credential for the Helix → this-repo dispatch](tickets/09-dispatch-credential.md) and [Register and install the sync GitHub App](tickets/10-register-github-app.md): push trigger dropped; owner wants only paths they can do without an org owner (2026-11-13).
