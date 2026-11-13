# 02 Trigger options, cost, auth (Helix release -> sync PR in SkillLane/team-pluton-skills)
Docs opened 2026-11-13. Read-only research; nothing created.

## Measured facts (gh run list -R SkillLane/team-pluton-skills --limit 200, 66 runs, 2026-05-20..2026-09-28)
| Workflow | runs | median s | p90 s | billed min if each job rounds up |
|---|---|---|---|---|
| Validate Skills (pull_request, path-filtered) | 22 | 46 | 113 | ~1 min/run (73 total) |
| Auto Changelog (PR merged) | 15 | 12 | outliers | ~1 min/run |
| Bump Plugin Version (push main) | 11 | 9 | 10 | 1 |
| Bump Doc Version (push main) | 18 | 9 | 11 | 1 |
Outliers (1110-1873 s, conclusion failure, same start time for Validate + Changelog) look like stalled/hung runs, not normal. validate-skills.yml: ubuntu-latest, timeout-minutes 5, trigger = pull_request with paths ('.claude/**','scripts/**', two workflow files) - NO workflow_dispatch.
- Org plan (gh api orgs/SkillLane): "team", 76 seats. Billing endpoint /orgs/SkillLane/settings/billing/actions = 404 and workflow-run quota needs admin:org scope (not granted) -> actual remaining minutes NOT measured.
- Repo setting (gh api .../actions/permissions/workflow): default_workflow_permissions=write, can_approve_pull_request_reviews=true -> GITHUB_TOKEN may open PRs here already.
- Per-release downstream cost if a PR is opened and merged: Validate ~1 + Auto Changelog ~1 + bump workflows ~1-2 = ~3-4 min. A sync job itself ~1 min (checkout + curl + git + gh pr create; estimate, not measured).

## Free quota
GitHub Team: included usage "expressed as" $18/month for private repos; Linux 2-core = $0.006/min -> 3,000 min/month (derived: 18/0.006). Without payment method usage is blocked at quota; with one it is billed. Source: https://docs.github.com/en/billing/concepts/product-billing/github-actions (opened 2026-11-13). The page does NOT state per-job rounding or default spending limit; rounding-up assumption is from general knowledge, unverified here. Public repos free for standard runners: https://docs.github.com/en/actions/concepts/billing-and-usage . Owner must check the org's payment method/budget in Billing settings (cannot be read with current token).

## Doc facts
- repository_dispatch / workflow_dispatch / schedule: workflow file must be on default branch; schedule only default branch; shortest interval 5 min; may be delayed/dropped under load; schedules auto-disabled after 60 days of no repo activity in PUBLIC repos (page does not confirm private). client_payload max 10 top-level props / 65,535 chars. https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows ; https://docs.github.com/en/actions/managing-workflow-runs-and-deployments/managing-workflow-runs/disabling-and-enabling-a-workflow
- Events caused by GITHUB_TOKEN do not create new workflow runs, except workflow_dispatch and repository_dispatch (same events page). So a PR opened by GITHUB_TOKEN will NOT fire validate-skills.yml (pull_request).
- Workarounds named by docs: GitHub App installation token or a PAT stored as secret: https://docs.github.com/en/actions/security-for-github-actions/security-guides/automatic-token-authentication
- Create repository_dispatch (POST /repos/{o}/{r}/dispatches): classic PAT/OAuth needs `repo` scope; fine-grained permission not stated on page; 204 on success; event_type <=100 chars; payload <64KB. https://docs.github.com/en/rest/repos/repos#create-a-repository-dispatch-event

## Comparison
| Option | Secrets + where | Triggers validate-skills.yml? | Min/run | Monthly min (1 release/day) | Polling cost | Latency | Security risk |
|---|---|---|---|---|---|---|---|
| A. Pull, schedule/manual, GITHUB_TOKEN PR | none (Helix public, curl its Releases API) | NO (GITHUB_TOKEN limit) | ~1 sync | ~30 sync + 0 validate = ~30 (+~90-120 if PRs merged: changelog/bump) | hourly: 720 min (24% of 3,000); daily: 30; every 6h: 120 | up to poll interval + queue delay (hourly ~0-60 min+) | Lowest: no cross-repo credential |
| A+ same, but PR via GitHub App token or PAT (secret in this repo) | App id+private key or PAT in team-pluton-skills secrets (org-owned private repo) | YES | ~1 sync + ~1 validate | ~60 (+ merge workflows ~90-120) | hourly: ~720 + 1/release; daily: ~30 + 1/release | same as A | Medium: PAT is user-bound, broad; App is scoped and better but needs org admin to create/install |
| B. Push: Helix publish job sends repository_dispatch | token with repo write on SkillLane repo, stored as Helix secret in PUBLIC repo | Only if sync workflow then opens PR with App/PAT; with GITHUB_TOKEN no | ~1 sync (+~1 validate) | ~30-60, zero idle runs | none | seconds-to-minutes (best) | Highest: org write credential in a public repo (secrets exposed to workflow edits by anyone with write on Helix; classic PAT needs full `repo`); also needs change to Helix workflow (owner approval, touches other repo) |
| C. Agent-run local command after release | none new; uses owner's gh auth | YES if PR opened with owner's own token (PAT-class actor, not GITHUB_TOKEN) | 0 sync + ~1 validate | ~30 validate | none | manual, hours-days; depends on owner remembering | Low; human in loop |

## Notes for decision
1. A is free in credentials but its PRs need a human to push an empty commit / close-reopen to trigger Validate (workaround from general experience, not in fetched docs), or add workflow_dispatch to validate-skills.yml and have the sync workflow dispatch it (dispatch runs do not attach as PR status checks, so cannot satisfy a required check) - or run scripts/validate-skills.sh inside the sync job before opening the PR.
2. Cheapest at scale: schedule daily (~30 min/mo, ~1% of 3,000) or manual dispatch; hourly polling costs 24% of quota each month even with no releases.
3. Cost = $0 as long as total org usage stays inside the Team included $18; cannot verify org-wide remaining minutes (needs admin:org). Per global rule 3, any App/PAT creation and Helix workflow edit need owner approval first.
