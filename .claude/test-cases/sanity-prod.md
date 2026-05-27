# Sanity Test Cases (Production)

Test cases to run immediately after a production deploy — verifies the system is still healthy.

> **Standard Reference** — Test case structure conforms to ISTQB® Certified Tester Foundation Level (CTFL) test case design principles and ISO/IEC/IEEE 29119-3 *Software and Systems Engineering — Software Testing — Part 3: Test Documentation*. Rollback criteria align with ISTQB release and deployment testing guidelines.
> **Preconditions** define required system state and data prior to execution;
> **State** tracks test case lifecycle (`draft` → `approved` → `deprecated`);
> **Result** records execution verdict (`Not Run` · `Pass` · `Fail` · `Blocked`).

## Quality Criteria

- [ ] Completes in < 5 minutes
- [ ] Covers critical paths only (not full regression)
- [ ] Any P0 failure → rollback immediately, do not wait

## Critical Path Checks (Automated)

**Preconditions:** Production deploy just completed · deploy logs show no errors · run within 30 minutes of deploy completion.

> Keep IDs stable — never renumber existing rows.

| ID | Check | Method | Expected Result | Rollback Trigger | Priority | State | Result |
|----|-------|--------|-----------------|-----------------|----------|-------|--------|
| SAN-001 | Health check endpoint | GET /api/health | 200, `{ status: "ok" }` | status ≠ 200 or status ≠ "ok" | P0 | draft | Not Run |
| SAN-002 | Homepage loads | GET / | 200, content visible | status ≠ 200 or content empty | P0 | draft | Not Run |
| SAN-003 | Auth works | POST /api/auth/login | 200, token returned | no token in response | P0 | draft | Not Run |
| SAN-004 | Core read endpoint | GET /api/\<core-resource\> | 200, data ≥ 1 items | status ≠ 200 or data empty | P0 | draft | Not Run |
| SAN-005 | Core write endpoint | POST /api/\<core-resource\> | 201, resource created | status ≠ 201 | P0 | draft | Not Run |
| SAN-006 | Static assets load | GET /assets/\<main-bundle\> | 200, correct content-type | status ≠ 200 | P1 | draft | Not Run |

## External Service Health

**Preconditions:** Production deploy complete · external service credentials active · health endpoints reachable from production network.

| ID | Check | Method | Expected Result | Rollback Trigger | Priority | State | Result |
|----|-------|--------|-----------------|-----------------|----------|-------|--------|
| SAN-010 | Payment gateway reachable | GET /api/health/payment or ping provider | 200, status ok | provider unreachable or latency > threshold | P0 | draft | Not Run |
| SAN-011 | Email service reachable | GET /api/health/email or ping provider | 200, status ok | cannot send email | P1 | draft | Not Run |
| SAN-012 | Storage / CDN reachable | GET \<cdn-url\>/\<known-asset\> | 200, correct content-type | asset fails to load | P1 | draft | Not Run |

## Background Job / Cron

**Preconditions:** Production deploy complete · at least one scheduled job cycle has elapsed since deploy.

| ID | Check | Method | Expected Result | Rollback Trigger | Priority | State | Result |
|----|-------|--------|-----------------|-----------------|----------|-------|--------|
| SAN-020 | Latest scheduled job succeeded | Check job dashboard / logs | last run = success; no stuck job | job failed or stuck > threshold | P1 | draft | Not Run |
| SAN-021 | Queue depth not growing | Check queue depth | pending messages < threshold | depth increases continuously | P1 | draft | Not Run |

## Database Connectivity

**Preconditions:** Production deploy complete · database migrations applied · connection pool warmed up.

| ID | Check | Method | Expected Result | Rollback Trigger | Priority | State | Result |
|----|-------|--------|-----------------|-----------------|----------|-------|--------|
| SAN-030 | DB connection healthy | GET /api/health/db or simple query | 200, response < 100 ms | connection failure or abnormal latency | P0 | draft | Not Run |
| SAN-031 | Schema matches deployed code | Check schema version | schema version matches deploy | schema mismatch | P0 | draft | Not Run |

## Smoke Checks (Manual)

- [ ] Open homepage in a real browser — content renders correctly, no layout break
- [ ] Log in with a test account — dashboard accessible
- [ ] Perform one core action (e.g. create / view / edit \<core-resource\>) — succeeds
- [ ] Check logs — no new errors that were not present before deploy

## How to Run

```bash
# TODO: fill in your project's test command
# e.g. pnpm test:sanity --env=production
```

## Rollback Decision

If any P0 check fails → rollback immediately, do not wait.  
See rollback steps at `.claude/skills/eng-deploy/ROLLBACK_TEMPLATE.md`
