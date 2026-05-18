# Integration Test Cases

test cases ระดับ integration — ทดสอบ API endpoints และ service interactions บน staging

## Quality Criteria

- [ ] ทดสอบบน staging environment จริง
- [ ] ครอบคลุม critical user flows
- [ ] ทดสอบ API contract ครบ (status code, response shape)
- [ ] ทดสอบ auth / permission boundaries

## TODO: เพิ่ม Test Cases ของ Project นี้

```markdown
### [ชื่อ API group / flow]

| # | Test Case | Method + Path | Input | Expected Status | Expected Response |
|---|-----------|--------------|-------|-----------------|-------------------|
| 1 | <scenario> | GET /api/... | <body/params> | 200 | <shape> |
```

## How to Run

```bash
# TODO: กรอก command สำหรับ project นี้
# เช่น: pnpm test:integration --env=staging
```

## Environment

- Target: staging
- Base URL: <!-- TODO: กรอก staging URL -->
