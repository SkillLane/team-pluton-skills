# Unit Test Cases

Test cases for unit-level testing — isolated function/module verification.

## Quality Criteria

- [ ] Each case tests a single behavior
- [ ] Covers happy path, edge cases, and error cases
- [ ] No external service dependencies (all dependencies mocked)
- [ ] Full suite runs in < 5 seconds

## Sample Patterns

> Replace with your project's actual modules. Keep IDs stable — never renumber existing rows.

### Calculation Module

| ID | Test Case | Input | Expected | Priority | State |
|----|-----------|-------|----------|----------|-------|
| UNIT-001 | Correct result — normal input | amount=100, rate=0.07 | 107 | P0 | draft |
| UNIT-002 | Returns 0 — amount is 0 | amount=0, rate=0.07 | 0 | P1 | draft |
| UNIT-003 | Throws — negative amount | amount=-1 | Error: "invalid amount" | P1 | draft |
| UNIT-004 | Correct result — rate is 0 | amount=100, rate=0 | 100 | P2 | draft |
| UNIT-005 | Correct result — max value | amount=999999999, rate=0.07 | 1069999998.93 | P2 | draft |

### Email Validation

| ID | Test Case | Input | Expected | Priority | State |
|----|-----------|-------|----------|----------|-------|
| UNIT-010 | Valid email accepted | "user@example.com" | true | P0 | draft |
| UNIT-011 | Missing @ rejected | "userexample.com" | false | P0 | draft |
| UNIT-012 | Empty string rejected | "" | false | P1 | draft |
| UNIT-013 | Null rejected | null | false | P1 | draft |
| UNIT-014 | Space in email rejected | "user @example.com" | false | P2 | draft |
| UNIT-015 | Exceeds max length rejected | "a{256}@example.com" | false | P3 | draft |

### Date Formatter

| ID | Test Case | Input | Expected | Priority | State |
|----|-----------|-------|----------|----------|-------|
| UNIT-020 | Formats valid date | "2026-01-15" | "15 Jan 2026" | P0 | draft |
| UNIT-021 | Throws — invalid date string | "not-a-date" | Error: "invalid date" | P1 | draft |
| UNIT-022 | Throws — null input | null | Error: "date required" | P1 | draft |
| UNIT-023 | Renders leading zero | "2026-01-05" | "05 Jan 2026" | P4 | draft |

### Async / Promise Helper

| ID | Test Case | Input | Expected | Priority | State |
|----|-----------|-------|----------|----------|-------|
| UNIT-030 | Resolves on success | id=1, mock returns { name: "A" } | resolved: { name: "A" } | P0 | draft |
| UNIT-031 | Rejects on timeout | id=1, mock delay 5 s, timeout 3 s | Error: "request timeout" | P0 | draft |
| UNIT-032 | Rejects on 404 | id=999, mock returns 404 | Error: "not found" | P1 | draft |
| UNIT-033 | Cache hit — no duplicate call | fetchData(1) called twice | mock called once; result identical | P2 | draft |

### Date / Time Utility

| ID | Test Case | Input | Expected | Priority | State |
|----|-----------|-------|----------|----------|-------|
| UNIT-040 | Converts ISO to display format | "2026-01-15T00:00:00Z" | "15 Jan 2026" | P0 | draft |
| UNIT-041 | Handles leap year | "2024-02-29" | valid date, no error | P1 | draft |
| UNIT-042 | Throws — invalid calendar date | "2026-02-30" | Error: "invalid date" | P1 | draft |
| UNIT-043 | Respects timezone offset | "2026-01-15T23:30:00+07:00" | display matches given timezone | P2 | draft |
| UNIT-044 | Throws — null / undefined | null | Error: "date required" | P1 | draft |

### Array / Collection Utility

| ID | Test Case | Input | Expected | Priority | State |
|----|-----------|-------|----------|----------|-------|
| UNIT-050 | Filter returns matches | [1,2,3,4], predicate > 2 | [3, 4] | P0 | draft |
| UNIT-051 | Filter returns empty — no match | [1,2], predicate > 10 | [] | P1 | draft |
| UNIT-052 | Sort ascending | [3,1,2] | [1, 2, 3] | P0 | draft |
| UNIT-053 | Deduplicates values | [1,2,2,3,3] | [1, 2, 3] | P1 | draft |
| UNIT-054 | Handles empty array | [] | [] | P1 | draft |
| UNIT-055 | Handles null input | null | Error: "input required" | P1 | draft |

## How to Run

```bash
# TODO: fill in your project's test command
# e.g. pnpm test:unit
```

## Coverage Target

<!-- TODO: set coverage targets for your project -->
- Statements: ≥ ?%
- Branches: ≥ ?%
