# Template Repo Completion & Rollout Plan

> **For agentic workers:** Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** ทำให้ `team-pluton-skills` มี skill files ที่ครบครันและทดสอบแล้ว จนสามารถ copy เข้า project จริงได้ทันที

**Tech Stack:** Markdown, AI slash commands (Claude Code / Cursor / Copilot / Gemini), GitHub

---

## สรุปสำหรับ Lead (อัปเดต 13 Nov 2026)

**ความคืบหน้า (เกณฑ์หลัก):** สกิลพร้อมใช้ **24/33 (73%)** — QA 14/14 · Documentation 3/3 · Team 1/1 · Engineer 6/12 · Product 0/3 ([วิธีวัด](#progress-metric))

**ภาพรวม:** ขั้นตาม Action Plan เสร็จ 3/16 (19%) · สกิล QA อัปเดตครบและใช้ทำงานจริงใน OLS และ Pyrite แล้ว · Phase 1 เหลือเติมความเชี่ยวชาญสกิล Product (Step 3) และ Engineer (Step 4) และทดสอบกับระบบจริง (Step 6–6a) · Phase 2–3 ยังไม่เริ่ม · plugin v1.1.7

**ใหม่ตั้งแต่ 28 Sep 2026**
- สกิล QA ซิงก์จาก helix อัตโนมัติทุกวัน (`helix-sync.yml` 02:17 UTC) พร้อมอัปเดตเอกสารในครั้งเดียว · release แรกที่ bot ซิงก์เอง helix v1.5.197 (#34, #35, #38) · ได้คำสั่งใหม่ `/eng-qa-tc-change-format`
- สกิล QA 13 ตัวใช้ทำงานจริงใน OLS และ Pyrite (ยืนยันโดยเจ้าของงาน 13 Nov 2026)
- เพิ่มสกิล Engineer 6 ตัว: `eng-remote-infra`, `eng-bug-family-hunter`, `eng-business-rule-drift-mapper`, `eng-upgrade-behavior-diff`, `eng-permission-delta-witness`, `eng-pr-slicer` (#41)
- ร่างประกาศทีมเรื่อง Helix sync พร้อมแล้ว ยังไม่ส่ง ([notice-draft](wayfinder-helix-sync/notice-draft.md))

**เสร็จแล้ว**
- ทุกสกิลเรียกใช้ได้ **33 คำสั่ง** (pm-eng 17 · QA 13 · Manual 3) — e2e บน main ผ่าน 26/26 (#28) · e2e cases เพิ่มเป็น 33 ใน #34–#41
- ทุกสกิลมี owner และระบุว่าต่อยอดที่ไหน · validator fail ถ้ามีสกิลไม่มี owner (#29)
- นำเข้า QA pack (helix + ols-qa) และ Manual pack พร้อม installer ติดตั้งลง project ทีละ pack (#27)
- `pm-prd` ออก PRD ตาม PRD-format ของทีม (Confluence) และ `pm-issue` ออก Jira card 8 section — config อยู่ใน `CLAUDE.md` หัวข้อ PM Skill Configuration (#31, #32)
- มี validator รันใน CI ทุก PR ที่แตะ `.claude/` หรือ `scripts/` และเอกสาร onboarding + แผนที่เอกสาร ([ONBOARDING](../ONBOARDING.md))

**ต้องการจาก Lead**
1. กำหนดกรอบเวลา (เดือน/วัน) ปิดงานอัปเดตสกิล และเริ่มใช้จริงกับ project
2. เลือก pilot project สำหรับ Phase 2 แบบที่ใช้ทุกสกิล
3. อนุมัติสิทธิ์ Jira, Confluence, Figma, Slack และ ticket ทดสอบ สำหรับ Step 6a

## Owner Backlog

baseline ทุกตัวเรียกใช้ได้แล้ว · อยู่ระหว่างเติมความเชี่ยวชาญให้ครบทุกสกิล · owner แก้ในไฟล์ของตัวเอง ([วิธีต่อยอด](../../CONTRIBUTING.md#ownership-table))

| Owner | Skill (คำสั่ง) | สถานะ | ที่ต้องเติม |
|-------|---------------|-------|------------|
| Team | `flow-guide` (`/flow`) | ✅ ใช้งานได้ | sync routing เมื่อสกิลอื่นเปลี่ยน |
| Product | `pm-prd` (`/pm-prd`) | 🔄 template เสร็จ รอทดสอบ | PRD-format ของทีมใส่แล้ว (#31) · เหลือทดสอบกับ BA/PO นำร่อง 1 คน ([Step 3](#step-3)) |
| Product | `pm-plan-phase` (`/pm-plan`) | 🔄 กำลังเติม | phase breakdown + milestone criteria |
| Product | `pm-issue` (`/pm-issue`) | 🔄 template เสร็จ รอทดสอบ | Jira card 8 section + AC/EC guide ใส่แล้ว (#31, #32) · เหลือทดสอบกับ BA/PO นำร่อง 1 คน |
| Engineer | `eng-system-design` (`/eng-design`) | 🔄 กำลังเติม | **ยังไม่มี** decision log ([Step 4](#step-4)) |
| Engineer | `eng-coding` (`/eng-code`) | 🔄 กำลังเติม | self-review checklist ฉบับเต็ม |
| Engineer | `eng-pr-review` (`/eng-review`) | 🔄 กำลังเติม | **ยังไม่มี** expedited review สำหรับ hotfix |
| Engineer / DevOps | `eng-deploy` (`/eng-deploy`) | 🔄 กำลังเติม | deploy commands จริง + rollback criteria |
| Engineer / DevOps | `eng-hotfix` (`/eng-hotfix`) | 🔄 กำลังเติม | ยืนยัน post-mortem template |
| Engineer | `eng-security` (`/eng-security`) | 🔄 กำลังเติม | **ยังไม่มี** OWASP checklist + remediation guide |
| Engineer | 6 สกิลใหม่ (`/eng-remote-infra`, `/eng-bug-family-hunter`, `/eng-business-rule-drift-mapper`, `/eng-upgrade-behavior-diff`, `/eng-permission-delta-witness`, `/eng-pr-slicer`) | ✅ เรียกใช้ได้ (#41) | dry-run กับงานจริงตาม [Step 6](#step-6) |
| QA | `eng-test` (`/eng-test`) | ✅ ใช้งานได้ | — |
| QA | QA 13 สกิล (`/eng-qa`, `/eng-qa-*`) | ✅ อัปเดตครบ · ใช้ทำงานจริงใน OLS และ Pyrite | ซิงก์จาก helix อัตโนมัติทุกวัน · แก้เนื้อหาที่ helix ต้นทาง · สกิลที่แตะ Jira/Figma ต้องเชื่อม connector |
| QA | Manual 3 สกิล (`/manual-maker`, `/screen-record`, `/confluence-docs`) | ✅ ใช้งานได้ | ต่อยอดที่ repo ต้นทาง (manual-maker) |

> ✅ ใช้งานได้ · 🔄 กำลังเติมความเชี่ยวชาญ · "ยังไม่มี" = ตรวจในไฟล์บน main แล้วไม่พบ

<a id="progress-metric"></a>
**วิธีวัดความคืบหน้า (เจ้าของงานกำหนด 13 Nov 2026):** % = จำนวนสกิลที่สถานะ ✅ ในตารางนี้ ÷ จำนวนสกิลทั้งหมด (นับรายสกิล แถวที่รวมหลายสกิลนับตามจำนวนสกิลในแถว) · สกิล 🔄 (กำลังเติม หรือ template เสร็จแต่รอทดสอบ) ยังไม่นับ · Phase 2–3 (pilot / rollout) รายงานแยกเป็นเริ่มแล้ว/ยังไม่เริ่ม · ใช้เกณฑ์นี้แทนการนับขั้นใน Action Plan เพราะการนับขั้นไม่สะท้อนสกิลที่เพิ่มหรืออัปเดตเข้ามา

---

## Action Plan

<table>
  <thead>
    <tr>
      <th width="230">Phase</th>
      <th>No.</th>
      <th>Action</th>
      <th>Expected Outcome</th>
      <th align="center">Status</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td valign="top"><strong>Phase 0</strong><br><small>Proposal &amp; Alignment</small></td>
      <td>1</td>
      <td>Present proposal to leads, align on scope, approach, and open questions</td>
      <td>Leads approve scope และ approach — พร้อมเดินหน้า Phase 1</td>
      <td align="center">✅</td>
    </tr>
    <tr>
      <td rowspan="6" valign="top"><strong>Phase 1</strong><br><small>Skill File Enhancement</small></td>
      <td>2</td>
      <td>สร้าง <code>docs/skill-writing-guide.md</code> — กำหนด definition of done ของ skill file</td>
      <td>ทีมมีเกณฑ์กลางในการเขียนและ review skill</td>
      <td align="center">✅</td>
    </tr>
    <tr>
      <td id="step-3">3</td>
      <td><strong>Product (PO/BA)</strong> — เสริม skill files ในความรับผิดชอบ<ul><li><code>pm-prd/SKILL.md</code> — output template สมบูรณ์ + pre-PRD questions</li><li><code>pm-plan-phase/SKILL.md</code> — phase breakdown format + milestone criteria</li><li><code>pm-issue/SKILL.md</code> — ticket template + acceptance criteria guide</li><li><code>flow-guide/SKILL.md</code> — อัปเดตตาม skill ใหม่ที่เพิ่ม (ต้องผ่าน team consensus)</li></ul></td>
      <td>AI สร้าง PRD / ticket / แผน phase ได้ถูก format โดยไม่ต้องบอกซ้ำ</td>
      <td align="center">🔄</td>
    </tr>
    <tr>
      <td id="step-4">4</td>
      <td><strong>Software Engineer</strong> — เสริม skill files ในความรับผิดชอบ<ul><li><code>eng-system-design/SKILL.md</code> — architecture diagram + decision log format</li><li><code>eng-coding/SKILL.md</code> — self-review checklist</li><li><code>eng-pr-review/SKILL.md</code> — expedited review mode สำหรับ hotfix</li><li><code>eng-deploy/SKILL.md</code> + <code>ROLLBACK_TEMPLATE.md</code> + <code>monitoring_checklist.md</code> — deploy commands template + rollback trigger criteria</li><li><code>eng-hotfix/SKILL.md</code> — hotfix pipeline + post-mortem template</li><li><code>eng-security/SKILL.md</code> — OWASP checklist + remediation guide</li></ul></td>
      <td>AI เดิน coding / deploy / hotfix / security flow ได้โดยอัตโนมัติ ลด back-and-forth</td>
      <td align="center">🔄</td>
    </tr>
    <tr>
      <td>5</td>
      <td><strong>QA</strong> — เสริม skill files และ test case patterns ในความรับผิดชอบ<ul><li><code>eng-test/SKILL.md</code> — test execution flow + coverage criteria</li><li><code>test-cases/unit.md</code> — เพิ่ม sample unit patterns</li><li><code>test-cases/integration.md</code> — เพิ่ม API integration patterns</li><li><code>test-cases/security.md</code> — เพิ่ม OWASP attack patterns</li><li><code>test-cases/perf.md</code> — เพิ่ม load test patterns + threshold placeholders</li><li><code>test-cases/e2e.md</code> — เพิ่ม user journey patterns</li><li><code>test-cases/sanity-prod.md</code> — เพิ่ม critical path patterns + rollback conditions</li></ul></td>
      <td>AI รัน test ได้ครบทุก type และ QA approve / ปรับแก้ได้โดยไม่ต้องเขียน test เองทั้งหมด</td>
      <td align="center">✅</td>
    </tr>
    <tr>
      <td id="step-6">6</td>
      <td>Dry-run ทุก skill กับ AI จริง และแก้ไขตามผล</td>
      <td>ทุก skill ผ่าน AI-agnostic checklist และทำงานได้จริง<br><small>routing ทุก 26 คำสั่งผ่าน e2e แล้ว · สกิล QA ใช้ทำงานจริงใน OLS และ Pyrite (13 Nov 2026) · dry-run เนื้อหา pm/eng (รวม 6 สกิลใหม่ใน #41) รอหลัง Step 3–4</small></td>
      <td align="center">🔄 (QA ✅ · routing ✅)</td>
    </tr>
    <tr>
      <td id="step-6a">6a</td>
      <td>ทดสอบเต็ม flow ของสกิลที่แตะระบบภายนอก (Jira / Confluence / Figma / Slack) กับ ticket ทดสอบจริง</td>
      <td>สกิล QA + Manual ทำงานครบ flow กับระบบจริง<br><small>ไม่มี connector: 9/9 หยุดที่ gate/intake ไม่แต่งข้อมูล (28 Sep 2026) · รอ authorize connector + ticket ทดสอบ</small></td>
      <td align="center">🔄</td>
    </tr>
    <tr>
      <td rowspan="6" valign="top"><strong>Phase 2</strong><br><small>Single-Project Pilot</small></td>
      <td>7</td>
      <td>เลือก pilot project + copy template + กรอก <code>CLAUDE.md</code></td>
      <td>Project พร้อมใช้ flow จริง</td>
      <td align="center">⬜</td>
    </tr>
    <tr>
      <td>8</td>
      <td>แทนที่ sample test cases ด้วย test cases จริงของ pilot project</td>
      <td><code>test-cases/</code> สะท้อน business logic จริงของ project</td>
      <td align="center">⬜</td>
    </tr>
    <tr>
      <td>9</td>
      <td>กรอก <code>eng-deploy/SKILL.md</code> ของ pilot project (deploy commands + monitoring duration)</td>
      <td>Deploy pipeline ทำงานได้จริงตาม project</td>
      <td align="center">⬜</td>
    </tr>
    <tr>
      <td>10</td>
      <td>รัน <code>/flow</code> กับ ticket จริง (Bug Fix หรือ Improvement) + บันทึก observation</td>
      <td>ได้ <code>docs/pilot-notes.md</code> พร้อม feedback</td>
      <td align="center">⬜</td>
    </tr>
    <tr>
      <td>11</td>
      <td>Retrospective + อัปเดต template ตาม pilot feedback</td>
      <td>Template แก้จุดบกพร่องที่พบจากการใช้จริง</td>
      <td align="center">⬜</td>
    </tr>
    <tr>
      <td>12</td>
      <td>ตัดสินใจ: template พร้อม rollout?</td>
      <td>Go / No-go decision ที่มีเหตุผลชัดเจน</td>
      <td align="center">⬜</td>
    </tr>
    <tr>
      <td rowspan="3" valign="top"><strong>Phase 3</strong><br><small>Team-Wide Rollout</small></td>
      <td>13</td>
      <td>สร้าง <code>docs/rollout-checklist.md</code></td>
      <td>มี checklist มาตรฐานสำหรับทุก project ที่ adopt</td>
      <td align="center">⬜</td>
    </tr>
    <tr>
      <td>14</td>
      <td>Rollout ไปยัง project แรก (นอกจาก pilot) ตาม checklist</td>
      <td>Project ที่ 2 ใช้ <code>/flow</code> ได้สำเร็จ</td>
      <td align="center">⬜</td>
    </tr>
    <tr>
      <td>15</td>
      <td>Rollout ไปยัง projects ที่เหลือทั้งหมด</td>
      <td>ทุก project ใน Pluton ใช้ template เดียวกัน</td>
      <td align="center">⬜</td>
    </tr>
  </tbody>
</table>

> ⬜ to do · 🔄 in progress · ✅ done

---

## Design Principles

### 1. AI-Agnostic Content

Skill files ต้องเขียนให้ **AI ทุกตัวอ่านและทำตามได้** — ไม่ใช่เฉพาะ Claude Code

**หลีกเลี่ยง:**
- คำสั่ง tool เฉพาะเจาะจง เช่น "use the Edit tool", "use Bash tool"
- พฤติกรรมเฉพาะ platform เช่น "กด Ctrl+K ใน Cursor"

**ใช้แทน:**
- ภาษาที่ AI ทั่วไปเข้าใจ: "แก้ไขไฟล์", "รันคำสั่ง", "สร้างไฟล์"
- อธิบาย **WHAT** และ **WHY** — AI แต่ละตัวจะเลือก **HOW** เอง

### 2. Test Cases เป็น Sample Pattern

`test-cases/` ใน template repo คือ **ตัวอย่าง pattern** — ไม่อ้างอิง project ใด

- ไม่มี project-specific URL, endpoint, หรือ business logic
- แต่ละ project **copy ไปแล้วแทนที่ตัวอย่างด้วยของจริงเอง**
- template repo ไม่เก็บ test cases ของ project ใดทั้งสิ้น

### 3. Folder Structure ปรับตาม AI Platform

```
.claude/          ← Claude Code (ใช้อยู่ตอนนี้)
.cursor/rules/    ← Cursor
AGENTS.md         ← OpenAI Codex / generic
copilot-instructions.md ← GitHub Copilot
GEMINI.md         ← Gemini CLI
```

เนื้อหา skill เหมือนกัน — แค่ "entry point" ต่างกันตาม AI

---

## Current Status

| ส่วน | สถานะ | หมายเหตุ |
|------|-------|---------|
| คำสั่ง (33) | ✅ | เรียกใช้ได้ทั้งหมด · e2e บน main 26/26 (#28) · e2e cases เพิ่มเป็น 33 |
| สกิล pm/eng (9) | 🔄 | กำลังเติมความเชี่ยวชาญตาม Owner Backlog |
| สกิล eng ใหม่ (6) | ✅ | เพิ่มใน #41 · รอ dry-run กับงานจริง |
| สกิล QA + Manual (17 รวม `eng-test`) | ✅ | QA ซิงก์จาก helix อัตโนมัติทุกวัน (#34, #35, #38) และใช้ทำงานจริงใน OLS และ Pyrite · Manual นำเข้าใน #27 · `eng-test` + `test-cases/` 126 cases เสร็จใน Step 5 |
| Installer + validator | ✅ | ติดตั้งทีละ pack · validator รันใน CI เมื่อ PR แตะ `.claude/` หรือ `scripts/` |
| `CONTRIBUTING.md` | ✅ | ownership table รายสกิลครบ 33 แถว + ต่อยอดที่ไหน |
| `CLAUDE.md` | ⚠️ placeholder | กรอกต่อ project ตอน pilot |
| Pilot / Rollout | ⬜ | ยังไม่มี `docs/pilot-notes.md` และ `docs/rollout-checklist.md` |

---

## Phase 1 — เสริม Skill Files (ใน template repo)

> **Owner:** ทีม (ช่วยกันเขียน) · **เป้า:** Skill ทุกตัวมี instructions ละเอียดพอให้ AI เดิน flow ได้โดยไม่เดา และเขียนแบบ AI-agnostic

### Task 1: กำหนด "Definition of Done" สำหรับ Skill File

**Files:**
- Create: `docs/skill-writing-guide.md`

- [ ] **Step 1: สร้าง guide**

สร้างไฟล์ `docs/skill-writing-guide.md` ที่ระบุว่า skill file ที่ดีต้องมีอะไร:

```markdown
# Skill Writing Guide

## Skill ที่ดีต้องมี

1. **เกณฑ์ผ่าน (Acceptance Criteria)** — AI รู้ว่างานเสร็จเมื่อไหร่
2. **ขั้นตอนชัดเจน** — AI ทำตามได้โดยไม่ต้องเดา
3. **ตัวอย่าง output** — AI รู้ว่า output ที่ดีหน้าตาเป็นแบบไหน
4. **"ถัดไป"** — AI รู้ว่าหลังเสร็จต้องทำอะไร

## AI-Agnostic Checklist

- [ ] ไม่มีคำสั่ง tool เฉพาะ platform? (ไม่มี "use Bash tool", "กด Ctrl+K")
- [ ] ใช้ภาษากลาง: "แก้ไขไฟล์", "รันคำสั่ง", "สร้างไฟล์"?
- [ ] อธิบาย WHAT + WHY — ไม่ระบุ HOW ที่ขึ้นกับ AI?

## Quality Checklist

- [ ] มี acceptance criteria ชัดเจน?
- [ ] มี step-by-step ที่ AI ทำตามได้?
- [ ] มี output template หรือตัวอย่าง?
- [ ] มีลิงก์ "ถัดไป" ที่ถูกต้อง?
- [ ] ทดสอบกับ AI จริงแล้ว (dry-run)?

## สิ่งที่ห้ามใส่ใน Skill

- test cases ที่อ้างอิง project จริง (URL, endpoint, business logic)
- hardcoded project name หรือ repo path
- ค่า threshold ที่ต้อง project-specific (ใส่ว่า "TODO: กำหนดตาม project" แทน)
```

- [ ] **Step 2: Commit**

```bash
git add docs/skill-writing-guide.md
git commit -m "docs: add AI-agnostic skill writing guide"
git push
```

---

### Task 2: เสริม pm-prd/SKILL.md

**Files:**
- Modify: `.claude/skills/pm-prd/SKILL.md`

- [ ] **Step 1: เพิ่ม output template ที่สมบูรณ์**

เปิดไฟล์และเพิ่มส่วน PRD template ให้สมบูรณ์กว่าเดิม:

```markdown
## Output Template (กรอกทุก field)

---
**Feature:** <ชื่อ feature>
**Date:** <วันที่>
**Status:** Draft | Review | Approved

### Problem Statement
<อธิบายปัญหาที่ user เจออยู่ ไม่ใช่ solution>
ตัวอย่าง: "User ต้องนับ credit ด้วยมือทุกครั้งที่ลงทะเบียน ทำให้เกิด error ~15% ต่อเดือน"

### Goals
- <goal ที่วัดได้ 1>
- <goal ที่วัดได้ 2>

### Non-Goals (สำคัญมาก — ระบุให้ชัด)
- <สิ่งที่ไม่ทำใน scope นี้ 1>
- <สิ่งที่ไม่ทำใน scope นี้ 2>

### User Stories
- As a **<role>**, I want **<action>** so that **<benefit>**

### Acceptance Criteria
- [ ] <criterion ที่ testable 1>
- [ ] <criterion ที่ testable 2>

### Success Metrics
- <metric ที่วัดได้ ภายใน X วัน>
---
```

- [ ] **Step 2: เพิ่ม "คำถามที่ต้องถามก่อน"**

เพิ่มหัวข้อนี้ในไฟล์:

```markdown
## คำถามที่ต้องถามก่อนเขียน PRD (ถ้ายังไม่มีคำตอบ)

1. user กลุ่มหลักคือใคร?
2. ปัญหานี้เกิดบ่อยแค่ไหน? (frequency, impact)
3. มี solution ที่ทีมอื่น/คนอื่นทำอยู่แล้วไหม?
4. deadline หรือ constraint อะไรบ้าง?
5. ใครต้อง approve PRD นี้?
```

- [ ] **Step 3: ทดสอบ dry-run กับ AI**

เปิด AI assistant แล้วพิมพ์:
```
/pm-prd สร้าง feature: user สามารถ download ใบเสร็จย้อนหลัง 3 เดือน
```
ตรวจว่า AI ถามคำถามที่ถูก และสร้าง PRD ตาม template ได้ — ไม่ว่าจะใช้ Claude Code หรือ Cursor

- [ ] **Step 4: Commit ถ้าผ่าน**

```bash
git add .claude/skills/pm-prd/SKILL.md
git commit -m "feat(skills): enrich pm-prd with output template and pre-questions"
git push
```

---

### Task 3: เสริม eng-coding/SKILL.md

**Files:**
- Modify: `.claude/skills/eng-coding/SKILL.md`

- [ ] **Step 1: เพิ่ม "self-review checklist" ที่ละเอียด**

เพิ่มหัวข้อนี้ก่อน "ถัดไป":

```markdown
## Self-Review Checklist (รันก่อนบอกว่าเสร็จ)

### Correctness
- [ ] code ทำตาม acceptance criteria ครบทุกข้อ?
- [ ] edge cases ครบ? (empty, null, max, min, concurrent)
- [ ] error handling ครบ? ไม่มี silent failure?

### Code Quality
- [ ] ไม่มี hardcoded value ที่ควรอยู่ใน config/env?
- [ ] function ทำสิ่งเดียว ชื่อสื่อความหมาย?
- [ ] ไม่มี dead code / commented-out code?

### No Regressions
- [ ] อ่าน diff ทั้งหมดแล้ว — ไม่กระทบ feature อื่น?
- [ ] ถ้ากระทบ → หยุดและแจ้ง user ก่อน

### Before Sending to Review
- [ ] lint ผ่าน
- [ ] type check ผ่าน
- [ ] unit tests ผ่าน
```

- [ ] **Step 2: ทดสอบ dry-run กับ scenario สมมติ**

```
/eng-code แก้ bug: login button ไม่ response เมื่อ password ผิด
```
(ใช้ scenario สมมติ — ไม่ต้องเป็น ticket จริงของ project ใด)

- [ ] **Step 3: Commit ถ้าผ่าน**

```bash
git add .claude/skills/eng-coding/SKILL.md
git commit -m "feat(skills): add self-review checklist to eng-coding"
git push
```

---

### Task 4: เสริม eng-pr-review/SKILL.md

**Files:**
- Modify: `.claude/skills/eng-pr-review/SKILL.md`

- [ ] **Step 1: เพิ่ม "expedited review mode" สำหรับ hotfix**

เพิ่มหัวข้อ:

```markdown
## Expedited Review (สำหรับ hotfix เท่านั้น)

ตรวจเฉพาะ:
1. แก้ถูก root cause จริงไหม? (ไม่ใช่ workaround)
2. มี test cover กรณีที่พัง?
3. ไม่มี breaking change ที่ไม่ตั้งใจ?

ข้ามได้: style issues, minor suggestions — สร้าง ticket ทีหลัง
```

- [ ] **Step 2: Commit**

```bash
git add .claude/skills/eng-pr-review/SKILL.md
git commit -m "feat(skills): add expedited review mode for hotfix"
git push
```

---

## Phase 2 — Pilot บน 1 Project

> **Owner:** 1 คน (volunteer หรือ assign) · **เป้า:** ทดสอบว่า template ทำงานได้จริงกับ ticket จริง

### Task 5: เลือก Pilot Project และ Setup

- [ ] **Step 1: เลือก project**

เลือก project ที่:
- มี ticket จริงที่กำลังจะทำ (Bug Fix หรือ Improvement — ไม่ต้องเป็น Feature ใหม่)
- Engineer ที่ทำคุ้นเคยกับ Claude Code แล้ว
- ไม่ใช่ hotfix/urgent

แนะนำ: Credit Port หรือ NDLP

- [ ] **Step 2: Copy template เข้า project**

```bash
team-pluton-skills/scripts/install-to-project.sh <project> --pack all   # หรือ --pack qa|manual|pm-eng
cp team-pluton-skills/CLAUDE.md   <project>/CLAUDE.md
```

- [ ] **Step 3: กรอก CLAUDE.md ของ project นั้น**

กรอกให้ครบทุก section:
- Tech Stack (ตาม project จริง)
- Domain (อธิบาย business domain)
- Conventions (branch, commit, PR pattern)
- Environment (staging URL, prod URL)

- [ ] **Step 4: แทนที่ sample test cases ด้วย test cases จริงของ project**

`test-cases/` ที่ copy มาเป็น **sample pattern** — ต้องแทนที่ด้วย test cases จริงของ project นี้:
- `unit.md` — ลบตัวอย่าง เพิ่ม test cases ของ module จริงอย่างน้อย 3 cases
- `integration.md` — ลบตัวอย่าง เพิ่ม API endpoints จริงของ project
- `sanity-prod.md` — ลบตัวอย่าง เพิ่ม critical checks ที่ตรงกับ prod จริง

**หมายเหตุ:** แก้เฉพาะใน project repo — ห้ามแก้ที่ `team-pluton-skills` template

- [ ] **Step 5: ปรับ eng-deploy/SKILL.md**

กรอก deploy commands จริงของ project:
```markdown
## TODO สำหรับ Project นี้
- deploy staging: `<actual command>`
- deploy prod: `<actual command>`
- monitoring duration: 15 นาที
```

---

### Task 6: Pilot Run — รัน /flow กับ Ticket จริง

- [ ] **Step 1: เลือก ticket ที่เหมาะสม**

เลือก ticket ที่:
- เป็น Bug Fix หรือ Improvement (ไม่ใช่ Feature ใหม่)
- scope ชัดเจน, ไม่ใหญ่เกินไป
- มี acceptance criteria แล้ว

- [ ] **Step 2: รัน /flow**

```
/flow แก้บัค <ticket-id>: <ชื่อ bug>
```

- [ ] **Step 3: บันทึก observation ระหว่างรัน**

จดไว้ใน `docs/pilot-notes.md`:
- ขั้นตอนไหนที่ Claude ทำได้ดี?
- ขั้นตอนไหนที่ Claude ทำผิดหรือต้องแก้?
- มีขั้นตอนไหนที่ขาดหายไปจาก flow?
- ใช้เวลาเท่าไหร่เทียบกับทำปกติ?

- [ ] **Step 4: สร้าง PR ตาม flow และ merge**

ทำตาม flow จนถึง merge — ไม่ข้ามขั้นตอน

---

### Task 7: Retrospective และอัปเดต Template

- [ ] **Step 1: Review pilot-notes.md**

ทีมช่วยกัน review หลัง pilot เสร็จ

- [ ] **Step 2: อัปเดต skill files ที่มีปัญหา**

แก้ไขตาม feedback ใน `team-pluton-skills` repo (ไม่ใช่ใน project):
```bash
# แก้ไฟล์ที่มีปัญหา
git add .claude/skills/<ที่แก้>/
git commit -m "fix(skills): <อธิบายสิ่งที่แก้> based on pilot feedback"
git push
```

- [ ] **Step 3: ตัดสินใจว่า template พร้อม rollout ไหม**

Template พร้อม rollout เมื่อ:
- [ ] pilot project ทำ ticket จบได้ตาม flow โดยไม่ต้องออกนอก flow
- [ ] ไม่มี skill file ที่ทำให้ AI งงหรือออกนอกเส้นทาง
- [ ] deploy pipeline ทำงานถูกต้อง
- [ ] skill files ไม่มีภาษาที่ผูกกับ AI ตัวใดตัวหนึ่ง (ผ่าน AI-agnostic checklist)

---

## Phase 3 — Rollout ไปยัง Projects ที่เหลือ

> **Owner:** แต่ละ project owner · **เป้า:** ทุก project ใช้ template เดียวกัน

### Task 8: สร้าง Rollout Checklist

**Files:**
- Create: `docs/rollout-checklist.md`

- [ ] **Step 1: สร้างไฟล์**

```markdown
# Project Rollout Checklist

## ก่อน Copy Template
- [ ] ดึง main ล่าสุดของ team-pluton-skills
- [ ] อ่าน CHANGELOG หรือ git log ดูว่ามี breaking change ไหม

## Copy และ Setup
- [ ] ติดตั้ง pack ด้วย `scripts/install-to-project.sh <project> --pack ...` ✓ (ดู [2026-09-27 plan](2026-09-27-qa-manual-skills-import.md))
- [ ] กรอก CLAUDE.md ครบทุก section ✓
- [ ] กรอก test-cases/ อย่างน้อย 3 cases ต่อประเภท ✓
- [ ] กรอก eng-deploy/SKILL.md: deploy commands จริง ✓
- [ ] กรอก eng-deploy/monitoring_checklist.md: thresholds จริง ✓

## แทนที่ Sample Test Cases
- [ ] ลบ sample cases ใน test-cases/ ทั้งหมด ✓
- [ ] ใส่ test cases จริงของ project อย่างน้อย 3 cases ต่อประเภท ✓

## Smoke Test
- [ ] restart AI assistant ✓
- [ ] รัน `/flow แก้บัค <ticket>` กับ ticket ง่ายๆ 1 อัน ✓
- [ ] AI เดิน flow ถูกต้อง ไม่ต้องช่วยเยอะ ✓

## Update Wiki
- [ ] เพิ่ม project ใน Setup-Guide.md table ✓
```

- [ ] **Step 2: Commit**

```bash
git add docs/rollout-checklist.md
git commit -m "docs: add rollout checklist for projects"
git push
```

---

### Task 9: Rollout ต่อ Project (ทำซ้ำต่อ project)

ทำตาม `docs/rollout-checklist.md` สำหรับแต่ละ project:

| Project | Owner | เป้าหมาย | สถานะ |
|---------|-------|---------|-------|
| Credit Port | — | — | ⬜ to do |
| NDLP | — | — | ⬜ to do |
| NCBS | — | — | ⬜ to do |
| GenEd | — | — | ⬜ to do |

---

## Timeline

```
Phase 1 (ทีม)      → เสริม skill files ให้ครบครัน + AI-agnostic   ~1-2 สัปดาห์
Phase 2 (1 คน)     → pilot บน 1 project จริง                       ~1 สัปดาห์
Phase 3 (แต่ละทีม) → rollout ต่อ project ที่เหลือ                  ต่อ project ~0.5 วัน
```

## Maintenance หลัง Rollout

- แก้ skill → แก้ที่ `team-pluton-skills` ก่อนเสมอ แล้วค่อย sync ไป projects
- ห้ามแก้ skills โดยตรงใน project repo (จะ drift จาก template)
- ถ้า project ต้องการ skill เฉพาะ → เพิ่มเป็น local skill ใน `.claude/skills/local/` แทน
- test cases ใน project repo เป็นของ project — ไม่ sync กลับมาที่ template

## AI Compatibility

เมื่อทีมเริ่มใช้ AI อื่นนอกจาก Claude Code:

| AI | Entry point | วิธีใช้ skills |
|----|------------|--------------|
| Claude Code | `.claude/CLAUDE.md` + `.claude/commands/` | ใช้ได้ทันที |
| Cursor | `.cursor/rules/` | copy skill content ไปใส่ใน rules |
| GitHub Copilot | `.github/copilot-instructions.md` | ใส่ flow summary ใน instructions |
| Gemini CLI | `GEMINI.md` | copy skill content เข้า GEMINI.md |

เนื้อหา skill เหมือนกัน — แค่เปลี่ยน entry point ตาม AI
