# Changelog

บันทึกการเปลี่ยนแปลง skill แต่ละตัว — เพิ่ม/แก้/ลบ rule, prompt, test case, config

## Naming Convention

ไฟล์ตั้งชื่อตาม skill ที่อัปเดต:

```
<skill-name>.md
```

เช่น `approve-leave.md`, `check-enrollment.md`

## Entry Format

แต่ละ entry ใน file:

```markdown
## YYYY-MM-DD

**ประเภท:** added | changed | fixed | removed
**ผู้ทำ:** ชื่อคน / AI session

รายละเอียดสิ่งที่เปลี่ยน:
- ...
- ...

**เหตุผล:** ทำไมถึงเปลี่ยน
```

## Tips

- เขียนทันทีหลังทำเสร็จ ไม่ต้องรอ
- ถ้าเปลี่ยนหลาย skill พร้อมกัน เขียนแยกไฟล์ตาม skill
- ใส่ link ไป PR ถ้ามี
