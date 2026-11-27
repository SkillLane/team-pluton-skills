# Which files in ols-qa are shared with Helix, and which are OLS-only

Type: `wayfinder:research` (AFK) · Status: closed 2026-11-27 · Assignee: Claude (owner session) · Blocked by: none

## Question

Under `skills/`, `references/`, `commands/` (and anything else the sync touches), classify every ols-qa file as
shared (same path in Helix main), OLS-only (not in Helix), or Helix-only (in Helix, missing in ols-qa). For shared
files, how many differ today and in which direction (`helix-parity.sh` result). List ols-qa tests, hooks and gates
that read shared files, and anything in ols-qa that edits shared files as part of normal work.

## Resolution (2026-11-27, research subagent; ols-qa origin/main 479c285a vs helix origin/main 98b626d)

**Skill text has not drifted.** All 79 shared `skills/` files and all 65 shared `references/` files are identical.
`helix-parity.sh` reports `DRIFT 1 of 158`: only `commands/test-data-prep.md`, which is intended because it is listed
in Helix `helix-owned-files.txt` (Helix generic, ols-qa OLS-specific).

| folder | shared | differ | OLS-only | Helix-only |
|---|---|---|---|---|
| skills | 79 | 0 | 3 (smoke-test, content-takedown + its procedure) | 0 |
| references | 65 | 0 | 3 (`ols-data-prep.md`, `ols-project-guide.md`, `qa-capture-tooling.md`) | 1 (`data-prep-recipe-template.md`) |
| commands | 14 | 1 (`test-data-prep.md`) | 4 (`content-takedown`, `retest-usage`, `smoke-test`, `sync-tc-result`) | 0 |
| docs | 16 | 6 (sdd docs) | 536 | 80 |
| scripts | 3 | 3 (`check-no-secrets.sh`, hooks `pre-commit`, `pre-push`: separate per-repo versions) | 18 | 66 |

**Facts the next tickets depend on**
- Same path but different on purpose; these must **never** be overwritten from Helix:
  - `commands/test-data-prep.md`: the ols-qa copy carries the OLS data link.
  - `scripts/check-no-secrets.sh`, `scripts/hooks/pre-commit`, `pre-push`: ols-qa's own secret guard
    (`~/.ols-qa-secrets/`).
  - The shared `docs/` copies.

  The new leg's scope is therefore **`skills/`, `references/`, `commands/`** only, minus a per-repo keep-list.
- OLS material sits only in OLS-only files; no shared skill or reference contains OLS or `ols-qa` text.
- ols-qa checks that read the skill tree: `.github/workflows/tests.yml` running `tools/**/*.test.js`
  (`skill-structure`, `skill-lint`, `skill-text-guard`, `skill-routing`, `portability/*`, `helix-sync/*`), plus about 30
  more tool suites that mention the folders. These suites are the gates the Helix → ols-qa run has to pass.
- `tools/helix-sync/*` (`parity.test.js`, `owned_files.test.js`) belongs to the old leg.
Not verified: whether each of the ~30 grep-matched tool suites really reads shared files.
