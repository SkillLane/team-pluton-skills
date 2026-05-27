# Sanity Test Cases (Production)

Test cases to run immediately after a production deploy — verifies the system is still healthy.

## Quality Criteria

- [ ] Completes in < 5 minutes
- [ ] Covers critical paths only (not full regression)
- [ ] Any P0 failure → rollback immediately, do not wait

## Critical Path Checks (Automated)

> Keep IDs stable — never renumber existing rows.

| ID | Check | Method | Expected | Rollback Trigger | Priority | State |
|----|-------|--------|----------|-----------------|----------|-------|
| SAN-001 | Health check endpoint | GET /api/health | 200, `{ status: "ok" }` | status ≠ 200 or status ≠ "ok" | P0 | draft |
| SAN-002 | Homepage loads | GET / | 200, content visible | status ≠ 200 or content empty | P0 | draft |
| SAN-003 | Auth works | POST /api/auth/login | 200, token returned | no token in response | P0 | draft |
| SAN-004 | Core read endpoint | GET /api/\<core-resource\> | 200, data ≥ 1 items | status ≠ 200 or data empty | P0 | draft |
| SAN-005 | Core write endpoint | POST /api/\<core-resource\> | 201, resource created | status ≠ 201 | P0 | draft |
| SAN-006 | Static assets load | GET /assets/\<main-bundle\> | 200, correct content-type | status ≠ 200 | P1 | draft |

## External Service Health

| ID | Check | Method | Expected | Rollback Trigger | Priority | State |
|----|-------|--------|----------|-----------------|----------|-------|
| SAN-010 | Payment gateway reachable | GET /api/health/payment or ping provider | 200, status ok | provider unreachable or latency > threshold | P0 | draft |
| SAN-011 | Email service reachable | GET /api/health/email or ping provider | 200, status ok | cannot send email | P1 | draft |
| SAN-012 | Storage / CDN reachable | GET \<cdn-url\>/\<known-asset\> | 200, correct content-type | asset fails to load | P1 | draft |

## Background Job / Cron

| ID | Check | Method | Expected | Rollback Trigger | Priority | State |
|----|-------|--------|----------|-----------------|----------|-------|
| SAN-020 | Latest scheduled job succeeded | Check job dashboard / logs | last run = success; no stuck job | job failed or stuck > threshold | P1 | draft |
| SAN-021 | Queue depth not growing | Check queue depth | pending messages < threshold | depth increases continuously | P1 | draft |

## Database Connectivity

| ID | Check | Method | Expected | Rollback Trigger | Priority | State |
|----|-------|--------|----------|-----------------|----------|-------|
| SAN-030 | DB connection healthy | GET /api/health/db or simple query | 200, response < 100 ms | connection failure or abnormal latency | P0 | draft |
| SAN-031 | Schema matches deployed code | Check schema version | schema version matches deploy | schema mismatch | P0 | draft |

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
