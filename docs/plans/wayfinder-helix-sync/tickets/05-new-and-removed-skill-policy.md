# What happens when Helix adds, renames or removes a skill

Type: `wayfinder:grilling` (HITL) · Status: closed 2026-11-13 · Assignee: Claude (owner session) · Blocked by: none

## Question

When a Helix release adds, renames or removes a skill or command, does the sync pick it up on its own
(derive the list from Helix instead of `HELIX_SKILLS`, auto-name `eng-qa-<name>`, add to the qa pack)
or stop and ask the owner?

## Resolution (2026-11-13, owner via AskUserQuestion)

Derive the skill and command lists from Helix itself on every sync (no hand-kept `HELIX_SKILLS`).
A new Helix skill is added automatically as `eng-qa-<name>`, put in the qa pack, and listed in the docs.
Maintainer-only commands (helix-check, helix-release) are excluded. Renames and removals follow the same
derived list (a removed Helix skill is removed here).
