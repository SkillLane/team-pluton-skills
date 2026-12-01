# Cutover: retire ols-qa to Helix, schedule the new leg (T6)

Type: `wayfinder:task` (AFK) · Status: closed 2026-11-27 · Assignee: Claude (owner session) · Blocked by: [ols-qa helix-sync workflow (T5)](12-ols-qa-helix-sync-workflow.md), [ols-qa guard on sync-owned paths (T3)](10-ols-qa-owned-path-guard.md)

## Question

Implement task T6 of [tasks.md](../../../sdd/skill-sync-simplify/tasks.md) in ols-qa, pluton-ai-agent, Helix, exactly as its row says. Own branch, one PR per repo, commits cite `Spec: skill-sync-simplify R<n>`; merge after review and green tests (main thread only).

## Resolution (2026-11-27)

Parity checked first: Helix main vs ols-qa main differ only in `commands/test-data-prep.md` (keep-list, intended), so nothing moved to Helix. The owner disabled and removed `helix-sync.timer` on skl-vm (`is-active` = inactive). Then merged: Thitic9203/pluton-ai-agent#990 (`5a7b205`, VM sync script and units removed, helix-auto-sync spec superseded), Thitic9203/ols-qa#312 (`12e111a`, old scripts and post-commit hook removed, daily 02:17 UTC schedule added), Thitic9203/helix#71 (`e878075`, AGENTS.md: edit shared skills in Helix only). Follow-up: the `skills` alert text in pluton-ai-agent `scripts/ols/vm/health.mjs` still names the retired timer.
