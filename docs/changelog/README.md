# Changelog

บันทึกการเปลี่ยนแปลง skill แต่ละตัว — เพิ่ม/แก้/ลบ rule, prompt, test case, config

## Naming Convention

ไฟล์นำหน้าด้วยวันที่อัปเดตล่าสุด ตามด้วยชื่อ skill:

```
YYYYMMDD-<skill-name>.md
```

เช่น `20260523-eng-test.md`, `20260520-approve-leave.md`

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
