# E2E Test Cases

test cases ระดับ end-to-end — ทดสอบ user flows จริงผ่าน browser บน staging

## Quality Criteria

- [ ] ครอบคลุม critical user journeys ทั้งหมด
- [ ] ทดสอบ happy path และ common error paths
- [ ] รันบน staging environment จริง
- [ ] ไม่ flaky (ผ่านสม่ำเสมอ ไม่ขึ้นกับ timing)

## TODO: เพิ่ม Test Cases ของ Project นี้

```markdown
### [User Journey ชื่อ]

| # | Step | Action | Expected |
|---|------|--------|----------|
| 1 | <step> | <user action> | <expected state> |
| 2 | ...  | ...    | ...      |

**Pass Criteria:** <สิ่งที่ต้องเห็นเพื่อถือว่าผ่าน>
```

## How to Run

```bash
# TODO: กรอก command สำหรับ project นี้
# เช่น: pnpm playwright test --project=chromium
```

## Environment

- Target: staging
- Browser: <!-- TODO: chromium / firefox / webkit -->
- Base URL: <!-- TODO: staging URL -->
