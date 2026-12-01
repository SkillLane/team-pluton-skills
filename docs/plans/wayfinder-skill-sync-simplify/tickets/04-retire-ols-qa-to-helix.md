# Retire the ols-qa → Helix leg

Type: `wayfinder:grilling` (HITL) · Status: closed 2026-11-27 · Assignee: Claude (owner session) · Blocked by: [What runs the ols-qa ↔ Helix sync today](01-current-ols-qa-helix-machinery.md)

## Question

Which pieces found in ticket 01 are removed or switched off (hooks, scripts, VM timer, specs), in which repos, in what
order relative to the new Helix → ols-qa leg going live, and how is a half-done state avoided (both directions
running, or neither)?

## Resolution (2026-11-27, decided from the owner's choice "edit in Helix only" + ticket 01 facts; no extra question)

**Removed or switched off** (each in its own repo, through its own PR; the VM change through pluton-ai-agent's deploy
path):
1. pluton-ai-agent: stop and disable `helix-sync.timer` on `skl-vm`, then remove `scripts/ols/vm/helix-sync.mjs`,
   `helix-sync.service`, `helix-sync.timer` and their install lines. Mark `docs/sdd/helix-auto-sync/` superseded,
   pointing to this map.
2. ols-qa: remove `scripts/sync-skills-to-helix.sh`, `scripts/sync-skills-pr-mode.sh` and the sync call in
   `scripts/hooks/post-commit` (other hook duties stay). `helix-parity.sh` stays as a read-only check until the
   Helix → ols-qa leg replaces it (decided in ticket 03).
3. Helix: rewrite `AGENTS.md:58-60` (edit shared skills in Helix only; ols-qa receives them). Remove
   `helix-owned-files.txt` once nothing reads it, because every shared file is Helix-owned now.

**Order (one cutover window, so the two directions never both run and nothing is lost):**
1. Parity first: run `helix-parity.sh`. Any shared file where ols-qa is ahead of Helix moves to Helix in one last PR,
   so no ols-qa edit is dropped.
2. Switch off the old leg: disable the VM timer (step 1 above); merge the ols-qa removal (step 2).
3. Switch on the new leg: the Helix → ols-qa automation from ticket 03 goes live and its first run must show no drift.
4. Update Helix `AGENTS.md` (step 3) in the same window.

**Half-done guard:** steps 2 and 3 happen in the same session. If step 3 fails, the old leg stays off, because a
working return leg would undo "Helix only". Shared edits wait in Helix and ols-qa catches up by hand (today's manual
path) until the new leg is fixed.
