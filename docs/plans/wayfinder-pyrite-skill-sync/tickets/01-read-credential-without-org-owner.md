# Read credential for Pyrite to pull this private repo, without an org owner

Type: `wayfinder:research` (AFK) · Status: closed 2026-11-26 · Assignee: Claude (owner session) · Blocked by: none

## Question

Which credential lets a scheduled workflow in SkillLane/Pyrite-monorepo **read** SkillLane/team-pluton-skills
(private), when the owner is an org `member` and ADMIN on both repos and wants no org-owner step?
Compare at least: a read-only **deploy key** on this repo (private key as a Pyrite secret), a fine-grained PAT,
a classic PAT. For each: does the SkillLane org policy allow it (measure it, e.g. deploy-key setting, PAT
approval policy), scope (one repo / read-only), expiry, who can create it, cost (must be free), and what a leak
exposes. Cite GitHub docs.

## Resolution (2026-11-26, research subagent, facts re-checked by main thread)

**Read-only deploy key on team-pluton-skills**, private key stored as the Pyrite Actions secret
`TEAM_PLUTON_SKILLS_DEPLOY_KEY`, used by `actions/checkout@v4` with `repository:` + `ssh-key:` +
`persist-credentials: false`. Free, one repo, read-only, no org-owner step (repo admin can add it).

Measured (`gh api`, 2026-11-26):
- `orgs/SkillLane` → `deploy_keys_enabled_for_repositories: true`; owner role `member`; admin on both repos.
- `repos/SkillLane/team-pluton-skills/keys` → none yet; Pyrite has no Actions secrets yet.
- Org PAT policy endpoints → 404 (need org owner), so (b)/(c) rest on GitHub defaults only.

Rejected: fine-grained PAT (org owner approves by default, max 366 days, user-bound); classic PAT (`repo`
scope reaches every private repo the user can, ~141 in the org).

Docs: [Managing deploy keys](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/managing-deploy-keys)
("Deploy keys only grant access to a single repository"),
[PAT policy](https://docs.github.com/en/organizations/managing-programmatic-access-to-your-organization/setting-a-personal-access-token-policy-for-your-organization),
[actions/checkout](https://github.com/actions/checkout).

Risks carried forward: key never expires (rotation goes to fog); an org owner could disable deploy keys
later; `ssh-key` with a second `repository` is not yet proven (first `workflow_dispatch` run proves it, in
[Owner creates the read credential and stores it in Pyrite](05-owner-adds-read-credential.md)); anyone with
write on Pyrite workflows can use the secret, so triggers stay `schedule` / `workflow_dispatch` on main.
New cost: NO. Other repos touched: deploy key on team-pluton-skills + secret on Pyrite, both owner-admin.
