# Sanity Test Cases (Production)

test cases สำหรับรันทันทีหลัง deploy production — ตรวจว่าระบบยังทำงานได้ปกติ

## Quality Criteria

- [ ] รันเร็ว (< 5 นาที)
- [ ] ครอบคลุม critical paths เท่านั้น (ไม่ต้องครบ 100%)
- [ ] ถ้าไม่ผ่าน → rollback ทันที ห้ามรอ

## Sample Patterns (ลบแล้วแทนที่ด้วย test cases จริงของ project)

### Critical Path Checks (Automated)

| # | Check | Method | Expected | Rollback if | Priority |
|---|-------|--------|----------|-------------|----------|
| 1 | Health check endpoint | GET /api/health | 200, { status: "ok" } | ไม่ได้ 200 หรือ status ไม่ใช่ ok | 0 |
| 2 | Homepage โหลดได้ | GET / | 200, content visible | ไม่ได้ 200 หรือ content ว่าง | 0 |
| 3 | Auth ทำงาน | POST /api/auth/login | 200, token returned | ไม่ได้ token | 0 |
| 4 | Core read endpoint | GET /api/<core-resource> | 200, data ≥ 1 items | ไม่ได้ 200 หรือ data ว่าง | 0 |
| 5 | Core write endpoint | POST /api/<core-resource> | 201, resource created | ไม่ได้ 201 | 0 |
| 6 | Static assets โหลด | GET /assets/<main-bundle> | 200, content-type ถูก | ไม่ได้ 200 | 1 |

### External Service Health

| # | Check | Method | Expected | Rollback if | Priority |
|---|-------|--------|----------|-------------|----------|
| 1 | Payment gateway ตอบ | GET /api/health/payment หรือ ping provider API | 200, status ok | provider ไม่ตอบ หรือ latency > threshold | 0 |
| 2 | Email service ตอบ | GET /api/health/email หรือ ping provider API | 200, status ok | ส่ง email ไม่ได้ | 1 |
| 3 | Storage / CDN ตอบ | GET <cdn-url>/<known-asset> | 200, content-type ถูก | asset โหลดไม่ได้ | 1 |

### Background Job / Cron

| # | Check | Method | Expected | Rollback if | Priority |
|---|-------|--------|----------|-------------|----------|
| 1 | Scheduled job ล่าสุดสำเร็จ | ตรวจ job dashboard / log | last run = success, ไม่มี stuck job | job fail หรือ stuck > threshold | 1 |
| 2 | Queue ไม่ค้าง | ตรวจ queue depth | pending messages < threshold | queue depth เพิ่มขึ้นเรื่อยๆ ไม่ลด | 1 |

### Database Connectivity

| # | Check | Method | Expected | Rollback if | Priority |
|---|-------|--------|----------|-------------|----------|
| 1 | DB connection ปกติ | GET /api/health/db หรือ simple query | 200, response < 100ms | connection fail หรือ latency สูงผิดปกติ | 0 |
| 2 | Migration ตรงกับ code | ตรวจ schema version | schema version ตรงกับที่ deploy | schema mismatch | 0 |

### Smoke Checks (Manual)

- [ ] เปิดหน้าแรกผ่าน browser จริง — content แสดงถูกต้อง ไม่มี layout แตก
- [ ] login ด้วย test account — เข้า dashboard ได้
- [ ] ทำ core action 1 ครั้ง (เช่น สร้าง/ดู/แก้ <core-resource>) — สำเร็จ
- [ ] ตรวจ log ไม่มี error ใหม่ที่ไม่เคยเห็น

> **หมายเหตุ:** ตัวอย่างข้างต้นเป็น sample pattern — แทนที่ด้วย critical paths จริงของ project

## How to Run

```bash
# TODO: กรอก command สำหรับ project นี้
# เช่น: pnpm test:sanity --env=production
```

## Rollback Decision

ถ้า sanity test ไม่ผ่าน → rollback ทันที อย่ารอ
ดู rollback steps ที่ `.claude/skills/eng-deploy/ROLLBACK_TEMPLATE.md`
