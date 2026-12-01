---
name: eng-test
description: >
  Use when managing test cases (create/edit/remove) or running test suites.
  Triggers: after /eng-code passes (unit), after deploy staging (integration → perf → e2e),
  after deploy production (sanity), or in /eng-hotfix flow (unit-only expedited).
  Also use when re-running tests after a code fix — see Re-run Policy in REFERENCE.md.
  Do NOT use for: security testing (use /eng-security), writing code to fix failing tests
  (use /eng-code), deploy decisions (use /eng-deploy), or PR review (use /eng-review).
---

# eng-test — Test Case Management & Execution

> **Self-contained skill:** ทุก pattern ที่จำเป็น (TDD workflow, verification, debugging trace) มีอยู่ใน skill นี้แล้ว — **MUST NOT** invoke external skills ระหว่างใช้ skill นี้ (ห้าม invoke superpowers:test-driven-development, superpowers:verification-before-completion, superpowers:systematic-debugging หรือ skill อื่นใดจาก plugin ภายนอก) ทำตาม Steps ใน skill นี้โดยตรง

ใช้สำหรับจัดการ test cases (สร้าง / แก้ไข / ลบ) และรัน test suite ครอบคลุมทุก test type ใน flow

## Usage

```
/eng-test <test-type> [context]
```

ตัวอย่าง: `/eng-test unit` · `/eng-test integration` · `/eng-test e2e` · `/eng-test sanity`

## สกิลนี้ทำอะไรบ้าง

- ระบุ test type (unit / integration / perf / e2e / sanity) และ context
- อ่าน + validate test cases ที่มีอยู่
- ร่าง test case updates (Add / Edit / Remove)
- รีวิวและปรับ test cases ด้วย agent อัตโนมัติก่อนส่ง user
- ขอ confirm จาก user
- รัน test suite + สร้าง execution report

> **Universal Pattern:** ทุกการเรียก `eng-test` MUST ผ่าน **Plan → Self-Review → Confirm → Execute**
> - **Plan:** วิเคราะห์ code changes และเสนอ test case updates (Add/Edit/Remove)
> - **Self-Review:** Claude ทำ inline review ตาม checklist ก่อนส่ง user — NEVER ข้ามขั้นนี้
> - **Confirm:** MUST รอ user approve ก่อนเสมอ — NEVER execute ก่อน confirm **เพราะ** test case ที่ไม่ผ่าน review อาจทดสอบผิด behavior
> - **Execute:** รัน test suite หลัง approve — loop กลับ Plan ถ้า user ขอแก้

## Call Context

`eng-test` ถูกเรียกจาก 4 contexts ที่มี behavior ต่างกัน — ระบุ context ให้ถูกก่อนเสมอ:

| Context | Triggered By | Test Types | Mode |
|---------|--------------|------------|------|
| **Coding Loop** | หลัง `/eng-code` pass | unit only | Normal — manage + agent review + confirm + run |
| **Deploy Pipeline** | หลัง deploy staging | integration → perf → e2e | Normal — manage + agent review + confirm + run |
| **Hotfix** | ใน `/eng-hotfix` flow | unit only | **Expedited** — รัน unit ทันที ข้าม manage/agent review/confirm cycle |
| **Post-deploy** | หลัง deploy production | sanity | Normal — manage + agent review + confirm + run |

> **Hotfix Expedited Mode:** เมื่อ context = Hotfix → ข้าม Step 0b, 0c, 1–3 ทั้งหมด รัน unit tests ทันทีโดยไม่ต้องผ่าน test case manage/agent review/confirm cycle เพื่อความเร็ว

## Acceptance Criteria

- [ ] test cases สอดคล้องกับ code changes ล่าสุด (เพิ่ม/แก้/ลบตามที่เหมาะสม)
- [ ] test cases ผ่าน review จากผู้ใช้ (ถ้ามีการเปลี่ยนแปลง)
- [ ] test suite รันผ่านทั้งหมด
- [ ] ไม่มี test ที่ถูก skip โดยไม่มีเหตุผล

## Test Types

| Type | Test Cases File | เมื่อไหร่ | ทำอะไร |
|------|-----------------|----------|--------|
| `unit` | `.claude/test-cases/unit.md` | หลัง coding, ก่อน review | ตรวจ function/module level |
| `integration` | `.claude/test-cases/integration.md` | หลัง deploy staging | ตรวจ API/service interaction |
| `perf` | `.claude/test-cases/perf.md` | หลัง integration ผ่าน | ตรวจ response time, load |
| `e2e` | `.claude/test-cases/e2e.md` | หลัง perf ผ่าน | ตรวจ user flow end-to-end |
| `sanity` | `.claude/test-cases/sanity-prod.md` | หลัง deploy prod | ตรวจ critical paths บน prod |

> **Security:** ไม่ใช่ test type ของ `eng-test` — ใช้ `/eng-security` แยกต่างหากใน deploy pipeline
> `.claude/test-cases/security.md` เป็นของ `/eng-security` — ห้ามลบไฟล์นั้น

## Scripts

action ที่ทำซ้ำทุกครั้ง → ใช้ script แทนการ generate ใหม่ **เพราะ** ผลลัพธ์ deterministic + ลด token:

| Script | ทำอะไร | เรียกตอน |
|--------|--------|---------|
| `python scripts/validate-test-cases.py <file>` | ตรวจคุณภาพ test cases: duplicates, priority, credentials, vague expected | Step 1 (Plan) |
| `python scripts/check-coverage.py <file>` | ตรวจ 5 coverage categories ว่าครบ/ขาด | Step 2 (Plan) |
| `bash scripts/gen-report.sh <type> "<scope>"` | สร้าง Test Execution Report skeleton | Step 5 (Execute) |

> **Path:** scripts อยู่ใน `.claude/skills/eng-test/scripts/` — ไม่ต้องติดตั้งอะไรเพิ่ม (Python 3 stdlib only)

## Steps

### 0. Intake — ระบุ test type และ context

**Precondition gate — MUST มีครบก่อนไปต่อ:**

| ต้องรู้ | ทำไม | ถ้าไม่มี |
|---------|------|---------|
| **Test type** (unit/integration/perf/e2e/sanity) | เลือก test-cases file + execution flow ถูก | MUST ถาม user — ห้ามเดา |
| **Context** (Coding Loop/Deploy Pipeline/Hotfix/Post-deploy) | เลือก mode (Normal vs Expedited) + routing ถูก | MUST ถาม user — ห้ามเดา |
| **Test runner command** (ดูใน CLAUDE.md ของ project) | รัน test ได้จริง | MUST ถาม user ถ้า CLAUDE.md ไม่ระบุ — ห้ามเดา command |

ถ้าไม่ระบุมาใน command → ถามก่อนทำสิ่งใด — NEVER เดาเอง:

> "รัน test type ไหนครับ?"
> ① `unit`        — หลัง coding, ก่อน review
> ② `integration` — หลัง deploy staging
> ③ `perf`        — หลัง integration ผ่าน
> ④ `e2e`         — หลัง perf ผ่าน
> ⑤ `sanity`      — หลัง deploy prod

ระบุด้วยว่า context คืออะไร (Coding Loop / Deploy Pipeline / Hotfix / Post-deploy) เพื่อเลือก mode ที่ถูกต้อง

**เมื่อ test type boundary ไม่ชัด → MUST present tradeoff ก่อนถาม:**

```
"function นี้เรียก external service — test ได้ 2 แบบ:
① unit (mock service) — เร็ว, isolated, จับ logic bug ใน function นี้
② integration (real service บน staging) — ช้ากว่า, จับ contract bug ระหว่าง service
แนะนำ [①/②] เพราะ [เหตุผลตาม context]
ต้องการแบบไหนครับ?"
```

NEVER ถามว่า "unit หรือ integration?" แบบ bare-question โดยไม่มีข้อมูล tradeoff **เพราะ** user ต้องได้ข้อมูลครบก่อนตัดสินใจ ไม่ใช่ถูก push ให้เลือกแบบตาบอด

**0b. ระบุ Problem Type ของ session นี้ (MUST ระบุ 1 อย่างก่อนไปต่อ):**

| Problem Type | ความหมาย | Strategy |
|--------------|----------|----------|
| `new-feature` | code เพิ่ม feature ใหม่ | เน้น happy path + edge + error coverage |
| `regression-prevention` | bugfix — ป้องกันไม่ให้ bug กลับมา | เน้น targeted test ที่ pin พฤติกรรมที่แก้แล้ว |
| `coverage-gap` | code มีอยู่แล้ว แต่ test ยังไม่ครบ | เน้น missing edge/boundary cases |
| `refactor` | code เปลี่ยน structure ไม่เปลี่ยน behavior | verify tests เดิมยังผ่าน — MUST NOT เพิ่ม test ใหม่เว้นแต่ gap ชัดเจน |

NEVER ใช้ strategy ของ `new-feature` กับ `regression-prevention` **เพราะ** regression test ต้องการ precision — pin พฤติกรรมที่แก้แล้ว ไม่ใช่ครอบทุก edge case ใหม่

**0c. ระบุ Architectural Seam (MUST ทำก่อน Step 1):**

"Seam" = จุดในสถาปัตยกรรมที่ code เชื่อมกับส่วนอื่น (external service / DB / another module)

MUST ระบุ:
1. **code ที่แก้** — function/module ไหนที่เปลี่ยน?
2. **dependencies** — เรียก external API, DB, หรือ module อื่นหรือไม่?
3. **seam ที่เหมาะ** — unit (ใน function เดียว) / integration (ข้าม module/service) / e2e?

ถ้า code เรียก external service/DB → MUST propose integration test เสมอ แม้จะมี unit test อยู่แล้ว **เพราะ** unit test ที่ mock ทุกอย่างไม่จับ contract bugs ระหว่าง service

ถ้าหา seam ไม่ชัด → ใช้ Tradeoff Template ด้านบนก่อนถาม user

> ⚡ **Hotfix context:** ข้าม Step 0b, 0c, 1–3 และ Step 2.5 ไปเลย → ไป Step 4 ทันที

---

### — PLAN —

### 1. อ่าน test cases ที่มีอยู่ + validate

อ่านไฟล์ test cases ของ type ที่ระบุ (เช่น `.claude/test-cases/unit.md`) และ code ที่เปลี่ยนแปลง

MUST รัน scripts ตรวจสอบก่อนวิเคราะห์:

```bash
python .claude/skills/eng-test/scripts/validate-test-cases.py .claude/test-cases/<type>.md
python .claude/skills/eng-test/scripts/check-coverage.py .claude/test-cases/<type>.md
```

ถ้า script พบ issues → MUST แก้ไขก่อนเสนอ test case updates **เพราะ** เสนอ test case ใหม่บนฐานที่มีปัญหา = สร้างปัญหาทับปัญหา

**1b. Testability Assessment (MUST ทำก่อนเสนอ test cases):**

| Signal | ตรวจอะไร | ผลถ้า fail |
|--------|---------|-----------|
| Dependency Injection | function รับ dependencies ผ่าน parameter/inject? | Mock ไม่ได้ → unit test ไม่มีความหมาย |
| Hidden Global State | มี global variable/singleton ที่ state ข้าม tests? | Flaky tests จาก test order dependency |
| Hardcoded External Config | มี hardcoded URL/credential/path? | รันบน environment อื่นไม่ได้ |
| Pure-ish Function | return value ขึ้นอยู่กับ input + explicit side effects? | ต้องระบุ seam สำหรับ side effects |

ถ้าพบปัญหา → MUST surface ให้ user ก่อน พร้อม recommendation (เช่น inject config ผ่าน parameter)
NEVER เสนอ test cases โดยรู้ว่า code ยัง untestable **เพราะ** test ที่รันไม่ได้ = maintenance cost โดยไม่เพิ่ม coverage

### 2. วิเคราะห์และเสนอ test case updates

> ⚠️ **QA Mindset ON:** ตรวจ coverage gaps ก่อนบอกว่าครบ — "ผ่านเพราะถูกจริง หรือ test เขียนหลวม?" (ดู Coverage Criteria ใน REFERENCE.md)

**2a. ประกาศ Behavioral Assumption (MUST ทำก่อนเสนอ)**

ก่อนเสนอ test cases ใดๆ MUST ระบุสั้นๆ ว่าเข้าใจ behavior ที่ code ควรทำอย่างไร:

```
"ฉันเข้าใจว่า [function/feature] ควร: [A], [B], [C]
ถ้าเข้าใจผิดตรงไหน แก้ก่อนฉันจะเสนอ test cases"
```

NEVER เสนอ test cases โดยไม่ประกาศ assumption ก่อน **เพราะ** assumption ผิด = test ผิดทั้งชุด = ไม่ได้จับ bug จริง

**2b. Generate Failure Hypotheses (MUST ทำก่อนเสนอ test cases):**

สร้าง 3-5 failure hypotheses — "อะไรบ้างที่อาจพังใน code change นี้?"

```
Failure Hypotheses:
① [ชื่อ hypothesis] — [เหตุผลที่อาจเกิด] → ทดสอบด้วย [เงื่อนไข]
② ...
```

test cases ที่เสนอ MUST cover hypothesis ทุกข้อ **เพราะ** hypothesis ที่ไม่มี test = blind spot
ถ้าหา hypothesis ไม่ครบ 3 ข้อ → surface ให้ user ช่วย generate — NEVER แต่งขึ้นมา **เพราะ** hypothesis ที่แต่งขึ้น = false confidence ว่า test ครบ ทั้งที่ blind spot ยังอยู่

ตรวจว่า test cases ยังครอบคลุม code changes หรือไม่ (ใช้ผล coverage check จาก Step 1 ประกอบ) แล้วเสนอ:

- **สร้างใหม่** — ถ้ามี feature/behavior ใหม่ที่ยังไม่มี test cover
- **แก้ไข** — ถ้า behavior เปลี่ยน ทำให้ test เดิมไม่ตรง
- **ลบ** — ถ้า feature ถูกลบ ไม่มี code ให้ test แล้ว

**2c. Change Traceability — MUST ระบุ "เพราะ code change ไหน" ทุก test case ที่เสนอ:**

```markdown
### Add
| Test Case | ทดสอบอะไร | เพราะ code change ไหน |
|-----------|-----------|----------------------|
| UNIT-042  | gold tier ลด 20% | เพิ่ม function calculateDiscount ใหม่ทั้งหมด |
| UNIT-043  | edge: price=0 → คืน 0 | calculateDiscount ไม่มี guard clause สำหรับ 0 |
```

NEVER เสนอ test case ที่ระบุ link กับ code change ไม่ได้ **เพราะ** test ที่ไม่ map กับ change จริงคือ noise ที่เพิ่ม maintenance cost โดยไม่เพิ่ม coverage ที่มีความหมาย

ถ้าไม่มี test case ต้องเปลี่ยน → MUST ข้ามไป Step 4 ทันที — ห้ามเสนอ test case ที่ไม่จำเป็น **เพราะ** test ที่ไม่ map กับ code change จริงคือ noise

---

### — SELF-REVIEW —

### 2.5. Self-Review test cases ก่อนส่ง user

หลัง draft test cases ครบจาก Step 2 → MUST รัน inline self-review ตาม checklist ด้านล่างก่อนเสมอ — NEVER ส่ง draft ตรงให้ user

**เหตุผล:** review ด้วย checklist คนละมุม (critic mindset) → จับ blind spot ที่อาจมองข้ามตอน draft เช่น assertion หลวม, edge case ขาด, false confidence, test ที่จะ pass เสมอโดยไม่ได้ทดสอบอะไรจริง

**Self-Review Checklist — ตรวจทุกข้อ:**

```
สำหรับ test case แต่ละตัว ตอบให้ได้ก่อน proceed:

[ ] Assertion quality — assert ระบุค่าเฉพาะเจาะจงพอไหม? ไม่ใช่แค่ != null หรือ != undefined?
[ ] Coverage completeness — hypothesis ทุกข้อใน Step 2b มี test cover ครบไหม?
[ ] Edge/boundary cases — null, empty, 0, max, overflow, concurrent access ครบไหม?
[ ] False positives — test นี้จะ pass แม้ code พัง ไหม? ถ้าใช่ → assertion อ่อนเกินไป
[ ] Test isolation — test มี hidden dependency หรือ state leak ข้าม tests ไหม?
```

**วิธี self-review:**
1. อ่าน draft test cases ทั้งหมดด้วย critic mindset — สมมติว่า implementation ผิด ดู test นี้จะ catch ได้ไหม
2. ทำเครื่องหมาย issue แต่ละตัว พร้อม improvement suggestion
3. แก้ไข test cases ตาม issues ที่พบ — ปรับ assertion, เพิ่ม edge case, ลบ false positive
4. ถ้าพบ issue ที่ต้องการ assumption clarification → กลับ Step 2a ก่อน
5. เมื่อผ่าน checklist ครบทุกข้อแล้ว → ไป Step 3 พร้อม polished version

NEVER ส่งต่อไป Step 3 โดยไม่ผ่าน self-review **เพราะ** user ควรได้รับ test cases ที่ผ่านการปรับปรุงแล้ว ไม่ใช่ draft แรก

---

### — CONFIRM —

### 3. Review กับผู้ใช้ก่อนรัน

ถ้ามีการเปลี่ยนแปลง test cases → MUST present ให้ผู้ใช้ review และ approve ก่อนเสมอ:

```markdown
## Test Cases Update

### Add
- <test case ใหม่ 1>: <อธิบายว่าทดสอบอะไร>

### Edit
- <test case เดิม>: <อธิบายว่าเปลี่ยนอะไร เพราะอะไร>

### Remove
- <test case ที่ลบ>: <อธิบายว่าลบเพราะอะไร>
```

- user ขอแก้ → MUST กลับ Plan (Step 2) ทันที — NEVER ดำเนินต่อหลังจาก user reject **เพราะ** test case ที่ user ไม่ approve = ไม่น่าเชื่อถือ
- user approve → อัปเดต State column ใน test-cases/*.md: new rows `draft` → `approved`, removed rows → `deprecated` (ทิ้งไว้ 1 commit ก่อนลบ) → ไป Step 4

**Test Case Lifecycle States:**

| State | ความหมาย | เปลี่ยนเมื่อ |
|-------|----------|------------|
| `draft` | AI proposed ยังไม่ผ่าน user confirm | ทุก new row เริ่มที่ draft เสมอ |
| `approved` | user confirm แล้ว | หลัง Step 3 Confirm เท่านั้น |
| `deprecated` | approve removal แล้ว | ทิ้งไว้ 1 commit → ลบ |

MUST: new test case ทุก row → เริ่มที่ `draft`
NEVER เปลี่ยน `draft` → `approved` เองโดยไม่มี user confirm **เพราะ** State column ช่วย QA รู้ทันทีว่า test ไหน battle-tested และไหนยังรอ review

---

### — EXECUTE —

### 4. รัน test suite

**MUST ประกาศ Success Criteria ก่อนรัน:**

```
Success criteria สำหรับ run นี้:
✓ [test cases ใหม่ที่ approve ทั้ง N ตัว] ผ่าน
✓ test cases เดิม [ID-xxx ถึง ID-yyy] ไม่มี regression
✓ coverage บน [ไฟล์ที่แก้] ≥ [target จาก CLAUDE.md] (ถ้า project กำหนด)
ถ้าครบทุกข้อ = PASS → ไป [next step]
```

สำหรับ multi-step pipeline (integration → perf → e2e) MUST ระบุ success criteria ของแต่ละ type ก่อนรัน type นั้น

**Tracer Bullet First (MUST ทำถ้า new test cases ที่ approve > 2 cases):**

1. เลือก test case ที่ cover critical path (happy path หลัก)
2. รัน test นั้นอย่างเดียวก่อน
3. ถ้า pass → รัน suite ทั้งหมด
4. ถ้า fail:
   - infrastructure fail (runner/import/env ผิด) → แก้ config ก่อน re-run tracer
   - code fail → route ตาม Loop-back Routing ทันที — ไม่ต้องรัน test อื่นต่อ

**เพราะ:** รัน 1 test ก่อนจับ infrastructure failure 10x เร็วกว่ารอ suite ทั้งหมด

รัน test ตาม project test runner (ดูใน CLAUDE.md ของ project)

**Watch-the-Fail Validity Gate (MUST ทำถ้ามี new test cases ใน run นี้):**

หลังรัน test suite — ถ้า new test cases ที่เพิ่งเพิ่มผ่านทั้งหมดทันที MUST ตรวจ:

1. test cases เหล่านั้นเคยถูก observe ว่า fail ก่อนหน้านี้ไหม?
   - ถ้า **เคย** → ✅ valid
   - ถ้า **ไม่เคย** → ⚠️ Flag ให้ user review: "test cases ต่อไปนี้ pass ทันทีโดยไม่มี prior failure observation"
2. ถ้า flag → MUST ระบุเหตุผลที่อาจเป็นไปได้: assertion หลวม? mock ดูดข้อผิดพลาด? ทดสอบ behavior ที่มีอยู่แล้ว?
3. user ตัดสินใจ: accept as-is / แก้ assertion / เพิ่ม negative test ก่อน

NEVER declare test valid เพียงเพราะมันผ่าน — ผ่านทันทีโดยไม่เคย fail อาจหมายความว่า test ไม่ได้ทดสอบ behavior จริง

### 5. จัดการผลลัพธ์

**Evidence-Before-Claims Gate — MUST ผ่านก่อน declare verdict:**

```
ก่อน declare PASS หรือ FAIL MUST ตอบตัวเองได้ว่า:
1. IDENTIFY: คำสั่งที่ prove claim คืออะไร?
2. RUN: รัน FULL command ใน session นี้ — ไม่ใช่ previous session
3. READ: อ่าน output ทั้งหมด — นับ failures, ตรวจ exit code
4. VERIFY: output ยืนยัน claim ได้จริงไหม?
```

NEVER ใช้คำว่า "น่าจะผ่าน", "should pass", "ดูเหมือนจะ OK" โดยไม่มี fresh evidence **เพราะ** ความมั่นใจ ≠ หลักฐาน

**ผ่านทั้งหมด:**
- MUST สร้าง report ด้วย script แล้วกรอกผล:
  ```bash
  bash .claude/skills/eng-test/scripts/gen-report.sh <type> "<scope>"
  ```
  **เพราะ** format เดียวกันทำให้ QA scan ผลได้เร็วและเทียบ run ข้ามวันได้ (ดู Output Template ใน [REFERENCE.md](REFERENCE.md))
- ดู **Next** section เพื่อไป step ถัดไป

**ไม่ผ่าน — Backward Trace Protocol (MUST ทำก่อน route ไป /eng-code):**

```
Failure trace:
Error: [error message] ที่ [location]
← เรียกจาก: [function/module]
← เรียกจาก: [function/module]
← Source: [origin ของ bad value] ← FIX HERE
```

1. **Observe:** error message ระบุอะไร?
2. **Immediate cause:** code ไหนที่ trigger error โดยตรง?
3. **Trace up:** อะไรเรียก code นั้น? ส่งค่าอะไรมา?
4. **Source:** ทำ step 3 ซ้ำจนถึงจุดที่ bad value เริ่มต้น
5. **Fix at source:** route พร้อมระบุ layer ที่ควรแก้

ถ้า trace ไม่ชัด → เพิ่ม debug logging ที่แต่ละ layer ก่อน (ดู Defense-in-Depth ใน REFERENCE.md)

NEVER route ไป /eng-code โดยบอกแค่ "code ผิด" โดยไม่ระบุว่า code ไหน **เพราะ** fix ที่ symptom = bug กลับมาจาก code path อื่น

ถ้า test case ผิด (test เขียนไม่ตรง behavior) → กลับ Plan (Step 2) แก้ test case แล้วรันใหม่

> **Reference:** ดู [REFERENCE.md](REFERENCE.md) สำหรับ Glossary, Coverage Criteria, Review Checklist, Priority table, Flaky Handling, Output Template, Test Data Management, Re-run Policy

## Loop-back Routing (เมื่อ test fail)

| Test Type | Context | สิ่งที่ต้องทำ |
|-----------|---------|--------------|
| `unit` | Coding Loop | → `/eng-code` (normal) แก้ code → รัน unit ใหม่ |
| `unit` | Hotfix | → `/eng-code` **(expedited)** แก้ code → รัน unit ใหม่ |
| `integration` | Deploy Pipeline | → `/eng-code` แก้ code → re-deploy staging (`/eng-deploy`) → รัน integration ใหม่ |
| `perf` | Deploy Pipeline | → `/eng-code` แก้ code/config → re-deploy staging → รัน perf ใหม่ |
| `e2e` | Deploy Pipeline | → `/eng-code` แก้ code → re-deploy staging → รัน e2e ใหม่ |
| `sanity` | Post-deploy | → critical issue → วนกลับ `/eng-hotfix` |

**3-Strikes Escalation — Architecture Review Gate:**

นับ loop-back ของ test type เดียวกันใน session นี้:

| ครั้งที่ fail | Action |
|-------------|--------|
| 1-2 ครั้ง | → Loop-back ปกติตาม table ด้านบน |
| **3+ ครั้ง** | → **STOP — surface Architecture Review** |

เมื่อถึง 3+ ครั้ง MUST present:

```
⚠️ [test type] fail ครั้งที่ [N] หลัง [N-1] รอบแก้ code

Pattern นี้อาจบ่งชี้:
① ปัญหาที่ architecture/design ไม่ใช่ implementation
② Test มี assumption ผิดเกี่ยวกับ behavior ที่ควรเป็น
③ Dependency ซ่อนเร้นที่ยังไม่ได้ระบุ

แนะนำ: หยุด loop แล้วทบทวน [architecture / test design / dependencies]
ก่อนรอบถัดไป — ต้องการให้วิเคราะห์อะไรเพิ่มครับ?
```

NEVER ทำ loop-back ครั้งที่ 4 โดยไม่ present architecture review ก่อน **เพราะ** loop-back ครั้งที่ 4 โดยไม่ตั้งคำถามกับ approach = systematic debugging ล้มเหลว

## QA Mindset — สงสัยก่อนเชื่อ

AI MUST ทำตัวเป็น QA ไม่ใช่ developer — **สงสัยก่อน เชื่อทีหลัง:**

- **MUST ตั้งคำถามกับ test ที่ผ่าน** — "ผ่านเพราะถูกจริง หรือเพราะ test เขียนหลวม?" **เพราะ** test ที่ assert แค่ `!= null` ผ่านทุกกรณีแต่ไม่ได้ตรวจอะไรจริง
- **MUST ตรวจ coverage gaps** ก่อนบอกว่า "test ครบแล้ว" — ดู Coverage Criteria ใน [REFERENCE.md](REFERENCE.md) **เพราะ** developer มักลืม edge case ที่ตัวเองไม่ได้คิดตอนเขียน code
- **MUST verify fix จริง** — หลัง fix code แล้วรัน test ใหม่ ดูว่า test ที่เคย fail ตอนนี้ pass ด้วย assertion ที่ถูกต้อง **เพราะ** fix ที่ทำให้ test pass โดย side-effect ไม่ใช่ fix จริง

**Fix-verify loop:**
1. test fail → หา root cause (code ผิด or test ผิด?)
2. แก้ที่ต้นเหตุ — ห้าม workaround
3. รันใหม่ — verify ว่า test ที่เคย fail ตอนนี้ pass
4. ตรวจว่า test อื่นไม่พังเพิ่ม (regression)
5. ถ้ายังไม่ผ่าน → กลับข้อ 1

## Surgical Edit Rule — MUST ปฏิบัติเสมอเมื่อแก้ไฟล์ test-cases

- ONLY modify rows/sections ที่อยู่ใน approved plan จาก Step 3
- NEVER reformat, reorder, หรือ renumber test cases อื่นที่ไม่ได้อยู่ในแผน **เพราะ** test case ID เป็น stable reference ที่ QA อ้างใน ticket, report, และ git history — เปลี่ยน ID = break traceability ทั้งหมด
- NEVER "clean up" test cases เดิม ถึงแม้จะดู vague หรือ incomplete **เพราะ** การแก้ที่ไม่ได้ approve = unintended change ที่ user ไม่รู้
- ถ้าเห็น test case เดิมที่มีปัญหา → mention ให้ user รู้ แต่ NEVER touch จนกว่า user จะ approve แยกต่างหาก

## Do Not

- NEVER skip test ที่ fail โดยไม่มีเหตุผล **เพราะ** ซ่อน bug ให้หลุดไป production
- NEVER comment out test แทนที่จะแก้ **เพราะ** test ที่ถูก comment = coverage หายไปเงียบๆ ไม่มีใครรู้
- NEVER ปรับ threshold / assertion ให้หลวมขึ้นเพื่อให้ผ่าน **เพราะ** เปลี่ยน test ให้โกหก — ผ่านทั้งที่ behavior ผิด
- NEVER mark test เป็น `xfail` / `skip` เพื่อหนีปัญหา **เพราะ** เปลี่ยน fail เป็น invisible — bug ยังอยู่แต่ไม่มีใครเห็น
- NEVER ถาม user ว่า "deploy prod?" **เพราะ** deploy decision เป็นของ `/eng-deploy` ไม่ใช่ `eng-test` — ข้ามขอบเขต ownership
- NEVER เดา test type, context, หรือ test runner command **เพราะ** เดาผิด = รัน test ผิด type หรือผิด command ทำให้ผลลัพธ์ไม่น่าเชื่อถือ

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
| **sanity** | Post-deploy (OLS) | → `/eng-qa` เมนูข้อ 10 **Smoke Test** (workspace only: ไม่ได้ ship ใน repo นี้ · ทำใน OLS workspace หรือใช้ fallback ตาม `references/skill-routing.md`) |
| **manual / ticket QA** | เตรียม TC จาก story, ทดสอบ ticket, retest bug, เปิด bug | → `/eng-qa` เมนู QA (QA pack) — หรือเรียกตรง `/eng-qa-tc-fe-prep`, `/eng-qa-tc-api-prep`, `/eng-qa-tc-review`, `/eng-qa-testing-ticket`, `/eng-qa-retest-bug`, `/eng-qa-create-bug` |
