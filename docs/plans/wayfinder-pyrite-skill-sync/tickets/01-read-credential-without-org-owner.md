# Read credential for Pyrite to pull this private repo, without an org owner

Type: `wayfinder:research` (AFK) · Status: open · Assignee: — · Blocked by: none

## Question

Which credential lets a scheduled workflow in SkillLane/Pyrite-monorepo **read** SkillLane/team-pluton-skills
(private), when the owner is an org `member` and ADMIN on both repos and wants no org-owner step?
Compare at least: a read-only **deploy key** on this repo (private key as a Pyrite secret), a fine-grained PAT,
a classic PAT. For each: does the SkillLane org policy allow it (measure it, e.g. deploy-key setting, PAT
approval policy), scope (one repo / read-only), expiry, who can create it, cost (must be free), and what a leak
exposes. Cite GitHub docs.
