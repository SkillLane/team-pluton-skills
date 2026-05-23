# Performance Test Cases

test cases ด้าน performance — ทดสอบ response time, throughput, และ load บน staging

## Quality Criteria

- [ ] ทดสอบ critical paths ที่ user ใช้บ่อยที่สุด
- [ ] วัด p95, p99 latency
- [ ] ทดสอบทั้ง normal load และ peak load
- [ ] ไม่มี memory leak หรือ resource exhaustion

## Sample Patterns (ลบแล้วแทนที่ด้วย test cases จริงของ project)

### Load Test Scenarios

| # | Scenario | Method + Path | Concurrent Users | Duration | p95 Target | p99 Target | Priority |
|---|----------|--------------|-----------------|----------|------------|------------|----------|
| 1 | Read-heavy endpoint (normal) | GET /api/<resources> | 50 | 60s | < 300ms | < 500ms | 0 |
| 2 | Read-heavy endpoint (peak) | GET /api/<resources> | 200 | 60s | < 1s | < 2s | 1 |
| 3 | Write endpoint (normal) | POST /api/<resources> | 20 | 60s | < 500ms | < 1s | 0 |
| 4 | Search / filter endpoint | GET /api/<resources>?q=... | 30 | 60s | < 500ms | < 1s | 1 |
| 5 | Auth endpoint | POST /api/auth/login | 50 | 30s | < 300ms | < 500ms | 0 |

### Stress Test Scenarios

| # | Scenario | Concurrent Users | Duration | Pass Criteria | Priority |
|---|----------|-----------------|----------|---------------|----------|
| 1 | Sustained high load | 500 | 300s | error rate < 1%, no crash | 1 |
| 2 | Spike test | 10 → 300 ใน 10s | 60s | ระบบ recover ภายใน 30s หลัง spike | 2 |

### Database Query Performance

| # | Scenario | Query Type | Data Size | Target | Priority |
|---|----------|-----------|-----------|--------|----------|
| 1 | Single record lookup by primary key | SELECT by id | > 1M rows | < 50ms | 1 |
| 2 | List query with pagination | SELECT with LIMIT/OFFSET | > 1M rows | < 200ms | 1 |
| 3 | Full-text search | SELECT with search condition | > 1M rows | < 500ms | 2 |
| 4 | Aggregation query | COUNT / SUM / GROUP BY | > 1M rows | < 1s | 2 |

### Resource Monitoring (ตรวจระหว่าง load test)

| # | Metric | วิธีตรวจ | Pass Criteria | Priority |
|---|--------|---------|---------------|----------|
| 1 | Memory usage | วัด RSS ก่อน/หลัง load test | ไม่เพิ่มขึ้นเรื่อยๆ (ไม่มี leak) | 1 |
| 2 | Open connections | ตรวจ DB connection pool | ไม่เกิน pool max, คืน connection หลังใช้ | 1 |
| 3 | File descriptors | ตรวจ open FDs ของ process | ไม่เพิ่มขึ้นเรื่อยๆ หลัง load test จบ | 2 |
| 4 | Event loop lag (Node.js) | วัด event loop delay | < 100ms ระหว่าง load | 2 |

### Thresholds (ล้มเหลวถ้า)

<!-- TODO: ปรับ threshold ตาม project — ค่าในวงเล็บเป็น typical range สำหรับอ้างอิง -->

| # | Metric | Threshold | Typical Range | Priority |
|---|--------|-----------|---------------|----------|
| 1 | p99 latency | > <!-- TODO: กำหนดตาม project --> ms | 500ms-2s สำหรับ API ทั่วไป | 0 |
| 2 | Error rate | > <!-- TODO: กำหนดตาม project --> % | < 1% normal load, < 5% peak load | 0 |
| 3 | Memory growth | > <!-- TODO: กำหนดตาม project --> MB | < 50MB ต่อ 1000 requests | 1 |
| 4 | CPU average | > <!-- TODO: กำหนดตาม project --> % | < 70% sustained | 1 |

> **หมายเหตุ:** ตัวอย่างข้างต้นเป็น sample pattern — แทนที่ endpoint, concurrent users, และ threshold ด้วยค่าจริงของ project

## How to Run

```bash
# TODO: กรอก command สำหรับ project นี้
# เช่น: k6 run tests/perf/load.js
```

## Environment

- Target: staging
- ห้ามรันบน production
