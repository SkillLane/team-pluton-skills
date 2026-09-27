---
name: eng-security
description: >
  Use for security review during PR review or as part of the deploy pipeline.
  Triggered by /eng-security or within /eng-deploy pipeline (after integration test, before perf test).
  Covers: auth/authz, input validation, XSS, secrets, dependency CVEs, error disclosure, CORS/headers.
  Do NOT use as the primary deployment skill or as a substitute for /eng-review.
---

# eng-security — Security Review

ใช้ระหว่าง code review และก่อน deploy ทุกครั้ง — ตรวจ security issues ที่พบบ่อยใน web application

## Usage

```
/eng-security [scope]
```

ตัวอย่าง:

```
/eng-security
/eng-security ตรวจ PR #42
/eng-security ตรวจ auth module
```

## สกิลนี้ทำอะไรบ้าง

- ตรวจ auth/authz ทุก endpoint
- ตรวจ input validation + SQL injection + XSS
- ตรวจ secrets + credentials ที่รั่วใน code
- ตรวจ dependency CVEs
- ตรวจ error disclosure + CORS + security headers
- ออก security verdict พร้อม severity (Critical / High / Medium / Low)

## When to Use

- ตอน `/eng-review` — รัน checklist นี้ทุก PR
- ตอน `/eng-code` — ใช้เป็น guide ขณะเขียน code
- ใน `/eng-deploy` — ตรวจครั้งสุดท้ายก่อนขึ้น prod (หลัง integration test)

---

## Checklist

### 1. Authentication & Authorization

- [ ] ทุก endpoint ที่ต้องการ auth มี middleware/guard ป้องกันจริง
- [ ] ไม่มี endpoint ที่เปิด public โดยไม่ตั้งใจ
- [ ] permission ตรวจบน server เสมอ — client-side check เป็นแค่ UX
- [ ] token / session หมดอายุได้และ revoke ได้
- [ ] ไม่ส่ง sensitive data (password, token) กลับใน response

### 2. Input Validation

- [ ] validate input ทุก field ทั้ง type, length, format
- [ ] ตรวจที่ server เสมอ — client validation เป็นแค่ convenience
- [ ] reject ก่อน process ถ้า input ไม่ถูกต้อง (fail fast)
- [ ] ไม่นำ user input ไปใส่ใน SQL query โดยตรง → ใช้ parameterized queries

### 3. XSS Prevention

- [ ] escape output ทุกที่ที่ render user content ใน HTML
- [ ] ไม่ใช้ `dangerouslySetInnerHTML` หรือ `innerHTML` กับ user data
- [ ] Content-Security-Policy header ตั้งค่าแล้ว (ถ้า project รองรับ)

### 4. Secrets & Credentials

- [ ] ไม่มี hardcoded secret, password, API key ใน code
- [ ] ไม่มี secret ใน log output
- [ ] ใช้ environment variable หรือ secret manager
- [ ] `.env` อยู่ใน `.gitignore`

### 5. Dependency Security

- [ ] ไม่มี dependency ที่มี known critical vulnerability (`npm audit` / `pip audit`)
- [ ] ไม่ใช้ package version ที่ EOL

### 6. Error Handling & Information Disclosure

- [ ] error message ที่ return ให้ client ไม่เปิดเผย stack trace หรือ internal path
- [ ] log error detail ไว้ server-side เท่านั้น
- [ ] response ไม่มี field ที่ไม่ควร expose (เช่น password hash, internal ID)

### 7. CORS & Headers

- [ ] CORS origin whitelist ถูกต้อง ไม่ใช่ `*` บน prod
- [ ] Security headers ตั้งค่าแล้ว (X-Content-Type-Options, X-Frame-Options)

---

## Reporting

ถ้าพบ issue ให้ระบุ:

```markdown
### [SECURITY] <ชื่อ issue>

**Severity:** Critical / High / Medium / Low
**Location:** <file:line>
**Issue:** <อธิบายปัญหา>
**Impact:** <ผลกระทบถ้าถูก exploit>
**Fix:** <วิธีแก้ที่แนะนำ>
```

**Severity Critical / High → บล็อก merge ทันที**
**Medium / Low → สร้าง ticket แก้ใน sprint ถัดไป**

## Next

| Context | ผลลัพธ์ | Next Step |
|---------|---------|-----------|
| Deploy Pipeline | ผ่าน (ไม่มี Critical/High) | → `/eng-test perf` |
| Deploy Pipeline | fail (มี Critical/High) | → `/eng-code` แก้ → re-deploy staging → `/eng-security` ใหม่ |
| PR Review / Coding | ผ่าน | → merge ต่อได้ |
| PR Review / Coding | fail (มี Critical/High) | → `/eng-code` แก้ก่อน re-review |
