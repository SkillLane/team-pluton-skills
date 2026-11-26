# Ship only the Helix subset, or the whole qa pack, to Pyrite

Type: `wayfinder:grilling` (HITL) · Status: open · Assignee: — · Blocked by: none

## Question

The 162 Helix files are not self-contained: the menu and routing name Smoke Test and Content Takedown
(ols-qa), and test-data-prep links to `ols-project-guide.md`
(see [Exact file set of the Helix QA skills, and does the installer fit](02-helix-qa-file-set-and-installer-fit.md)).
Does Pyrite get (a) the Helix subset with menu/routing/links trimmed during the sync, (b) the whole qa pack
(168 files, ols-qa included, contradicting the Helix-only scope), or (c) another cut?
