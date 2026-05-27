# Integration Test Cases

Test cases for integration-level testing — API endpoints and service interactions on staging.

> **Standard Reference** — Test case structure conforms to ISTQB® Certified Tester Foundation Level (CTFL) test case design principles and ISO/IEC/IEEE 29119-3 *Software and Systems Engineering — Software Testing — Part 3: Test Documentation*.
> **Preconditions** define required system state and data prior to execution;
> **State** tracks test case lifecycle (`draft` → `approved` → `deprecated`);
> **Result** records execution verdict (`Not Run` · `Pass` · `Fail` · `Blocked`).

## Quality Criteria

- [ ] Run against a real staging environment
- [ ] Cover critical user flows end-to-end at the API level
- [ ] Verify full API contract: status code + response shape
- [ ] Cover auth and permission boundaries

## Sample Patterns

> Replace with your project's actual endpoints. Keep IDs stable — never renumber existing rows.

### CRUD Resource

**Preconditions:** Staging environment running · database seeded with base data · valid admin auth token available.

| ID | Test Case | Method + Path | Request Body / Params | Expected Status | Expected Response | Priority | State | Result |
|----|-----------|--------------|----------------------|-----------------|-------------------|----------|-------|--------|
| INTG-001 | Create — success | POST /api/\<resources\> | valid payload + auth token | 201 | `{ id, status: "created" }` | P0 | draft | Not Run |
| INTG-002 | Create — no auth | POST /api/\<resources\> | valid payload, no token | 401 | `{ error: "unauthorized" }` | P0 | draft | Not Run |
| INTG-003 | Create — missing required field | POST /api/\<resources\> | payload missing field | 400 | `{ error: "validation failed", fields: [...] }` | P1 | draft | Not Run |
| INTG-004 | Read — existing resource | GET /api/\<resources\>/:id | valid id | 200 | `{ id, ...fields }` | P0 | draft | Not Run |
| INTG-005 | Read — not found | GET /api/\<resources\>/999999 | — | 404 | `{ error: "not found" }` | P1 | draft | Not Run |
| INTG-006 | Update — success | PUT /api/\<resources\>/:id | updated payload | 200 | `{ id, ...updated }` | P0 | draft | Not Run |
| INTG-007 | Delete — success | DELETE /api/\<resources\>/:id | valid id | 200 or 204 | — | P1 | draft | Not Run |
| INTG-008 | Delete — not found | DELETE /api/\<resources\>/999999 | — | 404 | `{ error: "not found" }` | P2 | draft | Not Run |

### List + Pagination

**Preconditions:** Staging environment running · dataset seeded with ≥ 20 records.

| ID | Test Case | Method + Path | Request Body / Params | Expected Status | Expected Response | Priority | State | Result |
|----|-----------|--------------|----------------------|-----------------|-------------------|----------|-------|--------|
| INTG-020 | First page | GET /api/\<resources\>?page=1&limit=10 | — | 200 | `{ data: [...], total: N, page: 1 }` | P0 | draft | Not Run |
| INTG-021 | Last page | GET /api/\<resources\>?page=\<last\> | — | 200 | `{ data: [...], total: N }` | P1 | draft | Not Run |
| INTG-022 | Empty dataset | GET /api/\<resources\>?page=1 | empty dataset | 200 | `{ data: [], total: 0 }` | P1 | draft | Not Run |
| INTG-023 | Filter by field | GET /api/\<resources\>?status=active | — | 200 | all items have `status=active` | P1 | draft | Not Run |

### Auth Flow

**Preconditions:** Staging environment running · test user accounts seeded (valid, wrong-password variant, and locked account) · no active sessions from prior test runs.

| ID | Test Case | Method + Path | Request Body / Params | Expected Status | Expected Response | Priority | State | Result |
|----|-----------|--------------|----------------------|-----------------|-------------------|----------|-------|--------|
| INTG-030 | Login — valid credentials | POST /api/auth/login | valid credentials | 200 | `{ token, expiresIn }` | P0 | draft | Not Run |
| INTG-031 | Login — wrong password | POST /api/auth/login | wrong password | 401 | `{ error: "invalid credentials" }` | P0 | draft | Not Run |
| INTG-032 | Login — unknown account | POST /api/auth/login | non-existent email | 401 | `{ error: "invalid credentials" }` | P0 | draft | Not Run |
| INTG-033 | Protected endpoint — expired token | GET /api/\<protected\> | expired token | 401 | `{ error: "token expired" }` | P0 | draft | Not Run |
| INTG-034 | Login — locked account | POST /api/auth/login | locked account email | 403 | `{ error: "account locked" }` | P1 | draft | Not Run |

### File Upload

**Preconditions:** Staging environment running · file storage service configured and reachable · valid auth token available.

| ID | Test Case | Method + Path | Request Body / Params | Expected Status | Expected Response | Priority | State | Result |
|----|-----------|--------------|----------------------|-----------------|-------------------|----------|-------|--------|
| INTG-040 | Upload — success | POST /api/\<resources\>/upload | valid file (multipart) + auth | 200 or 201 | `{ url, size }` | P1 | draft | Not Run |
| INTG-041 | Upload — file exceeds size limit | POST /api/\<resources\>/upload | file > max size | 413 or 400 | `{ error: "file too large" }` | P1 | draft | Not Run |
| INTG-042 | Upload — unsupported file type | POST /api/\<resources\>/upload | type not in whitelist | 400 | `{ error: "unsupported file type" }` | P1 | draft | Not Run |
| INTG-043 | Upload — no auth | POST /api/\<resources\>/upload | valid file, no token | 401 | `{ error: "unauthorized" }` | P0 | draft | Not Run |

### Webhook / Callback

**Preconditions:** Staging environment running · webhook endpoint registered · test signature secret configured · event payload templates available.

| ID | Test Case | Method + Path | Request Body / Params | Expected Status | Expected Response | Priority | State | Result |
|----|-----------|--------------|----------------------|-----------------|-------------------|----------|-------|--------|
| INTG-050 | Valid webhook received | POST /api/webhooks/\<provider\> | valid payload + valid signature | 200 | event processed correctly | P1 | draft | Not Run |
| INTG-051 | Invalid signature rejected | POST /api/webhooks/\<provider\> | valid payload + bad signature | 401 or 403 | rejected, not processed | P0 | draft | Not Run |
| INTG-052 | Incomplete payload | POST /api/webhooks/\<provider\> | missing required fields | 400 | `{ error: "invalid payload" }` | P1 | draft | Not Run |
| INTG-053 | Duplicate event (idempotency) | POST /api/webhooks/\<provider\> | same event id sent twice | 200 | processed once only | P2 | draft | Not Run |

### Batch Operations

**Preconditions:** Staging environment running · valid auth token available · batch size limit configured on server.

| ID | Test Case | Method + Path | Request Body / Params | Expected Status | Expected Response | Priority | State | Result |
|----|-----------|--------------|----------------------|-----------------|-------------------|----------|-------|--------|
| INTG-060 | Batch create — all valid | POST /api/\<resources\>/batch | array of valid items | 200 or 201 | `{ created: N, failed: 0 }` | P1 | draft | Not Run |
| INTG-061 | Batch create — partial failure | POST /api/\<resources\>/batch | mix of valid + invalid items | 207 | `{ created: X, failed: Y, errors: [...] }` | P1 | draft | Not Run |
| INTG-062 | Batch create — exceeds limit | POST /api/\<resources\>/batch | items > max batch size | 400 | `{ error: "batch size exceeded" }` | P2 | draft | Not Run |

## How to Run

```bash
# TODO: fill in your project's test command
# e.g. pnpm test:integration --env=staging
```

## Environment

- Target: staging
- Base URL: <!-- TODO: staging URL -->
