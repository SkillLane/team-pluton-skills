# Credential for the Helix → this-repo dispatch and sync PR

Type: `wayfinder:grilling` (HITL) · Status: closed 2026-11-13 (superseded) · Assignee: Claude (owner session) · Blocked by: none

## Question

Push trigger + auto-merge (ticket 03) need (a) a credential in public Helix that can send
`repository_dispatch` here, and (b) a token here that opens the sync PR so `validate-skills.yml` runs.
Which credential for each — a GitHub App installed on this repo only, a fine-grained PAT limited to this
repo (which permissions), or a classic PAT — who owns it, its expiry and rotation, and does org policy
allow it? Needs a research pass on fine-grained PAT / App permissions for `repository_dispatch` and
auto-merge before the owner decides.

## Resolution (2026-11-13, owner via AskUserQuestion)

**One org-owned GitHub App**, installed on this repo only, permissions Contents: write + Pull requests: write
(+ Metadata: read). It serves both sides:

- Helix release job: `actions/create-github-app-token` → `POST /repos/<target>/dispatches`. The App client ID is a
  variable and the private key a secret in Helix; the target repo name is also a variable/secret so no Helix
  file names it.
- Sync workflow here: mints its own App token to push the branch and open the PR, so `validate-skills.yml` runs.

Facts (GitHub docs, opened 2026-11-13):
- `repository_dispatch` accepts App installation tokens and fine-grained PATs; needs "Contents" repository
  permission (write) — [REST repos](https://docs.github.com/en/rest/repos/repos#create-a-repository-dispatch-event).
- GitHub recommends a GitHub App when `GITHUB_TOKEN` cannot reach another repo; client ID as variable, private key as
  secret — [App in Actions](https://docs.github.com/en/apps/creating-github-apps/authenticating-with-a-github-app/making-authenticated-api-requests-with-a-github-app-in-a-github-actions-workflow).
- Rejected: fine-grained PAT (org owner approval by default, max 366 days, user-bound) and classic PAT
  (no approval, but reaches every repo the user can, no expiry) — [PAT policy](https://docs.github.com/en/organizations/managing-programmatic-access-to-your-organization/setting-a-personal-access-token-policy-for-your-organization).

Measured: the owner's org role is `member`, so an org owner must register and install the App
→ [Register and install the sync GitHub App](10-register-github-app.md).
Residual risk (accepted with ticket 03): the App private key lives in public Helix's secrets; anyone who can run
Helix workflows with secrets can push to this repo. Contents write here is effectively code-push access.

## Superseded (2026-11-13)

Owner switched to the pull trigger (ticket 03 amendment), which needs no credential. The GitHub App is not needed.
