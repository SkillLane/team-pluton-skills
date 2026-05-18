# /eng-review — PR Review

Review PR ก่อน merge เพื่อให้แน่ใจว่า code มีคุณภาพและไม่ทำของเดิมมีปัญหา

## Usage

```
/eng-review [PR number หรือ branch]
```

## ตัวอย่าง

```
/eng-review PR #42
/eng-review feat/notification-system
/eng-review
```

## สิ่งที่ AI ทำ

1. อ่าน PR description + ticket
2. Review code: correctness, readability, architecture, security, performance
3. รัน `/eng-security` checklist ร่วมด้วย
4. สรุปผล: Approved หรือ Changes Requested

**Expedited mode** (สำหรับ hotfix): focus ที่ correctness + no regression เท่านั้น

## Skill File

`.claude/skills/eng-pr-review/SKILL.md`

## ถัดไป

- ผ่าน → merge to main → `/eng-deploy`
- ไม่ผ่าน → ส่งกลับ `/eng-code`
