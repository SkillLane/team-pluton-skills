# /eng-hotfix — Hotfix Pipeline

เมื่อ production มีปัญหาและต้องแก้ด่วน — ทำเร็ว แต่ไม่ข้ามขั้นตอนที่สำคัญ

## Usage

```
/eng-hotfix <อธิบายปัญหา>
```

## ตัวอย่าง

```
/eng-hotfix prod มีปัญหา: order ไม่บันทึกหลัง payment สำเร็จ
/eng-hotfix 500 error บน /api/users endpoint
```

## สิ่งที่ AI ทำ

1. ตัดสินใจ: rollback ก่อน หรือ fix เลย?
   - ผลกระทบรุนแรง / แก้ > 30 นาที → rollback ก่อน
   - แก้ได้เร็ว / ผลกระทบจำกัด → fix เลย
2. Reproduce & scope → ระบุ root cause (ห้ามเดา)
3. Expedited coding → unit test → expedited PR review
4. Merge → deploy prod (direct)
5. Sanity test → monitor → post-mortem

## Skill File

`.claude/skills/eng-hotfix/SKILL.md`
