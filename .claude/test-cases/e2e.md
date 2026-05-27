# E2E Test Cases

Test cases for end-to-end testing — real user flows via browser on staging.

> **Standard Reference** — Test case structure conforms to ISTQB® Certified Tester Foundation Level (CTFL) test case design principles and ISO/IEC/IEEE 29119-3 *Software and Systems Engineering — Software Testing — Part 3: Test Documentation*.
> **Preconditions** define required system state and data prior to execution;
> **State** tracks test case lifecycle (`draft` → `approved` → `deprecated`);
> **Result** records execution verdict (`Not Run` · `Pass` · `Fail` · `Blocked`).

## Quality Criteria

- [ ] Covers all critical user journeys
- [ ] Tests happy path and common error paths
- [ ] Runs against a real staging environment
- [ ] No flakiness — results are stable across repeated runs

## Scenarios

> `State` and `Result` are tracked at the scenario level. Steps within each scenario share the scenario's lifecycle and execution status.
> Keep IDs stable — never renumber existing rows.

| ID | Scenario | Preconditions | Priority | State | Result |
|----|----------|--------------|----------|-------|--------|
| E2E-001 | Login → Dashboard | Staging up · test user account exists with valid credentials | P0 | draft | Not Run |
| E2E-002 | CRUD Item | Staging up · user logged in with permission to create / edit / delete \<resources\> | P0 | draft | Not Run |
| E2E-003 | Search → View Detail | Staging up · user logged in · ≥ 1 item seeded matching the search keyword | P1 | draft | Not Run |
| E2E-004 | Error Recovery on Form | Staging up · user logged in with permission to create \<resources\> | P1 | draft | Not Run |
| E2E-005 | Form Validation UX | Staging up · user logged in with access to a form with required fields | P2 | draft | Not Run |

---

### E2E-001 Login → Dashboard

| Step | Action | Expected Result |
|------|--------|----------------|
| 1 | Navigate to /login | Login form visible (email + password fields) |
| 2 | Submit wrong credentials | Error message shown; stays on login page |
| 3 | Submit correct credentials | Redirected to /dashboard |
| 4 | Inspect dashboard | Header, nav, and content all loaded |

**Pass Criteria:** User sees dashboard with content after successful login.

---

### E2E-002 CRUD Item

| Step | Action | Expected Result |
|------|--------|----------------|
| 1 | Navigate to /\<resources\> | Item list (or empty state) visible |
| 2 | Click "Create" | Create form displayed |
| 3 | Fill all required fields and submit | Success message; new item appears in list |
| 4 | Click edit on the new item, change a value, save | Updated value shown in list |
| 5 | Click delete on item, confirm | Item removed from list |

**Pass Criteria:** Create / Read / Update / Delete complete in a single flow without errors.

---

### E2E-003 Search → View Detail

| Step | Action | Expected Result |
|------|--------|----------------|
| 1 | Navigate to /\<resources\> | Search bar visible |
| 2 | Type a keyword that has results | Matching results shown |
| 3 | Type a keyword with no results | Empty state / "No results found" shown |
| 4 | Click an item in results | Detail page of that item opens |

**Pass Criteria:** Search returns relevant results; detail page opens correctly.

---

### E2E-004 Error Recovery on Form

| Step | Action | Expected Result |
|------|--------|----------------|
| 1 | Navigate to /\<resources\>/new | Create form displayed |
| 2 | Submit with only some fields filled | Validation error shown on missing fields |
| 3 | Fill the missing fields and submit again | Created successfully; previously entered data not lost |

**Pass Criteria:** User can fix validation errors and resubmit without re-entering all fields.

---

### E2E-005 Form Validation UX

| Step | Action | Expected Result |
|------|--------|----------------|
| 1 | Type invalid email format and blur | Inline error shown on that field |
| 2 | Correct the email value | Error clears |
| 3 | Submit with a required field empty | Focus moves to first empty field; error shown |
| 4 | Fill all fields correctly and submit | Submission succeeds; no stale errors |

**Pass Criteria:** Validation errors appear immediately, clear on fix, and do not block valid submissions.

---

## How to Run

```bash
# TODO: fill in your project's e2e test command
# e.g. pnpm playwright test --project=chromium
```

> **Browser automation during manual e2e:** ถ้าต้องการ browser automation แบบ interactive (screenshot, form fill, link check)
> ให้ใช้ `/playwright-skill` ผ่าน Skill tool แทนที่จะรัน script เอง

## Environment

- Target: staging
- Browser: <!-- TODO: chromium / firefox / webkit -->
- Base URL: <!-- TODO: staging URL -->
