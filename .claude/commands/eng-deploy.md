# /eng-deploy — Deploy Pipeline

Deploy จาก main ไปยัง staging → run test suite → production

## Usage

```
/eng-deploy
```

## สิ่งที่ AI ทำ

1. Deploy staging
2. รัน test suite ตามลำดับ:
   - `/eng-test integration` → `/eng-security` → `/eng-test perf` → `/eng-test e2e`
   - test ไม่ผ่าน → แก้ code → `/eng-test unit` → `/eng-review` → merge → re-deploy staging
3. ถามผู้ใช้ "deploy prod?" (ห้าม deploy prod อัตโนมัติ)
4. ยืนยัน rollback plan พร้อม
5. Deploy prod
6. `/eng-test sanity` → post-deploy monitoring
7. มี alert → `/eng-hotfix` | ไม่มี alert → ✅ done

## Skill File

`.claude/skills/eng-deploy/SKILL.md`
