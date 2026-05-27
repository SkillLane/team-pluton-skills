# Test Cases Guide

A guide for QA on writing and maintaining test case files in `.claude/test-cases/`.

---

## What Are Test Case Files

Files in `.claude/test-cases/` are **test case registries** that the AI reads before every test run. The AI will:

1. Check whether existing test cases still cover the latest code changes
2. Propose additions / edits / removals with traceability to the code change
3. Wait for QA approval before executing
4. Run the test suite and report results

These files are **living documents** — update them continuously as the product evolves.

---

## Files to Maintain

| File | Test Type | When to Run | What It Tests |
|------|-----------|-------------|---------------|
| `unit.md` | Unit | After every coding session, before review | Isolated functions / components |
| `integration.md` | Integration | After deploy to staging | API / service interactions |
| `security.md` | Security | After integration passes | OWASP Top 10 vulnerabilities |
| `perf.md` | Performance | After security passes | Response time and load within thresholds |
| `e2e.md` | End-to-End | After perf passes | Real user flows via browser on staging |
| `sanity-prod.md` | Sanity | Immediately after production deploy | Critical paths still working on prod |

---

## Standard Reference

Test case structure in this template conforms to **ISTQB® Certified Tester Foundation Level (CTFL)** test case design principles and **ISO/IEC/IEEE 29119-3** *Software and Systems Engineering — Software Testing — Part 3: Test Documentation*. Performance metrics and efficiency thresholds additionally reference **ISO/IEC 25010** *Systems and Software Quality Requirements and Evaluation (SQuaRE) — Performance Efficiency* characteristics.

---

## Test Case Format

### ID Convention

Each test case has a stable ID — **never renumber or reassign existing IDs**.

| File | ID Prefix | Example |
|------|-----------|---------|
| `unit.md` | `UNIT-` | `UNIT-001` |
| `integration.md` | `INTG-` | `INTG-001` |
| `security.md` | `SEC-` | `SEC-001` |
| `e2e.md` | `E2E-` | `E2E-001` |
| `perf.md` | `PERF-` | `PERF-001` |
| `sanity-prod.md` | `SAN-` | `SAN-001` |

New IDs continue from the last used number in each file.

### State Column (Lifecycle)

Every row has a `State` column tracking test case lifecycle:

| State | Meaning | When Changed |
|-------|---------|-------------|
| `draft` | AI proposed — awaiting user approval | All new rows start here |
| `approved` | User confirmed in Step 3 (Confirm) | Only after explicit user approval |
| `deprecated` | Approved for removal — keep 1 commit before deleting | After user approves removal |

**NEVER** change `draft` → `approved` without explicit user approval.

### Result Column (Execution)

Every row has a `Result` column recording the last execution verdict (per ISO/IEC/IEEE 29119-3):

| Result | Meaning |
|--------|---------|
| `Not Run` | Test case has not been executed yet (default) |
| `Pass` | Actual result matches expected result |
| `Fail` | Actual result does not match expected result |
| `Blocked` | Execution could not proceed due to a blocker (environment, dependency, etc.) |

### Preconditions Block

Each test group has a **Preconditions** block above its table (per ISTQB test case design). Preconditions specify the required system state, environment, and data that must be in place before any case in the group can be executed.

### Priority

| Priority | Level | Meaning | If Fails |
|----------|-------|---------|---------|
| P0 | Critical | System broken without it | Blocks release immediately |
| P1 | High | Affects primary user flow | Fix in this sprint |
| P2 | Medium | Affects partial user flow | Fix in this sprint if possible |
| P3 | Low | Rare edge case | Fix in next sprint |
| P4 | Lowest | Cosmetic / no functional impact | Add to backlog |

> **All P0 cases must pass** before advancing to the next step in the deploy pipeline.

---

## Format Examples

### Unit Test Case

```markdown
### Module Name

**Preconditions:** Module imported; no external dependencies; all I/O mocked.

| ID | Test Case | Input | Expected Result | Priority | State | Result |
|----|-----------|-------|-----------------|----------|-------|--------|
| UNIT-001 | Correct result — normal input | amount=100, rate=0.07 | 107 | P0 | approved | Not Run |
| UNIT-002 | Returns 0 — amount is 0 | amount=0 | 0 | P1 | approved | Not Run |
| UNIT-003 | Throws — negative amount | amount=-1 | Error: "invalid amount" | P1 | draft | Not Run |
```

### Integration Test Case

```markdown
### API / Service Flow

**Preconditions:** Staging environment running · database seeded with base data · valid auth token available.

| ID | Test Case | Method + Path | Request Body / Params | Expected Status | Expected Response | Priority | State | Result |
|----|-----------|--------------|----------------------|-----------------|-------------------|----------|-------|--------|
| INTG-001 | Create — success | POST /api/<resources> | valid payload + auth token | 201 | `{ id, status: "created" }` | P0 | approved | Not Run |
| INTG-002 | Create — no auth | POST /api/<resources> | valid payload, no token | 401 | `{ error: "unauthorized" }` | P0 | approved | Not Run |
| INTG-003 | Create — missing field | POST /api/<resources> | missing required field | 400 | `{ error: "validation failed", fields: [...] }` | P1 | draft | Not Run |
```

### Security Test Case

```markdown
### Category (e.g. Authentication / Input Validation / Security Headers)

**Preconditions:** Staging environment running · test user accounts available.

| ID | Test Case | Scenario | Expected Result | Priority | State | Result |
|----|-----------|----------|-----------------|----------|-------|--------|
| SEC-001 | SQL injection in login | `' OR 1=1--` in email field | 400 / sanitized, no token | P0 | approved | Not Run |
| SEC-002 | Stored XSS | `<script>alert(1)</script>` saved and rendered | escaped, script not executed | P0 | approved | Not Run |
| SEC-003 | No token — rejected | request without Authorization header | 401 | P0 | approved | Not Run |
| SEC-004 | No server version in response | inspect response headers | no X-Powered-By or Server version | P1 | draft | Not Run |
```

### Performance Test Case

```markdown
### Load Test Scenarios

**Preconditions:** Staging environment running · database seeded · load testing tool configured.

| ID | Scenario | Method + Path | Concurrent Users | Duration | p95 Target | p99 Target | Priority | State | Result |
|----|----------|--------------|-----------------|----------|------------|------------|----------|-------|--------|
| PERF-001 | Read endpoint — normal load | GET /api/<resources> | 50 | 60 s | < 300 ms | < 500 ms | P0 | approved | Not Run |
| PERF-002 | Read endpoint — peak load | GET /api/<resources> | 200 | 60 s | < 1 s | < 2 s | P1 | approved | Not Run |
```

### E2E Test Case

```markdown
## Scenarios

| ID | Scenario | Preconditions | Priority | State | Result |
|----|----------|---------------|----------|-------|--------|
| E2E-001 | Login → Dashboard | Staging up · test user account exists | P0 | approved | Not Run |

### E2E-001 Login → Dashboard

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Navigate to /login | Login form visible (email + password fields) |
| 2 | Submit wrong credentials | Error message shown; stays on login page |
| 3 | Submit correct credentials | Redirected to /dashboard |
| 4 | Inspect dashboard | Header, nav, and content all loaded |

**Pass Criteria:** User sees dashboard with content after successful login.
```

### Sanity Test Case

```markdown
### Critical Path Checks

**Preconditions:** Production deploy just completed · deploy logs show no errors · run within 30 minutes of deploy completion.

| ID | Check | Method | Expected Result | Rollback Trigger | Priority | State | Result |
|----|-------|--------|-----------------|-----------------|----------|-------|--------|
| SAN-001 | Health check endpoint | GET /api/health | 200, `{ status: "ok" }` | status ≠ 200 | P0 | approved | Not Run |
| SAN-002 | Auth works | POST /api/auth/login | 200, token returned | no token | P0 | approved | Not Run |
| SAN-003 | <core feature> | <action> | <expected> | <condition> | P0 | draft | Not Run |
```

---

## Good vs Bad Test Case

### Bad — too vague, not verifiable

```markdown
| UNIT-001 | login works | - | pass | P0 | draft | Not Run |
```

*Issues: test case name is vague ("login works"), input is "-", expected is "pass" — `validate-test-cases.py` will flag this with `[VAGUE]`.*

### Good — specific input and expected result

```markdown
| INTG-030 | Login — valid credentials | POST /api/auth/login | valid credentials | 200 | `{ token, expiresIn }` | P0 | approved | Not Run |
| INTG-031 | Login — wrong password | POST /api/auth/login | wrong password | 401 | `{ error: "invalid credentials" }` | P0 | approved | Not Run |
| INTG-032 | Login — locked account | POST /api/auth/login | locked account email | 403 | `{ error: "account locked" }` | P1 | draft | Not Run |
```

### Bad — unit-level test placed in integration.md

```markdown
# integration.md
| INTG-099 | calculateTax returns correct value | amount=100 | 107 | P1 | draft | Not Run |
```

### Good — tests at the real service boundary

```markdown
# integration.md
| INTG-001 | Create order — tax calculated and persisted | POST /api/orders + valid payload | 201, order in DB has correct tax field | P0 | approved | Not Run |
```

---

## What Not to Include (Template Repo)

| Do Not Include | Reason | Use Instead |
|---------------|--------|-------------|
| Real project URLs | Template is shared across projects | `<!-- TODO: staging URL -->` |
| Real emails / passwords | Security risk | `<test-email>`, `<test-password>` |
| Project-specific business logic | Other projects cannot use it | Add directly in the project repo |
| Project-specific thresholds | Varies per project | `<!-- TODO: set for your project -->` |
| Real third-party service names (Stripe, Omise) | Project-specific | `<!-- TODO: payment provider -->` |

---

## Workflow for QA

### On New Code Changes

```
1. Receive code change (feature / bug fix) from Software Engineer
2. Check whether existing test cases still cover the change
3. Add / edit / remove test cases as needed (new rows start at State: draft)
4. Create PR → review by QA + Software Engineer
5. Merge into main
```

> The AI reads these files automatically on every `/eng-test` run and proposes changes.
> QA's role is to **approve or adjust** what the AI proposes — not to write every line manually.

### On Importing to a Real Project

Fill in all `TODO` markers in each file before use:

1. **`unit.md`** — test runner command + coverage targets
2. **`integration.md`** — test runner command + staging base URL
3. **`security.md`** — scope to test + tools + staging URL
4. **`perf.md`** — thresholds + load testing tool
5. **`e2e.md`** — browser target + staging URL + command
6. **`sanity-prod.md`** — production URL + project's critical paths
7. **`test-cases-guide.md`** — remove the "What Not to Include (Template Repo)" section; adapt the guide to your project

---

## When a Test Fails

| Cause | Action |
|-------|--------|
| Code is wrong | Route back to `/eng-code` with failure detail |
| Test case does not match actual behavior | Fix the test case, then re-run |
| Environment not ready (staging down) | Fix the environment — do not skip the test |
| Flaky test (passes sometimes) | Find root cause first — never skip |

> Never skip / comment out / loosen thresholds just to make a test pass.
