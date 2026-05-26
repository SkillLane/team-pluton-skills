# eng-test — Reference

> Detail sections แยกจาก SKILL.md — Claude โหลดเฉพาะเมื่อต้องใช้

## Glossary — Testing Terms (shared vocabulary)

> ถ้า user ใช้คำต่างจากนี้ MUST clarify ก่อน — clarity > brevity ในการสื่อสาร testing intent

| คำ | ความหมายใน eng-test context |
|----|----------------------------|
| **Seam** | จุดในสถาปัตยกรรมที่ test สามารถ intercept เพื่อ isolate หรือ observe behavior |
| **Boundary** | input value ที่อยู่ที่ขอบของ valid range (0, max, null, empty string) |
| **Edge case** | scenario ที่เกิดน้อยแต่มี risk สูงถ้า handle ผิด |
| **Coverage** | % ของ *behaviors* ที่มี test cover — ไม่ใช่ line coverage |
| **Flaky test** | test ที่ผล pass/fail ไม่ stable ข้าม run (race condition, global state, time dependency) |
| **Regression** | bug ที่เคยแก้แล้วกลับมาใหม่เพราะ code change อื่น |
| **Tracer bullet** | test 1 ตัวที่ cover critical path เพื่อ validate environment/setup ก่อน expand suite |
| **Draft test** | test case ที่ AI propose แต่ยังไม่ผ่าน user approve (State = draft) |

## Coverage Criteria

AI MUST ตรวจก่อนบอกว่า test cases ครบ — ถ้าขาดข้อใดข้อหนึ่ง MUST เสนอ test case เพิ่ม:

- [ ] **Happy path** — input ปกติ ทำงานถูกต้อง
- [ ] **Edge cases** — ค่าขอบ (0, empty, null, max, min, ค่าซ้ำ)
- [ ] **Error cases** — input ผิด, ขาด permission, service ล่ม
- [ ] **Boundary values** — ค่าชายแดนของ range ที่รองรับ
- [ ] **Regression cases** — กรณีที่เคยพังมาก่อน (ถ้ามี)

## Test Case Review Checklist

QA ใช้ approve/reject สิ่งที่ AI เสนอ — MUST ผ่านทุกข้อก่อน approve:

- [ ] test case ทดสอบ behavior เดียว ไม่ปนหลายเรื่อง?
- [ ] input + expected ระบุชัด ไม่คลุมเครือ? (ไม่ใช่ "ทำงานได้")
- [ ] priority ถูกต้อง? (0 = critical block release, 4 = cosmetic)
- [ ] ไม่ซ้ำกับ test case ที่มีอยู่แล้ว?
- [ ] อยู่ถูก test type? (unit ไม่ปนอยู่ใน integration)
- [ ] ไม่มี hardcoded credential / URL จริง?

## Priority-Based Execution

| Priority | ระดับ | กฎ |
|----------|-------|-----|
| **0** | Highest | MUST ผ่านทั้งหมดก่อนไป step ถัดไป — block release |
| **1** | High | MUST ผ่าน — แก้ใน sprint นี้ |
| **2** | Medium | ควรผ่าน — แก้ใน sprint นี้ถ้าทำได้ |
| **3** | Low | edge case ที่เกิดไม่บ่อย — แก้ sprint ถัดไป |
| **4** | Lowest | cosmetic — เก็บ backlog |

**กฎ:** Priority 0 MUST ผ่านหมดก่อนขยับ step ถัดไปได้ ถ้ามี Priority 0 fail → block ทันที **เพราะ** Priority 0 คือ critical path ที่กระทบ user โดยตรง ปล่อยผ่าน = ship bug ไปหา production

## Flaky Test Handling

ถ้า test ผ่านบ้างไม่ผ่านบ้าง:

1. MUST หา root cause ก่อน (timing? race condition? test data ไม่ clean?) **เพราะ** flaky test ที่ไม่แก้ root cause จะทำให้ทีมเพิกเฉย test failure ทั้งหมดในระยะยาว
2. MUST แก้ที่ต้นเหตุ ไม่ใช่ retry loop **เพราะ** retry ซ่อนปัญหา ไม่ได้แก้
3. NEVER skip / NEVER mark `xfail` เพื่อหนีปัญหา **เพราะ** เปลี่ยน fail เป็น invisible — bug ยังอยู่แต่ไม่มีใครเห็น
4. ถ้าแก้ไม่ได้ทันที → MUST สร้าง ticket ระบุ root cause + workaround ชั่วคราว

## Output Template — Test Execution Report

AI MUST สรุปผลรัน test ในรูปแบบนี้ทุกครั้ง **เพราะ** format เดียวกันทำให้ QA scan ผลได้เร็วและเทียบ run ข้ามวันได้:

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

- MUST ใช้ test account / test data ที่ระบุใน CLAUDE.md ของ project เท่านั้น **เพราะ** ใช้ data อื่นอาจกระทบ production หรือ user จริง
- NEVER ใช้ production data สำหรับ test **เพราะ** ละเมิด data privacy + อาจแก้ไข data จริงโดยไม่ตั้งใจ
- MUST clean up test data หลังรัน — ไม่ทิ้ง orphan records ใน staging **เพราะ** orphan data ทำให้ test run ถัดไปไม่ clean
- ถ้า test ต้องการ seed data → MUST ระบุไว้ใน "How to Run" ของแต่ละ test-cases file

## Re-run Policy

เมื่อ fix code แล้วต้องรันอะไรใหม่:

| สถานการณ์ | ต้องรันใหม่ |
|----------|-----------|
| unit fail → fix code | unit เท่านั้น |
| integration fail → fix code | unit + integration |
| perf fail → fix code/config | perf เท่านั้น (ถ้าไม่แก้ logic) |
| e2e fail → fix code | unit + integration + e2e |
| sanity fail → rollback | ดู rollback plan (`.claude/skills/eng-deploy/rollback-template.md`) |

**หลักการ:** ถ้า fix กระทบ logic → MUST รันตั้งแต่ unit ขึ้นมา **เพราะ** logic change อาจ break test ที่เคย pass ก่อนหน้า ถ้า fix แค่ config/threshold → รันเฉพาะ type ที่ fail

> **Security re-run:** ดู Re-run Policy ใน `/eng-security` skill

## Worked Example — Unit Test Cycle (Coding Loop)

ตัวอย่างการใช้ `eng-test unit` ใน Coding Loop context แบบครบ cycle:

### สถานการณ์
Developer เพิ่ม function `calculateDiscount(price, tier)` ใน billing module — `/eng-code` pass แล้ว ต้องรัน unit test

### Step 0: Intake
```
User: /eng-test unit
AI: ✅ test type = unit, context = Coding Loop → Normal mode
    test runner = `npm test` (จาก CLAUDE.md)
```

### Step 1–2: Plan
AI อ่าน `.claude/test-cases/unit.md` + code changes แล้วเสนอ:

```markdown
## Test Cases Update

### Add
- UNIT-042: calculateDiscount — happy path tier "gold" ลด 20% จาก 1000 → expected 800
- UNIT-043: calculateDiscount — edge case price = 0 → expected 0
- UNIT-044: calculateDiscount — error case tier ไม่รู้จัก "diamond" → expected throw InvalidTierError
- UNIT-045: calculateDiscount — boundary value price = Number.MAX_SAFE_INTEGER → ไม่ overflow

### Edit
- (ไม่มี)

### Remove
- (ไม่มี)
```

### Step 3: Confirm
```
AI: approve test cases ด้านบนไหมครับ?
User: approve ✅
```
AI อัปเดต `.claude/test-cases/unit.md` ตาม

### Step 4–5: Execute
```
AI: รัน `npm test`...

## Test Execution Report

**Type:** unit
**Date:** 2026-05-26
**Scope:** billing module — calculateDiscount function

### Results

| Status | Count |
|--------|-------|
| ✅ Passed | 3 |
| ❌ Failed | 1 |
| ⏭ Skipped | 0 |

### Failed Tests

| # | Test Case | Error | Root Cause | Action |
|---|-----------|-------|-----------|--------|
| 1 | UNIT-045 | overflow → NaN | code ไม่ handle large number | → /eng-code แก้ code |

### Verdict

**FAIL** — UNIT-045 overflow ไม่ได้ handle → route กลับ /eng-code แก้ code แล้วรัน unit ใหม่
```

### Loop-back
AI route ไป `/eng-code` แก้ overflow bug → กลับมารัน `/eng-test unit` ใหม่ → ผ่านทั้ง 4 → **PASS** → Next: `/eng-review`
