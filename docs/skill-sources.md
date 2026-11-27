# Skill Sources (provenance)

> Updated: 2026-09-27 · Plan: [2026-09-27 QA + Manual skills import](plans/2026-09-27-qa-manual-skills-import.md)

The QA and Manual packs were **copied** (not moved) from the upstream repos below. From this import on,
**this repo is the master**: edit the skills here. The upstream repos were read with `git archive <sha>`
and were not changed.

## Pinned upstream commits

<!-- gen:pins -->
| Upstream | Commit | Version | Imported into |
| :--- | :--- | :--- | :--- |
| <a href="https://github.com/Thitic9203/helix" target="_blank" rel="noopener noreferrer">Thitic9203/helix ↗</a> | `821751a` (tag v1.5.226) | 1.5.226 | 12 shared QA skills, `references/`, 12 commands → `eng-qa*` |
| <a href="https://github.com/Thitic9203/ols-qa" target="_blank" rel="noopener noreferrer">Thitic9203/ols-qa ↗</a> | `94a9882` (main) | — | 2 OLS skills, `references/ols-project-guide.md`, 2 commands → `eng-qa-*` |
| <a href="https://github.com/Thitic9203/manual-maker" target="_blank" rel="noopener noreferrer">Thitic9203/manual-maker ↗</a> | `ed9f311` (main) | — | 3 skills, 2 agents (no command files; see below) |
<!-- /gen:pins -->

Skills and `references/` that exist in both helix and ols-qa are taken from helix (helix wins; see
[wayfinder ticket 04](plans/wayfinder-helix-sync/tickets/04-skill-source-ownership.md)). The helix row is updated by the daily `helix-sync.yml`.

## What went where

| Pack | Items | Target |
| :--- | :--- | :--- |
| QA (helix) | `helix`, `tc-fe-prep-workflow`, `tc-api-prep-workflow`, `tc-review-workflow`, `tc-change-format-workflow`, `testing-ticket-workflow`, `retest-bug-workflow`, `create-bug-workflow`, `catch-ai-workflow`, `test-data-prep-workflow`, `review-result-workflow` | `.claude/skills/<name>/` |
| QA (ols-qa) | `smoke-test-workflow`, `content-takedown-workflow` | `.claude/skills/<name>/` |
| QA | Full procedures (`WORKFLOW.md` + per-skill refs) for 7 helix skills, whose `SKILL.md` is a thin entry that links here. `smoke-test`, `catch-ai`, `tc-review`, `tc-change-format` and `helix` keep the full procedure in `SKILL.md` | `.claude/skills/procedures/<name>/` |
| QA | Full procedure of `content-takedown-workflow` (ols-qa) | `.claude/skills/deprecated/<name>/` |
| QA | Shared references + linked docs and export scripts | `.claude/references/`, `.claude/docs/`, `.claude/scripts/` |
| QA | Commands `helix` → `eng-qa`; `<x>` → `eng-qa-<x>` | `.claude/commands/` |
| Manual | `manual-maker`, `screen-record`, `confluence-docs` (with `references/`, `scripts/`) | `.claude/skills/<name>/` |
| Manual | `manual-section-writer`, `manual-section-reviewer` | `.claude/agents/` |
| Manual | No command files. `/manual-maker`, `/screen-record`, `/confluence-docs` invoke the skills directly: when a project skill and a command share a name, Claude Code expands the skill (measured in e2e). User decision 2026-09-27: keep the short names; the upstream command's "drive to completion" wording is not carried over | — |

## Changes made to the copies

All changes are scripted in [`scripts/import/`](../scripts/import/). The rules live in `rewrite-map.tsv`.

- Upstream slash commands renamed to the `eng-qa` names (`/helix` → `/eng-qa`, `/tc-fe-prep` → `/eng-qa-tc-fe-prep`, …), and links to the renamed command files updated.
- Plugin-namespaced names dropped: `manual-maker:manual-section-writer` → `manual-section-writer`.
- The manual-maker script resolver looks in the project's `.claude/skills/<skill>/scripts` first, then the plugin cache. Without this, a machine that also has the plugin would run the plugin's scripts.
- Links to upstream files that must not live inside `.claude/` point to the pinned upstream GitHub URL instead. These are `CLAUDE.md` (it would become project memory), `AGENTS.md`, `README.md`, `hooks/`, repo tooling and maintainer docs.
- In `screen-record/SKILL.md`, upstream linked the name `superpowers:using-superpowers` to `../../../commands`, a path outside the repo. It is not a file, so it is now plain code text.

## Deliberately not imported

| Item | Reason |
| :--- | :--- |
| `ols-qa/references/OLS-*_FE_TC_draft.html` | Real ticket drafts, not template content. The validator fails if a `*_TC_draft*` file appears |
| ols-qa guard hooks (`.claude/hooks/*`) and `tools/` guard modules | Project-level guards for the OLS workspace. Candidate opt-in pack later |
| `helix-check`, `helix-release`, `sync-tc-result` commands | helix/ols-qa maintainer tooling |
| manual-maker hooks (`self-update.sh`, SessionStart, progress tick) | A persistent change on the user's machine (global rule 23) |

## Runtime dependencies (per user machine, not in git)

- **OLS skills:** `~/.ols-qa-secrets/ols-secrets.md` holds OLS accounts. Each user creates it locally. Never commit it.
- **manual-maker / screen-record:** `~/.manual-maker/runtime/` holds Playwright, Chromium and TTS, installed by the skill's own `preflight.sh --install` after the user confirms. Profiles are kept in `~/.manual-maker/profiles/`.
- **Jira, Confluence and Figma steps:** these need the Atlassian and Figma MCP connectors to be authorized.
- `skills/manual-maker/references/glossary-ndlp.md` links a real NDLP glossary Google Sheet (access-controlled by Google). It is kept as it is upstream.

## Downstream: SkillLane/Pyrite-monorepo

The QA skills sourced from Helix (the set `scripts/export/select_files.py` derives) also flow on to
SkillLane/Pyrite-monorepo every day at 03:17 UTC: its `team-skills-sync.yml` runs `scripts/export/export-pyrite.sh`
(select, rewrite Helix attribution, leak/link/shape gates) and merges the change there. Spec:
[docs/sdd/pyrite-sync](sdd/pyrite-sync/spec.md).

## Re-sync from upstream

```bash
scripts/import/import-upstream.sh <helix-sha> <ols-qa-sha> <manual-maker-sha>
scripts/validate-skills.sh
git diff --stat .claude/     # review every change before committing
```

Update the pinned commits table above in the same PR.

## Verify

```bash
scripts/validate-skills.sh     # static checks + installer behaviour (also runs in CI on PRs)
scripts/e2e/run-e2e.sh         # local only: installs --pack all into a temp project, runs all 33 commands headlessly
```

The e2e check needs a logged-in `claude` CLI (`claude auth login`). Each run gets only Read/Glob/Grep and no MCP
servers, so nothing can be written anywhere. If TLS fails with `UNABLE_TO_GET_ISSUER_CERT_LOCALLY` (endpoint
security intercepting TLS, e.g. Bitdefender), pass the interceptor's CA for that command only:
`NODE_EXTRA_CA_CERTS=/path/to/ca.pem scripts/e2e/run-e2e.sh`. Never disable TLS verification.
