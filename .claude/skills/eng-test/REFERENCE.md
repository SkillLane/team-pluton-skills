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
- [ ] priority ถูกต้อง? (P0 = critical block release, P4 = cosmetic)
- [ ] ไม่ซ้ำกับ test case ที่มีอยู่แล้ว?
- [ ] อยู่ถูก test type? (unit ไม่ปนอยู่ใน integration)
- [ ] ไม่มี hardcoded credential / URL จริง?

## Priority-Based Execution

| Priority | Level | Rule |
|----------|-------|------|
| **P0** | Critical | MUST all pass before advancing to next step — blocks release |
| **P1** | High | MUST pass — fix in this sprint |
| **P2** | Medium | Should pass — fix in this sprint if possible |
| **P3** | Low | Rare edge case — fix in next sprint |
| **P4** | Lowest | Cosmetic / no functional impact — add to backlog |

**กฎ:** P0 MUST ผ่านหมดก่อนขยับ step ถัดไปได้ ถ้ามี P0 fail → block ทันที **เพราะ** P0 คือ critical path ที่กระทบ user โดยตรง ปล่อยผ่าน = ship bug ไปหา production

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
| sanity fail → rollback | ดู rollback plan (`.claude/skills/eng-deploy/ROLLBACK_TEMPLATE.md`) |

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

---

## Anti-Rationalization Tables — Coverage & Test Decisions

> ถ้า AI หรือ user คิดแบบนี้ → STOP — rationalization กำลังเกิดขึ้น

### Coverage Cuts

| Excuse | Reality | Action |
|--------|---------|--------|
| "สั้นแค่นี้ไม่ต้องมี test" | code สั้น = ง่ายต่อ regression เช่นกัน — test 30 วินาที คุ้มกว่า debug 2 ชั่วโมง | เขียน test |
| "ฉัน manual test แล้ว" | manual ไม่มีหลักฐาน, รัน auto ไม่ได้เมื่อ code เปลี่ยน, ลืม edge case ได้ง่าย | เขียน automated test |
| "test เดิม cover อยู่แล้ว" | ต้องตรวจจริงว่า test เดิม assert behavior ใหม่นี้หรือไม่ — อย่าสมมติ | ตรวจ test เดิม + เพิ่มถ้าไม่ครบ |
| "เดี๋ยวค่อยเพิ่ม test ทีหลัง" | "ทีหลัง" ไม่เคยมา — tech debt สะสมและถูกลืม | เพิ่มตอนนี้ หรือสร้าง ticket ก่อน |
| "ไม่มีเวลา" | ไม่มีเวลา test = มีเวลา debug production ทีหลัง | เพิ่มอย่างน้อย P0 ก่อน |

### Test Skipping

| Excuse | Reality | Action |
|--------|---------|--------|
| "test นี้ fail แต่ไม่สำคัญ" | ถ้าไม่สำคัญ ทำไมมี test? ถ้าสำคัญ ต้องแก้ | แก้ root cause หรือลบ test พร้อมเหตุผล |
| "flaky test เกิดน้อย" | flaky test ทำให้ทีมเพิกเฉย failure ทั้งหมดในระยะยาว | หา root cause ทันที |
| "skip ไว้ก่อน เดี๋ยวแก้" | skip = invisible bug — ไม่มีใครเห็น ไม่มีใครแก้ | แก้ก่อน skip หรือสร้าง ticket ที่ระบุ owner + deadline |

### Assertion Weakening

| Excuse | Reality | Action |
|--------|---------|--------|
| "ลด threshold เพื่อให้ผ่าน" | threshold เดิมถูก — code หรือ config ที่ต้องแก้ ไม่ใช่ threshold | แก้ code/config |
| "แค่ check != null ก็พอ" | null check ≠ behavior test — ผ่านแม้ค่าผิดทั้งหมด | ระบุค่าที่คาดหวังให้เฉพาะเจาะจง |

---

## Testing Anti-Patterns — ห้ามทำ

> อ่านเมื่อ: เขียนหรือแก้ test, เพิ่ม mocks, หรือถูก tempt ให้เพิ่ม test-only methods ใน production code

### Anti-Pattern A: Testing Mock Behavior แทน Real Behavior

NEVER assert บน mock element โดยตรง **เพราะ** test ผ่านแม้ component จริงพัง — ทดสอบแค่ว่า mock ถูก inject ไม่ใช่ว่า behavior ถูก

**Gate ก่อนเขียน test:** "ฉันกำลังทดสอบ behavior ของ code จริง หรือแค่ว่า mock ถูก inject?"

### Anti-Pattern B: Incomplete Mocks

MUST ตรวจ real API/structure ก่อน mock **เพราะ** partial mock ซ่อน downstream failures — test ผ่านแต่ integration พัง

**Gate ก่อนสร้าง mock:** "ฉันรู้ว่า real structure มี field อะไรบ้าง? ครบทุก field ที่ code อาจใช้ไหม?"

### Anti-Pattern C: Test-Only Methods ใน Production Code

NEVER เพิ่ม method ใน production class เพื่อ test **เพราะ** ปนเปื้อน production API, อาจถูกเรียกโดยไม่ตั้งใจ

**Gate ก่อนเพิ่ม method:** "method นี้ถูกเรียกจาก production code หรือแค่ test?" → ถ้าแค่ test → ย้ายไป test utilities แทน

### Anti-Pattern D: Mocking โดยไม่เข้าใจ Dependencies

NEVER mock โดยไม่รู้ว่า real method มี side effects อะไร **เพราะ** mock อาจตัด side effect ที่ test ตั้งใจพึ่งพา

**Gate ก่อน mock:** "real method ทำอะไรบ้าง? test นี้พึ่งพา side effect ไหนของมัน?"

---

## Defense-in-Depth Coverage (Integration & E2E เท่านั้น)

สำหรับ test type `integration` และ `e2e` MUST ตรวจว่า coverage มีที่ **ทุก layer** ที่ data ผ่าน:

| Layer | ตรวจอะไร | ตัวอย่าง |
|-------|---------|---------|
| **Entry Point** | input validation ที่ API boundary | ส่ง empty/null input → ได้ error response ที่ถูก |
| **Business Logic** | rule/calculation ตรงกับ spec | discount calculation ตาม tier ถูกต้อง |
| **Data Layer** | ข้อมูลถูก persist/read ถูก | record ที่ save ≡ record ที่ query กลับมา |
| **External Service** | contract ระหว่าง service ตรง | response structure ตรงกับ consumer expects |

MUST: ถ้า system มี 4 layers → MUST มี test cover ≥ 3 layers **เพราะ** e2e test ผ่านไม่ได้พิสูจน์ว่าทุก layer ถูก — อาจมี layer หนึ่งที่ fail ซ่อนอยู่ใต้ retry logic

ถ้า coverage ไม่ครบทุก layer → MUST เสนอ test case เพิ่มก่อน flag ว่า coverage ครบ
