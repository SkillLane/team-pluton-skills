# /eng-design — System Design

ออกแบบ system architecture สำหรับ feature ใหญ่ก่อนลงมือ code

## Usage

```
/eng-design <feature หรือ component ที่ต้องออกแบบ>
```

## ตัวอย่าง

```
/eng-design ออกแบบ notification system architecture
/eng-design วาง API contract สำหรับ payment integration
```

## เมื่อไหร่ต้องใช้

ใช้เมื่อ feature มีลักษณะอย่างน้อย 1 ข้อ:
- แก้ > 3 files
- มี new API endpoint
- มี schema / data model change
- มี dependency กับ external system

**ข้ามได้** ถ้า scope เล็ก (< 3 files, ไม่มี new API, ไม่มี schema change)

## สิ่งที่ AI ทำ

1. อ่าน PRD + tickets ที่เกี่ยวข้อง
2. ร่าง design (components, API contract, data model, edge cases, trade-offs)
3. present ให้ผู้ใช้ review + approve

## Skill File

`.claude/skills/eng-system-design/SKILL.md`

## ถัดไป

หลัง approve → `/eng-code`
