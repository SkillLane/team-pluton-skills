# eng-test Skill Update — Plan

> Owner: @thitichaya · Updated: 2026-05-26 · Scope: ปรับ `eng-test` SKILL.md และ command file ให้สอดคล้องกับ AI Agent Flow workflow บน team-pluton-skills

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

> **Status legend:** ✅ Done · 🟡 In progress · ⬜ To Do · ❌ Failed · 🚫 Blocked
>
> **Updated:** 26/05/2026 (Bangkok)

**สถานะสรุป:** ✅ เสร็จสมบูรณ์ — 6/6 phases done, merged via [PR #4](https://github.com/SkillLane/team-pluton-skills/pull/4) (2026-05-26)

---

## Goal / Objectives

- ปรับ `eng-test` SKILL.md ให้มี Universal Pattern (Plan → Confirm → Execute) ตรงกับ AI Agent Flow workflow
- แก้ test types ให้ตรงกับ workflow — ลบ `security` ออก และระบุ ownership ให้ `/eng-security` ชัดเจน
- เพิ่ม call context awareness ครบ 4 modes (Coding Loop / Deploy Pipeline / Hotfix / Post-deploy)
- แก้ loop-back routing ให้ถูกต้องทุก test type และทุก context
- เพิ่ม intake question — ป้องกัน eng-test รันโดยไม่รู้ว่ากำลังรัน test type ไหน
- Sync `.claude/commands/eng-test.md` ให้ตรงกับ SKILL.md ที่แก้แล้ว

> **Scope:** `.claude/skills/eng-test/SKILL.md` และ `.claude/commands/eng-test.md` เท่านั้น — ไม่แตะไฟล์อื่น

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

## Success Criteria

- [x] SKILL.md มี Plan → Confirm → Execute structure ที่ชัดเจน ตรงกับ Universal Pattern ของ workflow
- [x] ไม่มี case ที่ `eng-test` ทำงานโดยไม่รู้ว่ากำลังรัน test type ไหน
- [x] Test types ตรงกับ workflow — ไม่มี overlap กับ `/eng-security` และ ownership ของ `test-cases/security.md` ชัดเจน
- [x] SKILL.md แยก behavior ตาม context ได้ถูกต้อง — Hotfix ไม่ช้าเพราะ manage cycle
- [x] Loop-back routing ถูกต้องครบทุก test type และ context — ไม่มีการ route ผิด step หรือ overlap กับ `eng-deploy`
- [x] Plan doc อยู่ใน main, SKILL.md merged via PR #4

---

## References

- <a href="https://github.com/SkillLane/team-pluton-skills/blob/main/docs/AI%20Agent%20Flow.md" target="_blank" rel="noopener noreferrer">AI Agent Flow workflow ↗</a>
- <a href="https://github.com/SkillLane/team-pluton-skills/blob/main/.claude/skills/eng-test/SKILL.md" target="_blank" rel="noopener noreferrer">Current eng-test SKILL.md ↗</a>
- <a href="https://github.com/SkillLane/team-pluton-skills/blob/main/.claude/commands/eng-test.md" target="_blank" rel="noopener noreferrer">eng-test command file ↗</a>
