# /eng-security — Security Review

ตรวจ security issues ที่พบบ่อยใน web application

## Usage

```
/eng-security [scope]
```

## Examples

```
/eng-security
/eng-security ตรวจ PR #42
/eng-security ตรวจ auth module
```

## When to Use

- ระหว่าง `/eng-review` — รัน checklist ทุก PR
- ระหว่าง `/eng-code` — ใช้เป็น guide ขณะเขียน code
- ใน `/eng-deploy` — ตรวจครั้งสุดท้ายก่อนขึ้น prod (หลัง integration test)

## What AI Does

1. รัน security checklist: auth, input validation, XSS, secrets, dependencies, error handling, CORS
2. Report issues พร้อม severity (Critical/High → block merge)
3. Medium/Low → สร้าง ticket แก้ใน sprint ถัดไป

## Skill File

`.claude/skills/eng-security/SKILL.md`
