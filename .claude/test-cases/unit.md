# Unit Test Cases

test cases ระดับ unit — ทดสอบ function / component เดี่ยวๆ แบบ isolated

## Quality Criteria

- [ ] test แต่ละ case ทดสอบ behavior เดียว
- [ ] ครอบคลุม happy path, edge cases, error cases
- [ ] ไม่มี dependency กับ external service (mock ทั้งหมด)
- [ ] รันเร็ว (< 5 วินาทีต่อ suite)

## Sample Patterns (ลบแล้วแทนที่ด้วย test cases จริงของ project)

### [Calculation Module — ตัวอย่าง]

| # | Test Case | Input | Expected | Priority |
|---|-----------|-------|----------|----------|
| 1 | คำนวณถูกเมื่อ input ปกติ | amount=100, rate=0.07 | 107 | 0 |
| 2 | คืนค่า 0 เมื่อ amount เป็น 0 | amount=0, rate=0.07 | 0 | 1 |
| 3 | throw error เมื่อ amount ติดลบ | amount=-1 | Error: "invalid amount" | 1 |
| 4 | คำนวณถูกเมื่อ rate เป็น 0 | amount=100, rate=0 | 100 | 2 |
| 5 | คำนวณถูกเมื่อค่า max | amount=999999999, rate=0.07 | 1069999998.93 | 2 |

### [Validation Utility — ตัวอย่าง]

| # | Test Case | Input | Expected | Priority |
|---|-----------|-------|----------|----------|
| 1 | email ถูก format | "user@example.com" | true | 0 |
| 2 | email ไม่มี @ | "userexample.com" | false | 0 |
| 3 | email ว่าง | "" | false | 1 |
| 4 | email เป็น null | null | false | 1 |
| 5 | email มี space | "user @example.com" | false | 2 |
| 6 | email ยาวเกิน limit | "a{256}@example.com" | false | 3 |

### [Formatting Utility — ตัวอย่าง]

| # | Test Case | Input | Expected | Priority |
|---|-----------|-------|----------|----------|
| 1 | format วันที่ปกติ | "2026-01-15" | "15 ม.ค. 2569" | 0 |
| 2 | format วันที่ invalid | "not-a-date" | Error: "invalid date" | 1 |
| 3 | format เมื่อ input เป็น null | null | Error: "date required" | 1 |

> **หมายเหตุ:** ตัวอย่างข้างต้นเป็น sample pattern — แทนที่ด้วย module จริงของ project

## How to Run

```bash
# TODO: กรอก command สำหรับ project นี้
# เช่น: pnpm test:unit
```

## Coverage Target

<!-- TODO: กำหนด coverage target สำหรับ project นี้ -->
- Statements: ≥ ?%
- Branches: ≥ ?%
