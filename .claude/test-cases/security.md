# Security Test Cases

test cases ด้าน security — ทดสอบ auth, authorization, input validation, และ common vulnerabilities

## Quality Criteria

- [ ] ทดสอบ authentication boundaries ครบ
- [ ] ทดสอบ authorization (role-based access) ครบ
- [ ] ทดสอบ input validation และ injection prevention
- [ ] ไม่มี sensitive data ใน response ที่ไม่ควรมี

## Sample Patterns (ลบแล้วแทนที่ด้วย test cases จริงของ project)

### Authentication

| # | Test Case | Scenario | Expected | Priority |
|---|-----------|----------|----------|----------|
| 1 | ไม่มี token → reject | request ไม่มี Authorization header | 401 | 0 |
| 2 | token หมดอายุ → reject | expired JWT | 401 | 0 |
| 3 | token ปลอม → reject | invalid signature JWT | 401 | 0 |
| 4 | token ถูก revoke → reject | revoked token ที่ยังไม่หมดอายุ | 401 | 1 |
| 5 | JWT algorithm confusion (alg: none) | JWT ที่ใช้ alg=none หรือเปลี่ยน algorithm จาก RS256 เป็น HS256 | 401, ไม่ยอมรับ token | 0 |

### Authorization

| # | Test Case | Scenario | Expected | Priority |
|---|-----------|----------|----------|----------|
| 1 | role ไม่มีสิทธิ์ → forbidden | user role เข้า admin endpoint | 403 | 0 |
| 2 | IDOR — เข้าถึง resource ของ user อื่น | user A เรียกข้อมูล user B ผ่าน id | 403 หรือ 404 | 0 |
| 3 | privilege escalation | user ส่ง request พร้อม role=admin ใน body | role ใน body ถูก ignore, ใช้ role จาก token | 0 |
| 4 | mass assignment / over-posting | user ส่ง field ที่ไม่ควรแก้ได้ (เช่น isAdmin, balance) ใน request body | field ที่ไม่อนุญาตถูก ignore, ไม่ถูก save | 0 |

### Input Validation

| # | Test Case | Input | Expected | Priority |
|---|-----------|-------|----------|----------|
| 1 | SQL injection — login form | `' OR 1=1--` ใน field email | 400 / sanitized, ไม่ได้ token | 0 |
| 2 | SQL injection — query param | `id=1; DROP TABLE users` | 400 / sanitized | 0 |
| 3 | XSS — stored | `<script>alert(1)</script>` ใน input ที่ถูก save + render | escaped ตอนแสดงผล, ไม่ execute script | 0 |
| 4 | XSS — reflected | `<img onerror=alert(1)>` ใน search query | escaped / rejected | 1 |
| 5 | Path traversal | `../../etc/passwd` ใน file path param | 400 / rejected | 1 |

### CSRF

| # | Test Case | Scenario | Expected | Priority |
|---|-----------|----------|----------|----------|
| 1 | POST ไม่มี CSRF token | ส่ง form POST โดยไม่มี CSRF token | 403 | 1 |
| 2 | POST ด้วย CSRF token ปลอม | ส่ง form POST ด้วย token ที่ generate เอง | 403 | 1 |

### Rate Limiting

| # | Test Case | Scenario | Expected | Priority |
|---|-----------|----------|----------|----------|
| 1 | เกิน rate limit | ส่ง request ซ้ำเร็วเกิน threshold | 429 Too Many Requests | 1 |
| 2 | brute force login | ส่ง login ผิดติดต่อกัน > <threshold> ครั้ง | account locked หรือ 429 | 0 |

### Sensitive Data Exposure

| # | Test Case | Scenario | Expected | Priority |
|---|-----------|----------|----------|----------|
| 1 | response ไม่มี server version | ดู response headers | ไม่มี X-Powered-By, Server version | 1 |
| 2 | error ไม่มี stack trace | ทำให้เกิด 500 error | response ไม่เปิดเผย stack trace / internal path | 0 |
| 3 | password hash ไม่อยู่ใน response | GET /api/users/:id | ไม่มี field password / hash ใน response | 0 |

### Security Headers

| # | Test Case | Scenario | Expected | Priority |
|---|-----------|----------|----------|----------|
| 1 | HSTS header มีอยู่ | ดู response headers ของ HTTPS request | มี Strict-Transport-Security header | 1 |
| 2 | CSP header มีอยู่ | ดู response headers | มี Content-Security-Policy header | 2 |
| 3 | X-Frame-Options ป้องกัน clickjacking | ดู response headers | มี X-Frame-Options: DENY หรือ SAMEORIGIN | 1 |
| 4 | X-Content-Type-Options | ดู response headers | มี X-Content-Type-Options: nosniff | 2 |

### CORS

| # | Test Case | Scenario | Expected | Priority |
|---|-----------|----------|----------|----------|
| 1 | origin ที่อนุญาต → ผ่าน | request จาก allowed origin | Access-Control-Allow-Origin ตรงกับ origin ที่ส่ง | 1 |
| 2 | origin ที่ไม่อนุญาต → reject | request จาก unknown origin | ไม่มี Access-Control-Allow-Origin หรือ request ถูก block | 1 |
| 3 | preflight OPTIONS → ตอบถูก | OPTIONS request จาก allowed origin | 200/204 พร้อม CORS headers ที่ถูกต้อง | 2 |

### Cookie Security

| # | Test Case | Scenario | Expected | Priority |
|---|-----------|----------|----------|----------|
| 1 | session cookie มี HttpOnly | ดู Set-Cookie header | มี flag HttpOnly | 0 |
| 2 | session cookie มี Secure | ดู Set-Cookie header บน HTTPS | มี flag Secure | 0 |
| 3 | session cookie มี SameSite | ดู Set-Cookie header | มี SameSite=Lax หรือ Strict | 1 |

> **หมายเหตุ:** ตัวอย่างข้างต้นเป็น sample pattern ตาม OWASP Top 10 — แทนที่ด้วย scope จริงของ project

## How to Run

```bash
# TODO: กรอก command สำหรับ project นี้
```

## Environment

- Target: staging
- Base URL: <!-- TODO: กรอก staging URL -->
