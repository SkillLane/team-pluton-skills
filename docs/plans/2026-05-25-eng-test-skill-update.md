# eng-test Skill Update — Plan

> Owner: @thitichaya · Updated: 2026-05-27 · Scope: ปรับ `eng-test` SKILL.md, REFERENCE.md, command file, และ scripts ให้สอดคล้องกับ AI Agent Flow workflow + claudeskill5rules บน team-pluton-skills

> [!IMPORTANT]
> **กฏ:** ทุกสิ่งที่ทำในแพลนนี้ต้องสอดคล้องกับสองเงื่อนไขนี้พร้อมกันเสมอ:
>
> **1. ขอบเขต workflow** — สอดคล้องกับความรับผิดชอบของ `eng-test` ใน [AI Agent Flow](../AI%20Agent%20Flow.md) เท่านั้น:
>
> | จุดเรียกใช้ | Test Type | Context |
> |------------|-----------|---------|
> | Coding Loop | unit | manage + run |
> | Deploy Pipeline | integration → perf → e2e | ตามลำดับ หลัง deploy staging |
> | Hotfix | unit only | expedited — ไม่ผ่าน manage cycle |
> | Post-deploy | sanity | หลัง deploy production |
>
> **2. ขอบเขต ownership** — แตะเฉพาะไฟล์ที่ QA รับผิดชอบตาม [CONTRIBUTING.md](../../CONTRIBUTING.md) เท่านั้น:
>
> | ไฟล์ที่แตะได้ | Owner |
> |--------------|-------|
> | `.claude/skills/eng-test/SKILL.md` | ✅ QA |
> | `.claude/skills/eng-test/REFERENCE.md` | ✅ QA |
> | `.claude/skills/eng-test/scripts/*` | ✅ QA |
> | `.claude/commands/eng-test.md` | ✅ QA |
>
> ห้ามแตะ: `eng-security`, `eng-deploy`, `eng-code`, `eng-review`, `eng-hotfix`, `eng-design` (Software Engineer), `pm-*` (Product), `flow-guide` (Team consensus)

---

## Implementation Progress

| No. | Phase | Status | PR/Commit |
| :---: | :--- | :---: | :--- |
| 1 | Universal Pattern (Plan → Confirm → Execute loop) | ✅ | <a href="https://github.com/SkillLane/team-pluton-skills/pull/4" target="_blank" rel="noopener noreferrer">#4 ↗</a> |
| 2 | Intake Question (ถ้าไม่ระบุ test type) | ✅ | <a href="https://github.com/SkillLane/team-pluton-skills/pull/4" target="_blank" rel="noopener noreferrer">#4 ↗</a> |
| 3 | Test Types & Security (ลบ security ออก, redirect → eng-security) | ✅ | <a href="https://github.com/SkillLane/team-pluton-skills/pull/4" target="_blank" rel="noopener noreferrer">#4 ↗</a> |
| 4 | Call Context & Hotfix Mode (4 modes) | ✅ | <a href="https://github.com/SkillLane/team-pluton-skills/pull/4" target="_blank" rel="noopener noreferrer">#4 ↗</a> |
| 5 | Loop-back Routing (ทุก test type + context) | ✅ | <a href="https://github.com/SkillLane/team-pluton-skills/pull/4" target="_blank" rel="noopener noreferrer">#4 ↗</a> |
| 6 | Self-review & Merge | ✅ | <a href="https://github.com/SkillLane/team-pluton-skills/commit/1c13b2d" target="_blank" rel="noopener noreferrer">1c13b2d ↗</a> |
| | **── Phase 2: claudeskill5rules alignment ──** | | |
| 7 | Frontmatter — trigger description + negative case (กฎ 1) | ✅ | <a href="https://github.com/SkillLane/team-pluton-skills/pull/6" target="_blank" rel="noopener noreferrer">#6 ↗</a> |
| 8 | Split SKILL.md — extract reference sections (กฎ 2) | ✅ | <a href="https://github.com/SkillLane/team-pluton-skills/pull/6" target="_blank" rel="noopener noreferrer">#6 ↗</a> |
| 9 | MUST/NEVER + reason — harden instructions + precondition gate (กฎ 3) | ✅ | <a href="https://github.com/SkillLane/team-pluton-skills/pull/6" target="_blank" rel="noopener noreferrer">#6 ↗</a> |
| 10 | Worked example — complete cycle demo (กฎ 2 checklist) | ✅ | <a href="https://github.com/SkillLane/team-pluton-skills/pull/6" target="_blank" rel="noopener noreferrer">#6 ↗</a> |
| 11 | QA / Bug hunt mindset — fix-verify loop (กฎ 5) | ✅ | <a href="https://github.com/SkillLane/team-pluton-skills/pull/6" target="_blank" rel="noopener noreferrer">#6 ↗</a> |
| 12 | Sync command file | ✅ | <a href="https://github.com/SkillLane/team-pluton-skills/pull/6" target="_blank" rel="noopener noreferrer">#6 ↗</a> |
| 13 | Final self-review against 5-rules checklist | ✅ | <a href="https://github.com/SkillLane/team-pluton-skills/pull/6" target="_blank" rel="noopener noreferrer">#6 ↗</a> |
| 14 | Scripts — validate, coverage check, report gen (กฎ 4) | ✅ | <a href="https://github.com/SkillLane/team-pluton-skills/pull/6" target="_blank" rel="noopener noreferrer">#6 ↗</a> |
| | **── Phase 3: Karpathy Guidelines alignment ──** | | |
| 15 | Behavioral Assumption Declaration — ประกาศ behavioral intent ก่อนเสนอ test cases | ⬜ | — |
| 16 | Change Traceability — เพิ่ม "เพราะ code change ไหน" ใน proposal table | ⬜ | — |
| 17 | Surgical Edit Rule — กฎห้ามแตะ test case rows นอกแผน | ⬜ | — |
| 18 | Success Criteria Declaration ก่อน Step 4 (Execute) | ⬜ | — |
| 19 | QA Mindset Reminder ที่ header ของ Step 2 | ⬜ | — |
| 20 | Tradeoff Surfacing Template ใน Step 0 เมื่อ boundary ไม่ชัด | ⬜ | — |
| | **── Phase 4: Matt Pocock Skills alignment ──** | | |
| 21 | Problem-Type Classification — classify session type ใน Step 0 | ⬜ | — |
| 22 | Seam Identification — ระบุ architectural seam ก่อน propose test cases | ⬜ | — |
| 23 | Failure Hypothesis Generation — สร้าง 3-5 failure hypotheses ก่อนออกแบบ tests | ⬜ | — |
| 24 | Tracer Bullet Protocol — รัน 1 critical-path test ก่อน expand full suite | ⬜ | — |
| 25 | Testability Assessment Gate — ตรวจ code testability ก่อน Step 1 | ⬜ | — |
| 26 | Test Case Lifecycle States — draft/approved/deprecated tracking ใน test-cases/*.md | ⬜ | — |
| 27 | Controlled Vocabulary Glossary — เพิ่ม Glossary section ใน REFERENCE.md | ⬜ | — |

> **Status legend:** ✅ Done · 🟡 In progress · ⬜ To Do · ❌ Failed · 🚫 Blocked
>
> **Updated:** 27/05/2026 (Bangkok)

**สถานะสรุป:** ✅ Phase 1 done (6/6) + Phase 2 done (8/8) — Phase 3 pending (0/6) — Phase 4 pending (0/7)

---

## Goal / Objectives

**Phase 1 (AI Agent Flow alignment):**
- ปรับ `eng-test` SKILL.md ให้มี Universal Pattern (Plan → Confirm → Execute) ตรงกับ AI Agent Flow workflow
- แก้ test types ให้ตรงกับ workflow — ลบ `security` ออก และระบุ ownership ให้ `/eng-security` ชัดเจน
- เพิ่ม call context awareness ครบ 4 modes (Coding Loop / Deploy Pipeline / Hotfix / Post-deploy)
- แก้ loop-back routing ให้ถูกต้องทุก test type และทุก context
- เพิ่ม intake question — ป้องกัน eng-test รันโดยไม่รู้ว่ากำลังรัน test type ไหน
- Sync `.claude/commands/eng-test.md` ให้ตรงกับ SKILL.md ที่แก้แล้ว

**Phase 2 (claudeskill5rules alignment):**
- Align frontmatter description ให้เป็น trigger + negative case (กฎ 1)
- แยก REFERENCE.md ออกจาก SKILL.md — ลด token load (กฎ 2)
- แปลงภาษาทั้งหมดเป็น MUST/NEVER + reason + precondition gate (กฎ 3)
- สร้าง 3 automation scripts: validate, coverage check, report gen (กฎ 4)
- เพิ่ม QA Mindset section + fix-verify loop (กฎ 5)
- เพิ่ม worked example — complete unit test cycle demo

> **Scope:** `.claude/skills/eng-test/` (SKILL.md, REFERENCE.md, scripts/) และ `.claude/commands/eng-test.md` — ไม่แตะ skill อื่น

---

## Gap Analysis

| # | Gap | รายละเอียด |
|---|-----|-----------|
| 1 | ไม่ follow Universal Pattern | SKILL.md ไม่มี Plan → Confirm → Execute loop ที่ workflow กำหนดให้ทุก step ต้องมี |
| 2 | `security` test type ซ้ำซ้อน | Workflow ใช้ `/eng-security` (skill แยก) ใน deploy pipeline แต่ SKILL.md ยังมี security เป็น test type ของตัวเอง — ต้องระบุว่า `test-cases/security.md` เป็นของ `/eng-security` ไม่ใช่ eng-test |
| 3 | ไม่มี call context awareness | `eng-test` ถูกเรียกจาก 4 จุด (Coding Loop / Deploy Pipeline / Hotfix / Post-deploy) แต่ SKILL.md ไม่แยก behavior ตาม context โดยเฉพาะ Hotfix expedited mode |
| 4 | Loop-back routing ผิดและไม่ครบ | (a) integration/perf/e2e fail → workflow กำหนดให้ loop กลับ Coding Loop แล้ว re-deploy staging แต่ SKILL.md แค่บอก route กลับ `/eng-code`; (b) e2e pass → SKILL.md ให้ eng-test ถาม "deploy prod?" แต่ workflow กำหนดให้ decision นี้อยู่ใน eng-deploy; (c) unit fail ใน Hotfix context → ต้องกลับ `/eng-code (expedited)` ไม่ใช่ normal mode |
| 5 | ไม่มี intake question | ถ้าผู้ใช้พิมพ์ `/eng-test` โดยไม่ระบุ test type → ควรถาม ไม่ใช่เดาหรือ error |
| 6 | Command file ไม่ sync | `.claude/commands/eng-test.md` ยังมี security ในตาราง test types และ "What AI Does" ไม่ตรงกับ modes ใหม่ |

---

## Phase Details

### Phase 1 — Universal Pattern

เพิ่ม Universal Pattern section ใน SKILL.md ให้ Steps ปฏิบัติตาม Plan → Confirm → Execute loop:

- **Plan:** เสนอ test cases ที่จะเพิ่ม/แก้/ลบ พร้อมเหตุผล
- **Confirm:** รอ user approve ก่อนเสมอ (ห้าม execute ก่อน confirm)
- **Execute:** รัน test suite หลัง approve
- Loop กลับ Plan ถ้า user ขอแก้

### Phase 2 — Intake Question

เพิ่ม intake question ที่ต้นของ Steps: ถ้าไม่ระบุ test type มา → ถามผู้ใช้ก่อนเสมอ:

```
"รัน test type ไหนครับ?"
① unit        — หลัง coding, ก่อน review
② integration — หลัง deploy staging
③ perf        — หลัง integration ผ่าน
④ e2e         — หลัง perf ผ่าน
⑤ sanity      — หลัง deploy prod
```

### Phase 3 — Test Types & Security

แก้ Test Types table:

- **ลบ** `security` ออกจาก test types ของ `eng-test`
- เพิ่ม note/redirect: "security ใช้ `/eng-security` (แยก skill) — `test-cases/security.md` เป็นของ `/eng-security` ไม่ใช่ eng-test ห้ามลบไฟล์นั้น"
- คง 5 types ที่เหลือ: unit / integration / perf / e2e / sanity

### Phase 4 — Call Context & Hotfix Mode

เพิ่ม **Call Context** section อธิบาย 4 modes ที่ `eng-test` ถูกเรียก:

| Context | Mode | Behavior |
|---------|------|----------|
| Coding Loop | Normal | unit only — manage + review + run |
| Deploy Pipeline | Normal | integration → perf → e2e ตามลำดับ |
| Hotfix | **Expedited** | unit only — ข้ามขั้น manage/review cycle เพื่อความเร็ว |
| Post-deploy | Normal | sanity — ตรวจ critical paths บน prod |

**Hotfix expedited mode:** เมื่อ context = Hotfix → รัน unit tests ทันทีโดยไม่ต้องผ่าน test case manage/review cycle ยาว

### Phase 5 — Loop-back Routing

แก้ "จัดการผลลัพธ์ / Next" section ให้ routing ตรงกับ workflow ครบทุก case:

**Unit fail (Coding Loop context):**
- → route กลับ `/eng-code` (normal)

**Unit fail (Hotfix context):**
- → route กลับ `/eng-code` **(expedited)**

**Integration / perf / e2e fail:**
- → route กลับ Coding Loop (`/eng-code`) แก้ code
- → re-deploy staging (ผ่าน `/eng-deploy`)
- → รัน test type นั้นใหม่

**e2e pass:**
- → รายงาน "e2e ผ่าน" แล้วส่งต่อ deploy pipeline
- ❌ **ห้าม** eng-test ถาม "deploy prod?" เอง — decision นั้นเป็นของ `eng-deploy`

**Sanity fail:**
- → critical issue → วนกลับ Hotfix flow

### Phase 6 — Self-review & Merge

- อ่านทบทวน SKILL.md ที่แก้แล้วทั้งไฟล์ตั้งแต่ต้นจนจบ
- ตรวจว่าครอบคลุมทุก gap ใน Gap Analysis ด้านบน
- Commit และ merge ไฟล์นี้ (plan doc) เข้า main ทันที
- เปิด PR สำหรับ SKILL.md ที่แก้แล้ว

---

## Phase 2 — claudeskill5rules Alignment

### Gap Analysis (5 กฎ)

> อ้างอิง: [docs/claudeskill5rules.md](../claudeskill5rules.md)

| กฎ | ชื่อ | สถานะปัจจุบัน | Gap |
|----|------|--------------|-----|
| 1 | Description = trigger instruction | มี description แต่ขาด edge case + negative case + proactive_triggers | ✅ **แก้แล้ว (Phase 7)** — frontmatter เป็น verb + scenario + edge (re-run) + negative (4 skills) |
| 2 | SKILL.md = สารบัญ, detail แยกไฟล์ | ทุกอย่างอยู่ใน SKILL.md เดียว (253 บรรทัด) ไม่มี reference file | ✅ **แก้แล้ว (Phase 8)** — แยก 7 sections ไป REFERENCE.md + worked example (Phase 10) |
| 3 | MUST/NEVER + เหตุผล | "Do Not" section มี ❌ แต่ไม่มีเหตุผล, ภาษาบางจุดยัง soft | ✅ **แก้แล้ว (Phase 9)** — MUST/NEVER + reason ทุกข้อ + precondition gate + soft language hardened |
| 4 | Scripts ฝังพร้อมรัน | ไม่มี `scripts/` เลย | ✅ **แก้แล้ว (Phase 14)** — สร้าง 3 scripts: `validate-test-cases.py`, `check-coverage.py`, `gen-report.sh` — Python 3 stdlib only |
| 5 | Bug hunt mindset / fix-verify loop | ไม่มี doubt instruction, ไม่มี fix-verify loop requirement, ไม่มี self-review before declaring pass | ✅ **แก้แล้ว (Phase 11)** — QA Mindset section + doubt instruction + 5-step fix-verify loop |
| — | Worked example (checklist ส่วนที่ 3) | ไม่มี worked example เลย | ✅ **แก้แล้ว (Phase 10)** — unit test cycle demo ครบ Step 0-5 + loop-back |

### Phase Details

#### Phase 7 — Frontmatter: trigger description + negative case (กฎ 1)

**ไฟล์:** `.claude/skills/eng-test/SKILL.md` — YAML frontmatter

**ปัจจุบัน:**
```yaml
---
name: eng-test
description: Use when running or managing test cases — unit after coding, integration/perf/e2e after deploy staging, sanity after deploy prod, or unit-only in hotfix context.
---
```

**เปลี่ยนเป็น:**
```yaml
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
```

**สูตร:** verb + scenario + edge case (re-run) + negative case (4 skills ที่ห้ามทับ)

---

#### Phase 8 — Split SKILL.md: extract reference sections (กฎ 2)

**ไฟล์:**
- แก้: `.claude/skills/eng-test/SKILL.md` — เหลือ overview + workflow + pointers
- สร้าง: `.claude/skills/eng-test/REFERENCE.md` — heavy detail sections

**ย้ายไป REFERENCE.md:**

| Section เดิมใน SKILL.md | เหตุผลที่ย้าย |
|-------------------------|--------------|
| Coverage Criteria (AI ต้องตรวจ...) | lookup table — ไม่ต้อง load ทุกครั้ง |
| Test Case Review Checklist (QA ใช้ approve/reject) | lookup table |
| Priority-Based Execution | lookup table |
| Flaky Test Handling | ใช้เฉพาะเมื่อเจอ flaky |
| Output Template — Test Execution Report | template — โหลดตอน execute เท่านั้น |
| Test Data Management | ใช้เฉพาะตอน setup |
| Re-run Policy | lookup table |

**SKILL.md เหลือ:**
- YAML frontmatter
- Overview (1-2 บรรทัด)
- Universal Pattern block
- Call Context table
- Intake question (Step 0)
- Steps 1-5 (workflow — Plan/Confirm/Execute)
- Loop-back Routing table
- Do Not section
- Next table
- Pointers → `REFERENCE.md`

**Pointer format ใน SKILL.md:**
```markdown
> 📋 ดู [REFERENCE.md](REFERENCE.md) สำหรับ: Coverage Criteria, Review Checklist, Priority table,
> Flaky Handling, Output Template, Test Data Management, Re-run Policy
```

---

#### Phase 9 — MUST/NEVER + reason + precondition gate (กฎ 3)

**ไฟล์:** `.claude/skills/eng-test/SKILL.md`

**9a. แปลง "Do Not" section → MUST/NEVER + reason:**

| เดิม | ใหม่ |
|------|------|
| ❌ skip test ที่ fail โดยไม่มีเหตุผล | **NEVER** skip test ที่ fail **เพราะ** test ที่ skip คือ test ที่ไม่เคยจับ bug — ถ้า fail แสดงว่า code หรือ test ผิดจริง ต้องหา root cause |
| ❌ comment out test แทนที่จะแก้ | **NEVER** comment out test **เพราะ** เปลี่ยน fail เป็น invisible — bug ยังอยู่แต่ไม่มีใครเห็น ให้แก้ test ให้ตรง behavior จริง หรือลบพร้อมเหตุผลใน PR |
| ❌ ปรับ threshold / assertion ให้หลวมขึ้นเพื่อให้ผ่าน | **NEVER** ลด threshold/assertion เพื่อให้ pass **เพราะ** เท่ากับซ่อน regression — ถ้า threshold เดิมผิดจริง ต้องมีเหตุผลและ user approve ก่อนเปลี่ยน |
| ❌ mark test เป็น xfail / skip เพื่อหนีปัญหา | **NEVER** mark xfail/skip เพื่อหนีปัญหา **เพราะ** สร้าง false sense of security — ให้สร้าง ticket ระบุ root cause แทน |
| ❌ ถาม user ว่า "deploy prod?" | **NEVER** ถาม "deploy prod?" **เพราะ** decision นั้นเป็นของ `/eng-deploy` ไม่ใช่ `eng-test` — ทำให้ boundary ระหว่าง skill ไม่ชัด |

**9b. เพิ่ม precondition gate (refusal pattern):**

```markdown
## Preconditions — MUST refuse ถ้าไม่ครบ

MUST refuse to proceed ถ้าข้อใดข้อหนึ่งไม่ผ่าน:

1. **ไม่รู้ test type** — ถ้า user ไม่ระบุและไม่ตอบ intake question → หยุด ห้ามเดา
2. **ไม่รู้ context** — ถ้าไม่ชัดว่ามาจาก Coding Loop / Deploy Pipeline / Hotfix / Post-deploy → ถามก่อน
3. **ไม่มี test runner config** — ถ้า project ไม่มี CLAUDE.md ที่ระบุ test runner → บอก user ว่าต้อง config ก่อน

NEVER guess test type หรือ context — ผิด test type = รัน test ผิดชุด = เสียเวลา + false confidence
```

**9c. แปลง soft language ที่เหลือ:**

| เดิม | ใหม่ |
|------|------|
| "ถ้าไม่มีอะไรต้องเปลี่ยน → ข้ามไป Step 4 ได้เลย" | "ถ้าไม่มี test case ต้องเปลี่ยน → **MUST** ข้ามไป Step 4 ทันที — ห้ามเสนอ test case ที่ไม่จำเป็น **เพราะ** test ที่ไม่ map กับ code change จริงคือ noise" |
| "user ขอแก้ → กลับ Plan (Step 2)" | "user ขอแก้ → **MUST** กลับ Plan (Step 2) ทันที — **NEVER** ดำเนินต่อหลังจาก user reject **เพราะ** ละเมิด Universal Pattern" |

---

#### Phase 10 — Worked example (กฎ 2 checklist)

**ไฟล์:** `.claude/skills/eng-test/REFERENCE.md` (ท้ายไฟล์)

เพิ่ม worked example แสดง complete cycle ของ eng-test unit mode:

```markdown
## Worked Example — Unit Test หลังเพิ่ม Login Feature

**Context:** Coding Loop / Mode: Normal / Test type: unit

### Step 0 — Intake
User: `/eng-test unit`
→ test type = unit, context = Coding Loop ✅

### Step 1 — อ่าน test cases
อ่าน `test-cases/unit.md` + ดู code changes (เพิ่ม `loginUser()` function)

### Step 2 — Plan: เสนอ test case updates
```
## Test Cases Update

### Add
- TC-U-012: loginUser() — valid credentials → return user object + token
- TC-U-013: loginUser() — wrong password → throw InvalidCredentialError
- TC-U-014: loginUser() — locked account → throw AccountLockedError

### Edit
(ไม่มี)

### Remove
(ไม่มี)
```

### Step 3 — Confirm
User: "approve" ✅

### Step 4 — Execute: รัน test suite
```
npm test -- --grep "loginUser"
✅ TC-U-012 PASS (45ms)
❌ TC-U-013 FAIL — expected InvalidCredentialError, got generic Error
✅ TC-U-014 PASS (12ms)
```

### Step 5 — จัดการผลลัพธ์
TC-U-013 fail → วิเคราะห์: code ไม่ throw error ที่ถูก type → root cause = code ผิด
→ route กลับ `/eng-code` (normal) พร้อมระบุ: "loginUser() ต้อง throw InvalidCredentialError แทน generic Error เมื่อ password ผิด"
```

---

#### Phase 11 — QA / Bug hunt mindset: fix-verify loop (กฎ 5)

**ไฟล์:** `.claude/skills/eng-test/SKILL.md` — เพิ่ม section ใหม่ก่อน "Do Not"

```markdown
## QA Mindset — Assume There Are Problems

> "ผล test ผ่านหมดไม่ได้แปลว่าไม่มี bug — แปลว่ายังไม่เจอ"

**Doubt instruction:** หลังรัน test suite ผ่านทั้งหมด MUST ตรวจสิ่งเหล่านี้ก่อนรายงาน PASS:

1. **Coverage check** — test cases ครอบ code changes จริงหรือไม่? (ดู Coverage Criteria ใน REFERENCE.md)
2. **False positive check** — มี test ที่ pass เพราะ assert ไม่เข้มพอหรือไม่?
3. **Missing edge case** — มี edge case ที่ยังไม่มี test cover หรือไม่?

**Fix-verify loop:** ถ้าพบปัญหาจาก 3 ข้อข้างบน:
- แก้ test case → รัน test ใหม่ → ตรวจซ้ำ
- NEVER declare PASS ก่อนทำ fix-verify อย่างน้อย 1 รอบ

**NEVER rubber-stamp** — ถ้า test ผ่านหมดแต่ coverage ไม่ครอบ code change → ต้องเสนอ test case เพิ่มก่อน
```

---

#### Phase 12 — Sync command file

**ไฟล์:** `.claude/commands/eng-test.md`

อัปเดต:
- **description** ใน "What AI Does" ให้ตรงกับ SKILL.md ใหม่
- เพิ่ม mention ว่ามี `REFERENCE.md` สำหรับ detail
- เพิ่ม "Preconditions" ที่ eng-test จะ refuse ถ้าไม่ครบ

---

#### Phase 13 — Final self-review against 5-rules checklist

ใช้ checklist จาก [claudeskill5rules.md ส่วนที่ 3](../claudeskill5rules.md) ตรวจทีละข้อ:

**Frontmatter:**
- [x] `description` เขียนเป็น trigger (verb + scenario + edge + negative case)
- [x] ไม่มี `proactive_triggers` (ข้ามได้ — eng-test ถูก invoke ผ่าน slash command เสมอ ไม่ใช่ auto-discover)

**โครงสร้างไฟล์:**
- [x] `SKILL.md` ไม่เกิน 500 บรรทัด — ถ้าเกิน split เพิ่ม
- [x] มี `REFERENCE.md` แยก detail ออก + มี pointer ใน SKILL.md
- [x] กฎ 4 (scripts) — มี 3 scripts: validate-test-cases.py, check-coverage.py, gen-report.sh
- [x] มี worked example อย่างน้อย 1 อันใน REFERENCE.md

**เนื้อหา:**
- [x] ภาษาเป็น MUST/NEVER + reason ทุกข้อ ไม่มี soft language
- [x] มี precondition gate — refuse ถ้า test type, context, หรือ test runner ไม่ระบุ
- [x] มี output flow ชัด (Output Template ใน REFERENCE.md)
- [x] มี QA section บังคับ fix-verify loop อย่างน้อย 1 รอบ

---

#### Phase 14 — Scripts: validate, coverage check, report gen (กฎ 4)

**ไฟล์:** `.claude/skills/eng-test/scripts/` (ใหม่)

**วิเคราะห์ repeated actions:**

| Action | ทำตอนไหน | ทำซ้ำทุกครั้ง? | Deterministic? |
|--------|---------|--------------|----------------|
| Validate test cases ตาม Review Checklist | Step 1 (Plan) | ✅ | ✅ pattern matching |
| Check 5 coverage criteria | Step 2 (Plan) | ✅ | ✅ keyword scan |
| Generate Test Execution Report | Step 5 (Execute) | ✅ | ✅ rigid template |

ทั้ง 3 actions ทำซ้ำ > 3 ครั้ง + ผลลัพธ์ deterministic → เขียนเป็น script ตามกฎ 4

**Scripts ที่สร้าง:**

| Script | ภาษา | ทำอะไร |
|--------|------|--------|
| `validate-test-cases.py` | Python 3 (stdlib only) | ตรวจ duplicates, priority 0-4, hardcoded credentials, vague expected |
| `check-coverage.py` | Python 3 (stdlib only) | ตรวจ 5 categories: happy/edge/error/boundary/regression |
| `gen-report.sh` | Bash | สร้าง Test Execution Report skeleton จาก type + scope |

**Integration กับ SKILL.md:**
- Step 1: MUST รัน validate + coverage ก่อนวิเคราะห์
- Step 5: MUST ใช้ gen-report สร้าง report skeleton

---

## Phase 3 — Karpathy Guidelines Alignment

> แรงบันดาลใจ: [andrej-karpathy-skills](https://github.com/multica-ai/andrej-karpathy-skills) — 4 หลักการลด LLM coding mistakes ที่ transplant เป็น "QA-flavored" version

### Gap Analysis (Karpathy 4 Rules → QA context)

| กฎ Karpathy | ชื่อ | Gap ใน eng-test ปัจจุบัน |
|-------------|------|--------------------------|
| 1 | Think Before Coding | AI ไม่ประกาศ behavioral assumption ก่อนเขียน test — อาจเขียน test ที่ assert behavior ผิดโดยไม่รู้ |
| 2 | Simplicity First | ไม่มีกลไก enforce "test ทุกตัวต้อง map กับ code change จริง" — AI อาจเสนอ test "nice to have" |
| 3 | Surgical Changes | ไม่มีกฎห้ามแตะ test case rows ที่ไม่ได้อยู่ในแผน — อาจ renumber/reformat โดยไม่ตั้งใจ |
| 4 | Goal-Driven Execution | Step 4 (Execute) ไม่มีการประกาศ success criteria ก่อนรัน — "ผ่าน" ไม่มีนิยามที่วัดได้ |

---

#### Phase 15 — Behavioral Assumption Declaration (กฎ 1: Think Before Testing)

**ไฟล์:** `.claude/skills/eng-test/SKILL.md` — เพิ่ม sub-step ใน Step 2 (Plan)

**ปัญหาที่แก้:** AI เห็น code change → เดา behavioral intent → เขียน test ที่ assert behavior ผิด → test ผ่าน (เพราะ test เองก็ใช้ค่าผิด) → bug หลุดไป production โดยไม่มีใครรู้

**สิ่งที่เพิ่ม — sub-step ก่อนเสนอ test cases ใน Step 2:**

```markdown
**2a. ประกาศ Behavioral Assumption (MUST ทำก่อนเสนอ)**

ก่อนเสนอ test cases ใดๆ MUST ระบุสั้นๆ ว่าเข้าใจ behavior ที่ code ควรทำอย่างไร:
"ฉันเข้าใจว่า [function/feature] ควร: [A], [B], [C]"

ถ้าเข้าใจผิด → user แก้ก่อน → AI ค่อยเสนอ test cases

NEVER เสนอ test cases โดยไม่ประกาศ assumption ก่อน **เพราะ** assumption ผิด = test ผิดทั้งชุด = ไม่ได้จับ bug จริง
```

**ตัวอย่าง (ดีกว่า):**
```
"ฉันเข้าใจว่า calculateDiscount(price, tier) ควร:
 - gold tier → ลด 20%, silver → ลด 10%
 - tier ไม่รู้จัก → throw InvalidTierError
 - price = 0 → คืน 0 (ไม่ error)
ถ้าเข้าใจผิดตรงไหน แก้ก่อนฉันจะเสนอ test cases"
```

---

#### Phase 16 — Change Traceability (กฎ 2: Simplicity First → Only Test What Changed)

**ไฟล์:** `.claude/skills/eng-test/SKILL.md` — ปรับ proposal format ใน Step 2

**ปัญหาที่แก้:** บรรทัด "ห้ามเสนอ test case ที่ไม่จำเป็น" มีอยู่แล้วแต่ไม่มีกลไก enforce — AI ยังเสนอ test "nice to have" ที่ดูสมเหตุสมผล surface แต่ไม่ได้ map กับ code change จริง

**สิ่งที่เพิ่ม — ปรับ Add table format:**

```markdown
### Add
| Test Case | ทดสอบอะไร | เพราะ code change ไหน |
|-----------|-----------|----------------------|
| UNIT-042  | gold tier ลด 20% | เพิ่ม function calculateDiscount ใหม่ทั้งหมด |
| UNIT-043  | edge: price=0 → คืน 0 | calculateDiscount ไม่มี guard clause สำหรับ 0 |
```

**กฎที่เพิ่มใน Step 2:**
```
MUST ระบุ "เพราะ code change ไหน" ทุก test case ที่เสนอ
NEVER เสนอ test case ที่ระบุ link กับ code change ไม่ได้ **เพราะ** test ที่ไม่ map กับ change จริงคือ noise ที่เพิ่ม maintenance cost โดยไม่เพิ่ม coverage ที่มีความหมาย
```

---

#### Phase 17 — Surgical Edit Rule (กฎ 3: Surgical Changes)

**ไฟล์:** `.claude/skills/eng-test/SKILL.md` — เพิ่ม rule ใน Step 3 (Confirm) และ Step 4 (Execute)

**ปัญหาที่แก้:** เมื่อ write ลง `.claude/test-cases/*.md` ไม่มีกฎห้าม AI แตะ rows อื่น — อาจ renumber test cases ทั้งหมด, reformat table, หรือ "clean up" test ที่ดู vague ได้โดยไม่ตั้งใจ ซึ่ง break traceability ที่ QA อ้างอิงใน ticket

**สิ่งที่เพิ่ม — Surgical Edit Rule section:**

```markdown
## Surgical Edit Rule — MUST ปฏิบัติเสมอเมื่อแก้ไฟล์ test-cases

- ONLY modify rows/sections ที่อยู่ใน approved plan จาก Step 3
- NEVER reformat, reorder, หรือ renumber test cases อื่นที่ไม่ได้อยู่ในแผน **เพราะ** test case ID เป็น stable reference ที่ QA อ้างใน ticket, report, และ git history — เปลี่ยน ID = break traceability ทั้งหมด
- NEVER "clean up" test cases เดิม ถึงแม้จะดู vague หรือ incomplete **เพราะ** การแก้ที่ไม่ได้ approve = unintended change ที่ user ไม่รู้
- ถ้าเห็น test case เดิมที่มีปัญหา → mention ให้ user รู้ แต่ NEVER touch จนกว่า user จะ approve แยกต่างหาก
```

---

#### Phase 18 — Success Criteria Declaration ก่อน Step 4 (กฎ 4: Goal-Driven Execution)

**ไฟล์:** `.claude/skills/eng-test/SKILL.md` — เพิ่ม declaration block ต้น Step 4

**ปัญหาที่แก้:** Step 4 บอกแค่ "รัน test ตาม project test runner" — ไม่มีการประกาศว่า "ผ่าน" หมายความว่าอะไร ทำให้ AI อาจรายงาน PASS ทั้งที่ coverage ต่ำกว่า target หรือมี regression ในโมดูลอื่น

**สิ่งที่เพิ่ม — declaration block ก่อนรัน:**

```markdown
### 4. รัน test suite

**MUST ประกาศ Success Criteria ก่อนรัน:**
```
Success criteria สำหรับ run นี้:
✓ [test cases ใหม่ที่ approve ทั้ง N ตัว] ผ่าน
✓ test cases เดิม [ID-xxx ถึง ID-yyy] ไม่มี regression
✓ coverage บน [ไฟล์ที่แก้] ≥ [target จาก CLAUDE.md] (ถ้า project กำหนด)
ถ้าครบทุกข้อ = PASS → ไป [next step]
```

สำหรับ multi-step pipeline (integration → perf → e2e) MUST ระบุครบทุก type:
```
1. integration → verify: [condition ที่วัดได้]
2. perf → verify: [condition ที่วัดได้]
3. e2e → verify: [condition ที่วัดได้]
```
```

---

#### Phase 19 — QA Mindset Reminder ที่ Step 2 Header

**ไฟล์:** `.claude/skills/eng-test/SKILL.md` — เพิ่ม 2 บรรทัดที่ header ของ Step 2

**ปัญหาที่แก้:** QA Mindset section อยู่ท้าย SKILL.md — แต่ mindset "สงสัยก่อนเชื่อ" ควรมีผลตั้งแต่ Step 2 (Plan) ไม่ใช่แค่ตอน verify ผล

**สิ่งที่เพิ่ม — reminder line ที่ต้น Step 2:**

```markdown
### 2. วิเคราะห์และเสนอ test case updates

> ⚠️ **QA Mindset ON:** ตรวจ coverage gaps ก่อนบอกว่าครบ — "ผ่านเพราะถูกจริง หรือ test เขียนหลวม?" (ดู Coverage Criteria ใน REFERENCE.md)
```

---

#### Phase 20 — Tradeoff Surfacing Template ใน Step 0

**ไฟล์:** `.claude/skills/eng-test/SKILL.md` — เพิ่ม template ใน Step 0 (Intake)

**ปัญหาที่แก้:** Step 0 บอก "NEVER เดา test type" แต่ไม่มี template สำหรับกรณีที่ boundary ของ test type ไม่ชัด — AI อาจ paralyzed หรือถามแบบไม่มีข้อมูลให้ user ตัดสินใจ

**สิ่งที่เพิ่ม — tradeoff surfacing template:**

```markdown
**เมื่อ test type boundary ไม่ชัด → MUST present tradeoff ก่อนถาม:**

"function นี้เรียก external service — test ได้ 2 แบบ:
① unit (mock service) — เร็ว, isolated, จับ logic bug ใน function นี้
② integration (real service บน staging) — ช้ากว่า, จับ contract bug ระหว่าง service
แนะนำ [①/②] เพราะ [เหตุผลตาม context]
ต้องการแบบไหนครับ?"

NEVER ถามว่า "unit หรือ integration?" แบบ bare-question โดยไม่มีข้อมูล tradeoff **เพราะ** user ต้องได้ข้อมูลครบก่อนตัดสินใจ ไม่ใช่ถูก push ให้เลือกแบบตาบอด
```

---

## Success Criteria

**Phase 3 (Karpathy Guidelines alignment):**
- [ ] Step 2 มี Behavioral Assumption Declaration sub-step — AI ประกาศ behavioral intent ก่อนเสนอ test ทุกครั้ง
- [ ] Add proposal table มีคอลัมน์ "เพราะ code change ไหน" — enforce change traceability
- [ ] มี Surgical Edit Rule section — ห้ามแตะ rows นอกแผน พร้อมเหตุผล (break traceability)
- [ ] Step 4 มี Success Criteria declaration block — ประกาศ "ผ่าน" หมายความว่าอะไรก่อนรันทุกครั้ง
- [ ] Step 2 header มี QA Mindset reminder — mindset active ตั้งแต่ Plan ไม่ใช่แค่ Execute
- [ ] Step 0 มี Tradeoff Surfacing template — present tradeoff ก่อนถาม ไม่ใช่ bare-question

**Phase 4 (Matt Pocock Skills alignment):**
- [ ] Step 0 มี Problem-Type Classification — AI ระบุ session type (new-feature/regression-prevention/coverage-gap/refactor) ก่อนเสมอ
- [ ] Step 0 มี Seam Identification — ระบุ architectural seam และ dependency ก่อน propose tests
- [ ] Step 1 มี Testability Assessment — surface untestable code ก่อนเสนอ test cases
- [ ] Step 2 มี Failure Hypothesis Generation — สร้าง 3-5 failure hypotheses ก่อน propose tests
- [ ] Step 4 มี Tracer Bullet Protocol — รัน 1 critical-path test ก่อน suite ถ้า > 2 new cases
- [ ] test-cases/*.md schema มีคอลัมน์ State (draft/approved/deprecated) + SKILL.md บังคับ lifecycle
- [ ] REFERENCE.md มี Glossary section ที่ head ของไฟล์ — define 8 คำหลัก

**Phase 1 (AI Agent Flow alignment):**
- [x] SKILL.md มี Plan → Confirm → Execute structure ที่ชัดเจน ตรงกับ Universal Pattern ของ workflow
- [x] ไม่มี case ที่ `eng-test` ทำงานโดยไม่รู้ว่ากำลังรัน test type ไหน
- [x] Test types ตรงกับ workflow — ไม่มี overlap กับ `/eng-security` และ ownership ของ `test-cases/security.md` ชัดเจน
- [x] SKILL.md แยก behavior ตาม context ได้ถูกต้อง — Hotfix ไม่ช้าเพราะ manage cycle
- [x] Loop-back routing ถูกต้องครบทุก test type และ context — ไม่มีการ route ผิด step หรือ overlap กับ `eng-deploy`
- [x] Plan doc อยู่ใน main, SKILL.md merged via PR #4

**Phase 2 (claudeskill5rules alignment):**
- [x] Frontmatter description เป็น trigger: verb + scenario + edge + negative case (กฎ 1)
- [x] SKILL.md เป็นสารบัญ, detail อยู่ใน REFERENCE.md (กฎ 2)
- [x] ทุกคำสั่งเป็น MUST/NEVER + reason, ไม่มี soft language (กฎ 3)
- [x] มี precondition gate: refuse ถ้า test type / context / test runner ไม่ระบุ (กฎ 3)
- [x] มี worked example อย่างน้อย 1 complete cycle (กฎ 2 checklist)
- [x] มี QA section: doubt instruction + fix-verify loop ≥ 1 รอบ (กฎ 5)
- [x] Command file sync กับ SKILL.md ใหม่
- [x] ผ่าน checklist จาก claudeskill5rules.md ส่วนที่ 3 ครบทุกข้อ

---

## Phase 4 — Matt Pocock Skills Alignment

> แรงบันดาลใจ: [mattpocock/skills](https://github.com/mattpocock/skills) — แนวคิด skill design ที่เน้น problem-centric architecture, seam-based testing, controlled vocabulary, tracer bullet workflows, และ hypothesis-driven test design

### Gap Analysis (Matt Pocock Patterns → QA context)

| Pattern ของ Pocock | ชื่อ | Gap ใน eng-test ปัจจุบัน |
|--------------------|------|--------------------------|
| Problem-Centric Architecture | ระบุ problem type ของ session | Step 0 ถาม test type แต่ไม่ classify "ประเภทปัญหา" — AI ใช้ approach เดียวกันไม่ว่าจะเป็น regression prevention หรือ new feature |
| Seam-Based Testing | ระบุ architectural seam ก่อน propose | Step 2 propose test cases โดยไม่ระบุ layer ที่เหมาะ — อาจเสนอ unit test สำหรับสิ่งที่ควรเป็น integration test |
| Tracer Bullets | 1 test ก่อน ครบทีหลัง | ไม่มี protocol "รัน 1 critical-path test ก่อน" — เสี่ยงเขียน suite ทั้งหมดแล้วพบว่า runner/environment ผิดตั้งแต่ต้น |
| Hypothesis-Driven Design | คิด failure modes ก่อนออกแบบ tests | มี behavioral assumption (item 15) แต่ไม่มี explicit step generate failure hypotheses — test อาจครอบ happy path แต่ miss failure modes ที่ไม่ชัดเจน |
| Testability Assessment | ตรวจ testability ก่อนเขียน test | Step 1 validate test-cases/*.md แต่ไม่ตรวจว่า code ที่จะ test มี proper seams/DI หรือไม่ — อาจเสนอ test ที่รันไม่ได้จริง |
| Lifecycle States | track state ของ test cases | test-cases/*.md ไม่มี state — ไม่รู้ว่า test ไหน AI-proposed ยัง draft หรือผ่าน approve แล้ว |
| Controlled Vocabulary | glossary เดียวกัน | REFERENCE.md มี lookup tables แต่ไม่มี Glossary — AI กับ user อาจใช้คำ "seam", "boundary", "coverage" ต่างความหมาย |

---

### Phase Details

#### Phase 21 — Problem-Type Classification ใน Step 0

**ไฟล์:** `.claude/skills/eng-test/SKILL.md` — เพิ่ม classification block ใน Step 0

**ปัญหาที่แก้:** Step 0 ถาม test type (unit/integration/…) แต่ไม่ classify ว่า session นี้แก้ปัญหาประเภทไหน — ทำให้ AI ใช้ depth และ strategy เดียวกันไม่ว่าจะเป็น "เพิ่ม feature ใหม่" หรือ "ป้องกัน regression จาก bugfix"

**สิ่งที่เพิ่ม — Problem-Type block ใน Step 0:**

```markdown
**0b. ระบุ Problem Type ของ session นี้ (MUST ระบุ 1 อย่างก่อนไปต่อ):**

| Problem Type | ความหมาย | Strategy |
|--------------|----------|----------|
| `new-feature` | code เพิ่ม feature ใหม่ | เน้น happy path + edge + error coverage |
| `regression-prevention` | bugfix — ป้องกันไม่ให้ bug กลับมา | เน้น targeted test ที่ pin พฤติกรรมที่แก้แล้ว |
| `coverage-gap` | code มีอยู่แล้ว แต่ test ยังไม่ครบ | เน้น missing edge/boundary cases |
| `refactor` | code เปลี่ยน structure ไม่เปลี่ยน behavior | verify tests เดิมยังผ่าน — MUST NOT เพิ่ม test ใหม่เว้นแต่ gap ชัดเจน |

NEVER ใช้ strategy ของ `new-feature` กับ `regression-prevention` **เพราะ** regression test ต้องการ precision — pin พฤติกรรมที่แก้แล้ว ไม่ใช่ครอบทุก edge case ใหม่
```

---

#### Phase 22 — Seam Identification ใน Step 0

**ไฟล์:** `.claude/skills/eng-test/SKILL.md` — เพิ่ม seam identification block ใน Step 0

**ปัญหาที่แก้:** AI เสนอ test ที่ level ผิด — เช่น เสนอ unit test สำหรับ logic ที่ขึ้นอยู่กับ external service ซึ่งควรเป็น integration test ทำให้ test ผ่านใน isolation แต่จับ contract bug ไม่ได้

**สิ่งที่เพิ่ม — Seam block ใน Step 0 (ทำหลัง 0b):**

```markdown
**0c. ระบุ Architectural Seam (MUST ทำก่อน Step 1):**

"Seam" = จุดในสถาปัตยกรรมที่ code เชื่อมกับส่วนอื่น (external service / DB / another module)

MUST ระบุ:
1. **code ที่แก้** — function/module ไหนที่เปลี่ยน?
2. **dependencies** — เรียก external API, DB, หรือ module อื่นหรือไม่?
3. **seam ที่เหมาะ** — unit (ใน function เดียว) / integration (ข้าม module/service) / e2e?

ถ้า code เรียก external service/DB → MUST propose integration test เสมอ แม้จะมี unit test อยู่แล้ว
**เพราะ** unit test ที่ mock ทุกอย่างไม่จับ contract bugs ระหว่าง service

ถ้าหา seam ไม่ชัด → ใช้ Tradeoff Template จาก Phase 20 ก่อนถาม user
```

---

#### Phase 23 — Failure Hypothesis Generation ใน Step 2

**ไฟล์:** `.claude/skills/eng-test/SKILL.md` — เพิ่ม sub-step ใน Step 2 (Plan)

**ปัญหาที่แก้:** item 15 (Behavioral Assumption) ให้ AI ประกาศว่าเข้าใจ *พฤติกรรมที่ถูกต้อง* — แต่ไม่มี step คิดว่า "อะไรน่าจะพัง" — ทำให้ test เน้น happy path แต่ miss failure modes ที่ไม่ชัดเจน

**ความแตกต่างจาก item 15:**
- **Item 15:** "ฉันเข้าใจว่า code ควร *ทำ* อะไร" (correct behavior)
- **Item 23:** "ฉันคิดว่า code อาจ *พัง* เพราะอะไร" (failure modes)

**สิ่งที่เพิ่ม — sub-step 2b ใน Step 2 (ทำหลัง behavioral assumption):**

```markdown
**2b. Generate Failure Hypotheses (MUST ทำก่อนเสนอ test cases):**

สร้าง 3-5 failure hypotheses — "อะไรบ้างที่อาจพังใน code change นี้?"

Format:
```
Failure Hypotheses:
① [ชื่อ hypothesis] — [เหตุผลที่อาจเกิด] → ทดสอบด้วย [เงื่อนไข]
② ...
```

ตัวอย่าง (calculateDiscount):
```
① Off-by-one ที่ tier threshold — exclusive แทน inclusive → input = ขอบบน threshold
② Null pointer เมื่อ tier = null — ไม่มี null guard → tier = null
③ Negative price ไม่มี validation → price = -100
```

test cases ที่เสนอ MUST cover hypothesis ทุกข้อ **เพราะ** hypothesis ที่ไม่มี test = blind spot
ถ้าหา hypothesis ไม่ครบ 3 ข้อ → surface ให้ user ช่วย generate — ห้ามแต่งขึ้นมา
```

---

#### Phase 24 — Tracer Bullet Protocol ใน Step 4

**ไฟล์:** `.claude/skills/eng-test/SKILL.md` — เพิ่ม protocol ต้น Step 4

**ปัญหาที่แก้:** ไม่มีกลไก "รันสักอย่างก่อน" — AI อาจเขียน test suite ทั้งชุด (5-10 cases) แล้วพบว่า test runner config ผิด, import path ผิด, หรือ test environment ไม่พร้อม — เสียเวลาทั้ง suite

**สิ่งที่เพิ่ม — Tracer Bullet block ต้น Step 4 (สำหรับ > 2 new test cases):**

```markdown
**Tracer Bullet First (MUST ทำถ้า new test cases ที่ approve > 2 cases):**

1. เลือก test case ที่ cover critical path (happy path หลัก)
2. รัน test นั้นอย่างเดียวก่อน
3. ถ้า pass → รัน suite ทั้งหมด
4. ถ้า fail:
   - infrastructure fail (runner/import/env ผิด) → แก้ config ก่อน re-run tracer
   - code fail → route ตาม Loop-back Routing ทันที — ไม่ต้องรัน test อื่นต่อ

**เพราะ:** รัน 1 test ก่อนจับ infrastructure failure 10x เร็วกว่ารอ suite ทั้งหมด
```

---

#### Phase 25 — Testability Assessment Gate ใน Step 1

**ไฟล์:** `.claude/skills/eng-test/SKILL.md` — เพิ่ม assessment block ใน Step 1

**ปัญหาที่แก้:** Step 1 validate test-cases/*.md แต่ไม่ตรวจ code ที่จะ test — AI อาจเสนอ test cases ที่ logic ดีแต่รันไม่ได้เพราะ code มี hidden dependencies (global state, hardcoded configs, ไม่มี DI)

**สิ่งที่เพิ่ม — Testability Assessment block ใน Step 1 (ทำก่อนวิเคราะห์ coverage):**

```markdown
**1b. Testability Assessment (MUST ทำก่อนเสนอ test cases):**

| Signal | ตรวจอะไร | ผลถ้า fail |
|--------|---------|-----------|
| Dependency Injection | function รับ dependencies ผ่าน parameter/inject? | Mock ไม่ได้ → unit test ไม่มีความหมาย |
| Hidden Global State | มี global variable/singleton ที่ state ข้าม tests? | Flaky tests จาก test order dependency |
| Hardcoded External Config | มี hardcoded URL/credential/path? | รันบน environment อื่นไม่ได้ |
| Pure-ish Function | return value ขึ้นอยู่กับ input + explicit side effects? | ต้องระบุ seam สำหรับ side effects |

ถ้าพบปัญหา → **MUST surface ให้ user ก่อน** พร้อม recommendation (เช่น inject config ผ่าน parameter)
**NEVER เสนอ test cases โดยรู้ว่า code ยัง untestable เพราะ** test ที่รันไม่ได้ = maintenance cost โดยไม่เพิ่ม coverage
```

---

#### Phase 26 — Test Case Lifecycle States

**ไฟล์:** `.claude/skills/eng-test/SKILL.md` + `.claude/skills/eng-test/REFERENCE.md`

**ปัญหาที่แก้:** test-cases/*.md ไม่มี state tracking — ไม่รู้ว่า test ไหน AI-proposed (draft), ผ่าน approve, หรือรอลบ ทำให้ QA ต้อง recall context จาก git history

**สิ่งที่เพิ่ม — State column ใน test-cases/*.md:**

```markdown
เพิ่มคอลัมน์ `State` ใน test-cases/*.md table:

| ID | Description | Expected | Priority | State |
|----|-------------|----------|----------|-------|
| UNIT-042 | ... | ... | P1 | approved |
| UNIT-043 | ... | ... | P2 | draft |
| UNIT-039 | ... | ... | P1 | deprecated |

State lifecycle:
- `draft` — AI proposed, ยังไม่ผ่าน user confirm (ทุก new row เริ่มที่ draft)
- `approved` — user confirm แล้ว (เปลี่ยนหลัง Step 3 Confirm เท่านั้น)
- `deprecated` — user approve removal — ทิ้งไว้ 1 commit ก่อนลบเพื่อให้ git track ได้

MUST: test case ใหม่ทุก row ที่ AI propose → เริ่มต้นที่ `draft` เสมอ
NEVER เปลี่ยน state จาก `draft` → `approved` เองโดยไม่มี user confirm ใน Step 3
**เพราะ:** State column ช่วย QA รู้ทันทีว่า test ไหน battle-tested และไหนยังรอรีวิว
```

---

#### Phase 27 — Controlled Vocabulary Glossary ใน REFERENCE.md

**ไฟล์:** `.claude/skills/eng-test/REFERENCE.md` — เพิ่ม Glossary section ต้นไฟล์

**ปัญหาที่แก้:** AI และ user อาจใช้คำเดียวกันต่างความหมาย — "boundary test" คืออะไร? "coverage" หมายถึง line coverage หรือ behavior coverage? ความคลุมเครือยืด feedback loop โดยไม่จำเป็น

**สิ่งที่เพิ่ม — Glossary section ต้น REFERENCE.md:**

```markdown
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
| **Draft test** | test case ที่ AI propose แต่ยังไม่ผ่าน user approve (state = draft) |
```

---

## References

- <a href="https://github.com/SkillLane/team-pluton-skills/blob/main/docs/AI%20Agent%20Flow.md" target="_blank" rel="noopener noreferrer">AI Agent Flow workflow ↗</a>
- <a href="https://github.com/SkillLane/team-pluton-skills/blob/main/.claude/skills/eng-test/SKILL.md" target="_blank" rel="noopener noreferrer">Current eng-test SKILL.md ↗</a>
- <a href="https://github.com/SkillLane/team-pluton-skills/blob/main/.claude/commands/eng-test.md" target="_blank" rel="noopener noreferrer">eng-test command file ↗</a>
- <a href="https://github.com/SkillLane/team-pluton-skills/blob/main/docs/claudeskill5rules.md" target="_blank" rel="noopener noreferrer">claudeskill5rules.md — 5 กฎเขียน Skill ระดับ Pro ↗</a>
