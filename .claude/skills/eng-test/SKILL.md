---
name: eng-test
description: Use when running or managing test cases — unit after coding, integration/perf/e2e after deploy staging, sanity after deploy prod, or unit-only in hotfix context.
---

# eng-test — Test Case Management & Execution

ใช้สำหรับจัดการ test cases (สร้าง / แก้ไข / ลบ) และรัน test suite ครอบคลุมทุก test type ใน flow

> **Universal Pattern:** ทุกการเรียก `eng-test` ต้องผ่าน **Plan → Confirm → Execute**
> - **Plan:** วิเคราะห์ code changes และเสนอ test case updates (Add/Edit/Remove)
> - **Confirm:** รอ user approve ก่อนเสมอ — ห้าม execute ก่อน confirm
> - **Execute:** รัน test suite หลัง approve — loop กลับ Plan ถ้า user ขอแก้

## Call Context

`eng-test` ถูกเรียกจาก 4 contexts ที่มี behavior ต่างกัน — ระบุ context ให้ถูกก่อนเสมอ:

| Context | Triggered By | Test Types | Mode |
|---------|--------------|------------|------|
| **Coding Loop** | หลัง `/eng-code` pass | unit only | Normal — manage + review + run |
| **Deploy Pipeline** | หลัง deploy staging | integration → perf → e2e | Normal — manage + review + run |
| **Hotfix** | ใน `/eng-hotfix` flow | unit only | **Expedited** — รัน unit ทันที ข้าม manage/review cycle |
| **Post-deploy** | หลัง deploy production | sanity | Normal — manage + review + run |

> **Hotfix Expedited Mode:** เมื่อ context = Hotfix → ข้าม Step 1–3 ทั้งหมด รัน unit tests ทันทีโดยไม่ต้องผ่าน test case manage/review cycle เพื่อความเร็ว

## Acceptance Criteria

- [ ] test cases สอดคล้องกับ code changes ล่าสุด (เพิ่ม/แก้/ลบตามที่เหมาะสม)
- [ ] test cases ผ่าน review จากผู้ใช้ (ถ้ามีการเปลี่ยนแปลง)
- [ ] test suite รันผ่านทั้งหมด
- [ ] ไม่มี test ที่ถูก skip โดยไม่มีเหตุผล

## Test Types

| Type | Test Cases File | เมื่อไหร่ | ทำอะไร |
|------|-----------------|----------|--------|
| `unit` | `test-cases/unit.md` | หลัง coding, ก่อน review | ตรวจ function/module level |
| `integration` | `test-cases/integration.md` | หลัง deploy staging | ตรวจ API/service interaction |
| `perf` | `test-cases/perf.md` | หลัง integration ผ่าน | ตรวจ response time, load |
| `e2e` | `test-cases/e2e.md` | หลัง perf ผ่าน | ตรวจ user flow end-to-end |
| `sanity` | `test-cases/sanity-prod.md` | หลัง deploy prod | ตรวจ critical paths บน prod |

> **Security:** ไม่ใช่ test type ของ `eng-test` — ใช้ `/eng-security` แยกต่างหากใน deploy pipeline
> `test-cases/security.md` เป็นของ `/eng-security` — ห้ามลบไฟล์นั้น

## Steps

### 0. Intake — ระบุ test type และ context

ถ้าไม่ระบุมาใน command → ถามก่อนทำสิ่งใด — ห้ามเดาเอง:

> "รัน test type ไหนครับ?"
> ① `unit`        — หลัง coding, ก่อน review
> ② `integration` — หลัง deploy staging
> ③ `perf`        — หลัง integration ผ่าน
> ④ `e2e`         — หลัง perf ผ่าน
> ⑤ `sanity`      — หลัง deploy prod

ระบุด้วยว่า context คืออะไร (Coding Loop / Deploy Pipeline / Hotfix / Post-deploy) เพื่อเลือก mode ที่ถูกต้อง

> ⚡ **Hotfix context:** ข้าม Step 1–3 ไปเลย → ไป Step 4 ทันที

---

### — PLAN —

### 1. อ่าน test cases ที่มีอยู่

อ่านไฟล์ test cases ของ type ที่ระบุ (เช่น `test-cases/unit.md`) และ code ที่เปลี่ยนแปลง

### 2. วิเคราะห์และเสนอ test case updates

ตรวจว่า test cases ยังครอบคลุม code changes หรือไม่ แล้วเสนอ:

- **สร้างใหม่** — ถ้ามี feature/behavior ใหม่ที่ยังไม่มี test cover
- **แก้ไข** — ถ้า behavior เปลี่ยน ทำให้ test เดิมไม่ตรง
- **ลบ** — ถ้า feature ถูกลบ ไม่มี code ให้ test แล้ว

ถ้าไม่มีอะไรต้องเปลี่ยน → ข้ามไป Step 4 ได้เลย

---

### — CONFIRM —

### 3. Review กับผู้ใช้ก่อนรัน

ถ้ามีการเปลี่ยนแปลง test cases → present ให้ผู้ใช้ review และ approve ก่อนเสมอ:

```markdown
## Test Cases Update

### Add
- <test case ใหม่ 1>: <อธิบายว่าทดสอบอะไร>

### Edit
- <test case เดิม>: <อธิบายว่าเปลี่ยนอะไร เพราะอะไร>

### Remove
- <test case ที่ลบ>: <อธิบายว่าลบเพราะอะไร>
```

- user ขอแก้ → กลับ Plan (Step 2) แก้ตาม feedback แล้วเสนอใหม่
- user approve → ไป Step 4

---

### — EXECUTE —

### 4. รัน test suite

รัน test ตาม project test runner (ดูใน CLAUDE.md ของ project)

### 5. จัดการผลลัพธ์

**ผ่านทั้งหมด:**
- รายงานผลด้วย Output Template ด้านล่าง
- ดู **Next** section เพื่อไป step ถัดไป

**ไม่ผ่าน:**
- ระบุ test ที่ fail + error message
- วิเคราะห์ root cause:
  - ถ้า code ผิด → route ตาม **Loop-back Routing** ด้านล่าง
  - ถ้า test case ผิด (test เขียนไม่ตรง behavior) → กลับ Plan (Step 2) แก้ test case แล้วรันใหม่

## Coverage Criteria (AI ต้องตรวจก่อนบอกว่า test cases ครบ)

- [ ] **Happy path** — input ปกติ ทำงานถูกต้อง
- [ ] **Edge cases** — ค่าขอบ (0, empty, null, max, min, ค่าซ้ำ)
- [ ] **Error cases** — input ผิด, ขาด permission, service ล่ม
- [ ] **Boundary values** — ค่าชายแดนของ range ที่รองรับ
- [ ] **Regression cases** — กรณีที่เคยพังมาก่อน (ถ้ามี)

## Test Case Review Checklist (QA ใช้ approve/reject สิ่งที่ AI เสนอ)

- [ ] test case ทดสอบ behavior เดียว ไม่ปนหลายเรื่อง?
- [ ] input + expected ระบุชัด ไม่คลุมเครือ? (ไม่ใช่ "ทำงานได้")
- [ ] priority ถูกต้อง? (0 = critical block release, 4 = cosmetic)
- [ ] ไม่ซ้ำกับ test case ที่มีอยู่แล้ว?
- [ ] อยู่ถูก test type? (unit ไม่ปนอยู่ใน integration)
- [ ] ไม่มี hardcoded credential / URL จริง?

## Priority-Based Execution

| Priority | ระดับ | กฎ |
|----------|-------|-----|
| **0** | Highest | ต้องผ่านทั้งหมดก่อนไป step ถัดไป — block release |
| **1** | High | ต้องผ่าน — แก้ใน sprint นี้ |
| **2** | Medium | ควรผ่าน — แก้ใน sprint นี้ถ้าทำได้ |
| **3** | Low | edge case ที่เกิดไม่บ่อย — แก้ sprint ถัดไป |
| **4** | Lowest | cosmetic — เก็บ backlog |

**กฎ:** Priority 0 ต้องผ่านหมดก่อนขยับ step ถัดไปได้ ถ้ามี Priority 0 fail → block ทันที

## Flaky Test Handling

ถ้า test ผ่านบ้างไม่ผ่านบ้าง:
1. หา root cause ก่อน (timing? race condition? test data ไม่ clean?)
2. แก้ที่ต้นเหตุ ไม่ใช่ retry loop
3. ห้าม skip / ห้าม mark `xfail` เพื่อหนีปัญหา
4. ถ้าแก้ไม่ได้ทันที → สร้าง ticket ระบุ root cause + workaround ชั่วคราว

## Output Template — Test Execution Report

AI ต้องสรุปผลรัน test ในรูปแบบนี้ทุกครั้ง:

```markdown
## Test Execution Report

**Type:** unit | integration | perf | e2e | sanity
**Date:** <วันที่รัน>
**Scope:** <อธิบาย code changes ที่ test ครอบคลุม>

### Results

| Status | Count |
|--------|-------|
| ✅ Passed | X |
| ❌ Failed | X |
| ⏭ Skipped (มีเหตุผล) | X |

### Failed Tests (ถ้ามี)

| # | Test Case | Error | Root Cause | Action |
|---|-----------|-------|-----------|--------|
| 1 | <ชื่อ test> | <error message> | code ผิด / test ผิด | → /eng-code / แก้ test |

### Test Cases Changed (ถ้ามี)

| Action | Test Case | เหตุผล |
|--------|-----------|--------|
| Add | <ชื่อ> | <ทำไมเพิ่ม> |
| Edit | <ชื่อ> | <ทำไมแก้> |
| Remove | <ชื่อ> | <ทำไมลบ> |

### Verdict

**<PASS / FAIL>** — <สรุป 1 บรรทัด>
```

## Test Data Management

- ใช้ test account / test data ที่ระบุใน CLAUDE.md ของ project เท่านั้น
- ห้ามใช้ production data สำหรับ test
- clean up test data หลังรัน — ไม่ทิ้ง orphan records ใน staging
- ถ้า test ต้องการ seed data → ระบุไว้ใน "How to Run" ของแต่ละ test-cases file

## Re-run Policy (เมื่อ fix code แล้วต้องรันอะไรใหม่)

| สถานการณ์ | ต้องรันใหม่ |
|----------|-----------|
| unit fail → fix code | unit เท่านั้น |
| integration fail → fix code | unit + integration |
| perf fail → fix code/config | perf เท่านั้น (ถ้าไม่แก้ logic) |
| e2e fail → fix code | unit + integration + e2e |
| sanity fail → rollback | ดู rollback plan (`.claude/skills/eng-deploy/rollback-template.md`) |

**หลักการ:** ถ้า fix กระทบ logic → รันตั้งแต่ unit ขึ้นมา ถ้า fix แค่ config/threshold → รันเฉพาะ type ที่ fail

> **Security re-run:** ดู Re-run Policy ใน `/eng-security` skill

## Loop-back Routing (เมื่อ test fail)

| Test Type | Context | สิ่งที่ต้องทำ |
|-----------|---------|--------------|
| `unit` | Coding Loop | → `/eng-code` (normal) แก้ code → รัน unit ใหม่ |
| `unit` | Hotfix | → `/eng-code` **(expedited)** แก้ code → รัน unit ใหม่ |
| `integration` | Deploy Pipeline | → `/eng-code` แก้ code → re-deploy staging (`/eng-deploy`) → รัน integration ใหม่ |
| `perf` | Deploy Pipeline | → `/eng-code` แก้ code/config → re-deploy staging → รัน perf ใหม่ |
| `e2e` | Deploy Pipeline | → `/eng-code` แก้ code → re-deploy staging → รัน e2e ใหม่ |
| `sanity` | Post-deploy | → critical issue → วนกลับ `/eng-hotfix` |

## Do Not

- ❌ skip test ที่ fail โดยไม่มีเหตุผล
- ❌ comment out test แทนที่จะแก้
- ❌ ปรับ threshold / assertion ให้หลวมขึ้นเพื่อให้ผ่าน
- ❌ mark test เป็น `xfail` / `skip` เพื่อหนีปัญหา
- ❌ ถาม user ว่า "deploy prod?" — decision นั้นเป็นของ `/eng-deploy` ไม่ใช่ `eng-test`

## Next

> **หมายเหตุ:** ชื่อ skill commands ด้านล่างเป็นค่า default ของ template — ปรับตาม project ถ้าใช้ชื่อต่างกัน

| Test Type | Context | Next Step |
|-----------|---------|-----------|
| **unit** | Coding Loop | → `/eng-review` |
| **unit** | Hotfix | → `/eng-review` **(expedited)** |
| **integration** | Deploy Pipeline | → `/eng-security` |
| **perf** | Deploy Pipeline | → `/eng-test e2e` |
| **e2e** | Deploy Pipeline | → ส่งต่อ deploy pipeline (`/eng-deploy` จะถามผู้ใช้ว่าพร้อม deploy production หรือไม่) |
| **sanity** | Post-deploy | → post-deploy monitoring → ✅ done |
