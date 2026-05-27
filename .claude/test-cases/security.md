# Security Test Cases

Test cases for security testing — authentication, authorization, input validation, and common vulnerabilities (OWASP Top 10).

> **Standard Reference** — Test case structure conforms to ISTQB® Certified Tester Foundation Level (CTFL) test case design principles and ISO/IEC/IEEE 29119-3 *Software and Systems Engineering — Software Testing — Part 3: Test Documentation*. Security scope and vulnerability categories reference OWASP Top 10.
> **Preconditions** define required system state and data prior to execution;
> **State** tracks test case lifecycle (`draft` → `approved` → `deprecated`);
> **Result** records execution verdict (`Not Run` · `Pass` · `Fail` · `Blocked`).

## Quality Criteria

- [ ] Covers authentication boundaries
- [ ] Covers authorization (role-based access)
- [ ] Covers input validation and injection prevention
- [ ] No sensitive data in responses where it should not appear

## Sample Patterns

> Replace with your project's actual scope and endpoints. Keep IDs stable — never renumber existing rows.

### Authentication

**Preconditions:** Staging environment running · test user accounts seeded (valid, expired-token variant, revoked-token variant) · JWT signing keys configured.

| ID | Test Case | Scenario | Expected Result | Priority | State | Result |
|----|-----------|----------|-----------------|----------|-------|--------|
| SEC-001 | No token → rejected | Request without Authorization header | 401 | P0 | draft | Not Run |
| SEC-002 | Expired token → rejected | Expired JWT in Authorization header | 401 | P0 | draft | Not Run |
| SEC-003 | Forged token → rejected | JWT with invalid signature | 401 | P0 | draft | Not Run |
| SEC-004 | Revoked token → rejected | Revoked token (not yet expired) | 401 | P1 | draft | Not Run |
| SEC-005 | JWT algorithm confusion | JWT with alg=none or RS256→HS256 swap | 401, token rejected | P0 | draft | Not Run |

### Authorization

**Preconditions:** Staging environment running · test accounts seeded with distinct roles (user, admin) · auth tokens for each role available.

| ID | Test Case | Scenario | Expected Result | Priority | State | Result |
|----|-----------|----------|-----------------|----------|-------|--------|
| SEC-010 | Unauthorized role → forbidden | User-role account accesses admin-only endpoint | 403 | P0 | draft | Not Run |
| SEC-011 | IDOR — access another user's resource | User A requests User B's data via ID | 403 or 404 | P0 | draft | Not Run |
| SEC-012 | Privilege escalation via request body | Send `role=admin` in request body | Role in body ignored; token role used | P0 | draft | Not Run |
| SEC-013 | Mass assignment / over-posting | Send non-editable fields (e.g. `isAdmin`, `balance`) in request body | Non-allowed fields ignored, not saved | P0 | draft | Not Run |

### Input Validation

**Preconditions:** Staging environment running · valid auth token available · input fields accessible on staging.

| ID | Test Case | Scenario | Expected Result | Priority | State | Result |
|----|-----------|----------|-----------------|----------|-------|--------|
| SEC-020 | SQL injection — login form | `' OR 1=1--` in email field | 400 / sanitized, no token returned | P0 | draft | Not Run |
| SEC-021 | SQL injection — query param | `id=1; DROP TABLE users` in query param | 400 / sanitized | P0 | draft | Not Run |
| SEC-022 | XSS — stored | `<script>alert(1)</script>` in a saved + rendered input field | Escaped on display; script not executed | P0 | draft | Not Run |
| SEC-023 | XSS — reflected | `<img onerror=alert(1)>` in search query | Escaped / rejected | P1 | draft | Not Run |
| SEC-024 | Path traversal | `../../etc/passwd` in file path param | 400 / rejected | P1 | draft | Not Run |

### CSRF

**Preconditions:** Staging environment running · CSRF protection configured · form submission endpoints accessible.

| ID | Test Case | Scenario | Expected Result | Priority | State | Result |
|----|-----------|----------|-----------------|----------|-------|--------|
| SEC-030 | POST without CSRF token | Form POST sent without CSRF token | 403 | P1 | draft | Not Run |
| SEC-031 | POST with forged CSRF token | Form POST with a self-generated token | 403 | P1 | draft | Not Run |

### Rate Limiting

**Preconditions:** Staging environment running · rate limits configured · login endpoint accessible.

| ID | Test Case | Scenario | Expected Result | Priority | State | Result |
|----|-----------|----------|-----------------|----------|-------|--------|
| SEC-040 | Exceed rate limit | Repeated requests above threshold in short window | 429 Too Many Requests | P1 | draft | Not Run |
| SEC-041 | Brute force login | Wrong credentials submitted > `<threshold>` times consecutively | Account locked or 429 | P0 | draft | Not Run |

### Sensitive Data Exposure

**Preconditions:** Staging environment running · valid auth token available · user detail endpoint and error-triggering path accessible.

| ID | Test Case | Scenario | Expected Result | Priority | State | Result |
|----|-----------|----------|-----------------|----------|-------|--------|
| SEC-050 | No server version in response | Inspect response headers | No `X-Powered-By` or `Server` version header | P1 | draft | Not Run |
| SEC-051 | Error response hides stack trace | Trigger a 500 error | Response does not expose stack trace or internal paths | P0 | draft | Not Run |
| SEC-052 | Password hash absent from response | GET /api/users/:id | No `password` or hash field in response body | P0 | draft | Not Run |

### Security Headers

**Preconditions:** Staging environment running · HTTPS configured · any endpoint reachable.

| ID | Test Case | Scenario | Expected Result | Priority | State | Result |
|----|-----------|----------|-----------------|----------|-------|--------|
| SEC-060 | HSTS header present | Inspect headers of HTTPS response | `Strict-Transport-Security` header present | P1 | draft | Not Run |
| SEC-061 | CSP header present | Inspect response headers | `Content-Security-Policy` header present | P2 | draft | Not Run |
| SEC-062 | X-Frame-Options blocks clickjacking | Inspect response headers | `X-Frame-Options: DENY` or `SAMEORIGIN` | P1 | draft | Not Run |
| SEC-063 | X-Content-Type-Options present | Inspect response headers | `X-Content-Type-Options: nosniff` | P2 | draft | Not Run |

### CORS

**Preconditions:** Staging environment running · CORS allowlist configured · test requests sent from both allowed and disallowed origins.

| ID | Test Case | Scenario | Expected Result | Priority | State | Result |
|----|-----------|----------|-----------------|----------|-------|--------|
| SEC-070 | Allowed origin → passes | Request from an origin on the allowlist | `Access-Control-Allow-Origin` matches origin | P1 | draft | Not Run |
| SEC-071 | Disallowed origin → rejected | Request from an unknown origin | No `Access-Control-Allow-Origin` or request blocked | P1 | draft | Not Run |
| SEC-072 | Preflight OPTIONS → correct response | OPTIONS request from allowed origin | 200 / 204 with correct CORS headers | P2 | draft | Not Run |

### Cookie Security

**Preconditions:** Staging environment running · HTTPS configured · login flow completes and issues a session cookie.

| ID | Test Case | Scenario | Expected Result | Priority | State | Result |
|----|-----------|----------|-----------------|----------|-------|--------|
| SEC-080 | Session cookie has HttpOnly | Inspect `Set-Cookie` header | `HttpOnly` flag present | P0 | draft | Not Run |
| SEC-081 | Session cookie has Secure | Inspect `Set-Cookie` header over HTTPS | `Secure` flag present | P0 | draft | Not Run |
| SEC-082 | Session cookie has SameSite | Inspect `Set-Cookie` header | `SameSite=Lax` or `Strict` | P1 | draft | Not Run |

> **Note:** Patterns above follow OWASP Top 10 — replace with your project's actual security scope and endpoints.

## How to Run

```bash
# TODO: fill in your project's test command
# e.g. pnpm test:security --env=staging
```

## Environment

- Target: staging
- Base URL: <!-- TODO: staging URL -->
- Scope: <!-- TODO: list endpoints / features in scope -->
