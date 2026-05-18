# Sanity Test Cases (Production)

test cases สำหรับรันทันทีหลัง deploy production — ตรวจว่าระบบยังทำงานได้ปกติ

## Criteria

- รันเร็ว (< 5 นาที)
- ครอบคลุม critical paths เท่านั้น (ไม่ต้องครบ 100%)
- ถ้าไม่ผ่าน → rollback ทันที ห้ามรอ

## TODO: เพิ่ม Test Cases ของ Project นี้

```markdown
### Critical Path Checks

| # | Check | Method | Expected | Rollback if |
|---|-------|--------|----------|-------------|
| 1 | Homepage loads | GET / | 200, content visible | ไม่ได้ 200 |
| 2 | Auth works | POST /api/login | 200, token returned | ไม่ได้ token |
| 3 | <core feature> | <action> | <expected> | <condition> |

### Smoke Checks (Manual)

- [ ] <manual check 1>
- [ ] <manual check 2>
```

## How to Run

```bash
# TODO: กรอก command สำหรับ project นี้
# เช่น: pnpm test:sanity --env=production
```

## Rollback Decision

ถ้า sanity test ไม่ผ่าน → rollback ทันที อย่ารอ
ดู rollback steps ที่ `.claude/skills/eng-deploy/rollback-template.md`
