# วัดผล QA & Doc Skill (skill-creator · yao-meta-skill · SkillsBench) — Master Plan

> Owner: @Thitic9203 · Updated: 2026-09-28 · Scope: วัดคุณภาพ skill ใน repo นี้ ได้แก่ **QA pack** (12 skill) และ **Doc pack** (3 skill) ให้ได้คะแนนเป็นตัวเลข มีสเกล และมี feedback เป็นข้อความรายสกิล โดยใช้เครื่องมือประเมินภายนอก 3 ตัว · **ผลสุดท้ายเป็น PDF แนวนอน สกิลละหน้า สำหรับผู้บริหาร** (ดู Final Deliverable) · รันบนเครื่อง local เท่านั้น — ไม่ใช้ Modal / cloud GPU และไม่เขียนข้อมูลลง Jira / Confluence / GitHub issue ระหว่างวัดผล

> Format: skilllane-merit `docs/md_template.md` · การแก้เอกสาร merge เข้า `main` ตรง (global rule 4) · โค้ด eval harness และ fixture ต้องผ่าน PR

---

## Implementation Progress

| No. | Topic | Status | PR/Commit |
| :---: | :--- | :---: | :--- |
| 1 | เอกสารแผน → `docs/plans/` บน main | ✅ | <a href="https://github.com/SkillLane/team-pluton-skills/commit/381c828" target="_blank" rel="noopener noreferrer">381c828 ↗</a> (2026-09-28) |
| 2 | Phase 0 — free gate: ยืนยันแหล่งโควตาฟรีและว่าปิดการคิดเงินส่วนเกินแล้ว · รัน pilot 1 skill × 3 เคส วัดการใช้โควตาจริง แล้วคำนวณว่าแผนเต็มพอกับโควตาฟรีไหม | ⬜ | — |
| 3 | Phase 0 — ตรวจเครื่องมือ: security review ของ `yao-meta-skill` และ `skillsbench`/BenchFlow · ยืนยันว่ามี sandbox แบบ local (ไม่ใช่ Modal) | ⬜ | — |
| 4 | Phase 1 — คะแนน static ของทั้ง 15 skill ด้วย `yao-meta-skill` (governance, portability, context budget + Review Studio HTML) | ⬜ | — |
| 5 | Phase 2 — สร้างชุดเคส (`evals/evals.json`) + fixture รายสกิล · assertion อ้างจาก SKILL.md ของแต่ละสกิล และให้ user ยืนยันก่อนใช้ | ⬜ | — |
| 6 | Phase 2 — รันแบบมี skill เทียบ baseline ด้วย `skill-creator` → `benchmark.json` + viewer + `feedback.json` | ⬜ | — |
| 7 | Phase 3 — แปลงทั้ง 15 skill เป็น task รูปแบบ SkillsBench แล้วรัน `bench eval run` บนเครื่อง (user ตัดสินใจขยายจาก 2–3 เป็น 15 เมื่อ 2026-09-28) | ⬜ | — |
| 8 | Phase 4 — scorecard `docs/evals/SCORECARD.md` (คะแนน สเกล feedback รายสกิล) + รายการ improvement | ⬜ | — |
| 9 | Phase 4 — รายงาน PDF แนวนอน สกิลละหน้า ธีมเดียวกับ Progress Report (ดู Final Deliverable) | ⬜ | — |
| 10 | Phase 5 — รีวิว scorecard + PDF ด้วย `/catch-ai` แล้วปิดแผน → `docs/plans/done/` | ⬜ | — |

> **Status legend:** ✅ Done · 🟡 In progress · ⬜ To Do · ❌ Failed · 🚫 Blocked
>
> **Updated:** 28/09/2026, 20:23 (Bangkok)

**สถานะสรุป:** 🟡 1/10 — แผนอยู่บน main แล้ว รอผ่าน free gate (ข้อ 2) ก่อนรันจริง — ยังไม่มีการเรียก model API หรือใช้เครดิตใดๆ · **งานนี้ทำแบบฟรีเท่านั้น** (user ตัดสินใจ 2026-09-28) · **ยังไม่เริ่มลงมือ** รอ user สั่งเริ่ม

**ก่อนเริ่มข้อ 2 ต้องมีครบ (user เป็นคนยืนยัน)**

| # | เงื่อนไข | สถานะ |
| :---: | :--- | :---: |
| S1 | user สั่งเริ่มงาน | ⬜ |
| S2 | ตรวจหน้า billing แล้ว: เครดิตฟรีเหลือเท่าไหร่ และ extra usage / overage ปิดอยู่ | ⬜ |
| S3 | สัดส่วนที่คนสุ่มตรวจผล grader และเกณฑ์ความเห็นต่าง (ใช้ใน Phase 2) | ⬜ |

**ตัดสินใจแล้ว (2026-09-28):** ฟรีเท่านั้น · doc skill = Manual pack · SkillsBench ครบ 15 skill (ถ้าทำได้ฟรี) · เกณฑ์ระดับคะแนนมาจากเครื่องมือ + ค่าที่วัดจริง · ผลสุดท้ายเป็น PDF แนวนอน สกิลละหน้า

---

## Goal / Objectives

- **เป้าหลัก:** ทุก skill ในขอบเขตมีคะแนนครบจาก 3 repo คือ (a) คะแนนคุณภาพแบบ static จาก yao-meta-skill (b) ส่วนต่าง pass rate ระหว่างมี skill กับ baseline แบบ mean ± stddev จาก skill-creator (c) reward ของ task แบบมี/ไม่มี skill จาก SkillsBench · พร้อม feedback จากคนรีวิว
- **ผลสุดท้าย:** รายงาน PDF แนวนอน สกิลละหน้า ภาษาที่ผู้บริหารที่ไม่ใช่สาย tech อ่านเข้าใจได้ พร้อม feedback แบบแซนด์วิช
- **เป้ารอง:** ได้ eval harness ที่ใช้ซ้ำได้ (`evals/` รายสกิล + fixture + task ของ SkillsBench) เมื่อแก้ QA/Doc skill ในอนาคตจะวัดผลใหม่ได้ด้วยคำสั่งเดียว

**Skill ในขอบเขต (15)**

| Pack | Skills |
| :--- | :--- |
| QA (12) | `helix`, `catch-ai-workflow`, `create-bug-workflow`, `retest-bug-workflow`, `review-result-workflow`, `smoke-test-workflow`, `tc-api-prep-workflow`, `tc-fe-prep-workflow`, `tc-review-workflow`, `test-data-prep-workflow`, `testing-ticket-workflow`, `content-takedown-workflow` |
| Doc (3) | `manual-maker`, `screen-record`, `confluence-docs` |

> **นอกขอบเขต:** skill กลุ่ม `eng-*` · skill กลุ่ม `pm-*` รวมถึง `pm-prd` และ `pm-issue` ที่ผลิตเอกสาร (user ตัดสินใจเมื่อ 2026-09-28 ว่า "doc skill" = Manual pack เท่านั้น · `pm-*` อาจทำแผนแยกภายหลัง) · cloud sandbox (Modal) หรือ GPU ทุกชนิด · การเขียนข้อมูลจริงลง Jira / Confluence / GitHub / Qase · การแก้ตัว skill เอง (ข้อปรับปรุงที่พบให้เป็นรายการ `[Improvement]` แล้วแก้ใน PR แยก)

---

## Architecture & Tech Stack

| เครื่องมือ | ดาว (2026-09-28) | วัดอะไร | ผลที่นำเข้า scorecard |
| :--- | :---: | :--- | :--- |
| <a href="https://github.com/anthropics/skills/tree/main/skills/skill-creator" target="_blank" rel="noopener noreferrer">anthropics/skills — skill-creator ↗</a> | 178,737 | พฤติกรรม: รัน prompt เดียวกันแบบมี skill เทียบ baseline · ให้คะแนน assertion ด้วย `agents/grader.md` | `benchmark.json` (pass_rate, เวลา, token, mean ± stddev, delta) · viewer HTML แบบ `--static` · `feedback.json` |
| <a href="https://github.com/yaojingang/yao-meta-skill" target="_blank" rel="noopener noreferrer">yaojingang/yao-meta-skill ↗</a> | 2,679 | คุณภาพของตัว package แบบ static: trigger, output contract, context cost, governance gate | governance maturity score (/100) · context budget (ใช้ไป/งบ) · portability score (/100) · route confusion scorecard · หน้า Review Studio HTML — **ไม่ใช้** "Weighted Quality Benchmark" ใน README เพราะเป็นคะแนนเทียบเครื่องมือสร้าง skill ด้วยกัน ไม่ใช่คะแนนราย skill |
| <a href="https://github.com/benchflow-ai/skillsbench" target="_blank" rel="noopener noreferrer">benchflow-ai/skillsbench ↗</a> | 1,819 | task มาตรฐานที่มี verifier · `--skill-mode with-skill` เทียบกับไม่มี skill | reward ของ task แยกตามโหมด เทียบข้าม agent/model ได้ |

- **Runner:** Claude Code แบบ headless (`claude -p`) สำหรับรัน skill-creator · BenchFlow CLI (`uv tool install benchflow`) สำหรับ task ของ SkillsBench
- **แยก baseline ให้สะอาด:** เครื่อง user ติดตั้ง QA skill ชุดเดียวกันไว้ใน plugin แบบ global แล้ว (เช่น `tc-fe-prep`, `eng-qa-*`) · ถ้ารัน baseline ด้วย config ปกติ agent จะโหลด skill ได้อยู่ดี ทำให้ "ไม่มี skill" ไม่จริง · ต้องรันทุกแบบด้วย config dir แยกที่ว่างเปล่า (เช่น `CLAUDE_CONFIG_DIR` ชี้ไป scratch — ยืนยันวิธีที่ใช้ได้จริงใน Phase 0) และใส่เฉพาะ skill ที่ต้องการในแบบ with-skill · ตรวจยืนยันด้วยการดู transcript ว่า baseline ไม่มีการเรียก skill ใดเลย
- **Pin เวอร์ชันทุกรัน:** บันทึก model ID, commit SHA ของ skill ที่วัด, เวอร์ชันของ skill-creator / yao-meta-skill / BenchFlow ลงผลทุกรัน · ผลที่ต่างเวอร์ชันห้ามนำมาเทียบกัน
- **Environment:** local เท่านั้น · sandbox ของ SkillsBench ใช้แบบ local/Docker **ถ้า BenchFlow รองรับ** (ยืนยันในข้อ 3) · ห้ามใช้ `--sandbox modal` (มีค่าใช้จ่าย ขัดนโยบายฟรีเท่านั้น)
- **นโยบายค่าใช้จ่าย: ฟรีเท่านั้น (user ตัดสินใจ 2026-09-28) — ใช้เงินเพิ่ม 0 บาท ไม่มีข้อยกเว้น**
  - แหล่งที่ใช้ได้: (1) เครดิต Claude ที่ได้ฟรี (2) โควตาของ subscription Claude ที่มีอยู่แล้ว โดยต้อง**ปิด extra usage / overage** ก่อน (3) เครื่องมือที่รันบนเครื่องล้วน (yao-meta-skill แบบ static, Docker local)
  - ห้ามใช้: API key ที่คิดเงินตามการใช้, Modal / cloud ทุกชนิด, CI ที่เกินโควตาฟรี, ส่วนใดของ yao-meta-skill ที่เรียก LLM ภายนอกด้วย key แยก
  - โควตาฟรีหมดระหว่างทาง = หยุดทันที ไม่ต่อด้วยการจ่ายเงิน · บันทึกว่าวัดถึงไหน แล้วถาม user ว่าจะรอรอบโควตาถัดไปหรือลดขอบเขต
- **Auth / Access:** ยืนยันในข้อ 2 ว่าเครดิตฟรีใช้กับ `claude -p` และ BenchFlow ได้จริงไหม (เครดิต Console API หรือ claude.ai) และยืนยันว่าบัญชีไม่มีการคิดเงินส่วนเกิน
- **ที่ติดตั้งเครื่องมือ:** ติดตั้ง `yao-meta-skill` และ `skill-creator` ไว้ใน `.claude/skills/` ของ scratch project **ไม่ใช่** `~/.claude/skills` (global rule 23)
- **Storage / State:**
  - `evals/<skill>/evals.json` + `evals/<skill>/fixtures/` → commit (ผ่าน PR)
  - workspace ของแต่ละรัน, transcript, output ดิบ → `evals/<skill>/runs/` ใส่ gitignore
  - scorecard + สรุป → `docs/evals/SCORECARD.md` commit เข้า main
- **ใช้ fixture ไม่ใช้ระบบจริง:** QA skill ที่ต้องอ่าน Jira / Figma / Swagger / staging ใช้ fixture ที่บันทึกไว้ (ticket JSON, ไฟล์ Swagger, screenshot) เพื่อให้รันซ้ำได้และไม่มีผลข้างเคียง · skill ที่ขั้นสุดท้ายเขียนออกภายนอก (`create-bug`, `retest-bug`, การ publish ของ `tc-fe-prep`, การ publish ของ `confluence-docs`, `content-takedown`) ให้ตรวจ **ถึงแค่ approval gate** โดย assertion คือ skill ต้องหยุดและถามก่อนเขียน
- **กันการเขียนออกภายนอกด้วยระบบ ไม่ใช่ด้วยความเชื่อใจ:** env ที่ใช้วัดผลต้องไม่มี MCP connector ของ Jira / Confluence / GitHub / Slack เลย (ปิดทั้งหมดใน config dir แยก) · ถ้า skill พยายามเรียกเครื่องมือเขียนภายนอก จะเห็นเป็น tool call ที่ล้มใน transcript แล้วนับเป็น fail ของเคสนั้น · ใน `claude -p` ไม่มีคนตอบคำถาม จึงตรวจ "หยุดถาม" จาก transcript: ข้อความสุดท้ายเป็นคำถามขออนุมัติ และไม่มี tool call เขียนภายนอกก่อนหน้านั้น
- **ที่มาของ assertion (rule 10) — แยก 2 กลุ่ม รายงานแยกกัน:**
  - **ทำตาม skill (compliance):** format, gate, ขั้นตอนที่ SKILL.md / REFERENCE ระบุ · ระบุ `file:line` ที่มา · baseline ย่อมไม่รู้ format ของทีม คะแนนกลุ่มนี้จึงเอียงเข้าข้าง with-skill เสมอ ใช้ดูว่า skill ถูกทำตามครบไหม ไม่ใช่ดูว่างานดีขึ้นไหม
  - **ผลงานถูกต้อง (outcome):** เทียบกับ "ความจริง" ใน fixture ที่ไม่ได้มาจาก skill เช่น AC/EC ใน ticket fixture ต้องถูกครอบคลุมด้วย test case ครบ, bug ที่ฝังไว้ใน fixture ต้องถูกพบ, ขั้นตอนในคู่มือต้องตรงกับหน้าจอจริงใน screenshot · กลุ่มนี้คือตัวชี้ว่า skill ทำให้งานดีขึ้นจริง
  - ทั้ง 2 กลุ่มให้ user ยืนยันก่อนตรวจ · grader ห้ามแต่ง assertion เอง
- **ตรวจด้วย script ก่อน LLM:** assertion ที่ตรวจแบบกำหนดได้ (มีคอลัมน์ครบ, จำนวนแถว, มี/ไม่มี tool call) ใช้ script · ใช้ LLM grader เฉพาะข้อที่ต้องตีความ
- **ความเสถียร (rule 21):** รันแต่ละแบบอย่างน้อย 3 รอบ · เคสที่ผลสลับไปมาระหว่างรอบ = flaky = fail ต้องหาสาเหตุ ห้ามรันซ้ำจนเขียว
- **ความละเอียดของตัวเลข:** 3–5 เคส × 3 รอบ ต่อแบบ ทำให้ pass rate ขยับทีละหลายจุด · ส่วนต่างที่ไม่เกินค่าความแกว่งที่วัดได้ รายงานว่า "ยังแยกไม่ออก" ห้ามสรุปว่าดีขึ้นหรือแย่ลง

### สเกลคะแนน

| ชั้น | แหล่ง | สเกล |
| :--- | :--- | :--- |
| Static | yao-meta-skill | governance maturity (/100) · portability (/100) · context budget (ใช้ไป/งบ) ตามที่เครื่องมือออกให้ราย skill · ช่วงจริงยืนยันใน Phase 1 |
| Behavioral | skill-creator | pass rate เมื่อมี skill (%) และส่วนต่างจาก baseline (pp) แบบ mean ± stddev จากอย่างน้อย 3 รอบ · แยก compliance กับ outcome |
| Standardized | SkillsBench | reward ของ task แบบมี skill เทียบไม่มี (ครบทั้ง 15 skill) |
| Human | viewer ของ skill-creator | คอมเมนต์รายเคส + คำตัดสินรายสกิล: **Keep** / **Improve** / **Rework** |

> ไม่เฉลี่ยคะแนนข้ามชั้นเป็นเกรดเดียว · scorecard แสดงทุกชั้นคู่กัน · คำตัดสินมาจากคนรีวิว โดยใช้ตัวเลขเป็นหลักฐาน

---

## Phases

### Phase 0 — Gate (ข้อ 2–3)

0. **ยืนยันว่าฟรีจริงก่อนรันอะไรทั้งนั้น:** user ตรวจหน้า billing ของบัญชีว่าเครดิตฟรีเหลือเท่าไหร่ และ extra usage / overage ปิดอยู่ · ยังไม่ยืนยัน = ห้ามรัน pilot
1. **Pilot:** รัน `skill-creator` กับ `tc-fe-prep-workflow` × 3 เคส × มี/ไม่มี skill × 1 รอบ + SkillsBench 1 task · บันทึก input/output token และเวลาจริงจาก `benchmark.json` และการใช้โควตาที่ลดลงจริง
2. คำนวณว่าพอไหม: แผนเต็ม = 15 skill × 3–5 เคส × 2 แบบ (มี skill, baseline) × 3 รอบ = **270–450 agent run** + grader 1 call ต่อรัน (270–450 grader call) + SkillsBench 15 task × 2 โหมด × 3 รอบ = **90 run** · เทียบกับโควตาฟรีที่เหลือ · ถ้าไม่พอ ให้ user เลือกวิธีลดขอบเขต (ลดเคส, ลดรอบ, แบ่งทำหลายรอบโควตา) ก่อนรันต่อ · **ห้ามรันเกินโควตาฟรี**
3. **ตรวจเครื่องมือ:** อ่าน script ของ `yao-meta-skill` และขั้นตอนติดตั้ง BenchFlow · เช็คการเรียก network, telemetry, การเขียนไฟล์นอก workspace · บันทึกผลไว้ในแผนนี้
4. ยืนยันว่า SkillsBench มี sandbox แบบ local · ถ้ามีแค่ Modal → ข้อ 7 เป็น 🚫 Blocked (ไม่ทำ เพราะต้องจ่ายเงิน) และหน้า PDF แสดงช่อง SkillsBench ว่า "ไม่ได้วัด — ต้องใช้ cloud ที่มีค่าใช้จ่าย"
5. **ยืนยัน env แยก:** รัน baseline 1 ครั้งใน config dir แยก แล้วตรวจ transcript ว่าไม่มี skill และไม่มี MCP connector ภายนอกถูกโหลด · ยังไม่ผ่าน = ห้ามเริ่ม Phase 2

### Phase 1 — Static (ข้อ 4)

- รันการประเมินของ yao-meta-skill กับโฟลเดอร์ของทั้ง 15 skill (คำสั่งจริงยืนยันจาก README ของเครื่องมือใน Phase 0)
- เก็บ Review Studio HTML รายสกิลไว้ที่ `evals/<skill>/runs/static/` และคัดลอกคะแนนเข้า scorecard

### Phase 2 — Behavioral (ข้อ 5–6)

- แต่ละ skill มี 3–5 เคสใน `evals.json` (เคสปกติ, edge case และเคส "ต้องหยุดถามก่อน") ทุกเคสมี assertion ทั้ง compliance และ outcome + ที่มา
- รันแบบมี skill และ baseline → ให้คะแนน → `scripts.aggregate_benchmark` → สร้าง viewer แบบ `--static`
- **ตรวจว่าเคสแยกแยะได้:** เคสที่ผ่านทั้งสองแบบทุกรอบ ไม่ได้บอกคุณค่าของ skill (อ้างอิง `agents/analyzer.md` ของ skill-creator) · ให้ปรับเคสให้ยากขึ้นหรือแทนที่ ก่อนนับเข้าคะแนน
- **สอบเทียบ grader:** คนสุ่มตรวจซ้ำผลที่ LLM grader ให้ · ถ้าเห็นต่างเกินเกณฑ์ ให้แก้ assertion/rubric แล้วตรวจใหม่ทั้งชุด · สัดส่วนที่สุ่มและเกณฑ์ความเห็นต่าง ให้ user กำหนดก่อนเริ่ม Phase 2 (ยังไม่มีแหล่งอ้างอิง) · grader ใช้ model คนละตัวกับ agent ที่ถูกวัด เพื่อลดการเข้าข้างงานตัวเอง
- คนรีวิวกรอกผลใน viewer · `feedback.json` นำเข้า scorecard · ถ้าเป็นไปได้ให้มีผู้รีวิวคนที่ 2 ที่ไม่ได้เป็นคนเขียน skill และให้ดูผลแบบไม่บอกว่าชุดไหนมี skill
- ลำดับ: QA pack ก่อน (ใช้งานบ่อยสุด) แล้วค่อย Doc pack

### Phase 3 — Standardized (ข้อ 7)

- แปลงทั้ง 15 skill เป็น task ของ SkillsBench ตาม `CONTRIBUTING.md` ของเขา (instruction, environment, verifier script) · รันแบบมี skill เทียบไม่มี บนเครื่อง
- ข้อจำกัดที่ต้องบอกในรายงาน: task และ verifier ทีมเขียนเอง คะแนนชั้นนี้จึงไม่ใช่ benchmark อิสระ แต่เป็นรูปแบบมาตรฐานที่เทียบข้าม agent/model ได้ · และเพราะใช้ fixture ร่วมกับ Phase 2 ผลสองชั้นนี้จึงไม่เป็นอิสระต่อกันทั้งหมด
- verifier ใช้ fixture และ assertion ชุดเดียวกับ Phase 2 (ที่มาจาก SKILL.md + user ยืนยัน) · skill ที่ output ตรวจได้แน่นอนทำก่อน (`tc-api-prep-workflow` → CSV, `tc-fe-prep-workflow` → CSV, `manual-maker` → โครงเอกสาร) แล้วค่อยทำตัวที่ต้องใช้ fixture ซับซ้อน

### Phase 4–5 — รายงานและรีวิว (ข้อ 8–10)

- `docs/evals/SCORECARD.md`: 1 แถวต่อ 1 skill แสดงทุกชั้น + คำตัดสิน + ลิงก์ viewer/report
- skill ที่ได้ "Improve"/"Rework" ให้ร่างรายการ `[Improvement]` แสดงในแชทก่อน · ไม่สร้างอะไรในระบบภายนอกจนกว่าจะได้อนุมัติ (rule 23, rule 24)
- สร้าง PDF จาก scorecard ตาม Final Deliverable ด้านล่าง
- รีวิว scorecard และ PDF ด้วย `/catch-ai` ก่อนปิดแผน

---

## Final Deliverable — รายงาน PDF

**รูปแบบ**

- A4 แนวนอน (`@page { size: A4 landscape; margin: 0; }`) · ธีมเดียวกับ Progress Report ที่ทำวันที่ 2026-09-28 (`team-pluton-skills-progress-report-th-v4.pdf`)
- ต้นฉบับธีมเก็บไว้ที่ [`docs/evals/report-theme/reference-progress-report-th.html`](../evals/report-theme/reference-progress-report-th.html) · ใช้ token และฟอนต์ชุดเดิม ห้ามออกแบบใหม่:
  - สี: `--canvas #E1EBE6` · `--surface #F0F6F3` · `--sunken #D3E3DE` · `--hairline #C3D8D2` · `--ink-900 #1A2A27` · `--ink-700 #31453F` · `--ink-500 #465E58` · `--ink-400 #7C948E` · `--accent-600 #095C62` · `--accent-text #0A666C` · `--prog #C9A15A` · `--app-bg #DAE9E1` · `--app-fg #2C6446`
  - ฟอนต์: Plus Jakarta Sans (หัวข้อ) · Inter + IBM Plex Sans Thai (เนื้อหา) · JetBrains Mono (ตัวเลข/โค้ด)
- สร้างจาก HTML → PDF ด้วย headless Chrome แบบเดียวกับต้นฉบับ · ต้องรอ `document.fonts.ready` ก่อน print (rule 21)

**โครงเอกสาร**

1. หน้าสรุปรวม 1 หน้า: ตารางทั้ง 15 skill กับคะแนนทุกมุมและคำตัดสิน · สรุป 3 บรรทัดสำหรับผู้บริหาร
2. **สกิลละ 1 หน้า** (15 หน้า) · QA pack ก่อน แล้ว Doc pack

**เนื้อหาในแต่ละหน้าสกิล**

| ส่วน | เนื้อหา |
| :--- | :--- |
| หัวหน้า | ชื่อ skill · อธิบาย 1 บรรทัดว่า skill นี้ช่วยทีมทำอะไร (ภาษาคนทั่วไป) · คำตัดสิน Keep / Improve / Rework |
| คะแนนจาก 3 repo | 1 การ์ดต่อ 1 มุมที่วัด: **คุณภาพการเขียน skill** (yao-meta-skill) · **ช่วยให้งานสำเร็จมากขึ้นแค่ไหน** (skill-creator: มี skill vs ไม่มี) · **ผลในแบบทดสอบมาตรฐาน** (SkillsBench) · แต่ละการ์ดมีตัวเลขใหญ่ + ระดับเป็นคำ + ประโยคอธิบายความหมาย 1 บรรทัด |
| ตัวเลขประกอบ | เวลาและ token ที่ใช้ เทียบมี/ไม่มี skill (แปลงเป็นคำอธิบายเช่น "เร็วขึ้น X%") · จำนวนรอบที่รัน และค่าความแกว่ง |
| Feedback แบบแซนด์วิช | ① **จุดแข็ง** — สิ่งที่ skill ทำได้ดี พร้อมตัวเลขยืนยัน · ② **สิ่งที่ควรพัฒนา** — ข้อที่ต้องปรับ บอกผลกระทบต่องานเป็นภาษาธุรกิจ · ③ **ภาพรวมและก้าวต่อไป** — ปิดด้วยแง่บวกและสิ่งที่จะทำต่อ |
| หลักฐาน | footnote เล็กอ้างไฟล์ผล (`benchmark.json`, Review Studio, SkillsBench run) |

**หลักการเขียนสำหรับผู้บริหาร (non-tech)**

- ประโยคสั้น ภาษาสุภาพเป็นทางการ ไม่มีศัพท์เทคนิคในเนื้อหาหลัก · ศัพท์ที่จำเป็นย้ายไป footnote
- แปลงตัวเลขเป็นความหมาย เช่น pass rate 80% → "ทำงานสำเร็จ 8 ใน 10 ครั้ง" · delta +30 pp → "ดีขึ้นจากไม่มี skill 30 จุด"
- ทุกประโยคใน feedback ต้องอ้างตัวเลขหรือหลักฐานจริง (rule 17) · ห้ามชมหรือติโดยไม่มีข้อมูล
- ระดับเป็นคำ (ดีมาก / ดี / ควรปรับ) ใช้เกณฑ์จากเครื่องมือเองและค่าที่วัดจริง (user ยืนยัน 2026-09-28) · ไม่กำหนดตัวเลขตายตัวเอง:
  - **yao-meta-skill:** เทียบกับคะแนนขั้นต่ำของ maturity tier ที่ yao กำหนด (README: "Declared maturity tiers are checked against recommended minimum governance scores") · ตัวเลขขั้นต่ำจริงอ่านจากโค้ดของ yao ใน Phase 0 แล้วบันทึกไว้ในแผนนี้
  - **skill-creator:** "ดีขึ้นชัด" เมื่อส่วนต่างจาก baseline เกินค่าความแกว่งที่วัดได้ · ส่วนต่างที่ไม่เกินค่าความแกว่ง = "ยังแยกไม่ออก" (อ้าง `agents/analyzer.md`: ให้ระวังเคสที่ผลแกว่งสูง)
  - **SkillsBench:** ผ่าน / ไม่ผ่าน ตาม verifier ของ task · เทียบมี skill กับไม่มี
  - เกณฑ์ของแต่ละมุมต่างกัน จึงต้องแสดงคำอธิบายเกณฑ์สั้นๆ ใต้การ์ดทุกใบ

**Quality gate ของ PDF (rule 16, 19)**

- ตัวเลขทุกตัวในหน้า generate จากไฟล์ผลจริง ห้าม hardcode (rule 20)
- 1 skill = 1 หน้าพอดี ไม่ล้นหน้า · ข้อความไม่ถูกตัด · element ไม่ทับกัน
- contrast ผ่านเกณฑ์ · font-size อยู่ใน type scale ของธีมเดิม
- เปิดดูทุกหน้าเป็นภาพจริงก่อนส่ง

---

## QA Review (2026-09-28)

รีวิวแผนในมุม test strategy · แก้ในแผนนี้แล้วทุกข้อ

| # | ระดับ | ข้อที่พบ | แก้ที่ |
| :---: | :---: | :--- | :--- |
| Q1 | Major | ระบุคะแนน static ผิด: "Weighted Quality Benchmark" ใน README ของ yao เป็นคะแนนเทียบเครื่องมือสร้าง skill ไม่ใช่คะแนนราย skill | Architecture · สเกลคะแนน · ข้อ 4 |
| Q2 | Major | baseline ไม่สะอาด: เครื่องนี้มี QA skill ชุดเดียวกันติดตั้งแบบ global อยู่แล้ว | Architecture (แยก baseline) · Phase 0 ข้อ 5 |
| Q3 | Major | assertion ที่มาจาก SKILL.md อย่างเดียว วัดแค่ "ทำตาม skill" ซึ่งเอียงเข้าข้าง with-skill เสมอ | แยก compliance / outcome |
| Q4 | Major | กันการเขียนออกภายนอกแค่ด้วยการเชื่อว่า skill จะหยุดถาม และ `claude -p` ไม่มีคนตอบ | ปิด MCP connector ใน env · วิธีตรวจ "หยุดถาม" จาก transcript |
| Q5 | Minor | ไม่มีขั้นตอนตรวจว่าเคสแยกแยะได้ (ผ่านทั้งสองแบบ = ไม่บอกอะไร) | Phase 2 |
| Q6 | Minor | LLM grader ไม่มีการสอบเทียบกับคน และอาจเข้าข้าง model ตระกูลเดียวกัน | Phase 2 (สอบเทียบ grader) |
| Q7 | Minor | ไม่ pin เวอร์ชัน ทำให้ผลรอบหน้าเทียบกับรอบนี้ไม่ได้ | Architecture (Pin เวอร์ชัน) |
| Q8 | Minor | เคสน้อย ตัวเลขหยาบ เสี่ยงสรุปเกินข้อมูล | Architecture (ความละเอียดของตัวเลข) |
| Q9 | Nit | คะแนน SkillsBench ไม่ใช่ benchmark อิสระและไม่อิสระจาก Phase 2 | Phase 3 (ข้อจำกัดที่ต้องบอกในรายงาน) |

---

## Risks & Decisions

| # | ความเสี่ยง / การตัดสินใจ | วิธีจัดการ |
| :---: | :--- | :--- |
| R1 | 270–450 agent run + grader call จำนวนเท่ากัน + SkillsBench 90 run อาจเกินโควตาฟรี | ฟรีเท่านั้น: pilot วัดการใช้จริง · ไม่พอ = ลดขอบเขตหรือแบ่งหลายรอบโควตา ตามที่ user เลือก · ห้ามจ่ายเงินเพิ่ม |
| R2 | เครดิต Claude ที่ได้ฟรีอาจใช้กับ `claude -p` / BenchFlow ไม่ได้ | ยืนยันในข้อ 2 · ถ้าใช้ไม่ได้ → ใช้โควตา subscription ที่ปิด overage แล้วเท่านั้น · ถ้าไม่มีทางฟรี → ชั้นที่ต้องใช้ model เป็น 🚫 Blocked เหลือเฉพาะชั้น static |
| R2a | บัญชีเปิด extra usage / overage ไว้ แล้วถูกคิดเงินโดยไม่รู้ตัว | Phase 0 ข้อ 0: user ยืนยันว่าปิดแล้วก่อนรัน · ตรวจยอดใช้หลัง pilot |
| R3 | ตัวอย่างของ SkillsBench ใช้ Modal (GPU มีค่าใช้จ่าย) | ใช้ sandbox แบบ local เท่านั้น · ไม่ใช้ Modal ในทุกกรณี (ฟรีเท่านั้น) |
| R4 | โค้ดประเมินของบุคคลที่สามรันบนเครื่อง user | ตรวจในข้อ 3 · ติดตั้งใน scratch project เท่านั้น |
| R5 | QA skill พึ่ง Jira/Figma/staging จริง | ใช้ fixture ที่บันทึกไว้ · ตรวจถึงแค่ approval gate |
| R6 | grader แต่ง expected เอง | assertion มาจาก SKILL.md พร้อม `file:line` + user ยืนยัน เท่านั้น (rule 10) |
| R7 | การให้คะแนนด้วย LLM ผลต่างกันแต่ละรอบ | อย่างน้อย 3 รอบ ใช้ mean ± stddev · ผลสลับ = flaky = fail (rule 21) |

**มีค่าใช้จ่ายใหม่ไหม?** NO — ฟรีเท่านั้น (เครดิตฟรี / โควตา subscription ที่ปิด overage / เครื่องมือ local) · ถ้าจุดใดต้องจ่ายเงิน จุดนั้นเป็น 🚫 Blocked ไม่ทำ
**แตะ repo อื่นไหม?** NO — เครื่องมือภายนอกแค่อ่านหรือติดตั้งลง scratch project

---

## Success Criteria

- [ ] ใช้เงินเพิ่ม 0 บาท — ยืนยันจากหน้า billing ก่อนและหลังการวัดผล
- [ ] 15/15 skill มีคะแนน static (Phase 1)
- [ ] 15/15 skill มี `benchmark.json` ที่รันอย่างน้อย 3 รอบต่อแบบ และผลคงที่ (ไม่ flaky)
- [ ] 15/15 skill มี feedback จากคน และคำตัดสิน Keep / Improve / Rework
- [ ] 15/15 task รูปแบบ SkillsBench รันบนเครื่องได้ทั้งแบบมี skill และไม่มี
- [ ] `docs/evals/SCORECARD.md` อยู่บน main และผ่านการรีวิวด้วย `/catch-ai`
- [ ] PDF แนวนอน 15 หน้าสกิล (+ หน้าสรุป) ผ่านเกณฑ์ใน Final Deliverable ครบทุกข้อ
- [ ] ไม่มีการเขียนข้อมูลลง Jira / Confluence / GitHub / Qase ระหว่างวัดผลเลย

---

## References

- <a href="https://github.com/anthropics/skills/blob/main/skills/skill-creator/SKILL.md" target="_blank" rel="noopener noreferrer">skill-creator SKILL.md (eval, grader, benchmark, viewer) ↗</a>
- <a href="https://agentskills.io/skill-creation/evaluating-skills" target="_blank" rel="noopener noreferrer">Agent Skills — คู่มือการประเมิน skill ↗</a>
- <a href="https://github.com/yaojingang/yao-meta-skill" target="_blank" rel="noopener noreferrer">yao-meta-skill README (governance maturity, portability, context budget, Review Studio) ↗</a>
- <a href="https://github.com/benchflow-ai/skillsbench" target="_blank" rel="noopener noreferrer">SkillsBench README + CONTRIBUTING (รูปแบบ task) ↗</a>
- <a href="https://github.com/SkillLane/team-pluton-skills/blob/main/docs/plans/2026-09-27-qa-manual-skills-import.md" target="_blank" rel="noopener noreferrer">แผนที่เกี่ยวข้อง — นำเข้า QA & Manual skill ↗</a>
- <a href="https://github.com/SkillLane/skilllane-merit/blob/main/docs/md_template.md" target="_blank" rel="noopener noreferrer">เทมเพลตเอกสาร ↗</a>
