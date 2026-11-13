# Tasks: automatic Helix sync with doc updates

Spec: [spec.md](spec.md) · Plan: [plan.md](plan.md). Each task lands as its own PR; commits cite `Spec: helix-sync R<n>`.

| # | Task | Rules | Test that fails first | Done when |
|---|------|-------|-----------------------|-----------|
| T1 | Test fixtures: tiny fake Helix (good, moved layout, removed skill) and a test runner in `scripts/tests/` wired into CI | all | runner exists, 0 tests | CI runs the runner |
| T2 | Import builds in a temp dir and swaps in only on success | R14 | broken-layout fixture leaves `.claude/` changed | broken fixture: `.claude/` byte-identical, exit ≠ 0 |
| T3 | Copy `skills/procedures/`; derive skills/commands from the release; exclude maintainer commands; Helix wins overlaps; reuse other pins | R4–R8 | good fixture: procedures missing, new skill missing | all fixture skills + procedures present, `eng-qa-<name>` commands, OLS overlap from Helix |
| T4 | `resolve_links.py` vendors procedure links; `check-procedures.py` | R9, R4 | fixture link becomes a GitHub URL | no rewired procedure link; check fails on a planted rewire |
| T5 | `manifest.json` + `gen_menu.py`; retire the overlay; manifest-based menu check in `validate_skills.py` | R10, R11 | menu test expects a manifest skill that is absent | menu lists exactly the manifest; overlay deleted |
| T6 | Generated-section markers + `gen-docs.py` + `check-drift.py`; drift check in `validate-skills.yml` | R12, R16 | hand-edited table not detected | drift check fails on a hand edit and on a missing entry; generated docs match |
| T7 | Changelog entry + plugin (and doc) version bump written by the sync | R13 | no changelog after a sync run in the test | sync output contains one changelog file and bumped versions |
| T8 | `helix-sync.yml`: schedule + dispatch(tag), skip when pinned = latest, one open PR, 4 checks, merge only if green, failure body | R1–R3, R15, R17–R19 | manual `workflow_dispatch` on a feature branch with a fixture tag shows no PR / no checks yet | manual run on a branch opens a PR with all checks shown; a failing fixture leaves it unmerged |
| T9 | First real sync to the latest Helix release; message the skill-quality session to unblock its step 18 | Done-when | — | merged PR with docs, changelog, versions; validate passes |

Order: T1 → T2 → T3 → T4 → T5 → T6 → T7 → T8 → T9. T4–T6 may run in parallel after T3.
