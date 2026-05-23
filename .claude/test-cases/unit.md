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
| 2 | คืนค่า 0 เมื่อ amount เป็น 0 | amount=0, rate=0.07 | 0 (ศูนย์) | 1 |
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
| 4 | format วันที่แสดง leading zero ถูก | "2026-01-05" | "05 ม.ค. 2569" (มี leading zero) | 4 |

### [Async / Promise Utility — ตัวอย่าง]

| # | Test Case | Input | Expected | Priority |
|---|-----------|-------|----------|----------|
| 1 | fetch data สำเร็จ | id=1 (mock API คืน { name: "A" }) | resolved: { name: "A" } | 0 |
| 2 | reject เมื่อ service ไม่ตอบภายใน 3s | id=1, mock delay 5s | Error: "request timeout" | 0 |
| 3 | reject เมื่อ id ไม่มีอยู่จริง | id=999 (mock API คืน 404) | Error: "not found" | 1 |
| 4 | ไม่ call ซ้ำถ้ามี cache | เรียก fetchData(1) สองครั้งติดกัน | mock ถูก call แค่ 1 ครั้ง, ผลลัพธ์เท่ากัน | 2 |

### [Date / Time Utility — ตัวอย่าง]

| # | Test Case | Input | Expected | Priority |
|---|-----------|-------|----------|----------|
| 1 | แปลง ISO date เป็น Thai format | "2026-01-15T00:00:00Z" | "15 ม.ค. 2569" | 0 |
| 2 | handle leap year ถูก | "2024-02-29" | valid date, ไม่ error | 1 |
| 3 | handle invalid date | "2026-02-30" | Error: "invalid date" | 1 |
| 4 | handle timezone ต่างกัน | "2026-01-15T23:30:00+07:00" | แสดงวันที่ตาม timezone ที่กำหนด | 2 |
| 5 | handle null / undefined | null | Error: "date required" | 1 |

### [Array / Collection Utility — ตัวอย่าง]

| # | Test Case | Input | Expected | Priority |
|---|-----------|-------|----------|----------|
| 1 | filter ได้ถูกเมื่อมี match | [1,2,3,4], filter > 2 | [3, 4] | 0 |
| 2 | filter คืน empty เมื่อไม่มี match | [1,2], filter > 10 | [] | 1 |
| 3 | sort เรียงลำดับถูก | [3,1,2] | [1, 2, 3] | 0 |
| 4 | deduplicate ลบค่าซ้ำ | [1,2,2,3,3] | [1, 2, 3] | 1 |
| 5 | handle empty array | [] | [] (ไม่ error) | 1 |
| 6 | handle null input | null | Error: "input required" หรือ [] | 1 |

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
