# /pm-issue — สร้าง Ticket / Issue

แตกงานออกเป็น ticket ที่ engineer รับไปทำได้

## Usage

```
/pm-issue <งานที่ต้องแตก ticket>
```

## ตัวอย่าง

```
/pm-issue แตก ticket สำหรับ phase 1 ของ notification system
/pm-issue สร้าง improvement ticket: optimize dashboard query
```

## สิ่งที่ AI ทำ

1. รับ scope จาก phase plan หรือ improvement request
2. แตกเป็น ticket ขนาดเหมาะสม (1-2 วัน) พร้อม acceptance criteria
3. ระบุ priority และ dependencies
4. present ให้ผู้ใช้ review + approve

## Skill File

`.claude/skills/pm-issue/SKILL.md`

## ถัดไป

- Feature ใหญ่ → `/eng-design`
- อื่นๆ → `/eng-code`
