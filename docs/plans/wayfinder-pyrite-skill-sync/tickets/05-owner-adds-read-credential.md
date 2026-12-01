# Owner creates the read credential and stores it in Pyrite

Type: `wayfinder:task` (HITL) · Status: closed 2026-11-26 · Assignee: Claude (owner session) · Blocked by: [Read credential for Pyrite to pull this private repo, without an org owner](01-read-credential-without-org-owner.md)

## Question

Create the credential chosen in ticket 01 and store it as a Pyrite-monorepo secret, following a precise
checklist from the agent. Resolved when a test job in Pyrite can read this repo; the answer records the
secret name and any expiry date.

## Resolution (2026-11-26, owner ran the checklist; main thread re-checked)

Done by the owner from their own shell (the agent never handled the private key):
- ed25519 key `pyrite-ci-read-team-pluton-skills`, fingerprint `SHA256:C6YmRz6NFEvL8N7N2iO1qGtJuNlEW81Xd3S3GFOwIyM`.
- Deploy key on SkillLane/team-pluton-skills, title `Pyrite CI read-only`: `gh api repos/SkillLane/team-pluton-skills/keys`
  → `{"read_only":true,"title":"Pyrite CI read-only"}`.
- Read proven with the key: `git ls-remote git@github.com:SkillLane/team-pluton-skills.git refs/heads/main`
  → `7ecf5d2e33363a20bbead94f5c869b1d603abc38 refs/heads/main`.
- Pyrite Actions secret `TEAM_PLUTON_SKILLS_DEPLOY_KEY`, set 2026-11-26T16:46:53Z (`gh secret list`).
- Local key files removed (temp folder empty; no `tps_deploy*` found under the temp dir or home).

Expiry: none (deploy keys do not expire); rotation stays in fog. Not yet proven: `actions/checkout` with
`repository:` + `ssh-key:` inside a Pyrite job. The first `workflow_dispatch` run of the implemented job proves it
(it stays a gate on the first real sync).
