# Changelog

บันทึกการเปลี่ยนแปลง skill แต่ละตัว — เพิ่ม/แก้/ลบ rule, prompt, test case, config

## ใครเขียน

workflow `Auto Changelog` เขียนให้อัตโนมัติเมื่อ PR แก้ `.claude/skills/<name>/SKILL.md` — 1 entry ต่อ PR (push ซ้ำไม่เพิ่ม entry) · entry ที่บอทสร้างมีรายละเอียดเป็น "(ดูรายละเอียดใน PR)" → แก้เป็นสิ่งที่เปลี่ยนจริงใน PR เดียวกันได้

## Naming Convention

1 skill = 1 ไฟล์ · นำหน้าด้วยวันที่อัปเดตล่าสุด ตามด้วยชื่อ skill ที่เปลี่ยน `-` เป็น `_` (ไฟล์ถูก rename เมื่อมี entry วันใหม่):

```
YYYYMMDD_<skill_name>.md
```

เช่น `20260927_eng_test.md`, `20260927_tc_fe_prep_workflow.md`

## Entry Format

ดูโครงเต็มที่ [CHANGELOG_TEMPLATE.md](CHANGELOG_TEMPLATE.md) — ตาราง Update Summary ด้านบน + section ต่อ entry (ใหม่สุดก่อน):

```markdown
## YYYY-MM-DD — Short Title

**ประเภท:** added | changed | fixed | removed | verified
**ผู้ทำ:** ชื่อคน + AI session

รายละเอียดสิ่งที่เปลี่ยน:
- ...

**เหตุผล:** ทำไมถึงเปลี่ยน

PR: [#N](...) · Commit: `abc1234`
```

## Tips

- ถ้าแก้ skill โดยไม่ผ่าน PR (ไม่ควรเกิด) ให้เขียนเองตาม template ทันทีหลังทำเสร็จ
- ถ้าเปลี่ยนหลาย skill พร้อมกัน เขียนแยกไฟล์ตาม skill
- ใส่ link ไป PR ถ้ามี
