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
- [Trigger and merge policy](tickets/03-trigger-and-merge-policy.md): push from Helix (`repository_dispatch` from the release job) and auto-merge on green checks — owner's choice, 3 risks recorded; auto-merge only after checks run and are required.

## Not yet specified

- Implementation tickets (workflow file, import script changes, doc generator/drift check, tests) —
  graduate once trigger, ownership, new-skill and doc-update decisions close.
- Rollback: what happens when a synced release is bad (revert PR, pin previous tag).
- Owner-facing notice to the team that sync is automatic now.

## Out of scope

- Syncing ols-qa and manual-maker automatically (owner, 2026-11-13: Helix only).
