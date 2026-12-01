# Schedule and gate checks for the Pyrite sync job

Type: `wayfinder:grilling` (HITL) · Status: closed 2026-11-26 · Assignee: Claude (owner session) · Blocked by: [Exact file set of the Helix QA skills, and does the installer fit](02-helix-qa-file-set-and-installer-fit.md), [Rewrite rules for Helix wording in the Pyrite copy](03-helix-wording-rewrite-rules.md), [Ship only the Helix subset, or the whole qa pack, to Pyrite](08-helix-subset-or-whole-qa-pack.md)

## Question

When does the Pyrite job run (cron relative to `helix-sync.yml` at 02:17 UTC, plus manual run), how does it
know there is something new (pin of this repo's commit or plugin version), and which checks must pass before
it auto-merges (clean install, no local conflicts, Helix-leak gate, skill validation)? What does a failed run
leave behind, and what does it cost in Actions minutes per month?

## Resolution (2026-11-26, decided from precedent; no owner question needed)

Every part has a decided precedent in the Helix sync map, so it was decided without a popup
(owner feedback 18 Nov 2026: decide sourced defaults, ask only at ADLC gates).

1. **Schedule:** daily cron `17 3 * * *` (UTC) plus `workflow_dispatch`, `concurrency` one at a time.
   Measured: the last 5 `helix-sync.yml` runs started 02:25-02:27 UTC and ended by 02:28, so 03:17 leaves about
   50 minutes after the upstream merge. Precedent: [Trigger and merge policy](../../wayfinder-helix-sync/tickets/03-trigger-and-merge-policy.md).
2. **What is new:** no separate pin. Each run exports the tree from team-pluton-skills `main` and diffs it with
   Pyrite's synced paths; no diff = no PR, exit 0. The source commit SHA and plugin version are recorded in a
   lock file in Pyrite (provenance, drives removals).
3. **Sync owns its set:** the synced paths are exactly the files the export lists in the lock. A file that leaves
   the export is deleted in the sync PR; a new one is added. Precedent: [What happens when Helix adds, renames or
   removes a skill](../../wayfinder-helix-sync/tickets/05-new-and-removed-skill-policy.md) ("a removed Helix skill
   is removed here"). This graduates the fog patch about installer ORPHANs.
4. **Local edits:** a synced file edited in Pyrite (hash differs from the lock) **fails** the run; never `--force`
   (global rule 7: no bypass). Pyrite QA has no custom skills, so a local edit is a mistake to surface.
5. **Gates, all inside the job, before merge:** export exits 0 · leak gate · broken-link gate (both from
   [Rewrite rules for Helix wording in the Pyrite copy](03-helix-wording-rewrite-rules.md)) · `validate-skills`
   on the exported tree · local-edit check. Built in a temp dir and swapped in only when all pass (precedent:
   helix-sync ticket 14). A `GITHUB_TOKEN` PR starts no other workflow, so the gates cannot live in a separate
   workflow (helix-sync ticket 02).
6. **Failure leaves:** one open PR on branch `bot/team-skills-sync` with the failing check and its output in the
   body; nothing merges, Pyrite `main` unchanged. All green: squash auto-merge (map Notes).
7. **Cost:** about 1.5 min a run (export measured 25-30 s + checkouts; helix-sync jobs take 1-1.5 min) ≈ 45 min
   a month, inside the Team plan's included minutes. Remaining org quota is not measurable without org admin
   (same as helix-sync ticket 02). New cost: NO, provided the org spending limit stays at $0, so running out of
   minutes stops the job instead of billing.
