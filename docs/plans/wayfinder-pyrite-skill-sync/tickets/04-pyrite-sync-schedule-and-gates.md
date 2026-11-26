# Schedule and gate checks for the Pyrite sync job

Type: `wayfinder:grilling` (HITL) · Status: open · Assignee: — · Blocked by: [Exact file set of the Helix QA skills, and does the installer fit](02-helix-qa-file-set-and-installer-fit.md), [Rewrite rules for Helix wording in the Pyrite copy](03-helix-wording-rewrite-rules.md), [Ship only the Helix subset, or the whole qa pack, to Pyrite](08-helix-subset-or-whole-qa-pack.md)

## Question

When does the Pyrite job run (cron relative to `helix-sync.yml` at 02:17 UTC, plus manual run), how does it
know there is something new (pin of this repo's commit or plugin version), and which checks must pass before
it auto-merges (clean install, no local conflicts, Helix-leak gate, skill validation)? What does a failed run
leave behind, and what does it cost in Actions minutes per month?
