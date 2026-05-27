# /pm-issue — สร้าง Ticket / Issue

แตกงานออกเป็น ticket ที่ engineer รับไปทำได้

## Usage

```
/pm-issue <งานที่ต้องแตก ticket>
```

## Examples

```
/pm-issue แตก ticket สำหรับ phase 1 ของ notification system
/pm-issue สร้าง improvement ticket: optimize dashboard query
```

## What AI Does

1. รับ scope จาก phase plan หรือ improvement request
2. แตกเป็น ticket ขนาดเหมาะสม (1-2 วัน) พร้อม acceptance criteria
3. ระบุ priority และ dependencies
4. present ให้ผู้ใช้ review + approve

## Skill File

`.claude/skills/pm-issue/SKILL.md`

## Next

หลัง approve → ตรวจ scope ของ ticket:

| Scope | เกณฑ์ | Next Step |
|-------|-------|-----------|
| ใหญ่ | แก้ ≥ 3 ไฟล์ **หรือ** มี API endpoint ใหม่ **หรือ** เปลี่ยน schema/data model | → `/eng-design` |
| เล็ก | แก้ < 3 ไฟล์, ไม่มี API ใหม่, ไม่เปลี่ยน schema | → `/eng-code` |
