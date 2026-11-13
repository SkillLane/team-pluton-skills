# Trigger options, Actions cost and auth for a Helix → this-repo sync

Type: `wayfinder:research` (AFK) · Status: closed 2026-11-13 · Assignee: Claude · Blocked by: none

## Question

Which ways can a new Helix release start a sync here, and what does each cost and require?

Compare, citing GitHub docs (with date opened):

- **Pull**: scheduled or manual workflow here polls Helix's latest release tag (Helix is public, so no
  secret needed) and opens a PR with `GITHUB_TOKEN`.
- **Push**: Helix release workflow sends `repository_dispatch` here — needs a token with write access
  stored in the public Helix repo (security cost).
- **Agent-run**: a command/skill the owner runs locally after each release.

For each: secrets needed and where, whether a PR opened by `GITHUB_TOKEN` triggers this repo's
`validate-skills.yml` (known GitHub limitation), Actions minutes per run on a private org repo vs the
org's free quota (measure from existing runs if possible), and latency from release to PR.

## Resolution (2026-11-13)

Full findings: [02-trigger-findings.md](https://github.com/SkillLane/team-pluton-skills/blob/research/helix-sync-dry-run/docs/plans/wayfinder-helix-sync/research/02-trigger-findings.md).

- GitHub docs (opened 2026-11-13): events caused by `GITHUB_TOKEN` start no workflow runs (except
  workflow_dispatch / repository_dispatch), so a GITHUB_TOKEN-opened sync PR does **not** run validate-skills.yml.
  Workarounds: GitHub App token or PAT, or run `scripts/validate-skills.sh` inside the sync job.
- Measured (66 runs): Validate median 46 s; changelog/bump jobs ~10 s. Sync job itself unmeasured (~1 min est.).
- Org plan Team: $18/mo included for private repos (~3,000 Linux min/mo, derived). Remaining org quota **not measured**
  (needs admin:org); owner must confirm in Billing.
- Options: A pull (schedule/manual, no secret; daily ≈ 30 min/mo, hourly ≈ 720) · A+ pull with App/PAT stored here
  (triggers Validate) · B push from Helix (write token in a public repo — highest risk, edits Helix CI) ·
  C agent-run local command (no new secret, manual latency).
