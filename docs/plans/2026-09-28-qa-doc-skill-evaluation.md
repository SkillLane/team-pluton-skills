# วัดผล QA & Doc Skill (skill-creator · yao-meta-skill · SkillsBench) — Master Plan

> Owner: @Thitic9203 · Updated: 2026-09-28 · Scope: วัดคุณภาพ skill ใน repo นี้ ได้แก่ **QA pack** (12 skill) และ **Doc pack** (3 skill) ให้ได้คะแนนเป็นตัวเลข มีสเกล และมี feedback เป็นข้อความรายสกิล โดยใช้เครื่องมือประเมินภายนอก 3 ตัว · รันบนเครื่อง local เท่านั้น — ไม่ใช้ Modal / cloud GPU และไม่เขียนข้อมูลลง Jira / Confluence / GitHub issue ระหว่างวัดผล

> Format: skilllane-merit `docs/md_template.md` · การแก้เอกสาร merge เข้า `main` ตรง (global rule 4) · โค้ด eval harness และ fixture ต้องผ่าน PR

---

## Implementation Progress

| No. | Topic | Status | PR/Commit |
| :---: | :--- | :---: | :--- |
| 1 | เอกสารแผน → `docs/plans/` บน main | ✅ | <a href="https://github.com/SkillLane/team-pluton-skills/commit/381c828" target="_blank" rel="noopener noreferrer">381c828 ↗</a> (2026-09-28) |
| 2 | Phase 0 — cost gate: รัน pilot 1 skill × 3 เคส วัด token จริง คำนวณประมาณการ แล้วขออนุมัติเป็นลายลักษณ์อักษร (rule 3) | ⬜ | — |
| 3 | Phase 0 — ตรวจเครื่องมือ: security review ของ `yao-meta-skill` และ `skillsbench`/BenchFlow · ยืนยันว่ามี sandbox แบบ local (ไม่ใช่ Modal) | ⬜ | — |
| 4 | Phase 1 — คะแนน static ของทั้ง 15 skill ด้วย `yao-meta-skill` (lint + Review Studio HTML) | ⬜ | — |
| 5 | Phase 2 — สร้างชุดเคส (`evals/evals.json`) + fixture รายสกิล · assertion อ้างจาก SKILL.md ของแต่ละสกิล และให้ user ยืนยันก่อนใช้ | ⬜ | — |
| 6 | Phase 2 — รันแบบมี skill เทียบ baseline ด้วย `skill-creator` → `benchmark.json` + viewer + `feedback.json` | ⬜ | — |
| 7 | Phase 3 — แปลง 2–3 skill เป็น task รูปแบบ SkillsBench แล้วรัน `bench eval run` บนเครื่อง | ⬜ | — |
| 8 | Phase 4 — scorecard `docs/evals/SCORECARD.md` (คะแนน สเกล feedback รายสกิล) + รายการ improvement | ⬜ | — |
| 9 | Phase 5 — รีวิว scorecard ด้วย `/catch-ai` แล้วปิดแผน → `docs/plans/done/` | ⬜ | — |

> **Status legend:** ✅ Done · 🟡 In progress · ⬜ To Do · ❌ Failed · 🚫 Blocked
>
> **Updated:** 28/09/2026, 18:33 (Bangkok)

**สถานะสรุป:** 🟡 1/9 — แผนอยู่บน main แล้ว รอผ่าน cost gate (ข้อ 2) ก่อนรันจริง — ยังไม่มีการเรียก model API หรือใช้เครดิตใดๆ

---

## Goal / Objectives

- **เป้าหลัก:** ทุก skill ในขอบเขตมีแถวใน scorecard ครบ 3 อย่าง คือ (a) คะแนนคุณภาพแบบ static (b) ส่วนต่าง pass rate ระหว่างมี skill กับ baseline แบบ mean ± stddev (c) feedback เป็นข้อความจากคนรีวิว
- **เป้ารอง:** ได้ eval harness ที่ใช้ซ้ำได้ (`evals/` รายสกิล + fixture) เมื่อแก้ QA/Doc skill ในอนาคตจะวัดผลใหม่ได้ด้วยคำสั่งเดียว
- **Stretch:** 2–3 skill อยู่ในรูปแบบ task ของ SkillsBench เพื่อเทียบผลกับ agent/model ภายนอกได้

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
| <a href="https://github.com/yaojingang/yao-meta-skill" target="_blank" rel="noopener noreferrer">yaojingang/yao-meta-skill ↗</a> | 2,679 | คุณภาพของตัว package แบบ static: trigger, output contract, context cost, governance gate | คะแนน weighted quality benchmark · หน้า Review Studio HTML |
| <a href="https://github.com/benchflow-ai/skillsbench" target="_blank" rel="noopener noreferrer">benchflow-ai/skillsbench ↗</a> | 1,819 | task มาตรฐานที่มี verifier · `--skill-mode with-skill` เทียบกับไม่มี skill | reward ของ task แยกตามโหมด เทียบข้าม agent/model ได้ |

- **Runner:** Claude Code แบบ headless (`claude -p`) สำหรับรัน skill-creator · BenchFlow CLI (`uv tool install benchflow`) สำหรับ task ของ SkillsBench
- **Environment:** local เท่านั้น · sandbox ของ SkillsBench ใช้แบบ local/Docker **ถ้า BenchFlow รองรับ** (ยืนยันในข้อ 3) · ห้ามใช้ `--sandbox modal` จนกว่าจะได้อนุมัติแยก
- **Auth / Access:** ใช้แค่ model API key · ต้องยืนยันในข้อ 2 ก่อนรันว่าเครดิตไหนจ่าย (เครดิต Claude ที่ได้ฟรี · Console API หรือ claude.ai)
- **ที่ติดตั้งเครื่องมือ:** ติดตั้ง `yao-meta-skill` และ `skill-creator` ไว้ใน `.claude/skills/` ของ scratch project **ไม่ใช่** `~/.claude/skills` (global rule 23)
- **Storage / State:**
  - `evals/<skill>/evals.json` + `evals/<skill>/fixtures/` → commit (ผ่าน PR)
  - workspace ของแต่ละรัน, transcript, output ดิบ → `evals/<skill>/runs/` ใส่ gitignore
  - scorecard + สรุป → `docs/evals/SCORECARD.md` commit เข้า main
- **ใช้ fixture ไม่ใช้ระบบจริง:** QA skill ที่ต้องอ่าน Jira / Figma / Swagger / staging ใช้ fixture ที่บันทึกไว้ (ticket JSON, ไฟล์ Swagger, screenshot) เพื่อให้รันซ้ำได้และไม่มีผลข้างเคียง · skill ที่ขั้นสุดท้ายเขียนออกภายนอก (`create-bug`, `retest-bug`, การ publish ของ `tc-fe-prep`, การ publish ของ `confluence-docs`, `content-takedown`) ให้ตรวจ **ถึงแค่ approval gate** โดย assertion คือ skill ต้องหยุดและถามก่อนเขียน
- **ที่มาของ assertion (rule 10):** expected ทุกข้อมาจาก SKILL.md / REFERENCE ของ skill นั้นเอง (output, gate, format ที่ระบุไว้) · ทุกเคสระบุ `file:line` ที่มา และให้ user ยืนยันก่อนตรวจ · grader ห้ามแต่ง assertion เอง
- **ความเสถียร (rule 21):** รันแต่ละแบบอย่างน้อย 3 รอบ · เคสที่ผลสลับไปมาระหว่างรอบ = flaky = fail ต้องหาสาเหตุ ห้ามรันซ้ำจนเขียว

### สเกลคะแนน

| ชั้น | แหล่ง | สเกล |
| :--- | :--- | :--- |
| Static | yao-meta-skill | ใช้ weighted score ของเครื่องมือตามจริง (0–100 ถ้าช่วงของเครื่องมือเป็นแบบนั้น — ยืนยันใน Phase 1) |
| Behavioral | skill-creator | pass rate เมื่อมี skill (%) และส่วนต่างจาก baseline (pp) แบบ mean ± stddev จากอย่างน้อย 3 รอบ |
| Standardized | SkillsBench | reward ของ task แบบมี skill เทียบไม่มี (เฉพาะบางสกิล) |
| Human | viewer ของ skill-creator | คอมเมนต์รายเคส + คำตัดสินรายสกิล: **Keep** / **Improve** / **Rework** |

> ไม่เฉลี่ยคะแนนข้ามชั้นเป็นเกรดเดียว · scorecard แสดงทุกชั้นคู่กัน · คำตัดสินมาจากคนรีวิว โดยใช้ตัวเลขเป็นหลักฐาน

---

## Phases

### Phase 0 — Gate (ข้อ 2–3)

1. **Cost pilot:** รัน `skill-creator` กับ `tc-fe-prep-workflow` × 3 เคส × มี/ไม่มี skill × 1 รอบ · บันทึก input/output token และเวลาจริงจาก `benchmark.json`
2. คำนวณประมาณการ: 15 skill × 3–5 เคส × 2 แบบ (มี skill, baseline) × 3 รอบ = **270–450 agent run** บวก grader 1 call ต่อรัน (270–450 grader call) · ใส่ตัวเลข (token และ USD ตามราคาปัจจุบัน) ไว้ในแผนนี้ แล้วขออนุมัติเป็นลายลักษณ์อักษร · **ห้ามรันเต็มชุดก่อนได้อนุมัติ**
3. **ตรวจเครื่องมือ:** อ่าน script ของ `yao-meta-skill` และขั้นตอนติดตั้ง BenchFlow · เช็คการเรียก network, telemetry, การเขียนไฟล์นอก workspace · บันทึกผลไว้ในแผนนี้
4. ยืนยันว่า SkillsBench มี sandbox แบบ local · ถ้ามีแค่ Modal → ข้อ 7 เป็น 🚫 Blocked และขออนุมัติแยก

### Phase 1 — Static (ข้อ 4)

- รันการประเมินของ yao-meta-skill กับโฟลเดอร์ของทั้ง 15 skill (คำสั่งจริงยืนยันจาก README ของเครื่องมือใน Phase 0)
- เก็บ Review Studio HTML รายสกิลไว้ที่ `evals/<skill>/runs/static/` และคัดลอกคะแนนเข้า scorecard

### Phase 2 — Behavioral (ข้อ 5–6)

- แต่ละ skill มี 3–5 เคสใน `evals.json` (เคสปกติ, edge case และเคส "ต้องหยุดถามก่อน") ทุกเคสมี assertion + `file:line` ที่มา
- รันแบบมี skill และ baseline → ให้คะแนน → `scripts.aggregate_benchmark` → สร้าง viewer แบบ `--static`
- คนรีวิว (เจ้าของงาน QA) กรอกผลใน viewer · `feedback.json` นำเข้า scorecard
- ลำดับ: QA pack ก่อน (ใช้งานบ่อยสุด) แล้วค่อย Doc pack

### Phase 3 — Standardized (ข้อ 7)

- เลือก 2–3 skill ที่ output ตรวจได้แน่นอน (ตัวเลือก: `tc-api-prep-workflow` → CSV, `tc-fe-prep-workflow` → CSV, `manual-maker` → โครงเอกสาร)
- แปลงแต่ละตัวเป็น task ของ SkillsBench ตาม `CONTRIBUTING.md` ของเขา (instruction, environment, verifier script) · รันแบบมี skill เทียบไม่มี บนเครื่อง

### Phase 4–5 — รายงานและรีวิว (ข้อ 8–9)

- `docs/evals/SCORECARD.md`: 1 แถวต่อ 1 skill แสดงทุกชั้น + คำตัดสิน + ลิงก์ viewer/report
- skill ที่ได้ "Improve"/"Rework" ให้ร่างรายการ `[Improvement]` แสดงในแชทก่อน · ไม่สร้างอะไรในระบบภายนอกจนกว่าจะได้อนุมัติ (rule 23, rule 24)
- รีวิว scorecard ด้วย `/catch-ai` ก่อนปิดแผน

---

## Risks & Decisions

| # | ความเสี่ยง / การตัดสินใจ | วิธีจัดการ |
| :---: | :--- | :--- |
| R1 | ค่า model API จาก 270–450 agent run + grader call จำนวนเท่ากัน | pilot ใน Phase 0 + ประมาณการเป็นตัวเลข + ขออนุมัติเป็นลายลักษณ์อักษร (rule 3) · บันทึกการอนุมัติในแผนนี้และใน `RISK_REGISTER.md` |
| R2 | เครดิต Claude ที่ได้ฟรีอาจใช้เป็น API credit ไม่ได้ | ยืนยันในข้อ 2 · ถ้าใช้ไม่ได้ → ถามก่อนใช้ key ที่มีค่าใช้จ่าย |
| R3 | ตัวอย่างของ SkillsBench ใช้ Modal (GPU มีค่าใช้จ่าย) | ใช้ sandbox แบบ local เท่านั้น · Modal ต้องขออนุมัติแยก |
| R4 | โค้ดประเมินของบุคคลที่สามรันบนเครื่อง user | ตรวจในข้อ 3 · ติดตั้งใน scratch project เท่านั้น |
| R5 | QA skill พึ่ง Jira/Figma/staging จริง | ใช้ fixture ที่บันทึกไว้ · ตรวจถึงแค่ approval gate |
| R6 | grader แต่ง expected เอง | assertion มาจาก SKILL.md พร้อม `file:line` + user ยืนยัน เท่านั้น (rule 10) |
| R7 | การให้คะแนนด้วย LLM ผลต่างกันแต่ละรอบ | อย่างน้อย 3 รอบ ใช้ mean ± stddev · ผลสลับ = flaky = fail (rule 21) |

**มีค่าใช้จ่ายใหม่ไหม?** YES — ค่า model API · บล็อกไว้จนกว่าข้อ 2 จะได้อนุมัติ
**แตะ repo อื่นไหม?** NO — เครื่องมือภายนอกแค่อ่านหรือติดตั้งลง scratch project

---

## Success Criteria

- [ ] ประมาณการค่าใช้จ่ายได้รับอนุมัติเป็นลายลักษณ์อักษรก่อนรันเต็มชุด
- [ ] 15/15 skill มีคะแนน static (Phase 1)
- [ ] 15/15 skill มี `benchmark.json` ที่รันอย่างน้อย 3 รอบต่อแบบ และผลคงที่ (ไม่ flaky)
- [ ] 15/15 skill มี feedback จากคน และคำตัดสิน Keep / Improve / Rework
- [ ] 2–3 task รูปแบบ SkillsBench รันบนเครื่องได้ทั้งแบบมี skill และไม่มี
- [ ] `docs/evals/SCORECARD.md` อยู่บน main และผ่านการรีวิวด้วย `/catch-ai`
- [ ] ไม่มีการเขียนข้อมูลลง Jira / Confluence / GitHub / Qase ระหว่างวัดผลเลย

---

## References

- <a href="https://github.com/anthropics/skills/blob/main/skills/skill-creator/SKILL.md" target="_blank" rel="noopener noreferrer">skill-creator SKILL.md (eval, grader, benchmark, viewer) ↗</a>
- <a href="https://agentskills.io/skill-creation/evaluating-skills" target="_blank" rel="noopener noreferrer">Agent Skills — คู่มือการประเมิน skill ↗</a>
- <a href="https://github.com/yaojingang/yao-meta-skill" target="_blank" rel="noopener noreferrer">yao-meta-skill README (weighted quality benchmark, Review Studio) ↗</a>
- <a href="https://github.com/benchflow-ai/skillsbench" target="_blank" rel="noopener noreferrer">SkillsBench README + CONTRIBUTING (รูปแบบ task) ↗</a>
- <a href="https://github.com/SkillLane/team-pluton-skills/blob/main/docs/plans/2026-09-27-qa-manual-skills-import.md" target="_blank" rel="noopener noreferrer">แผนที่เกี่ยวข้อง — นำเข้า QA & Manual skill ↗</a>
- <a href="https://github.com/SkillLane/skilllane-merit/blob/main/docs/md_template.md" target="_blank" rel="noopener noreferrer">เทมเพลตเอกสาร ↗</a>
