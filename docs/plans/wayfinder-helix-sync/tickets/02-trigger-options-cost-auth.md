# Trigger options, Actions cost and auth for a Helix → this-repo sync

Type: `wayfinder:research` (AFK) · Status: open · Assignee: — · Blocked by: none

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
