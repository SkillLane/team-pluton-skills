# Drop the OLS skills from team-pluton-skills

Type: `wayfinder:task` (AFK) · Status: closed 2026-11-27 · Assignee: Claude (owner session) · Blocked by: none

## Question

List what removing `smoke-test-workflow` and `content-takedown-workflow` touches in this repo and downstream:
the importer's `OLS_SKILLS` / `OLS_COMMANDS` / `OLS_EXTRA_REFS`, the ols-qa pin in the manifest, `rewrite-map.tsv`
rules for rows 8/10, the menu and routing text, docs and packs, the Pyrite export trim rules that exist only because
of them, and the helix-sync and pyrite-sync specs that mention them. Output: the change list for the SDD plan.

## Resolution (2026-11-27, inventory from main 8bac0e7)

Change list for the SDD plan:

- **Files removed from `.claude/`** (all came from ols-qa): `skills/smoke-test-workflow/`,
  `skills/content-takedown-workflow/`, `skills/deprecated/content-takedown-workflow/`,
  `commands/eng-qa-smoke-test.md`, `commands/eng-qa-content-takedown.md`, `references/ols-project-guide.md`. Since
  Helix v1.5.226, only these two OLS skills link `ols-project-guide.md`, so nothing else breaks.
- **Importer (`scripts/import/import-upstream.sh`):** drop the ols-qa upstream entirely: `OLS_SKILLS`, `OLS_COMMANDS`,
  `OLS_EXTRA_REFS`, the ols-qa extract, the ols-qa entry for `resolve_links.py`, the ols-qa pin lookup and argument,
  and the Helix-wins-overlap logic (R7). Delete `scripts/import/ols-extra-refs.txt`. `helix-sync.yml` stops cloning
  ols-qa. manual-maker stays as it is (Manual pack; not part of this effort).
- **Manifest and generators:** remove `ols_qa` from `scripts/import/manifest.json` (`write_manifest.py`), the
  ols-qa row in `docs/skill-sources.md` pins (`gen-docs.py`), the two skills in `scripts/packs/qa.txt`, the menu
  (`gen_menu.py`), `gen-docs-descriptions.json`, README, ONBOARDING and CONTRIBUTING rows.
- **Rewrite rules (`scripts/import/rewrite-map.tsv`):** drop the `/smoke-test` and `/content-takedown` command
  renames and the rows-8/10 rules (lines 30-34), so Helix's own text stays: "Rows 8 and 10 are not shipped in helix",
  with "(ols-qa workspace only)" and the fallbacks. The routing and menu rows themselves come from Helix and stay.
- **Validator and checks:** `scripts/lib/validate_skills.py`, `check-procedures.py`, `install-to-project.sh`,
  `scripts/e2e/run-e2e.sh` (the two e2e cases) need their ols-qa expectations removed.
- **Tests:** fixtures and the tests that build a fake ols-qa (`lib.sh` `make_ols`, `import-derive`, `import-atomic`,
  `manifest-menu`, `procedures`, `fixtures`) change to a Helix + manual-maker world. The export fixtures
  (`export-lib.sh` etc.) keep OLS files on purpose as "must not export" cases until the export rules change.
- **Pyrite export:** the rows-8/10 trim rules and the `ols-project-guide` link rule in `scripts/export/pyrite-rewrite.tsv`
  become no-ops once the team repo carries Helix's own text. Removing them, and dropping `ols-extra-refs.txt` from
  `select_files.py`, is a cleanup.
- **Specs to amend:** helix-sync (R7, R8 and the ols-qa mentions), pyrite-sync (R4 ols-qa exclusion, R8 trim).
