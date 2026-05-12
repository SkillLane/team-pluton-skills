# /flow — Master Entry Point

ทางเข้าเดียวสำหรับทุกประเภทงาน Claude จะถามประเภทงานและ route ไปยัง skill ที่ถูกต้องโดยอัตโนมัติ

## Usage

```
/flow <งานที่ต้องการทำ>
```

## ตัวอย่าง

```
/flow แก้บัค ABC-123
/flow สร้าง feature ใหม่: user profile page
/flow hotfix: prod พัง order ไม่บันทึก
/flow ปรับปรุง: optimize query ใน dashboard
```

## ประเภทงานที่รองรับ

| ประเภท | เมื่อใช้ | เริ่มที่ |
|--------|---------|---------|
| Feature | งานใหม่จาก roadmap | /pm:prd |
| Improvement | ปรับปรุงของเดิม | /pm:issue |
| Bug Fix | แก้บัคในแผน | /eng:coding |
| Hotfix | prod พัง ต้องแก้ด่วน | ตัดสินใจ rollback หรือแก้เลย |

## Universal Pattern (ทุก step)

1. ทำความเข้าใจคำสั่ง — อ่าน input, ระบุขอบเขต, เชื่อม context
2. ถามเมื่อไม่แน่ใจ — ถามครั้งละ 1 อย่าง ห้ามเดาเอง
3. วางแผน — เสนอ 2-3 ทาง พร้อม trade-off
4. คอนเฟิร์มแผน — รอ approval ก่อนลงมือ
5. ลงมือทำ — วน loop จนผ่านเกณฑ์

## Full Flow Reference

ดูรายละเอียด flow ทั้งหมดได้ที่ `.claude/skills/flow-guide/SKILL.md`
