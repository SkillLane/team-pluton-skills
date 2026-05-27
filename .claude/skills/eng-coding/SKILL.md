---
name: eng-coding
description: >
  Use when writing or editing code per ticket/acceptance criteria.
  Triggered by /eng-code or when routed from /flow (Bug Fix), /eng-design (after approve),
  /pm-issue (small scope), or /eng-test (fail → fix code), or /eng-review (changes requested).
  Do NOT use for reviewing PRs (use /eng-review), running tests (use /eng-test), or deploying (use /eng-deploy).
---

# eng-coding — Coding

ใช้สำหรับเขียนหรือแก้ code ตาม ticket / acceptance criteria

## สกิลนี้ทำอะไรบ้าง

- วิเคราะห์ ticket + acceptance criteria ก่อนลงมือ
- ออกแบบ approach (ไฟล์ที่แก้, ลำดับขั้นตอน)
- เขียนหรือแก้ code ตาม acceptance criteria
- รัน type check + tests เพื่อยืนยันก่อนส่ง
- ส่งต่อไป `/eng-test`

## Acceptance Criteria

- [ ] code ทำงานตาม acceptance criteria ครบ
- [ ] ไม่มี regression บน feature เดิม
- [ ] ผ่าน lint และ type check
- [ ] unit test cases อัปเดตแล้ว (เพิ่ม / แก้ / ลบตามที่เหมาะสม)

## Steps

### 1. อ่าน ticket และ context

- อ่าน acceptance criteria
- อ่าน code ที่เกี่ยวข้องใน repo
- ระบุ files ที่ต้องแก้

### 2. วางแผน implementation

เสนอ approach พร้อม trade-off และรอ approve ก่อน (ถ้างานใหม่หรือ non-trivial)

### 3. ลงมือ code

- แก้ทีละ concern ชัดเจน ไม่ปนหลายเรื่องใน commit เดียว
- ห้าม comment out code ทิ้งไว้
- ห้ามใช้ `any`, `// @ts-ignore`, `eslint-disable` โดยไม่มีเหตุผล
- ห้าม hardcode ค่าที่ควรอยู่ใน config / env

### 4. Self-review ก่อนส่ง

- อ่านทบทวน diff ทั้งหมด
- ตรวจ edge cases
- ตรวจว่าไม่ทำของเดิมมีปัญหา

## Next

หลังผ่าน → `/eng-test unit`
