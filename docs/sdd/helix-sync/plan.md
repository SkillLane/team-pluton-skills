# Plan: automatic Helix sync with doc updates

Spec: [spec.md](spec.md) · free tools only (bash, python3 stdlib, `gh`, GitHub Actions on `ubuntu-latest`).

## Files touched

| File | Change | Rules |
|------|--------|-------|
| `scripts/import/import-upstream.sh` | Copy `skills/procedures/`; derive Helix skills/commands from the release; drop test-data-prep/review-result from the OLS lists; take pins for ols-qa/manual-maker from the manifest when not given; build in a temp dir and swap into `.claude/` only on success | R4–R8, R14 |
| `scripts/import/resolve_links.py` | Vendor procedure targets (`skills/procedures/`) instead of rewiring them | R9 |
| `scripts/import/overlays/01-eng-qa-menu-ols.patch` | Delete (retired) | R10 |
| `scripts/import/gen_menu.py` (new) | Write the `eng-qa` menu from the manifest | R10 |
| `scripts/import/manifest.json` (new, generated) | Skills, commands, eng-qa names, source, pins | R11 |
| `scripts/gen-docs.py` (new) | Rewrite marked sections (`<!-- gen:skills -->…<!-- /gen -->`) in README, ONBOARDING, skill-sources; write `packs/qa.txt` and the e2e case list | R12 |
| `scripts/check-drift.py` (new) | Fail on names not in the manifest, or generated sections out of date | R16 |
| `scripts/check-procedures.py` (new) | Every skill's `WORKFLOW.md` present; no GitHub-rewired procedure links | R4, R9, R15 |
| `scripts/lib/validate_skills.py` | Replace the hard-coded menu check with the manifest-based one | R10 |
| `.github/workflows/helix-sync.yml` (new) | schedule (daily) + `workflow_dispatch` (input: tag); run import, 4 checks, changelog + plugin bump; open/update one PR; `gh pr merge --squash` only if all pass | R1–R3, R13, R15, R17–R19 |
| `.github/workflows/validate-skills.yml` | Also run `check-drift.py` on human PRs | R16 |
| `scripts/tests/*` (new) | Fixture upstreams: good, broken layout, removed skill; run in CI | all |
| README.md, docs/ONBOARDING.md, docs/skill-sources.md | Add the generated-section markers once | R12 |

## Alternatives weighed

- Push trigger / GitHub App: dropped — needs an org owner (ticket 09/10).
- Agent-written doc diffs: rejected — metered and not reproducible (ticket 06).
- Required status checks on `main`: not usable, since a `GITHUB_TOKEN` PR starts no workflows; checks run in the job.

## What could break

- `.github/` changes affect every contributor; `validate-skills.yml` gains the drift check, so the first PR must
  also add the generated-section markers or every human PR fails.
- Squash-merging with `GITHUB_TOKEN` skips `auto-changelog` and both bump workflows; R13 covers changelog and plugin
  version, and the doc version bump must be done the same way (check `bump-doc-version.yml` paths in task T7).
- Concurrent run of `auto-changelog.yml` on a human merge vs the sync job pushing: the sync merges via PR, not direct
  push, so it only races on the merge itself; `concurrency:` on the workflow keeps one sync at a time.
- Actions minutes: daily run ≈ 1–2 min, ~30–60 min/month (ticket 02); org quota is not measured — the owner checks Billing.
- The OLS-only content in ols-qa's test-data-prep / review-result disappears here (accepted, ticket 04).
