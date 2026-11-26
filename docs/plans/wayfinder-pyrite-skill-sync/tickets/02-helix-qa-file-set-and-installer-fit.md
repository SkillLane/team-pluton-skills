# Exact file set of the Helix QA skills, and does the installer fit

Type: `wayfinder:research` (AFK) · Status: open · Assignee: — · Blocked by: none

## Question

Which paths in this repo make up "the QA skills that came from Helix" (skills, procedures, commands,
references, agents), derived from `scripts/import/manifest.json`, `scripts/packs/qa.txt` and
`docs/skill-sources.md`, not typed by hand? Can `scripts/install-to-project.sh` install only that set
(it currently ships the whole qa pack, ols-qa included), and how do its lock, CONFLICT and ORPHAN states
behave for a scheduled, unattended run? List every place in that set where the word "helix" appears, grouped
as: source attribution, functional identifier (plugin namespace, paths like `~/.helix`, script names), other.
