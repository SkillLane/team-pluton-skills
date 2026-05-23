# คู่มือเขียน Claude Skill ระดับโปร

> สำหรับคนที่กำลังเขียน skill ของตัวเอง · สรุปจาก 2 แหล่งอ้างอิงระดับ pro:
> Anthropic open-source skills (17 ตัว) + 9arm-skills ของคุณ thananon (4 skill สาย dev)

---

## ส่วนที่ 0 · ทำความเข้าใจก่อน: Skill คืออะไร

**Skill** = ชุดคำสั่งที่ Claude หยิบมาใช้อัตโนมัติตอนเจอ task ที่เข้าเงื่อนไข — เก็บเป็น folder · มี `SKILL.md` เป็นไฟล์หลัก · เสริมด้วย reference files และ scripts ได้

โครงสร้างขั้นต่ำของ skill:
```
my-skill/
├── SKILL.md         # ไฟล์หลัก — มี YAML frontmatter + instruction
├── reference.md     # (optional) detail แยก
└── scripts/         # (optional) code ที่เรียกใช้ได้
    └── do-thing.py
```

**YAML frontmatter** = ส่วนหัวของ `SKILL.md` (คั่นด้วย `---`) ที่ Claude scan **ก่อนตัดสินใจว่าจะหยิบ skill นี้มาใช้หรือไม่** — ตรงนี้คือจุดชี้เป็นชี้ตาย

```yaml
---
name: my-skill
description: <ตรงนี้สำคัญที่สุด>
---
```

---

## ส่วนที่ 1 · 5 กฎหลักจาก Anthropic Open-Source Skills

Anthropic เปิด source skill 17 ตัวที่ใช้จริงใน production — อ่าน `SKILL.md` ของ pdf, pptx, docx, doc-coauthoring แล้วเจอ pattern ซ้ำ 5 อย่าง

### กฎที่ 1 · Description = trigger instruction (ไม่ใช่คำอธิบาย)

`description` ใน frontmatter ไม่ได้บอกว่า "skill นี้ทำอะไร" แต่บอก Claude ว่า **"เจอ scenario แบบไหนให้หยิบมาใช้"**

**ตัวอย่างจริงจาก `pdf/SKILL.md` line 3:**
> *"Use this skill whenever the user wants to do anything with PDF files. This includes reading or extracting text/tables from PDFs, combining or merging multiple PDFs into one..."*

**ตัวอย่างจาก `docx/SKILL.md` — เพิ่ม negative case:**
> *"Do NOT use for PDFs, spreadsheets, Google Docs, or general coding tasks unrelated to document generation."*

**สูตรเขียน description ที่ดี:**

```
verb (ลงมือทำอะไร)
  + scenario (ตอนไหนให้ใช้)
  + edge case (กรณีพิเศษ)
  + negative case (ห้ามใช้ตอนไหน)
```

❌ ไม่ดี: "ช่วยตอบลูกค้า"
✅ ดี: "Use when user asks to draft customer reply for refund requests. Includes order lookup, refund policy check, and reply tone calibration. Do NOT use for complaint escalation or legal inquiries."

---

### กฎที่ 2 · SKILL.md = สารบัญ · ไฟล์ย่อยเก็บ detail

Skill ระดับ pro ไม่ยัดทุกอย่างใน `SKILL.md` แต่ split เป็น `reference.md`, `forms.md`, `editing.md` แล้วใส่ pointer ใน `SKILL.md` ให้ Claude ไปอ่านต่อตาม context

**ตัวอย่างจาก `pdf/SKILL.md` line 11:**
> *"For advanced features, JavaScript libraries, and detailed examples, see REFERENCE.md. If you need to fill out a PDF form, read FORMS.md and follow its instructions."*

**ทำไมต้อง split:**
- `SKILL.md` ยาวเกิน 500 บรรทัด → Claude โหลด context ทุกครั้งที่หยิบ skill = เปลือง token
- Split แล้วใส่ pointer → Claude โหลดเฉพาะที่ต้องใช้
- ค่า token ลด, response เร็วขึ้น, ไม่ overflow context

**Pattern ที่นิยม:**
- `SKILL.md` = overview + workflow + pointer
- `REFERENCE.md` = API/library/syntax detail
- `EXAMPLES.md` = worked examples
- `<task>.md` = sub-workflow แยกเป็นไฟล์ (เช่น `FORMS.md` สำหรับการกรอกฟอร์ม PDF)

---

### กฎที่ 3 · NEVER / MUST + เหตุผล (ไม่ใช่ "ลองพิจารณา")

Pro skill ไม่ใช้ภาษา soft อย่าง `"should consider"`, `"อาจจะ"`, `"ลองพิจารณา"` แต่ใช้คำสั่งชัดเจน **+ บอกเหตุผลที่ห้ามทุกครั้ง**

**ตัวอย่างจาก `pptx/SKILL.md` line 137:**
> ห้ามใช้เส้น accent ใต้ title เด็ดขาด **เพราะ**เป็นลายเซ็นของ slide ที่ AI generate ขึ้นมา · ให้ใช้ whitespace หรือสีพื้นหลังแทน

โครงสร้างที่ดี:
```
MUST/NEVER <action>
  เพราะ <reason>
  ให้ใช้ <alternative> แทน
```

**ทำไมต้องใส่ reason:**
- Claude เข้าใจ intent → adapt ได้เมื่อเจอเคสใหม่ที่กฎเดิมไม่ครอบคลุม
- ไม่ใส่ reason = Claude อาจ override กฎเมื่อมั่นใจว่า "เคสนี้ต่าง"
- มี reason = กฎกลายเป็น principle ไม่ใช่ rule lookup

---

### กฎที่ 4 · Scripts ฝังพร้อมรัน (ไม่ใช่ instruction ตัวอักษร)

Skill ที่มี action ทำซ้ำ (parse file, call API, render template) ควรมี **script จริงให้เรียก** ไม่ใช่บอก Claude เขียน code ใหม่ทุกครั้ง

**ตัวอย่างจาก `pptx` skill — มี `scripts/` folder:**
- `thumbnail.py` — สร้าง visual overview ของ slide
- `unpack.py` — แตก XML จาก .pptx
- `soffice.py` — แปลงเป็น PDF

`SKILL.md` แค่เรียก: `python scripts/thumbnail.py <input>` — ไม่ต้อง re-implement

**ประโยชน์:**
- ผลลัพธ์ deterministic (script เดิมรันได้ผลเดิม)
- ลด token ที่ Claude ใช้ generate code
- Test ได้แยก (run script ตรงๆ ก็เห็นผล)
- Version control script แยกจาก instruction

**Rule of thumb:** ถ้า action นี้ Claude ต้องทำซ้ำ > 3 ครั้ง → เขียนเป็น script

---

### กฎที่ 5 · Bug hunt mindset · "Assume there are problems"

Pattern ที่ **หายากสุดใน skill ของคนทั่วไป** — pro skill จบด้วย verify loop และมักบังคับเรียก subagent (Claude ตัวที่สองขึ้นมารีวิวด้วย fresh eyes)

**ตัวอย่างจาก `pptx/SKILL.md`:**
> *"Assume there are problems. Your job is to find them."* (line 143)
> *"Your first render is almost never correct."* (line 145)
> *"Do not declare success until you've completed at least one fix-and-verify cycle."* (line 203)

**โครง QA section ที่ดี:**
1. **Doubt instruction** — สั่งให้ Claude สงสัย output ของตัวเอง
2. **Specific checks** — list สิ่งที่ต้องตรวจ (rendering correct? data complete? edge case handled?)
3. **Fix-verify loop** — ห้ามประกาศเสร็จก่อนทำรอบ fix-verify อย่างน้อย 1 ครั้ง
4. **Subagent review** (optional) — เรียก subagent มา review เป็น fresh eyes

ค่า token เพิ่ม แต่ accuracy ขึ้นชัด — คุ้ม

---

## ส่วนที่ 2 · Case Study: `thananon/9arm-skills` ของจริง

repo ของ คุณ thananon (9arm) เป็นตัวอย่างที่เอา 5 กฎข้างบนมาใช้ได้ดีที่สุดสำหรับสาย dev — เพิ่ม pattern ระดับ repo และ refusal-first design ที่ Anthropic skill ไม่มี

### 2.1 ระดับ repo · Lifecycle-aware structure

```
skills/
├── engineering/    # daily code work — ship แล้ว
├── productivity/   # daily non-code workflow — ship แล้ว
├── misc/           # เก็บไว้ใช้นานๆ ที — ship แล้ว
├── personal/       # ผูกกับ setup ตัวเอง · ไม่ promote
├── in-progress/    # draft ยังไม่ ship
└── deprecated/     # เลิกใช้
```

**บังคับด้วย meta-rule ใน `CLAUDE.md` ระดับ repo:**
> *"Every skill in `engineering/`, `productivity/`, or `misc/` must have a reference in the top-level `README.md` and an entry in `.claude-plugin/plugin.json`. Skills in `personal/`, `in-progress/`, and `deprecated/` must not appear in either."*

**Tooling ช่วย install + discover:**
- `./scripts/link-skills.sh` — symlink เฉพาะ skill ที่ ship แล้วเข้า `~/.claude/skills/`
- `./scripts/list-skills.sh` — list ทุก `SKILL.md` ใน repo

**Take-away:** แยก ship-ready ออกจาก draft/personal ตั้งแต่ระดับ folder · skill ที่ยังไม่พร้อมไม่หลุดไปให้ Claude หยิบโดยพลาด

### 2.2 ระดับ skill · 4 skill เด่น แยกตาม pattern

#### `debug-mantra` — Mantra/Recital pattern

- บังคับ Claude **ท่อง mantra 4 ข้อ verbatim** ครั้งเดียวต้น session แล้วทำตามลำดับ:
  1. Reproduce reliably
  2. Know the fail path (debugger → source trace → instrumentation)
  3. Falsify the hypothesis
  4. Every run is a breadcrumb (cross-reference)

- มี `proactive_triggers` ระบุ scenario:
  - user reports a bug
  - pastes stack trace or error log
  - asks to debug/diagnose/investigate

- **NEVER list ที่เด็ดมาก:**
  - NEVER propose fix ก่อน step 1 (reliable repro) ผ่าน
  - NEVER test hypothesis ก่อน step 2 (fail path narrowed)
  - NEVER commit hypothesis ก่อน step 3 (disproof attempted)
  - NEVER declare correct ก่อน step 4 (cross-reference complete)

**Pattern ที่ยืม:** บังคับ Claude recite framework verbatim → ป้องกัน paraphrase/skip step

---

#### `post-mortem` — Required-inputs gate + refusal pattern

- **MUST refuse to draft** ถ้าไม่มี 4 อินพุตครบ:
  1. Reliable repro
  2. Root cause identified
  3. Fix pointer (PR/commit)
  4. Validation evidence

- **MUST get sign-off** ก่อน post ลง JIRA
- **NEVER invent** root cause, owner, validation, action items
- **NEVER blame individuals** — describe gap แทน
- มี **handoff option** ส่งต่อไป `management-talk` skill ตอนจบ
- มี **worked example** (JIRA-12345 Tada hang) ฝังในไฟล์เป็น reference

**Pattern ที่ยืม:** Refusal-first — skill กล้าปฏิเสธทำงานถ้า precondition ไม่ครบ + skill chaining (ต่อกันได้)

---

#### `scrutinize` — Outsider stance + verdict line

- 3 core stance: outsider perspective / end-to-end tracing / actionable output
- Workflow บังคับลำดับ: intent → code path → verification → report
- **No rubber-stamps** — generic approval = no value
- **Citation required** — ทุก claim อ้าง location ใน code
- **Mandatory alternatives pass** — ตั้งคำถามว่ามีวิธีง่ายกว่าไหมก่อนเสมอ
- จบด้วย **single-line verdict**: `ship / fix-then-ship / rework / reject`

**Pattern ที่ยืม:** Output schema ชัด (verdict line) → Claude ไม่ waffle

---

#### `management-talk` — Channel-specific output matrix

ตารางบังคับ format ต่อ channel:

| Channel | Structure | Length |
|---------|-----------|--------|
| JIRA | Bolded sections (Status/Impact/Owner/Next Steps) | Full block |
| Slack | TL;DR + 2-4 bullets | ~80 words |
| Standup | state/thing/owner/next | 1-3 lines |
| Email | Flowing paragraph + subject noun phrase | 2-3 paragraphs |
| Meeting | Speaking bullets | Short clauses |

มี **Preserve / Remove / Translate list** ชัดเจน:
- **Preserve:** product names, JIRA keys, PR numbers, customer IDs
- **Remove:** function names, file paths, struct fields, commit SHAs
- **Translate:** `scratchBuf == NULL` → "uninitialized buffer"

- **NEVER post directly** — hand draft กลับ user เสมอ
- **NEVER advocate** — produce status updates only

**Pattern ที่ยืม:** บังคับ output format ด้วย matrix ไม่ใช่คำพูดลอย

---

### 2.3 Pattern ร่วมที่เห็นได้ทุก skill ใน 9arm-skills

1. **Trigger ชัด** — `/command` + `proactive_triggers` (scenario คำพูด) คู่กัน
2. **Refusal-first design** — skill กล้าปฏิเสธถ้า precondition ไม่ครบ
3. **MUST/NEVER ติด reason** — ไม่มี soft language เลย
4. **Output flow มี gate** — sign-off ก่อนยิงออก (post JIRA, send Slack)
5. **Skill chaining** — skill ต่อกันได้ (post-mortem → management-talk)
6. **Worked examples ฝัง** — มี case study จริงใน `SKILL.md`
7. **Tone rule บังคับ** — "no hedging," "active voice," "blameless," "mechanism over narrative"

---

## ส่วนที่ 3 · Checklist เขียน skill ของตัวเอง

ใช้ list นี้ตรวจ skill ของคุณก่อน ship:

### Frontmatter
- [ ] `description` เขียนเป็น **trigger** (verb + scenario + edge + negative case)
- [ ] มี `proactive_triggers` list scenario ที่ Claude ควรหยิบ skill นี้

### โครงสร้างไฟล์
- [ ] `SKILL.md` ไม่เกิน 500 บรรทัด — ถ้าเกิน split เป็น `REFERENCE.md` / `EXAMPLES.md` ใส่ pointer
- [ ] มี `scripts/` ถ้า action ทำซ้ำ > 3 ครั้ง
- [ ] มี worked example อย่างน้อย 1 อันใน skill

### เนื้อหา
- [ ] ภาษาเป็น MUST/NEVER + reason ไม่ใช่ "should consider"
- [ ] มี precondition gate — skill ปฏิเสธทำถ้า input ไม่ครบ
- [ ] มี output flow ชัด รวมถึง sign-off ก่อนยิงออก (ถ้ามี side effect)
- [ ] มี QA section บังคับ fix-verify loop อย่างน้อย 1 รอบ

### Repo-level (ถ้ามีหลาย skill)
- [ ] แยก folder ตาม lifecycle (`engineering/`, `in-progress/`, `deprecated/`)
- [ ] มี `CLAUDE.md` ระดับ repo คอย enforce convention
- [ ] มี script install/list ช่วย discover skill

---

## ส่วนที่ 4 · 1 step เริ่มวันนี้

1. เปิด [`github.com/anthropics/skills`](https://github.com/anthropics/skills) เลือก 1 skill ใกล้สาขาตัวเอง (pdf · pptx · docx · xlsx · doc-coauthoring · skill-creator)
2. เปิด [`github.com/thananon/9arm-skills`](https://github.com/thananon/9arm-skills) ดู refusal-first design
3. เอา **5 กฎ + checklist** จากเอกสารนี้ทับ skill ของตัวเอง

ไม่ต้อง code ใหม่ แค่:
- เปลี่ยน `description` ให้เป็น **trigger** ไม่ใช่ description
- แทน `"ลองพิจารณา"` ด้วย **MUST/NEVER + reason**
- เพิ่ม **precondition gate** (skill ปฏิเสธถ้า input ไม่ครบ)
- เพิ่ม **QA section** ปิดท้าย

Skill เดิมก็ทำงานต่างไปเลย

---

## เครดิตที่มา

### บทความหลัก
- **AI Daily TH** — โพสต์ "5 กฎเขียน Skill ของ Claude · รู้แล้วจะดีขึ้น 10x"
  facebook.com/AIDailyTH
- **AI Daily TH** — โพสต์ "รีวิว 9arm-skills · Claude Code Skills ที่สาย dev ควรดู"
  facebook.com/AIDailyTH

### Source code อ้างอิง
- **Anthropic Open-Source Skills (17 skills):** [github.com/anthropics/skills](https://github.com/anthropics/skills)
  - อ้างอิงเฉพาะ: `pdf/SKILL.md` line 3, line 11 · `docx/SKILL.md` · `pptx/SKILL.md` line 137, 143, 145, 203
- **9arm-skills โดย thananon:** [github.com/thananon/9arm-skills](https://github.com/thananon/9arm-skills)
  - skills อ้างอิง:
    - [`debug-mantra/SKILL.md`](https://github.com/thananon/9arm-skills/blob/main/skills/engineering/debug-mantra/SKILL.md)
    - [`post-mortem/SKILL.md`](https://github.com/thananon/9arm-skills/blob/main/skills/engineering/post-mortem/SKILL.md)
    - [`scrutinize/SKILL.md`](https://github.com/thananon/9arm-skills/blob/main/skills/engineering/scrutinize/SKILL.md)
    - [`management-talk/SKILL.md`](https://github.com/thananon/9arm-skills/blob/main/skills/productivity/management-talk/SKILL.md)

### Docs ทางการ
- **Claude Code Skills documentation:** [code.claude.com/docs/en/skills](https://code.claude.com/docs/en/skills)

### เรียบเรียง
- เรียบเรียงโดย Claude (Opus 4.7) — สรุปและ synthesize จาก source ข้างบน
- วันที่: 2026-05-23
