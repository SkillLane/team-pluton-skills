# Template Repo Completion & Rollout Plan

> **For agentic workers:** Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** ทำให้ `team-pluton-skills` มี skill files ที่ครบครันและทดสอบแล้ว จนสามารถ copy เข้า project จริงได้ทันที

**Architecture:** แบ่งเป็น 3 phase — (1) เสริม skill files ให้ Claude ทำงานได้จริง, (2) pilot บน 1 project, (3) rollout ที่เหลือ

**Tech Stack:** Markdown, Claude Code slash commands, GitHub

---

## สถานะปัจจุบัน

| ไฟล์/โฟลเดอร์ | สถานะ | หมายเหตุ |
|---------------|-------|---------|
| `.claude/commands/` | ✅ ครบ | flow.md, pm.md, eng.md |
| `.claude/skills/` | ⚠️ scaffold | เนื้อหาดี แต่ยังไม่ละเอียดพอสำหรับ Claude |
| `.claude/test-cases/` | ⚠️ template | ต้องกรอก test cases จริงต่อ project |
| `CLAUDE.md` | ⚠️ placeholder | ต้องกรอกต่อ project |
| `docs/plans/` | ✅ ไฟล์นี้ | — |

---

## Phase 1 — เสริม Skill Files (ใน template repo)

> **Owner:** ทีม (ช่วยกันเขียน) · **เป้า:** Skill ทุกตัวมี instructions ละเอียดพอให้ Claude เดิน flow ได้โดยไม่เดา

### Task 1: กำหนด "Definition of Done" สำหรับ Skill File

**Files:**
- Create: `docs/skill-writing-guide.md`

- [ ] **Step 1: สร้าง guide**

สร้างไฟล์ `.claude/skills/skill-writing-guide.md` ที่ระบุว่า skill file ที่ดีต้องมีอะไร:

```markdown
# Skill Writing Guide

## Skill ที่ดีต้องมี

1. **เกณฑ์ผ่าน (Acceptance Criteria)** — Claude รู้ว่างานเสร็จเมื่อไหร่
2. **ขั้นตอนชัดเจน** — Claude ทำตามได้โดยไม่ต้องเดา
3. **ตัวอย่าง output** — Claude รู้ว่า output ที่ดีหน้าตาเป็นแบบไหน
4. **"ถัดไป"** — Claude รู้ว่าหลังเสร็จต้องทำอะไร

## ตรวจก่อน merge

- [ ] มี acceptance criteria ชัดเจน?
- [ ] มี step-by-step ที่ Claude ทำตามได้?
- [ ] มี output template หรือตัวอย่าง?
- [ ] มีลิงก์ "ถัดไป" ที่ถูกต้อง?
- [ ] ทดสอบกับ Claude แล้ว (dry-run)?
```

- [ ] **Step 2: Commit**

```bash
git add docs/skill-writing-guide.md
git commit -m "docs: add skill writing guide"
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

- [ ] **Step 3: ทดสอบ dry-run กับ Claude**

เปิด Claude Code แล้วพิมพ์:
```
/pm:prd สร้าง feature: user สามารถ download ใบเสร็จย้อนหลัง 3 เดือน
```
ตรวจว่า Claude ถามคำถามที่ถูก และสร้าง PRD ตาม template ได้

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

- [ ] **Step 2: ทดสอบ dry-run กับ ticket จริง**

```
/eng:coding แก้ bug: login button ไม่ response เมื่อ password ผิด
```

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
cp -r team-pluton-skills/.claude/ <project>/.claude/
cp team-pluton-skills/CLAUDE.md   <project>/CLAUDE.md
```

- [ ] **Step 3: กรอก CLAUDE.md ของ project นั้น**

กรอกให้ครบทุก section:
- Tech Stack (ตาม project จริง)
- Domain (อธิบาย business domain)
- Conventions (branch, commit, PR pattern)
- Environment (staging URL, prod URL)

- [ ] **Step 4: กรอก test-cases/ ของ project**

เปิดแต่ละไฟล์และเพิ่ม test cases จริงอย่างน้อย 3 cases ต่อประเภท:
- `unit.md` — test cases ของ module ที่จะแตะ
- `integration.md` — API endpoints หลัก
- `sanity-prod.md` — critical checks หลัง deploy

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
- [ ] ไม่มี skill file ที่ทำให้ Claude งงหรือออกนอกเส้นทาง
- [ ] deploy pipeline ทำงานถูกต้อง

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
- [ ] cp .claude/ เข้า project ✓
- [ ] กรอก CLAUDE.md ครบทุก section ✓
- [ ] กรอก test-cases/ อย่างน้อย 3 cases ต่อประเภท ✓
- [ ] กรอก eng-deploy/SKILL.md: deploy commands จริง ✓
- [ ] กรอก eng-deploy/monitoring-checklist.md: thresholds จริง ✓

## Smoke Test
- [ ] restart Claude Code ✓
- [ ] รัน `/flow แก้บัค <ticket>` กับ ticket ง่ายๆ 1 อัน ✓
- [ ] Claude เดิน flow ถูกต้อง ไม่ต้องช่วยเยอะ ✓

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
| Credit Port | — | — | ⬜ pending |
| NDLP | — | — | ⬜ pending |
| NCBS | — | — | ⬜ pending |
| GenEd | — | — | ⬜ pending |

---

## สรุป Timeline

```
Phase 1 (ทีม)      → เสริม skill files ให้ครบครัน      ~1-2 สัปดาห์
Phase 2 (1 คน)     → pilot บน 1 project จริง            ~1 สัปดาห์
Phase 3 (แต่ละทีม) → rollout ต่อ project ที่เหลือ       ต่อ project ~0.5 วัน
```

## Maintenance หลัง Rollout

- แก้ skill → แก้ที่ `team-pluton-skills` ก่อนเสมอ แล้วค่อย sync ไป projects
- ห้ามแก้ skills โดยตรงใน project repo (จะ drift จาก template)
- ถ้า project ต้องการ skill เฉพาะ → เพิ่มเป็น local skill ใน `.claude/skills/local/` แทน
