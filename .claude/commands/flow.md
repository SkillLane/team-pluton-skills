# /flow — Master Entry Point

ทางเข้าเดียวสำหรับทุกประเภทงาน AI จะถามประเภทงานและ route ไปยัง skill ที่ถูกต้องโดยอัตโนมัติ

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
| Feature | งานใหม่จาก roadmap | `/pm-prd` |
| Improvement | ปรับปรุงของเดิม | `/pm-issue` |
| Bug Fix | แก้บัคในแผน | `/eng-code` |
| Hotfix | prod พัง ต้องแก้ด่วน | `/eng-hotfix` |

## Fallback

ถ้า classify ประเภทงานไม่ได้จาก input ที่ผู้ใช้ให้มา → ถามผู้ใช้ให้ชี้ชัดก่อน route ห้ามเดาเอง

## Universal Pattern (ทุก step)

1. ทำความเข้าใจคำสั่ง — อ่าน input, ระบุขอบเขต, เชื่อม context
2. ถามเมื่อไม่แน่ใจ — ถามครั้งละ 1 อย่าง ห้ามเดาเอง
3. วางแผน — เสนอ 2-3 ทาง พร้อม trade-off
4. คอนเฟิร์มแผน — รอ approval ก่อนลงมือ
5. ลงมือทำ — วน loop จนผ่านเกณฑ์

## Available Commands

| Command | หน้าที่ |
|---------|---------|
| `/pm-prd` | สร้าง PRD สำหรับ feature ใหม่ |
| `/pm-plan` | วางแผน phase/milestone |
| `/pm-issue` | สร้าง ticket/issue |
| `/eng-design` | ออกแบบ system architecture |
| `/eng-code` | เขียน/แก้โค้ด |
| `/eng-test` | จัดการ test cases + รัน test |
| `/eng-review` | Review PR ก่อน merge |
| `/eng-deploy` | Deploy pipeline (staging → prod) |
| `/eng-hotfix` | Hotfix pipeline |
| `/eng-security` | Security review checklist |

## Full Flow Reference

ดูรายละเอียด flow ทั้งหมดได้ที่ `.claude/skills/flow-guide/SKILL.md`
