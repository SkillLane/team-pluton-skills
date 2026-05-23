# Integration Test Cases

test cases ระดับ integration — ทดสอบ API endpoints และ service interactions บน staging

## Quality Criteria

- [ ] ทดสอบบน staging environment จริง
- [ ] ครอบคลุม critical user flows
- [ ] ทดสอบ API contract ครบ (status code, response shape)
- [ ] ทดสอบ auth / permission boundaries

## Sample Patterns (ลบแล้วแทนที่ด้วย test cases จริงของ project)

### [CRUD Resource — ตัวอย่าง]

| # | Test Case | Method + Path | Input | Expected Status | Expected Response | Priority |
|---|-----------|--------------|-------|-----------------|-------------------|----------|
| 1 | สร้าง resource สำเร็จ | POST /api/<resources> | valid payload + auth token | 201 | { id: ..., status: "created" } | 0 |
| 2 | สร้าง resource — ไม่มี auth | POST /api/<resources> | valid payload, no token | 401 | { error: "unauthorized" } | 0 |
| 3 | สร้าง resource — payload ไม่ครบ | POST /api/<resources> | missing required field | 400 | { error: "validation failed", fields: [...] } | 1 |
| 4 | ดึง resource ที่มีอยู่ | GET /api/<resources>/:id | valid id | 200 | { id: ..., ...fields } | 0 |
| 5 | ดึง resource ที่ไม่มี | GET /api/<resources>/999999 | non-existent id | 404 | { error: "not found" } | 1 |
| 6 | แก้ไข resource สำเร็จ | PUT /api/<resources>/:id | updated payload | 200 | { id: ..., ...updated fields } | 0 |
| 7 | ลบ resource สำเร็จ | DELETE /api/<resources>/:id | valid id | 200 หรือ 204 | — | 1 |
| 8 | ลบ resource ที่ไม่มี | DELETE /api/<resources>/999999 | non-existent id | 404 | { error: "not found" } | 2 |

### [List + Pagination — ตัวอย่าง]

| # | Test Case | Method + Path | Input | Expected Status | Expected Response | Priority |
|---|-----------|--------------|-------|-----------------|-------------------|----------|
| 1 | ดึง list หน้าแรก | GET /api/<resources>?page=1&limit=10 | — | 200 | { data: [...], total: N, page: 1 } | 0 |
| 2 | ดึง list หน้าสุดท้าย | GET /api/<resources>?page=<last-page-number> | — | 200 | { data: [...], total: N } | 1 |
| 3 | ดึง list เมื่อไม่มีข้อมูล | GET /api/<resources>?page=1 | empty dataset | 200 | { data: [], total: 0 } | 1 |
| 4 | filter ตาม field | GET /api/<resources>?status=active | — | 200 | ทุก item มี status=active | 1 |

### [Auth Flow — ตัวอย่าง]

| # | Test Case | Method + Path | Input | Expected Status | Expected Response | Priority |
|---|-----------|--------------|-------|-----------------|-------------------|----------|
| 1 | login สำเร็จ | POST /api/auth/login | valid credentials | 200 | { token: "...", expiresIn: ... } | 0 |
| 2 | login ด้วย password ผิด | POST /api/auth/login | wrong password | 401 | { error: "invalid credentials" } | 0 |
| 3 | login ด้วย account ที่ไม่มี | POST /api/auth/login | non-existent email | 401 | { error: "invalid credentials" } | 0 |
| 4 | เรียก protected endpoint ด้วย token หมดอายุ | GET /api/<protected> | expired token | 401 | { error: "token expired" } | 0 |

> **หมายเหตุ:** ตัวอย่างข้างต้นเป็น sample pattern — แทนที่ด้วย API จริงของ project

## How to Run

```bash
# TODO: กรอก command สำหรับ project นี้
# เช่น: pnpm test:integration --env=staging
```

## Environment

- Target: staging
- Base URL: <!-- TODO: กรอก staging URL -->
