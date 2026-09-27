# Proactive QA triggers (suggest-only)

Rules for **suggesting** the right Helix workflow from context (branch, linked ticket, changed files) instead of waiting for the user to open the `/eng-qa` menu. **Suggestion only — never auto-run** (CLAUDE.md Rule #5: do not act on work the user did not ask for).

## Hard guardrails

| Rule | Because |
|------|---------|
| MUST only **suggest**, never start a workflow automatically | Rule #5 — no unrequested side effects |
| MUST respect opt-out `HELIX_PROACTIVE=0` (env var) | User keeps manual control |
| MUST suggest **at most one** workflow per turn, once | Avoid nagging |
| MUST fall back to branch + commit when no Jira context | Works without Jira MCP |
| NEVER call paid Managed Agents API for triggers | Free hook/router only (Rule #3) |
| NEVER post to Jira / create issues from a suggestion | Side effects belong in the chosen workflow |

## Trigger table

Match the **strongest** signal available. Ticket type wins over branch when both are known.

| Signal | Suggest | Command |
|--------|---------|---------|
| Branch `feat/*` **+** linked Jira type = Story | TC FE prep | `/eng-qa-tc-fe-prep` |
| Branch `feat/*` touching API/Swagger only | TC API prep | `/eng-qa-tc-api-prep` |
| Branch `fix/*` **+** linked Jira type = Bug | Retest bug | `/eng-qa-retest-bug` |
| Ticket needs a Playwright run (UI/E2E scope) | Testing ticket | `/eng-qa-testing-ticket` |
| Defects found in chat, no ticket filed yet | Create bug | `/eng-qa-create-bug` |
| Signal ambiguous / none | Show `/eng-qa` menu | `/eng-qa` |

Routing source of truth: [skill-routing.md](skill-routing.md).

## Fallback when no Jira MCP

If linked-ticket type cannot be read (no MCP, offline), infer from **branch name + last commit subject** only:

- `feat/login-*`, commit "add ..." → likely Story → suggest tc-fe-prep
- `fix/*`, commit "fix ..." → likely Bug → suggest retest-bug

State the inference so the user can correct it: *"Branch looks like a feature — want TC FE prep? (or pick from /eng-qa)"*.

## Suggestion wording (one line, then wait)

```text
Based on branch {branch} and {linked ticket or commit}, you may want **{workflow}** (`/{command}`).
Say the number/name to start, or ignore this. (Set HELIX_PROACTIVE=0 to silence.)
```

Then **wait** — do not load or run the workflow until the user picks it.

## Where this plugs in

- Router suggestion block → [skills/helix/SKILL.md](../skills/helix/SKILL.md)
- SessionStart hint → [hooks/session-start](https://github.com/Thitic9203/helix/blob/e419bbd/hooks/session-start) — emits a one-line branch-based suggestion (feat/* → TC FE prep, fix/* → retest); read-only, never auto-runs, honors `HELIX_PROACTIVE=0`.
