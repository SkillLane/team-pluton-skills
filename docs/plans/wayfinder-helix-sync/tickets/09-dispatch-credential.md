# Credential for the Helix → this-repo dispatch and sync PR

Type: `wayfinder:grilling` (HITL) · Status: in progress · Assignee: Claude (owner session) · Blocked by: none

## Question

Push trigger + auto-merge (ticket 03) need (a) a credential in public Helix that can send
`repository_dispatch` here, and (b) a token here that opens the sync PR so `validate-skills.yml` runs.
Which credential for each — a GitHub App installed on this repo only, a fine-grained PAT limited to this
repo (which permissions), or a classic PAT — who owns it, its expiry and rotation, and does org policy
allow it? Needs a research pass on fine-grained PAT / App permissions for `repository_dispatch` and
auto-merge before the owner decides.
