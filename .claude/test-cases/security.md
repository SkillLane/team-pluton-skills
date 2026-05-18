# Security Test Cases

test cases ด้าน security — ทดสอบ auth, authorization, input validation, และ common vulnerabilities

## Quality Criteria

- [ ] ทดสอบ authentication boundaries ครบ
- [ ] ทดสอบ authorization (role-based access) ครบ
- [ ] ทดสอบ input validation และ injection prevention
- [ ] ไม่มี sensitive data ใน response ที่ไม่ควรมี

## TODO: เพิ่ม Test Cases ของ Project นี้

```markdown
### Authentication

| # | Test Case | Scenario | Expected |
|---|-----------|----------|----------|
| 1 | ไม่มี token → reject | request ไม่มี Authorization header | 401 |
| 2 | token หมดอายุ → reject | expired JWT | 401 |
| 3 | token ปลอม → reject | invalid signature | 401 |

### Authorization

| # | Test Case | Scenario | Expected |
|---|-----------|----------|----------|
| 1 | role ไม่มีสิทธิ์ → forbidden | user role เข้า admin endpoint | 403 |

### Input Validation

| # | Test Case | Input | Expected |
|---|-----------|-------|----------|
| 1 | SQL injection attempt | `' OR 1=1--` | 400 / sanitized |
| 2 | XSS attempt | `<script>alert(1)</script>` | escaped / rejected |
```

## How to Run

```bash
# TODO: กรอก command สำหรับ project นี้
```
