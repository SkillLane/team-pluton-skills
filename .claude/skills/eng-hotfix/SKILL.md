---
name: eng-hotfix
description: >
  Use when production has an urgent issue requiring immediate fix.
  Triggered by /eng-hotfix or from /flow with work type = Hotfix.
  Covers: assess impact (rollback vs fix), expedited code fix, unit test, PR review,
  direct prod deploy, sanity check, post-mortem.
  Do NOT use for planned bug fixes — use /eng-code → /eng-test → /eng-review → /eng-deploy instead.
---

# eng-hotfix — Hotfix Pipeline

ใช้เมื่อ production มีปัญหาและต้องแก้ด่วน — ทำเร็ว แต่ไม่ข้ามขั้นตอนที่สำคัญ

## Usage

```
/eng-hotfix <อธิบายปัญหา>
```

ตัวอย่าง:

```
/eng-hotfix prod มีปัญหา: order ไม่บันทึกหลัง payment สำเร็จ
/eng-hotfix 500 error บน /api/users endpoint
```

## สกิลนี้ทำอะไรบ้าง

- ประเมิน impact และตัดสินใจ rollback vs fix
- แก้ code แบบ expedited (ข้ามขั้นที่ไม่จำเป็น)
- รัน unit tests cover กรณีที่มีปัญหา
- review PR แบบ expedited
- deploy ตรงไป production พร้อม rollback plan
- รัน sanity check + monitor
- เขียน post-mortem

## First Step: Rollback or Fix

```
prod มีปัญหา
  │
  ├─── ผลกระทบรุนแรง / แก้ใช้เวลา > 30 นาที ──→ ROLLBACK ก่อน
  │                                                ดู ROLLBACK_TEMPLATE.md
  │
  └─── แก้ได้เร็ว / ผลกระทบจำกัด ──→ FIX เลย (ทำตาม steps ด้านล่าง)
```

**กฎ:** ถ้าไม่แน่ใจ → rollback ก่อน ดีกว่าปล่อย prod มีปัญหานาน

## Hotfix Steps (กรณีแก้เลย)

### 1. Reproduce & Scope
- ระบุ error message / symptom จาก logs
- ระบุว่ากระทบ user กลุ่มไหน, มากแค่ไหน
- ระบุ root cause (ห้ามเดา)

### 2. แก้ Code (Expedited)
- แก้เฉพาะจุดที่ทำให้มีปัญหา ห้ามแก้งานอื่นพ่วง
- ใช้ `/eng-code` — แต่ข้ามขั้น "วางแผน 2-3 ทาง" ได้ถ้าชัดเจน

### 3. Unit Test (ย่อ)
- เพิ่ม / แก้ test ที่ cover กรณีที่มีปัญหา
- รัน unit test suite ผ่านก่อนเสมอ

### 4. PR Review (Expedited)
- ใช้ `/eng-review` — focus ที่ correctness และ no regression
- reviewer คนเดียวก็พอในกรณีฉุกเฉิน แต่ห้าม self-merge

### 5. Merge → Deploy Prod (Direct)
- hotfix สามารถ deploy prod โดยไม่ผ่าน full test suite บน staging ได้
- **แต่ต้องมี rollback plan พร้อมก่อน**
- ดู `eng-deploy/ROLLBACK_TEMPLATE.md`

### 6. Verify
- รัน sanity test ทันทีหลัง deploy
- monitor 15 นาที (หรือตามที่ project กำหนด)
- ถ้าไม่ผ่าน → rollback ทันที

### 7. Post-Mortem (ทำหลังเสร็จ)
- บันทึก root cause, timeline, และ preventive measures
- สร้าง ticket เพื่อเพิ่ม test case ป้องกันไม่ให้เกิดซ้ำ

## Acceptance Criteria

- [ ] root cause ระบุชัด ไม่ใช่ workaround
- [ ] unit test cover กรณีที่มีปัญหา
- [ ] ผ่าน PR review
- [ ] sanity test ผ่านบน prod
- [ ] monitor ผ่านโดยไม่มี alert ใหม่

## Never Do (Even in Urgency)

- ❌ merge โดยไม่มี review
- ❌ deploy โดยไม่มี rollback plan
- ❌ แก้หลายอย่างพร้อมกันใน hotfix เดียว
- ❌ ปิด alert แทนที่จะแก้ที่ต้นเหตุ

## Next

| สถานะ | Next Step |
|-------|-----------|
| rollback path — prod กลับ stable | → เข้า Coding Loop ปกติ (`/eng-code` → unit → review → merge → `/eng-deploy`) |
| fix path — sanity ผ่าน + monitoring ผ่าน | → ✅ done — สร้าง post-mortem ticket ใน sprint ถัดไป |
| fix path — sanity fail / monitoring alert | → วนกลับ `/eng-hotfix` (assess impact ใหม่) |
