# How related docs are kept current

Type: `wayfinder:grilling` (HITL) · Status: closed 2026-11-13 · Assignee: Claude (owner session) · Blocked by: none

## Question

How does each sync update README, docs/ONBOARDING.md, docs/changelog, scripts/packs/*.txt, scripts/e2e
and every other file that names a skill: generated sections from one manifest, a script that edits
known tables, an agent-written diff, or a CI drift check that fails the PR until a human fixes it
(or a mix)?

## Resolution (2026-11-13, owner via AskUserQuestion)

Generate + drift check: skill/command tables and lists in README, docs/ONBOARDING.md, docs/skill-sources.md,
scripts/packs/qa.txt and scripts/e2e are generated from one manifest written by the import; the sync job
writes a changelog entry; a CI check fails when any file names a skill or command that does not match the
manifest (same idea as Helix's `ci-check-doc-skill-lists.sh`). Needed because auto-merge has no human reviewer.
