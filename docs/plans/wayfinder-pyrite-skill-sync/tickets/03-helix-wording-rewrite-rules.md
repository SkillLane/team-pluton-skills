# Rewrite rules for Helix wording in the Pyrite copy

Type: `wayfinder:grilling` (HITL) · Status: closed 2026-11-26 · Assignee: Claude (owner session) · Blocked by: [Exact file set of the Helix QA skills, and does the installer fit](02-helix-qa-file-set-and-installer-fit.md), [Ship only the Helix subset, or the whole qa pack, to Pyrite](08-helix-subset-or-whole-qa-pack.md)

## Question

Using the "helix" occurrences grouped in ticket 02: which ones are rewritten to team-pluton-skills, which
are kept because changing them would break the skill (and how the gate tells them apart), and where the
rewrite rules live (this repo or Pyrite) so the leak gate can enforce them?
Same question for the trimming rules decided in ticket 08: how menu/routing rows and links for skills not
shipped (Smoke Test, Content Takedown, `ols-project-guide.md`) are removed or repointed (Pyrite has its own
`references/pyrite-data-prep.md`), and how the broken-link gate checks it.

## Resolution (2026-11-26, owner via AskUserQuestion for 1-2; 3-4 decided from precedent)

1. **Rewrite source attribution only** (about 37 hits): links to `github.com/Thitic9203/helix/...` and prose
   naming the Helix repo or install as the source become team-pluton-skills (a repo-relative link when the target
   file ships to Pyrite, otherwise a team-pluton-skills link). **Keep** functional identifiers (file names such as
   `helix-session-constraints.md`, `skills/helix/`, `HELIX_*` env vars, tracker values, `@helix`) and the product
   name in prose ("Helix router", "Helix menu", trigger text in `description:`), so no skill breaks and triggers
   keep working. Rejected: renaming the product name; removing every "helix".
2. **Rules live in team-pluton-skills**: an export step next to `scripts/import/rewrite-map.tsv` builds the
   Pyrite-ready tree; the Pyrite job checks this repo out (deploy key) and runs it, so no Helix pattern is stored
   in Pyrite. Rejected: rules inside Pyrite (the rule file itself would carry the word and need a gate exception).
3. **Trimming** (from ticket 08), decided from precedent: rows 8 and 10 (Content Takedown, Smoke Test) in
   `references/skill-routing.md` / `menu-text.md` go back to Helix's own text for workspaces without them
   (Helix ships "Rows 8 and 10 are not shipped in helix: ... offer only the fallback named on that row"; this
   repo currently rewrites it in `rewrite-map.tsv`). Links to files not shipped (`ols-project-guide.md`) are
   dropped to plain text; Pyrite's own recipe `references/pyrite-data-prep.md` is not linked by the sync.
4. **Gates on the exported tree**: (a) leak gate: no attribution pattern left (Helix repo URL, "Helix repo" /
   "from Helix" source phrases), matched by the same rule file; (b) broken-link gate: every relative link in a
   shipped file resolves inside the shipped set or to an existing Pyrite file.
