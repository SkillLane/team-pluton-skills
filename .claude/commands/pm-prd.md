# /pm-prd — สร้าง PRD

สร้าง Product Requirements Document สำหรับ feature ใหม่

## Usage

```
/pm-prd <feature description>
```

## ตัวอย่าง

```
/pm-prd feature: user สามารถ download ใบเสร็จย้อนหลัง 3 เดือน
/pm-prd สร้าง notification system สำหรับแจ้ง payment status
```

## สิ่งที่ AI ทำ

1. ถามคำถามที่จำเป็นก่อนเขียน PRD (ถ้ายังไม่มีคำตอบ)
2. ร่าง PRD ตาม template ใน skill
3. present ให้ผู้ใช้ review + approve

## Skill File

`.claude/skills/pm-prd/SKILL.md`

## ถัดไป

หลัง approve → `/pm-plan`
