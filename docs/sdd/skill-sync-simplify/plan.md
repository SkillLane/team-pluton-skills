# Plan: simplified skill sync, Helix as the only source

Spec: [spec.md](spec.md) · free tools only (bash, python3 stdlib, node already used by ols-qa tools, `gh`, GitHub Actions).

## Files touched

| Repo | File | Change | Rules |
|------|------|--------|-------|
| ols-qa | `.github/workflows/helix-sync.yml` (new) | schedule `17 2 * * *` + dispatch(tag); fetch Helix tag; apply; run `scripts/run-test-suites.sh` + `check-no-secrets.sh` + sdd-gate; one PR on `bot/helix-sync`; merge if green, red if not | R3, R7, R9 |
| ols-qa | `scripts/helix-sync/apply.py` (new) | Select Helix paths under the 3 folders, minus `helix-keep.txt`; lock read/write; refuse edited owned files; add/delete owned files | R4-R6 |
| ols-qa | `helix-keep.txt`, `.helix-sync.lock` (new) | Keep-list (`commands/test-data-prep.md`); lock of owned paths + Helix tag | R4, R5 |
| ols-qa | `tools/helix-sync-guard/*.test.js` (new, run by `tests.yml`) | Fail a PR that changes a lock-owned path | R8 |
| ols-qa | `scripts/sync-skills-to-helix.sh`, `scripts/sync-skills-pr-mode.sh`, `tools/helix-sync/*` (old), `scripts/hooks/post-commit` (sync call only) | Remove | R1, R10 |
| pluton-ai-agent | `scripts/ols/vm/helix-sync.mjs`, `helix-sync.service`, `helix-sync.timer`, install lines; `docs/sdd/helix-auto-sync/` | Remove; disable the timer on `skl-vm`; mark the spec superseded | R10 |
| Helix | `AGENTS.md:58-60`, `helix-owned-files.txt` | Rewrite to "edit shared skills in Helix only"; remove the file once ols-qa no longer reads it | R1, R10 |
| team-pluton-skills | `scripts/import/import-upstream.sh`, `ols-extra-refs.txt`, `rewrite-map.tsv`, `manifest.json`, generators, packs, README/ONBOARDING/CONTRIBUTING, `.claude/` (6 paths), tests and fixtures, `helix-sync.yml`, specs helix-sync and pyrite-sync | Drop the ols-qa upstream (ticket 05 list) | R11 |
| team-pluton-skills | `scripts/export/pyrite-rewrite.tsv`, `select_files.py` | Remove the now no-op rows-8/10 trim rules and the ols-extra-refs read | R11 |

## Alternatives weighed

- Keep a filtered ols-qa → Helix return leg: rejected by the owner ("edit in Helix only").
- Push from Helix into ols-qa: would need an ols-qa write credential stored in public Helix; pull needs none.
- Overwrite ols-qa edits on sync: rejected; silent loss (same reasoning as Pyrite R14).

## What could break

- ols-qa tool suites that assume ols-qa authors shared files (`tools/helix-sync/*`, maybe `portability/synced_links`)
  must be updated in the same PR as the removal, or `tests.yml` goes red.
- `tools/retest-guard/` (ols-qa only) checks retest-bug-workflow; once the skill is edited in Helix, the guard runs in
  ols-qa's sync gate (R7). A Helix change that breaks it is caught there, not before the Helix release.
- ols-qa Actions need write permission and PR creation turned on once (owner).
- The VM timer runs every 10 minutes: disable it before removing the ols-qa scripts, or it fails noisily.
- Actions minutes: ols-qa is public, so minutes are free. New cost: NO. Other repos touched: ols-qa, Helix,
  pluton-ai-agent, team-pluton-skills, all owner-created or allowlisted.
