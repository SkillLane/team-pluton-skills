# /eng-code — Coding

เขียนหรือแก้ code ตาม ticket / acceptance criteria

## Usage

```
/eng-code <ticket หรืองานที่ต้องทำ>
```

## ตัวอย่าง

```
/eng-code แก้ bug: login button ไม่ response เมื่อ password ผิด
/eng-code implement ticket ABC-123
/eng-code เพิ่ม validation สำหรับ email field
```

## สิ่งที่ AI ทำ

1. อ่าน ticket, acceptance criteria, code ที่เกี่ยวข้อง
2. วางแผน implementation (ถ้า non-trivial → เสนอ approach + รอ approve)
3. ลงมือ code
4. Self-review — อ่าน diff, ตรวจ edge cases, ตรวจว่าไม่ทำของเดิมมีปัญหา
5. lint + type check ผ่าน

## Skill File

`.claude/skills/eng-coding/SKILL.md`

## ถัดไป

หลังผ่าน → `/eng-test` (unit)
