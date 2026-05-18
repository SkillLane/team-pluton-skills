# Performance Test Cases

test cases ด้าน performance — ทดสอบ response time, throughput, และ load บน staging

## Quality Criteria

- [ ] ทดสอบ critical paths ที่ user ใช้บ่อยที่สุด
- [ ] วัด p50, p95, p99 latency
- [ ] ทดสอบทั้ง normal load และ peak load
- [ ] ไม่มี memory leak หรือ resource exhaustion

## TODO: เพิ่ม Test Cases ของ Project นี้

```markdown
### Load Test Scenarios

| # | Scenario | Concurrent Users | Duration | p99 Target | Throughput Target |
|---|----------|-----------------|----------|------------|-------------------|
| 1 | <critical endpoint> | ? | ?s | < ?ms | ? req/s |

### Thresholds (ล้มเหลวถ้า)

- p99 latency > ?ms
- Error rate > ?%
- Memory growth > ?MB ในช่วงทดสอบ
```

## How to Run

```bash
# TODO: กรอก command สำหรับ project นี้
# เช่น: k6 run tests/perf/load.js
```

## Environment

- Target: staging
- ห้ามรันบน production
