# eng-test — Test Case Management & Execution

ใช้สำหรับจัดการ test cases (สร้าง / แก้ไข / ลบ) และรัน test suite ครอบคลุมทุก test type ใน flow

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
| `security` | `test-cases/security.md` | หลัง integration ผ่าน | ตรวจ OWASP top 10 |
| `perf` | `test-cases/perf.md` | หลัง security ผ่าน | ตรวจ response time, load |
| `e2e` | `test-cases/e2e.md` | หลัง perf ผ่าน | ตรวจ user flow end-to-end |
| `sanity` | `test-cases/sanity-prod.md` | หลัง deploy prod | ตรวจ critical paths บน prod |

## Steps

### 1. รับ test type และ context

ระบุว่ากำลังรัน test type ไหน และ code changes ที่เกี่ยวข้องคืออะไร

**ถ้า user ไม่ระบุ test type:** ถามก่อนทำสิ่งใด — ห้ามเดาเอง
> "ต้องการรัน test ประเภทไหนครับ? (unit / integration / security / perf / e2e / sanity)"

### 2. อ่าน test cases ที่มีอยู่

อ่านไฟล์ test cases ของ type ที่ระบุ (เช่น `test-cases/unit.md`) และ code ที่เปลี่ยนแปลง

### 3. จัดการ test cases

ตรวจว่า test cases ยังครอบคลุม code changes หรือไม่:

- **สร้างใหม่** — ถ้ามี feature/behavior ใหม่ที่ยังไม่มี test cover
- **แก้ไข** — ถ้า behavior เปลี่ยน ทำให้ test เดิมไม่ตรง
- **ลบ** — ถ้า feature ถูกลบ ไม่มี code ให้ test แล้ว

### 4. review กับผู้ใช้

ถ้ามีการเปลี่ยนแปลง test cases → present ให้ผู้ใช้ review ก่อนรัน:

```markdown
## Test Cases Update

### Add
- <test case ใหม่ 1>: <อธิบายว่าทดสอบอะไร>

### Edit
- <test case เดิม>: <อธิบายว่าเปลี่ยนอะไร เพราะอะไร>

### Remove
- <test case ที่ลบ>: <อธิบายว่าลบเพราะอะไร>
```

### 5. รัน test suite

รัน test ตาม project test runner (ดูใน CLAUDE.md ของ project)

### 6. จัดการผลลัพธ์

**ผ่านทั้งหมด:**
- รายงานผล → ไป step ถัดไปตาม flow

**ไม่ผ่าน:**
- ระบุ test ที่ fail + error message
- วิเคราะห์ root cause:
  - ถ้า code ผิด → route กลับ `/eng-code` พร้อมระบุจุดที่ต้องแก้
  - ถ้า test case ผิด (test เขียนไม่ตรง behavior) → แก้ test case แล้วรันใหม่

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

**Type:** unit | integration | security | perf | e2e | sanity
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
| security fail → fix code | unit + integration + security |
| perf fail → fix code/config | perf เท่านั้น (ถ้าไม่แก้ logic) |
| e2e fail → fix code | unit + integration + e2e |
| sanity fail → rollback | ดู rollback plan (`.claude/skills/eng-deploy/rollback-template.md`) |

**หลักการ:** ถ้า fix กระทบ logic → รันตั้งแต่ unit ขึ้นมา ถ้า fix แค่ config/threshold → รันเฉพาะ type ที่ fail

## Do Not

- ❌ skip test ที่ fail โดยไม่มีเหตุผล
- ❌ comment out test แทนที่จะแก้
- ❌ ปรับ threshold / assertion ให้หลวมขึ้นเพื่อให้ผ่าน
- ❌ mark test เป็น `xfail` / `skip` เพื่อหนีปัญหา

## Next

> **หมายเหตุ:** ชื่อ skill commands ด้านล่างเป็นค่า default ของ template — ปรับตาม project ถ้าใช้ชื่อต่างกัน

- **unit** ผ่าน → `/eng-review`
- **integration** ผ่าน → `/eng-security` (ใน deploy pipeline)
- **security** ผ่าน → `/eng-test perf`
- **perf** ผ่าน → `/eng-test e2e`
- **e2e** ผ่าน → ถามผู้ใช้ "deploy prod?"
- **sanity** ผ่าน → post-deploy monitoring → done
