# Plan: automatic sync of the Helix QA skills into Pyrite-monorepo

Spec: [spec.md](spec.md) · free tools only (bash, python3 stdlib, `gh`, GitHub Actions on `ubuntu-latest`).

## Files touched

All new files; no existing script changes its behaviour.

| Repo | File | Change | Rules |
|------|------|--------|-------|
| team-pluton-skills | `scripts/export/export-pyrite.sh` (new) | Build the Helix QA set from the manifest into a temp dir, apply rewrite/trim rules, run the export gates, print the file list | R4, R6-R10 |
| team-pluton-skills | `scripts/export/select_files.py` (new) | Derive the exported paths from `scripts/import/manifest.json` (Helix skills, procedures, commands) plus the Helix release tree listing at the manifest pin for shared folders: the importer also vendors ols-qa files into `references/` and records no provenance, so a shared file is Helix-sourced only if Helix has the same path. `export-pyrite.sh` gets the listing from the public Helix repo (`git ls-remote`/shallow fetch of the pinned sha, no credential) | R4, R5 |
| team-pluton-skills | `scripts/export/pyrite-rewrite.tsv` (new) | Attribution rewrites (R6) and trim rules (R8), same format as `scripts/import/rewrite-map.tsv`; applied by the existing `scripts/import/rewrite.py` engine through a new scope, or a thin wrapper if the scope list is hard-coded | R6-R9 |
| team-pluton-skills | `scripts/export/check_leak.py` (new) | Fail on attribution patterns left in the tree | R11 |
| team-pluton-skills | `scripts/export/check_links.py` (new) | Fail on relative links that resolve to nothing | R12 |
| team-pluton-skills | `scripts/export/check_shape.py` (new) | Frontmatter + procedure presence per exported skill (reads `scripts/lib/validate_skills.py` helpers, does not change them) | R13 |
| team-pluton-skills | `scripts/tests/export-*.test.sh` (new) | Fixtures: good tree, leaked link, broken link, missing frontmatter, removed skill; picked up by the existing runner | all |
| team-pluton-skills | `docs/skill-sources.md` | One line naming Pyrite-monorepo as a downstream of the Helix set | — |
| Pyrite-monorepo | `.github/workflows/team-skills-sync.yml` (new) | schedule `17 3 * * *` + `workflow_dispatch`, `concurrency`; checkout Pyrite, checkout this repo with `ssh-key`, `persist-credentials: false`; run export; local-edit check against the lock; swap into `.claude/`; diff; open/update one PR; merge only if green | R1-R3, R14-R18 |
| Pyrite-monorepo | `scripts/skill-sync/apply.py` (new) | Lock read/write, local-edit check, delete owned files that left the export, write the new tree | R5, R14, R15 |
| Pyrite-monorepo | `.claude/**`, `.claude/team-pluton-skills.lock` (generated) | The synced skills | R4, R15 |
| Pyrite-monorepo | README.md / `docs/pyrite-skill-flow.md` | One line: skills under `.claude/` sync daily from team-pluton-skills; do not edit them here | R14, R19 |

The Pyrite workflow header and PR body cite this spec as "SkillLane/team-pluton-skills `docs/sdd/pyrite-sync` R<n>"
and say nothing about Helix (R19).

## Data

- Lock: same file name and line format as `scripts/install-to-project.sh` writes (header + `sha256  path`), plus
  `source=<commit>` in the header. Reusing the format keeps a later hand install from colliding.
- Export output: a directory tree mirroring `.claude/` + a file list on stdout.

## Alternatives weighed

- `install-to-project.sh --pack qa` as is: rejected; whole-pack only (ships ols-qa), writes before failing on a
  conflict, never deletes (ticket 02).
- Rules and gates inside Pyrite: rejected; the rule file would carry the Helix word (ticket 03).
- Push from this repo into Pyrite: rejected; would need a Pyrite write credential stored here (charting decision).
- A separate validation workflow in Pyrite: not usable, a `GITHUB_TOKEN` PR starts no workflow (helix-sync ticket 02).

## What could break

- Pyrite repo setting "Allow GitHub Actions to create and approve pull requests" must stay on, or the PR step fails
  (measured on 2026-11-26: on, workflow permissions `write`).
- `actions/checkout` with `ssh-key` + `repository` is unproven in Actions (ticket 05); the first manual run proves it.
  Fallback if it fails: plain `git clone` with `GIT_SSH_COMMAND` in a step, same key.
- A rewrite rule that is too broad could change a functional identifier (R7); the shape and link gates catch broken
  paths, and the fixtures pin the identifiers that must survive.
- Helix changes its wording: a new attribution phrase passes the leak gate unless a rule matches it; the leak gate
  also fails on any `github.com/Thitic9203/helix` URL as a catch-all.
- Pyrite has no other workflows yet; this is its first `.github/` file.
- Actions minutes: about 1.5 min a run, about 45 min a month, inside the Team plan's included minutes; remaining org
  quota is not measurable without org admin. New cost: NO (spending limit $0). Other repos touched: Pyrite-monorepo
  (owner is admin; in the owner's allowlist).
