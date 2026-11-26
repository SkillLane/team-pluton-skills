# Rewrite rules for Helix wording in the Pyrite copy

Type: `wayfinder:grilling` (HITL) · Status: open · Assignee: — · Blocked by: [Exact file set of the Helix QA skills, and does the installer fit](02-helix-qa-file-set-and-installer-fit.md), [Ship only the Helix subset, or the whole qa pack, to Pyrite](08-helix-subset-or-whole-qa-pack.md)

## Question

Using the "helix" occurrences grouped in ticket 02: which ones are rewritten to team-pluton-skills, which
are kept because changing them would break the skill (and how the gate tells them apart), and where the
rewrite rules live (this repo or Pyrite) so the leak gate can enforce them?
Same question for the trimming rules decided in ticket 08: how menu/routing rows and links for skills not
shipped (Smoke Test, Content Takedown, `ols-project-guide.md`) are removed or repointed (Pyrite has its own
`references/pyrite-data-prep.md`), and how the broken-link gate checks it.
