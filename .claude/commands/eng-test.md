# /eng-test — Test Case Management & Execution

> **MUST:** อ่าน `.claude/skills/eng-test/SKILL.md` ก่อนเริ่มทำงานทุกครั้ง **เพราะ** ไฟล์นี้มี precondition gate, scripts, QA mindset, Do Not rules ที่ command file สรุปไม่หมด

จัดการ test cases (สร้าง / แก้ไข / ลบ) และรัน test suite ตาม Universal Pattern: **Plan → Confirm → Execute**

## Usage

```
/eng-test <test-type> [context]
```

## Test Types

| Type | เมื่อไหร่ | Test Cases File |
|------|----------|-----------------|
| `unit` | หลัง coding, ก่อน review | `.claude/test-cases/unit.md` |
| `integration` | หลัง deploy staging | `.claude/test-cases/integration.md` |
| `perf` | หลัง integration ผ่าน | `.claude/test-cases/perf.md` |
| `e2e` | หลัง perf ผ่าน | `.claude/test-cases/e2e.md` |
| `sanity` | หลัง deploy prod | `.claude/test-cases/sanity-prod.md` |

> **Security:** ใช้ `/eng-security` แยกต่างหาก — ไม่ใช่ test type ของ `/eng-test`

## Call Modes

| Context | Mode | Behavior |
|---------|------|----------|
| Coding Loop | Normal | manage test cases → confirm → run |
| Deploy Pipeline | Normal | manage test cases → confirm → run |
| **Hotfix** | **Expedited** | รัน unit tests ทันที ข้าม manage/confirm cycle |
| Post-deploy | Normal | manage test cases → confirm → run |

## Examples

```
/eng-test unit
/eng-test integration
/eng-test e2e
/eng-test sanity
```

## Preconditions (MUST มีครบก่อนเริ่ม)

| ต้องรู้ | ถ้าไม่มี |
|---------|---------|
| Test type (unit/integration/perf/e2e/sanity) | ถาม user — ห้ามเดา |
| Context (Coding Loop/Deploy Pipeline/Hotfix/Post-deploy) | ถาม user — ห้ามเดา |
| Test runner command (จาก CLAUDE.md ของ project) | ถาม user — ห้ามเดา |

## What AI Does

**Normal mode (Coding Loop / Deploy Pipeline / Post-deploy):**
1. ตรวจ preconditions — ถามถ้าไม่ครบ
2. อ่าน test cases file และ code changes
3. **[PLAN]** เสนอ test case updates (Add/Edit/Remove) พร้อมเหตุผล
4. **[CONFIRM]** MUST รอ user approve ก่อนรันเสมอ — loop กลับถ้า user ขอแก้
5. **[EXECUTE]** รัน test suite
6. ถ้าไม่ผ่าน → route กลับตาม Loop-back Routing (ดู SKILL.md)

**Expedited mode (Hotfix):**
1. รัน unit tests ทันที — ข้ามขั้น manage/confirm
2. ถ้าไม่ผ่าน → route กลับ `/eng-code (expedited)`

## Skill Files

- `.claude/skills/eng-test/SKILL.md` — workflow หลัก
- `.claude/skills/eng-test/REFERENCE.md` — Coverage Criteria, Review Checklist, Priority table, Output Template, Re-run Policy
- `.claude/skills/eng-test/scripts/` — automation scripts:
  - `validate-test-cases.py` — ตรวจคุณภาพ test cases (duplicates, priority, credentials)
  - `check-coverage.py` — ตรวจ 5 coverage categories
  - `gen-report.sh` — สร้าง Test Execution Report skeleton

## Next

| Test Type | Context | Next Step |
|-----------|---------|-----------|
| unit | Coding Loop | → `/eng-review` |
| unit | Hotfix | → `/eng-review (expedited)` |
| integration | Deploy Pipeline | → `/eng-security` |
| perf | Deploy Pipeline | → `/eng-test e2e` |
| e2e | Deploy Pipeline | → deploy pipeline ต่อ (`/eng-deploy` จัดการ production deploy decision) |
| sanity | Post-deploy | → post-deploy monitoring → ✅ done |
| sanity | Post-deploy (OLS) | → `/eng-qa-smoke-test` (QA pack) |
| manual / ticket QA | เตรียม TC จาก story, ทดสอบ ticket, retest bug, เปิด bug | → `/eng-qa` เมนู QA (QA pack) — หรือเรียกตรง `/eng-qa-tc-fe-prep`, `/eng-qa-tc-api-prep`, `/eng-qa-tc-review`, `/eng-qa-testing-ticket`, `/eng-qa-retest-bug`, `/eng-qa-create-bug` |
