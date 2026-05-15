# /eng-test — Test Case Management & Execution

จัดการ test cases (สร้าง / แก้ไข / ลบ) และรัน test suite

## Usage

```
/eng-test <test-type> [context]
```

## Test Types

| Type | เมื่อไหร่ | Test Cases File |
|------|----------|-----------------|
| `unit` | หลัง coding, ก่อน review | `test-cases/unit.md` |
| `integration` | หลัง deploy staging | `test-cases/integration.md` |
| `security` | หลัง integration test ผ่าน | `test-cases/security.md` |
| `perf` | หลัง security test ผ่าน | `test-cases/perf.md` |
| `e2e` | หลัง perf test ผ่าน | `test-cases/e2e.md` |
| `sanity` | หลัง deploy prod | `test-cases/sanity-prod.md` |

## ตัวอย่าง

```
/eng-test unit
/eng-test integration
/eng-test sanity
```

## สิ่งที่ AI ทำ

1. อ่าน test cases file ของ type ที่ระบุ
2. review test cases ที่มีอยู่ — สร้างใหม่ / แก้ไข / ลบ ตามที่เหมาะสมกับ code changes
3. รอ approve จากผู้ใช้ก่อนรัน (ถ้ามี test cases ใหม่)
4. รัน test suite
5. ถ้าไม่ผ่าน → ระบุ failure แล้ว route กลับ `/eng-code`

## Skill File

`.claude/skills/eng-test/SKILL.md`

## ถัดไป

- unit ผ่าน → `/eng-review`
- integration/security/perf/e2e ผ่าน → test type ถัดไปใน deploy pipeline
- sanity ผ่าน → post-deploy monitoring → ✅ done
