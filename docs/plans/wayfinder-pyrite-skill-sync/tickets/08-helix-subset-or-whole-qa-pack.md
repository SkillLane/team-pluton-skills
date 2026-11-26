# Ship only the Helix subset, or the whole qa pack, to Pyrite

Type: `wayfinder:grilling` (HITL) · Status: closed 2026-11-26 · Assignee: Claude (owner session) · Blocked by: none

## Question

The 162 Helix files are not self-contained: the menu and routing name Smoke Test and Content Takedown
(ols-qa), and test-data-prep links to `ols-project-guide.md`
(see [Exact file set of the Helix QA skills, and does the installer fit](02-helix-qa-file-set-and-installer-fit.md)).
Does Pyrite get (a) the Helix subset with menu/routing/links trimmed during the sync, (b) the whole qa pack
(168 files, ols-qa included, contradicting the Helix-only scope), or (c) another cut?

## Resolution (2026-11-26, owner via AskUserQuestion)

**(a) The Helix subset, with dangling links trimmed during the sync.** Pyrite gets only the files whose source
is Helix (derived from `scripts/import/manifest.json` each run, 162 today). The sync removes menu and routing
rows for skills it does not ship (Smoke Test, Content Takedown) and repoints or drops links to files it does not
ship (`ols-project-guide.md`); a gate fails the run if any shipped file still links to a missing file.
Rejected: adding smoke-test (it comes from ols-qa and is written for OLS only), and the whole qa pack (brings
OLS skills into Pyrite).

Consequence: the stock `install-to-project.sh --pack qa` cannot be used as is; the trimming rules join the
rewrite rules in [Rewrite rules for Helix wording in the Pyrite copy](03-helix-wording-rewrite-rules.md).
