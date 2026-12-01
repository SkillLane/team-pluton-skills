# Spec: simplified skill sync, Helix as the only source

Status: approved by the owner as written (ADLC gate 3, map ticket 07) · 2026-11-27
Source of every rule: [wayfinder map](../../plans/wayfinder-skill-sync-simplify/MAP.md), tickets 01-05 (owner decisions
and measurements, 2026-11-27).

## Scope

- In: a new automatic Helix → ols-qa leg; retiring the ols-qa → Helix leg; team-pluton-skills dropping its ols-qa
  import; docs and specs that describe the old direction.
- Out: moving smoke-test or content-takedown into Helix; the manual-maker import; the Pyrite leg beyond the cleanup
  that follows from R11.
- Roles: the ols-qa sync workflow (bot, `GITHUB_TOKEN`); the existing team-pluton-skills and Pyrite sync workflows; the
  owner (one-time ols-qa Actions setting, approves the plan).

## Rules

**Direction** (owner, 27 Nov)
- R1. Skill files that exist in both Helix and ols-qa must be edited in Helix only; no automation may copy a change
  from ols-qa into Helix.
- R2. The only automatic legs must be Helix → ols-qa, Helix → team-pluton-skills and team-pluton-skills →
  Pyrite-monorepo, each one-way.

**Helix → ols-qa** (tickets 02, 03)
- R3. When the daily schedule fires (02:17 UTC) or someone runs it by hand (optional tag), an ols-qa workflow must
  read Helix's latest `v*` release and stop with no PR when ols-qa already matches it.
- R4. The sync may write only paths under `skills/`, `references/` and `commands/` that exist in Helix at that tag,
  minus the keep-list in ols-qa (`commands/test-data-prep.md` today). It must never touch OLS-only files or anything
  outside those three folders.
- R5. A lock in ols-qa must record every path the sync owns (sha256) and the Helix tag; a new Helix file must be
  added, and an owned file Helix removed must be deleted.
- R6. When an owned file no longer matches its lock hash (edited in ols-qa), the run must fail red naming the file
  and must not overwrite it.
- R7. The run must pass ols-qa's own test suite on the synced tree before merging; it must open or update one PR on
  `bot/helix-sync` and squash-merge it only when every gate passes; when a gate fails, the run must fail red and the
  PR must stay open with the reason.
- R8. An ols-qa CI check must fail a human PR that changes a sync-owned path.
- R9. The workflow must use `GITHUB_TOKEN` only (both repos are public).

**Retire ols-qa → Helix** (ticket 04)
- R10. The VM timer route (pluton-ai-agent `helix-sync.mjs` + systemd units on `skl-vm`), ols-qa
  `sync-skills-to-helix.sh`, `sync-skills-pr-mode.sh`, the sync call in `scripts/hooks/post-commit`, Helix
  `helix-owned-files.txt` and the `AGENTS.md` rule "land in ols-qa first" must be removed or rewritten. The cutover
  runs in one session: parity first (ols-qa-ahead shared changes moved to Helix), old leg off, new leg on.

**team-pluton-skills** (ticket 05)
- R11. team-pluton-skills must import from Helix (and manual-maker) only: the ols-qa upstream, its two skills, their
  commands, `ols-project-guide.md` and the rows-8/10 rewrite rules must go, so Helix's own row text stays.

## Edge cases

- A Helix release adds a skill: R5 adds it to ols-qa; ols-qa tests must pass before merge (R7).
- Someone edits a shared skill in ols-qa: the human PR fails R8; if it slipped through, the next sync fails red (R6).
- The new leg fails at cutover: the old leg stays off (R1); ols-qa catches up by hand until the new leg is fixed.
- A file Helix keeps generic but ols-qa needs OLS-specific: it goes on the keep-list (R4), decided case by case.

## Done when

- ols-qa `helix-sync.yml` merges a Helix release with no human step, and a planted edit to an owned file fails red.
- The VM timer is disabled and removed, the ols-qa sync scripts and hook call are gone, and Helix `AGENTS.md` says to
  edit shared skills in Helix only.
- team-pluton-skills has no ols-qa files or upstream; validate-skills is green; the Pyrite sync still merges.
- One Helix release reaches ols-qa, team-pluton-skills and Pyrite-monorepo with no human step.
