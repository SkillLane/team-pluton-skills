# Performance Test Cases

Test cases for performance testing — response time, throughput, and load on staging.

> **Standard Reference** — Test case structure conforms to ISTQB® Certified Tester Foundation Level (CTFL) test case design principles and ISO/IEC/IEEE 29119-3 *Software and Systems Engineering — Software Testing — Part 3: Test Documentation*. Performance metrics and pass/fail thresholds additionally reference ISO/IEC 25010 *Systems and Software Quality Requirements and Evaluation (SQuaRE) — Performance Efficiency* characteristics.
> **Preconditions** define required system state and data prior to execution;
> **State** tracks test case lifecycle (`draft` → `approved` → `deprecated`);
> **Result** records execution verdict (`Not Run` · `Pass` · `Fail` · `Blocked`).

## Quality Criteria

- [ ] Tests critical paths used most frequently by users
- [ ] Measures p95 and p99 latency
- [ ] Covers both normal load and peak load
- [ ] No memory leak or resource exhaustion under sustained load

## Load Test Scenarios

**Preconditions:** Staging environment running · representative test data seeded · no concurrent load tests in progress · system monitoring active (CPU, memory, latency).

> Keep IDs stable — never renumber existing rows.

| ID | Scenario | Method + Path | Concurrent Users | Duration | p95 Target | p99 Target | Priority | State | Result |
|----|----------|--------------|-----------------|----------|------------|------------|----------|-------|--------|
| PERF-001 | Read endpoint — normal load | GET /api/\<resources\> | 50 | 60 s | < 300 ms | < 500 ms | P0 | draft | Not Run |
| PERF-002 | Read endpoint — peak load | GET /api/\<resources\> | 200 | 60 s | < 1 s | < 2 s | P1 | draft | Not Run |
| PERF-003 | Write endpoint — normal load | POST /api/\<resources\> | 20 | 60 s | < 500 ms | < 1 s | P0 | draft | Not Run |
| PERF-004 | Search / filter endpoint | GET /api/\<resources\>?q=... | 30 | 60 s | < 500 ms | < 1 s | P1 | draft | Not Run |
| PERF-005 | Auth endpoint | POST /api/auth/login | 50 | 30 s | < 300 ms | < 500 ms | P0 | draft | Not Run |

## Stress Test Scenarios

**Preconditions:** Same as Load Test Scenarios · error-rate alerts configured · rollback plan ready.

| ID | Scenario | Concurrent Users | Duration | Pass Criteria | Priority | State | Result |
|----|----------|-----------------|----------|---------------|----------|-------|--------|
| PERF-010 | Sustained high load | 500 | 300 s | error rate < 1%, no crash | P1 | draft | Not Run |
| PERF-011 | Spike test | 10 → 300 in 10 s | 60 s | system recovers within 30 s after spike | P2 | draft | Not Run |

## Database Query Performance

**Preconditions:** Staging database seeded with > 1 M rows in target table · query analyzer / slow-query log enabled.

| ID | Scenario | Query Type | Data Size | Target | Priority | State | Result |
|----|----------|-----------|-----------|--------|----------|-------|--------|
| PERF-020 | Single record lookup by primary key | SELECT by id | > 1 M rows | < 50 ms | P1 | draft | Not Run |
| PERF-021 | List with pagination | SELECT with LIMIT/OFFSET | > 1 M rows | < 200 ms | P1 | draft | Not Run |
| PERF-022 | Full-text search | SELECT with search condition | > 1 M rows | < 500 ms | P2 | draft | Not Run |
| PERF-023 | Aggregation query | COUNT / SUM / GROUP BY | > 1 M rows | < 1 s | P2 | draft | Not Run |

## Resource Monitoring (during load test)

**Preconditions:** Load test running · system monitoring tool active (e.g. Prometheus, Grafana, or equivalent).

| ID | Metric | How to Measure | Pass Criteria | Priority | State | Result |
|----|--------|---------------|---------------|----------|-------|--------|
| PERF-030 | Memory usage | measure RSS before / after load | no continuous growth (no leak) | P1 | draft | Not Run |
| PERF-031 | DB connection pool | inspect open connections | stays within pool max; connections returned | P1 | draft | Not Run |
| PERF-032 | File descriptors | inspect open FDs of process | no continuous growth after load test | P2 | draft | Not Run |
| PERF-033 | Event loop lag (Node.js) | measure event loop delay | < 100 ms during load | P2 | draft | Not Run |

## Failure Thresholds

<!-- TODO: adjust thresholds to your project's SLA — values in brackets are typical ranges for reference -->

**Preconditions:** Load test completed · metrics collected and exported.

| ID | Metric | Fail If | Typical Range | Priority | State | Result |
|----|--------|---------|---------------|----------|-------|--------|
| PERF-040 | p99 latency | > <!-- TODO --> ms | 500 ms – 2 s (general API) | P0 | draft | Not Run |
| PERF-041 | Error rate | > <!-- TODO --> % | < 1% normal · < 5% peak | P0 | draft | Not Run |
| PERF-042 | Memory growth | > <!-- TODO --> MB | < 50 MB per 1 000 requests | P1 | draft | Not Run |
| PERF-043 | CPU average | > <!-- TODO --> % | < 70% sustained | P1 | draft | Not Run |

## How to Run

```bash
# TODO: fill in your project's test command
# e.g. k6 run tests/perf/load.js
```

## Environment

- Target: staging
- **Do NOT run against production**
