# What runs the ols-qa ↔ Helix sync today

Type: `wayfinder:research` (AFK) · Status: closed 2026-11-27 · Assignee: Claude (owner session) · Blocked by: none

## Question

List every piece that moves skill files between ols-qa and Helix today, in either direction, and where each runs:
git hooks in ols-qa (post-commit → `scripts/sync-skills-to-helix.sh`, PR mode), Helix workflows, the pluton-ai-agent
VM timer route (`docs/sdd/helix-auto-sync`, `scripts/ols/vm/helix-sync.mjs`?), launchd or cron jobs, and any manual
procedure (memory: new Helix skills are vendored into ols-qa by hand via `helix-parity.sh`). For each: repo, file,
trigger, credentials it uses, and whether it is active (last run or last commit it produced). Cite paths and commits.

## Resolution (2026-11-27, research subagent; key facts re-checked by main thread)

**ols-qa → Helix (automatic, active):**
1. pluton-ai-agent `scripts/ols/vm/helix-sync.mjs` + systemd user `helix-sync.service` / `.timer` on `skl-vm`. It runs
   every 10 minutes and at boot with the VM's `gh` login; its last run was 27 Nov 10:34 (success). It calls (2).
2. ols-qa `scripts/sync-skills-to-helix.sh`, which in `HELIX_SYNC_MODE=pr` sources `scripts/sync-skills-pr-mode.sh`.
   It copies shared files only, pushes branch `sync/ols-qa-auto` and opens one Helix PR; it never merges.
   Helix PRs from that branch: #69 and #64 merged, #58/#49/#46 closed (checked).
3. ols-qa `scripts/hooks/post-commit` runs (2) in main-push mode. It is installed (`core.hooksPath` on the Mac) but
   is a no-op in practice: Helix ruleset 27092786 blocks pushes to main.
- Filter: `helix-owned-files.txt` lives in **Helix** (repo root, checked). Its 4 test-data-prep paths are never synced.
- Read-only helpers: `helix-parity.sh`, `helix-link-check.sh`.

**Helix → ols-qa: no automation.** It is done by hand in ols-qa PRs (e.g. #304, #299, last merged 19 Nov).

**Written policy today:** Helix `AGENTS.md:58-60` (checked) says retest-bug-workflow changes land in ols-qa first.
Its renderer and template test (`tools/retest-guard/`) exist only in ols-qa, and the post-commit hook copies shared
files to Helix. This policy flips under the new design.

Helix has one workflow (`version.yml`), which releases on merge and never reads ols-qa. No launchd or cron job is
involved; `pyrite-vm` has no helix-sync.
Not verified: other clones with the hook installed; which machine made Helix PR #69 (authored by the owner, so a hand run).
