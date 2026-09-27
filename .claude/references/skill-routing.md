# Helix skill routing

Canonical map for `/eng-qa`, [commands/eng-qa.md](../commands/eng-qa.md), and [AGENTS.md](https://github.com/Thitic9203/helix/blob/e419bbd/AGENTS.md). Do not duplicate this table elsewhere — link here.

## Primary menu

| User intent | Skill | Command |
|-------------|-------|---------|
| FE manual TC from story AC/EC | `tc-fe-prep-workflow` | `/eng-qa-tc-fe-prep` |
| API manual TC from spec + Swagger | `tc-api-prep-workflow` | `/eng-qa-tc-api-prep` |
| Retest a bug after dev fix | `retest-bug-workflow` | `/eng-qa-retest-bug` |
| Playwright test for one ticket | `testing-ticket-workflow` | `/eng-qa-testing-ticket` |
| File bug(s) on Jira/GitHub | `create-bug-workflow` | `/eng-qa-create-bug` |
| Hide a set of published content from public view | `content-takedown-workflow` | `/eng-qa-content-takedown` |
| Review an existing TC document against a ticket's AC/EC | `tc-review-workflow` | `/eng-qa-tc-review` |
| Review already-recorded results and their evidence clips | `review-result-workflow` | `/eng-qa-review-result` |
| Audit finished work against its governing sources | `catch-ai-workflow` | `/eng-qa-catch-ai` |
| Unsure / multi-step | `helix` skill or `/eng-qa` (Claude Code) | `/eng-qa` or `@helix` |

## Proactive suggestion (suggest-only)

From context (branch, linked ticket, defects in chat) the router MAY **suggest** one workflow instead of showing the full menu — rules in [proactive-qa-triggers.md](proactive-qa-triggers.md). Suggestion only, never auto-run (Rule #5); honor `HELIX_PROACTIVE=0`.

## Handoffs (after a workflow ends)

| User says next | Route to |
|----------------|----------|
| File / log / open a bug | `create-bug-workflow` |
| Retest after fix | `retest-bug-workflow` |
| Write FE TC table | `tc-fe-prep-workflow` |
| Write API TC table | `tc-api-prep-workflow` |
| Run Playwright on a ticket | `testing-ticket-workflow` |
| Update test results sheet/Jira (already tested) | `testing-ticket-workflow` Phase G only if same session; otherwise new `/eng-qa-testing-ticket` |

## Do not cross-use

| From skill | Do not |
|------------|--------|
| `testing-ticket-workflow` | Open bugs (→ create-bug) |
| `create-bug-workflow` | Run full Playwright pass (→ testing-ticket) |
| `tc-fe-prep-workflow` | API-only Swagger TC (→ tc-api-prep) |
| `tc-api-prep-workflow` | Story AC/EC FE table (→ tc-fe-prep) |
| `tc-review-workflow` | Design or edit test cases, run them, or decide the product's pass/fail verdict |
| `retest-bug-workflow` | Draft new TC tables or file new bugs |
| `content-takedown-workflow` | Delete content permanently, rename items, or hide an item whose defect has not been surfaced first |
| `review-result-workflow` | Run the tests being reviewed, retest a ticket after a dev fix, or rename an evidence file |
| `catch-ai-workflow` | File the bug it confirms (→ create-bug), retest a ticket after a dev fix (→ retest-bug), or rewrite the audited work |
