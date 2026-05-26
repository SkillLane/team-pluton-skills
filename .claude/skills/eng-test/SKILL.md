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

ใช้สำหรับจัดการ test cases (สร้าง / แก้ไข / ลบ) และรัน test suite ครอบคลุมทุก test type ใน flow

> **Universal Pattern:** ทุกการเรียก `eng-test` MUST ผ่าน **Plan → Confirm → Execute**
> - **Plan:** วิเคราะห์ code changes และเสนอ test case updates (Add/Edit/Remove)
> - **Confirm:** MUST รอ user approve ก่อนเสมอ — NEVER execute ก่อน confirm **เพราะ** test case ที่ไม่ผ่าน review อาจทดสอบผิด behavior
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

> ⚡ **Hotfix context:** ข้าม Step 1–3 ไปเลย → ไป Step 4 ทันที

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

### 2. วิเคราะห์และเสนอ test case updates

ตรวจว่า test cases ยังครอบคลุม code changes หรือไม่ (ใช้ผล coverage check จาก Step 1 ประกอบ) แล้วเสนอ:

- **สร้างใหม่** — ถ้ามี feature/behavior ใหม่ที่ยังไม่มี test cover
- **แก้ไข** — ถ้า behavior เปลี่ยน ทำให้ test เดิมไม่ตรง
- **ลบ** — ถ้า feature ถูกลบ ไม่มี code ให้ test แล้ว

ถ้าไม่มี test case ต้องเปลี่ยน → MUST ข้ามไป Step 4 ทันที — ห้ามเสนอ test case ที่ไม่จำเป็น **เพราะ** test ที่ไม่ map กับ code change จริงคือ noise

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
- user approve → ไป Step 4

---

### — EXECUTE —

### 4. รัน test suite

รัน test ตาม project test runner (ดูใน CLAUDE.md ของ project)

### 5. จัดการผลลัพธ์

**ผ่านทั้งหมด:**
- MUST สร้าง report ด้วย script แล้วกรอกผล:
  ```bash
  bash .claude/skills/eng-test/scripts/gen-report.sh <type> "<scope>"
  ```
  **เพราะ** format เดียวกันทำให้ QA scan ผลได้เร็วและเทียบ run ข้ามวันได้ (ดู Output Template ใน [REFERENCE.md](REFERENCE.md))
- ดู **Next** section เพื่อไป step ถัดไป

**ไม่ผ่าน:**
- ระบุ test ที่ fail + error message
- วิเคราะห์ root cause:
  - ถ้า code ผิด → route ตาม **Loop-back Routing** ด้านล่าง
  - ถ้า test case ผิด (test เขียนไม่ตรง behavior) → กลับ Plan (Step 2) แก้ test case แล้วรันใหม่

> **Reference:** ดู [REFERENCE.md](REFERENCE.md) สำหรับ Coverage Criteria, Review Checklist, Priority table, Flaky Handling, Output Template, Test Data Management, Re-run Policy

## Loop-back Routing (เมื่อ test fail)

| Test Type | Context | สิ่งที่ต้องทำ |
|-----------|---------|--------------|
| `unit` | Coding Loop | → `/eng-code` (normal) แก้ code → รัน unit ใหม่ |
| `unit` | Hotfix | → `/eng-code` **(expedited)** แก้ code → รัน unit ใหม่ |
| `integration` | Deploy Pipeline | → `/eng-code` แก้ code → re-deploy staging (`/eng-deploy`) → รัน integration ใหม่ |
| `perf` | Deploy Pipeline | → `/eng-code` แก้ code/config → re-deploy staging → รัน perf ใหม่ |
| `e2e` | Deploy Pipeline | → `/eng-code` แก้ code → re-deploy staging → รัน e2e ใหม่ |
| `sanity` | Post-deploy | → critical issue → วนกลับ `/eng-hotfix` |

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
