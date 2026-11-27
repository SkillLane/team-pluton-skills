# Tasks: automatic sync of the Helix QA skills into Pyrite-monorepo

Spec: [spec.md](spec.md) · Plan: [plan.md](plan.md). Each task lands as its own PR; commits cite `Spec: pyrite-sync R<n>`.

| # | Task | Repo | Rules | Test that fails first | Done when |
|---|------|------|-------|-----------------------|-----------|
| T1 | Export fixtures (good, leaked link, broken link, missing frontmatter, removed skill) + test files in `scripts/tests/` | team | all | runner finds the new tests, all fail (no export yet) | CI runs them |
| T2 | `select_files.py`: derive the Helix QA set from the manifest | team | R4, R5 | good fixture: an ols-qa file is selected / a Helix skill is missing | exact Helix set, no ols-qa file; today's repo gives 162 files |
| T3 | `pyrite-rewrite.tsv` + rewrite application; trim rules for rows 8/10 and unshipped links | team | R6-R9 | fixture attribution link survives; `helix-session-constraints.md` path renamed | attribution rewritten, identifiers untouched, rows 8/10 use Helix's own fallback text |
| T4 | `check_leak.py`, `check_links.py`, `check_shape.py` | team | R11-R13 | each planted fixture passes the gate | each planted fixture fails its gate; good fixture passes all |
| T5 | `export-pyrite.sh`: temp dir, rules, gates, file list | team | R10 | broken fixture still writes output | broken fixture: no output tree, exit ≠ 0; good: tree + list |
| T6 | `apply.py`: lock, local-edit check, delete removed owned files | Pyrite | R5, R14, R15 | edited synced file is overwritten in a local test | edit fails the run naming the file; removed skill deleted; lock has source + hashes |
| T7 | Re-check the Pyrite setting "Allow GitHub Actions to create and approve pull requests" just before T8 (measured on 2026-11-26: already on, `can_approve_pull_request_reviews: true`, `default_workflow_permissions: write`) | Pyrite | R17 | — | the same `gh api repos/SkillLane/Pyrite-monorepo/actions/permissions/workflow` output on the day T8 starts |
| T8 | `team-skills-sync.yml`: schedule + dispatch, checkout with `ssh-key`, export, apply, one PR, merge only if green, failure body | Pyrite | R1-R3, R16-R19 | manual run with `source_ref` = a team-repo test branch carrying a planted leak merges | workflow merged to Pyrite `main` with `workflow_dispatch` only; manual runs: planted-leak source fails red with the reason in the job summary and opens no PR, unchanged source opens no PR, `main` source merges; then a second PR adds the schedule |
| T9 | First real sync into Pyrite `main` from a manual run, then one scheduled run after a `helix-sync.yml` merge | both | Done-when | — | merged sync PR in Pyrite with no human step; README/flow doc line added |

Order: T1 → T2 → T3 → T4 → T5 → T6; T7 any time before T8; T8 → T9. T3 and T4 may run in parallel after T2.
