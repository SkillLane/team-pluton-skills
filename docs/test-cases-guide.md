# Test Cases Guide

คู่มือสำหรับ QA ในการเขียนและดูแลไฟล์ test cases ใน `.claude/test-cases/`

---

## What Are Test Case Files

ไฟล์ใน `.claude/test-cases/` คือ **รายการ test cases** ที่ AI จะอ่านก่อนรัน test ทุกครั้ง AI จะ:

1. ตรวจว่า test cases ยังครอบคลุม code changes ล่าสุดหรือไม่
2. เสนอเพิ่ม / แก้ไข / ลบ test cases ตามที่เหมาะสม
3. รอ QA approve ก่อนรัน
4. รัน test suite และรายงานผล

ไฟล์เหล่านี้คือ **living document** — ต้องอัปเดตตลอดตามที่ product เปลี่ยน ไม่ใช่เขียนครั้งเดียวแล้วทิ้ง

---

## Files to Maintain

| ไฟล์ | Test Type | เมื่อไหร่ที่รัน | ทดสอบอะไร |
|------|-----------|----------------|-----------|
| `unit.md` | Unit | หลัง coding ทุกครั้ง ก่อน review | function / component เดี่ยวๆ แบบ isolated |
| `integration.md` | Integration | หลัง deploy staging | API / service ทำงานร่วมกันได้ |
| `security.md` | Security | หลัง integration ผ่าน | ช่องโหว่ OWASP top 10 |
| `perf.md` | Performance | หลัง security ผ่าน | response time, load ภายใต้เกณฑ์ |
| `e2e.md` | End-to-End | หลัง perf ผ่าน | user flows จริงผ่าน browser บน staging |
| `sanity-prod.md` | Sanity | ทันทีหลัง deploy production | critical paths ยังทำงานได้บน prod |

---

## Format ของ Test Case ที่ดี

### Unit Test Case

```markdown
### [ชื่อ module / function]

| # | Test Case | Input | Expected | Priority |
|---|-----------|-------|----------|----------|
| 1 | คำนวณถูกเมื่อ input ปกติ | amount=100, rate=0.07 | 107 | 0 |
| 2 | คืนค่า 0 เมื่อ amount เป็น 0 | amount=0 | 0 | 1 |
| 3 | throw error เมื่อ amount ติดลบ | amount=-1 | Error: "invalid amount" | 1 |
```

### Integration Test Case

```markdown
### [ชื่อ API / service flow]

| # | Test Case | Method + Path | Input | Expected Status | Expected Response | Priority |
|---|-----------|--------------|-------|-----------------|-------------------|----------|
| 1 | สร้าง order สำเร็จ | POST /api/<resources> | valid payload + auth token | 201 | { id: ..., status: "created" } | 0 |
| 2 | สร้าง order — ไม่มี auth | POST /api/<resources> | valid payload, no token | 401 | { error: "unauthorized" } | 0 |
| 3 | สร้าง order — payload ไม่ครบ | POST /api/<resources> | missing required field | 400 | { error: "validation failed", fields: [...] } | 1 |
```

### Security Test Case

```markdown
### [ชื่อหมวด เช่น Authentication / Input Validation / Security Headers]

| # | Test Case | Scenario | Expected | Priority |
|---|-----------|----------|----------|----------|
| 1 | SQL injection ใน login | ใส่ `' OR 1=1--` ใน field email | 400 / sanitized, ไม่ได้ token | 0 |
| 2 | XSS — stored | ใส่ `<script>alert(1)</script>` ใน input ที่ save + render | escaped, ไม่ execute script | 0 |
| 3 | ไม่มี token → reject | request ไม่มี Authorization header | 401 | 0 |
| 4 | response ไม่มี server version | ดู response headers | ไม่มี X-Powered-By, Server version | 1 |
```

### Performance Test Case

```markdown
### Load Test Scenarios

| # | Scenario | Method + Path | Concurrent Users | Duration | p95 Target | p99 Target | Priority |
|---|----------|--------------|-----------------|----------|------------|------------|----------|
| 1 | Read-heavy endpoint (normal) | GET /api/<resources> | 50 | 60s | < 300ms | < 500ms | 0 |
| 2 | Read-heavy endpoint (peak) | GET /api/<resources> | 200 | 60s | < 1s | < 2s | 1 |
| 3 | Write endpoint (normal) | POST /api/<resources> | 20 | 60s | < 500ms | < 1s | 0 |
```

### E2E Test Case

```markdown
### [ชื่อ user journey]

| # | Step | Action | Expected | Priority |
|---|------|--------|----------|----------|
| 1 | เปิดหน้า login | navigate ไป /login | เห็น form email + password | 0 |
| 2 | กรอก credential ผิด | email=wrong@x.com, password=wrong | เห็น error message | 0 |
| 3 | กรอก credential ถูก | email=<test-email>, password=<test-password> | redirect ไป /dashboard | 0 |
| 4 | เห็น dashboard | - | header, เมนู, content โหลดครบ | 0 |

**Pass Criteria:** user เห็น dashboard พร้อม content หลัง login สำเร็จ
```

### Sanity Test Case

```markdown
### Critical Path Checks

| # | Check | Method | Expected | Rollback if | Priority |
|---|-------|--------|----------|-------------|----------|
| 1 | Homepage โหลดได้ | GET / | 200, content แสดงผล | ไม่ได้ 200 | 0 |
| 2 | Login ได้ | POST /api/auth/login | 200, token returned | ไม่ได้ token | 0 |
| 3 | <core feature สำคัญ> | <action> | <expected> | <condition> | 0 |

### Smoke Checks (Manual)

- [ ] <manual check 1>
- [ ] <manual check 2>
```

---

## Priority ของ Test Case

| Priority | ระดับ | ความหมาย | ถ้า fail |
|----------|-------|----------|---------|
| **0** | Highest | Critical — ระบบพังถ้าไม่มี | block release ทันที |
| **1** | High | กระทบ user flow หลัก | ต้องแก้ใน sprint นี้ |
| **2** | Medium | กระทบ user flow บางส่วน | ควรแก้ใน sprint นี้ถ้าทำได้ |
| **3** | Low | edge case ที่เกิดไม่บ่อย | แก้ใน sprint ถัดไป |
| **4** | Lowest | cosmetic / ไม่กระทบ function | เก็บไว้ใน backlog |

> **Priority 0 (Highest) ต้องผ่านทั้งหมด** ก่อนขยับไป step ถัดไปใน deploy pipeline ได้

---

## Good vs Bad Test Case

### Bad — กว้างเกินไป ตรวจสอบไม่ได้

```markdown
| 1 | login ทำงานได้ | - | ผ่าน | 0 |
```

### Good — ระบุ input/expected ชัดเจน

```markdown
| 1 | login ด้วย email + password ถูกต้อง | email=<test-email>, password=<test-password> | 200 + JWT token ใน response | 0 |
| 2 | login ด้วย password ผิด | email=<test-email>, password=WRONG | 401 + { error: "invalid credentials" } | 0 |
| 3 | login ด้วย account ที่ถูก lock | email=<locked-email> | 403 + { error: "account locked" } | 1 |
```

### Bad — unit test ซ้ำอยู่ใน integration.md

```markdown
# integration.md
| 1 | ฟังก์ชัน calculateTax คืนค่าถูก | amount=100 | 107 | 1 |
```

### Good — test ที่ service boundary จริง

```markdown
# integration.md
| 1 | สั่งซื้อสินค้า — ระบบคำนวณภาษีและบันทึก DB ถูก | POST /orders + valid payload | order ใน DB มี tax field ถูกต้อง | 0 |
```

---

## What Not to Include (Template Repo)

| ห้าม | เหตุผล | ทำแทน |
|------|--------|-------|
| URL จริงของ project | template ใช้ร่วมทุก project | ใช้ `<!-- TODO: กรอก staging URL -->` |
| email / password จริง | security risk | ใช้ `<test-email>`, `<test-password>` |
| business logic เฉพาะ project | project อื่นใช้ไม่ได้ | ใส่ใน test-cases ของ project repo โดยตรง |
| threshold ที่ต้อง project-specific | แต่ละ project ต่างกัน | ใส่ `TODO: กำหนดตาม project` |
| service จริงของ third-party (Stripe, Omise) | ต้อง project-specific | ใส่ `TODO: กำหนด payment provider` |

---

## Workflow สำหรับ QA

### On New Code Changes

```
1. รับ code change (feature / bug fix) จาก Software Engineer
2. ดูว่า test cases เดิมยังครอบคลุมหรือไม่
3. เพิ่ม / แก้ / ลบ test cases ตามที่เหมาะสม
4. สร้าง PR → review โดย QA + Software Engineer
5. merge เข้า main
```

> AI จะอ่านไฟล์นี้และเสนอการเปลี่ยนแปลงให้อัตโนมัติทุกครั้งที่รัน `/eng-test`
> QA ทำหน้าที่ **approve หรือปรับ** สิ่งที่ AI เสนอ — ไม่ต้องเขียน test ทุกบรรทัดเอง

### On Importing to a Real Project

กรอก `TODO` ทั้งหมดในแต่ละไฟล์ก่อนใช้งาน:

1. **`unit.md`** — กรอก command รัน test + coverage target
2. **`integration.md`** — กรอก command + base URL ของ staging
3. **`security.md`** — กรอก scope ที่ต้องตรวจ + tools ที่ใช้ + staging URL
4. **`perf.md`** — กรอก threshold ที่ยอมรับได้ + load testing tool
5. **`e2e.md`** — กรอก browser target + staging URL + command
6. **`sanity-prod.md`** — กรอก production URL + critical paths ของ project
7. **`test-cases-guide.md`** — ลบส่วน "What Not to Include (Template Repo)" ที่ไม่จำเป็นใน project repo + ปรับ guide ให้ตรงกับ project

---

## When a Test Fails

| สาเหตุ | สิ่งที่ทำ |
|--------|---------|
| Code ผิด | route กลับ `/eng-code` พร้อมระบุ failure |
| Test case เขียนไม่ตรง behavior จริง | แก้ test case แล้วรันใหม่ |
| Environment ไม่พร้อม (staging ดาวน์) | แก้ environment ก่อน ไม่ skip test |
| Flaky test (ผ่านบ้างไม่ผ่านบ้าง) | หา root cause ก่อน — ห้าม skip |

> ห้าม skip / comment out / ปรับ threshold ให้หลวมขึ้นเพื่อให้ผ่าน
