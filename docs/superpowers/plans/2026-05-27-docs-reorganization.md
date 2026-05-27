# Docs Reorganization Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Eliminate duplicate content across README.md, CONTRIBUTING.md, docs/, and Wiki by establishing single sources of truth and replacing duplicates with links.

**Architecture:** Each file gets one clear responsibility. Duplicated sections are removed and replaced with a one-line link to the canonical source. No content is lost — it just lives in one place.

**Tech Stack:** Markdown files only. Git for commits. Wiki is a separate git repo at `/tmp/team-pluton-skills.wiki/` (already cloned).

---

## File Map

| File | What changes |
|------|-------------|
| `README.md` | Replace Getting Started (Steps 1-5) with Quick Start + links; remove Updating the Standard section; remove AI Compatibility section |
| `CONTRIBUTING.md` | Remove SKILL.md skeleton block from Step 4; replace checklist items in Step 7 with link |
| `docs/skill-writing-guide.md` | Remove "Who Writes What" table; remove "Workflow สำหรับแก้ไข Skill" section |
| `docs/README.md` | Remove Who Owns What table, Repo Structure tree, How to Write a New Skill steps |
| `docs/AI Agent Flow.md` | Remove "How to Use in Your Project" section (Steps 1-6 at end of file) |
| `/tmp/team-pluton-skills.wiki/Home.md` | Remove description, Principles, Quick Start, Usage sections |

---

## Task 1: README.md — Replace Getting Started + Remove Updating the Standard + Remove AI Compatibility

**Files:**
- Modify: `README.md`

- [ ] **Step 1: Verify old content exists**

```bash
grep -n "## Getting Started" README.md
grep -n "## Updating the Standard" README.md
grep -n "## AI Compatibility" README.md
```

Expected: all three headings found with line numbers.

- [ ] **Step 2: Replace "Getting Started" section with Quick Start**

Replace this entire block (from `## Getting Started` through the closing `---` before `## Updating the Standard`):

```markdown
## Getting Started

ทำครั้งเดียวเมื่อเริ่มใช้ใน project จริง

### Prerequisites (ต้องมีก่อน)

| สิ่งที่ต้องการ | ตรวจสอบ | ถ้ายังไม่มี |
|--------------|---------|-----------|
| **AI coding assistant** — ใช้รัน `/flow` และ skill ทั้งหมด ดูรายการที่รองรับใน [AI Compatibility](#ai-compatibility) | ขึ้นอยู่กับ AI ที่เลือก | ดูส่วน AI Compatibility ด้านล่าง |
| **Git** | พิมพ์ `git --version` ใน terminal | ติดตั้งผ่าน [git-scm.com](https://git-scm.com) |
| **Terminal** — Command Line บน Mac (Terminal.app / iTerm) หรือ Windows (WSL / Git Bash) | เปิดได้เลย | — |

> **AI coding assistant คืออะไร?** — เป็นโปรแกรม AI ที่ทำงานใน editor หรือ terminal พิมพ์คำสั่งเช่น `/flow` แล้ว AI จะถามคำถามเพื่อเข้าใจงาน จากนั้นช่วยวางแผนและเขียนโค้ดได้เลย — ไม่ใช่แค่ search หรือ chatbot ทั่วไป

---

### Step 1 — Clone repo นี้ แล้ว copy files เข้า project

เปิด terminal แล้วรัน command ด้านล่าง **ในตำแหน่งที่ clone `team-pluton-skills` ไว้**:

```bash
# บอกว่า project ของคุณอยู่ที่ไหน (เปลี่ยน path ให้ตรง)
PROJECT=/path/to/your-project-repo   # เช่น /Users/yourname/work/ndlp

# copy ไฟล์ทั้งหมดที่จำเป็น
cp -r .claude/          "$PROJECT/.claude/"
cp    CLAUDE.md         "$PROJECT/CLAUDE.md"
mkdir -p "$PROJECT/.github"
cp    .github/PULL_REQUEST_TEMPLATE.md "$PROJECT/.github/PULL_REQUEST_TEMPLATE.md"
```

> **ไม่แน่ใจ path?** เปิด Finder / Explorer แล้วหา folder ของ project ลาก folder มาวางใน terminal เพื่อรับ path อัตโนมัติ

### Step 2 — Fill in CLAUDE.md

เปิด `CLAUDE.md` ใน project repo แล้วแทนที่ทุก `<...>` placeholder:

| Section | ต้องกรอก | ตัวอย่าง |
|---------|---------|---------|
| Tech Stack | Frontend, Backend, Database, Infrastructure, CI/CD | `Next.js 14, FastAPI, PostgreSQL, GCP Cloud Run, GitHub Actions` |
| Domain | อธิบาย system และ user หลัก + glossary | `ระบบ LMS สำหรับ learner / instructor — course, enrollment, certificate` |
| Repository Structure | directories สำคัญและหน้าที่ | `src/app/ ← Next.js pages, api/ ← FastAPI routes` |
| Conventions | branch naming, commit format | `feat/<ticket>-desc`, `conventional commits` |
| Environment | URL staging, prod, local | `staging.example.com`, `example.com`, `localhost:3000` |
| Key Contacts | Tech Lead, Product, DevOps | ชื่อ + @handle |

> Fields **Tech Stack**, **Domain**, **Repository Structure**, และ **Environment** คือ required — AI จะ route ผิดถ้าไม่กรอก

### Step 3 — Replace sample test cases

`.claude/test-cases/` มีแค่ตัวอย่าง — ต้องแทนที่ด้วย test cases จริงของ project ก่อนใช้งาน:

```
.claude/test-cases/
├── unit.md          ← แทนที่ด้วย unit test checklist ของ project
├── integration.md   ← แทนที่ด้วย integration test checklist
├── e2e.md           ← แทนที่ด้วย E2E scenarios จริง
├── perf.md          ← แทนที่ด้วย SLA ที่ต้องผ่าน
├── security.md      ← แทนที่ด้วย threat model ของ project
└── sanity-prod.md   ← แทนที่ด้วย sanity check หลัง deploy prod
```

### Step 4 — Configure deploy skill

เปิด `.claude/skills/eng-deploy/SKILL.md` แล้วกรอกส่วน TODO:

```
## TODO (ปรับตาม project)
- [ ] deploy command สำหรับ staging   → <e.g. gh workflow run deploy.yml -f env=staging>
- [ ] deploy command สำหรับ production → <e.g. gh workflow run deploy.yml -f env=prod>
- [ ] เวลา monitoring หลัง deploy      → <e.g. 15 นาที>
```

### Step 5 — Reload AI assistant แล้วเริ่มใช้

หลัง copy ไฟล์เสร็จ ต้อง reload AI assistant เพื่อให้มันอ่าน skill ใหม่:

| AI ที่ใช้ | วิธี reload |
|----------|------------|
| Claude Code (CLI) | พิมพ์ `exit` แล้วรัน `claude` ใหม่ใน folder project |
| Claude Code (Desktop) | ปิดแล้วเปิด app ใหม่ |
| Cursor | เปิด project folder ใน Cursor ใหม่ |
| GitHub Copilot | reload window ใน VS Code (`Cmd+Shift+P` → Reload Window) |
| Gemini CLI | พิมพ์ `exit` แล้วรัน `gemini` ใหม่ |

จากนั้นพิมพ์:
```
/flow
```

**สิ่งที่จะเกิดขึ้น:** AI จะทักทายและถามคำถามทีละข้อ เช่น "งานที่ต้องการดำเนินการเป็นประเภทใด?" — ตอบไปได้เลย AI จะ route งานไปยัง step ที่ถูกต้องเอง ไม่ต้องรู้จัก skill ทั้งหมดก่อน

---
```

With:

```markdown
## Quick Start

ทำครั้งเดียวเมื่อเริ่มใช้ใน project จริง:

```bash
PROJECT=/path/to/your-project-repo

cp -r .claude/          "$PROJECT/.claude/"
cp    CLAUDE.md         "$PROJECT/CLAUDE.md"
mkdir -p "$PROJECT/.github"
cp    .github/PULL_REQUEST_TEMPLATE.md "$PROJECT/.github/PULL_REQUEST_TEMPLATE.md"
```

จากนั้นกรอก `CLAUDE.md`, แทนที่ sample test cases, กรอก deploy config แล้ว restart AI assistant

→ ขั้นตอนแบบละเอียดทุก step: [Setup Guide](https://github.com/SkillLane/team-pluton-skills/wiki/Setup-Guide)

---
```

- [ ] **Step 3: Replace "Updating the Standard" section**

Replace this block:

```markdown
## Updating the Standard

เมื่อ template repo นี้มีการอัปเดต skills — ดึง update เข้า project โดยไม่ทับของที่ customize แล้ว:

```bash
PROJECT=<path-to-your-project-repo>

cp -r .claude/skills/   "$PROJECT/.claude/skills/"
cp -r .claude/commands/ "$PROJECT/.claude/commands/"

# ⚠️ ห้าม copy สิ่งเหล่านี้ทับ:
#   test-cases/  — project มี test cases จริงของตัวเองแล้ว
#   CLAUDE.md    — กรอก context เฉพาะ project แล้ว
```
```

With:

```markdown
## Updating the Standard

→ [Setup Guide → Updating the Standard](https://github.com/SkillLane/team-pluton-skills/wiki/Setup-Guide#updating-the-standard)
```

- [ ] **Step 4: Replace "AI Compatibility" section**

Replace this block:

```markdown
## AI Compatibility

เนื้อหา skill เหมือนกัน — entry point ต่างกันตาม AI:

| AI | Entry point | หมายเหตุ |
|----|------------|---------|
| Claude Code | `.claude/CLAUDE.md` + `.claude/commands/` | ใช้ได้ทันที |
| Cursor | `.cursor/rules/` | copy skill content เข้า rules |
| GitHub Copilot | `.github/copilot-instructions.md` | ใส่ flow summary |
| Gemini CLI | `GEMINI.md` | copy skill content เข้า GEMINI.md |
```

With:

```markdown
## AI Compatibility

→ [Setup Guide → AI Compatibility](https://github.com/SkillLane/team-pluton-skills/wiki/Setup-Guide#ai-compatibility)
```

- [ ] **Step 5: Verify changes**

```bash
grep -n "## Getting Started\|## Quick Start" README.md
grep -n "Setup-Guide" README.md
grep -n "Prerequisites" README.md
```

Expected:
- `## Quick Start` found, `## Getting Started` NOT found
- `Setup-Guide` link appears 3 times (Quick Start, Updating Standard, AI Compatibility)
- `Prerequisites` NOT found

- [ ] **Step 6: Commit**

```bash
git add README.md
git commit -m "docs(readme): replace Getting Started with Quick Start + link to Wiki/Setup-Guide"
```

---

## Task 2: CONTRIBUTING.md — Remove SKILL.md Skeleton + Replace Checklist With Link

**Files:**
- Modify: `CONTRIBUTING.md`

- [ ] **Step 1: Verify old content exists**

```bash
grep -n "name: <skill-name>" CONTRIBUTING.md
grep -n "AI-agnostic checklist" CONTRIBUTING.md
```

Expected: both found with line numbers.

- [ ] **Step 2: Remove SKILL.md skeleton from Step 4**

In `CONTRIBUTING.md`, find Step 4 and replace this block:

```markdown
**ไฟล์ที่แก้บ่อยที่สุด: `.claude/skills/<skill-name>/SKILL.md`**

โครงสร้างที่ทุก SKILL.md ต้องมีครบ:

```
---
name: <skill-name>          ← ชื่อ skill (ตรงกับชื่อ folder)
description: >              ← AI ใช้ตัดสินใจว่าจะ route มา skill นี้มั้ย
  Use when ...
  Do NOT use for: ...
---

# <skill-name> — <Title>   ← H1 + title
<คำอธิบายสั้น 1 บรรทัด>

## สกิลนี้ทำอะไรบ้าง      ← ต้องอยู่ถัดจาก H1 เสมอ (bullet list สั้นๆ)

## Acceptance Criteria      ← AI รู้ว่างานเสร็จเมื่อไหร่ (checklist)

## Steps                    ← ลำดับขั้นตอนที่ AI ทำตาม

## Do Not                   ← สิ่งที่ห้ามทำ + เหตุผล

## Next                     ← หลังเสร็จไปต่อ skill ไหน
```
```

With:

```markdown
**ไฟล์ที่แก้บ่อยที่สุด: `.claude/skills/<skill-name>/SKILL.md`**

โครงสร้าง 5 ส่วนที่ทุก SKILL.md ต้องมีครบ — ดูที่ [`docs/skill-writing-guide.md`](docs/skill-writing-guide.md)
```

- [ ] **Step 3: Replace checklist in Step 7**

Replace this block:

```markdown
### Step 7: ตรวจ Checklist ก่อน Push

**AI-agnostic checklist** (จาก [`docs/skill-writing-guide.md`](docs/skill-writing-guide.md)):
- [ ] ไม่มีคำสั่ง tool เฉพาะ platform (ไม่มี "use Bash tool", "use Edit tool", "กด Ctrl+K")
- [ ] ใช้ภาษากลาง ("แก้ไขไฟล์", "รันคำสั่ง", "สร้างไฟล์")
- [ ] อธิบาย WHAT + WHY — ไม่ระบุ HOW ที่ขึ้นกับ AI
- [ ] ไม่มี hardcoded project name, repo path, URL
- [ ] ไม่มี test case ที่อ้างอิง business logic จริงของ project ใด

**Quality checklist:**
- [ ] มี Acceptance Criteria ที่ตรวจสอบได้
- [ ] มี step-by-step ที่ AI ทำตามได้โดยไม่ต้องเดา
- [ ] มี output template หรือตัวอย่าง
- [ ] มี Next step ที่ถูกต้อง
- [ ] section `## สกิลนี้ทำอะไรบ้าง` อยู่ถัดจาก H1 ทันที
- [ ] ไม่แก้ไฟล์ที่ไม่เกี่ยวข้องกับ skill นั้น
- [ ] dry-run กับ AI จริงแล้ว (ถ้าทำได้)
```

With:

```markdown
### Step 7: ตรวจ Checklist ก่อน Push

ตรวจ **AI-agnostic checklist** และ **Quality checklist** ทุก item ก่อน push — ดูรายการครบที่ [`docs/skill-writing-guide.md`](docs/skill-writing-guide.md)
```

- [ ] **Step 4: Verify changes**

```bash
grep -n "name: <skill-name>" CONTRIBUTING.md
grep -n "skill-writing-guide" CONTRIBUTING.md
grep -n "AI-agnostic checklist" CONTRIBUTING.md
```

Expected:
- `name: <skill-name>` NOT found
- `skill-writing-guide` link found twice (Step 4 and Step 7)
- `AI-agnostic checklist` found once only in Step 7 link line (not as inline checklist header)

- [ ] **Step 5: Commit**

```bash
git add CONTRIBUTING.md
git commit -m "docs(contributing): replace SKILL.md skeleton and checklist with links to skill-writing-guide"
```

---

## Task 3: docs/skill-writing-guide.md — Remove Who Writes What + Workflow

**Files:**
- Modify: `docs/skill-writing-guide.md`

- [ ] **Step 1: Verify old content exists**

```bash
grep -n "## Who Writes What" docs/skill-writing-guide.md
grep -n "## Workflow สำหรับแก้ไข Skill" docs/skill-writing-guide.md
```

Expected: both found with line numbers.

- [ ] **Step 2: Replace "Who Writes What" section**

Replace this block (lines ~7-17):

```markdown
## Who Writes What

| Role | Skills ที่รับผิดชอบ |
|------|---------------------|
| **PO / BA** | `flow-guide`, `pm-prd`, `pm-plan-phase`, `pm-issue` |
| **Software Engineer** | `eng-system-design`, `eng-coding`, `eng-pr-review`, `eng-deploy`, `eng-hotfix`, `eng-security` |
| **QA** | `eng-test` + ไฟล์ `test-cases/*.md` ทั้งหมด |

> QA ดูคู่มือเขียน test cases เพิ่มเติมได้ที่ [test-cases-guide.md](test-cases-guide.md)

---
```

With:

```markdown
> ดู Ownership Table (ใครรับผิดชอบ skill ไหน) ได้ที่ [CONTRIBUTING.md](../CONTRIBUTING.md#ownership-table)

---
```

- [ ] **Step 3: Replace "Workflow" section at end of file**

Replace this block (last section in file):

```markdown
---

## Workflow สำหรับแก้ไข Skill

```
1. สร้าง branch จาก main
2. แก้ SKILL.md ที่ต้องการ
3. ตรวจ AI-agnostic checklist + quality checklist
4. (optional) dry-run กับ AI จริง
5. สร้าง PR → review โดยทีม
6. merge เข้า main
```

> ⚠️ **ห้ามแก้ skill โดยตรงใน project repo** — แก้ที่ template repo นี้ก่อนเสมอ แล้วค่อย sync ไป project
```

With:

```markdown
---

## Workflow สำหรับแก้ไข Skill

→ [CONTRIBUTING.md → How to Edit a Skill](../CONTRIBUTING.md#how-to-edit-a-skill)
```

- [ ] **Step 4: Verify changes**

```bash
grep -n "## Who Writes What" docs/skill-writing-guide.md
grep -n "CONTRIBUTING.md" docs/skill-writing-guide.md
grep -n "1. สร้าง branch จาก main" docs/skill-writing-guide.md
```

Expected:
- `## Who Writes What` NOT found
- `CONTRIBUTING.md` link found twice (ownership and workflow)
- `1. สร้าง branch จาก main` NOT found

- [ ] **Step 5: Commit**

```bash
git add docs/skill-writing-guide.md
git commit -m "docs(skill-writing-guide): remove Who Writes What table and Workflow section — link to CONTRIBUTING.md"
```

---

## Task 4: docs/README.md — Remove Who Owns What, Repo Structure, How to Write

**Files:**
- Modify: `docs/README.md`

- [ ] **Step 1: Verify old content exists**

```bash
grep -n "## Who Owns What\|## Repo Structure\|## How to Write a New Skill" docs/README.md
```

Expected: all three headings found.

- [ ] **Step 2: Replace the three sections after Reading Order**

Keep lines 1-18 (intro + Reading Order content). Replace from the `---` separator on line 19 to the end of the file with:

```markdown
---

## Who Owns What

→ [CONTRIBUTING.md → Ownership Table](../CONTRIBUTING.md#ownership-table)

---

## Repo Structure

→ [README.md → Structure](../README.md#structure)

---

## How to Write a New Skill

→ [CONTRIBUTING.md → How to Edit a Skill](../CONTRIBUTING.md#how-to-edit-a-skill)
```

- [ ] **Step 3: Verify changes**

```bash
grep -n "## Who Owns What\|## Repo Structure\|## How to Write a New Skill" docs/README.md
grep -n "CONTRIBUTING.md" docs/README.md
wc -l docs/README.md
```

Expected:
- All three headings still present (as link-only sections)
- `CONTRIBUTING.md` link found twice
- Line count significantly reduced (from 73 to ~30)

- [ ] **Step 4: Commit**

```bash
git add docs/README.md
git commit -m "docs(docs/README): slim to navigation-only — replace tables and steps with links"
```

---

## Task 5: docs/AI Agent Flow.md — Remove "How to Use in Your Project"

**Files:**
- Modify: `docs/AI Agent Flow.md`

- [ ] **Step 1: Verify old content exists**

```bash
grep -n "## How to Use in Your Project" "docs/AI Agent Flow.md"
grep -n "### Step 1 — Copy files into project repo" "docs/AI Agent Flow.md"
```

Expected: both found. Note the line number of `## How to Use in Your Project` — it should be near the end of the file (~line 458).

- [ ] **Step 2: Replace "How to Use in Your Project" section**

Replace this entire block (from `---\n\n## How to Use in Your Project` to the line before the final Source footnote):

```markdown
---

## How to Use in Your Project

### Step 1 — Copy files into project repo

Run once when setting up a new project (e.g. NDLP, NCBS):

```bash
PROJECT=<path-to-your-project-repo>

cp -r team-pluton-skills/.claude/          "$PROJECT/.claude/"
cp    team-pluton-skills/CLAUDE.md         "$PROJECT/CLAUDE.md"
mkdir -p "$PROJECT/.github"
cp    team-pluton-skills/.github/PULL_REQUEST_TEMPLATE.md \
      "$PROJECT/.github/PULL_REQUEST_TEMPLATE.md"
```

### Step 2 — Fill in CLAUDE.md

Open `CLAUDE.md` in the project repo and replace every `<...>` placeholder:

| Section | Required | What to fill in |
|---------|----------|----------------|
| Tech Stack | ✅ | Frontend, Backend, Database, Infrastructure, CI/CD |
| Domain | ✅ | What the system does, who uses it, key glossary terms |
| Repository Structure | ✅ | Key directories and their roles |
| Conventions | — | Branch naming format, commit message format |
| Environment | ✅ | Staging URL, Production URL, local dev command |
| Key Contacts | — | Tech Lead, Product, DevOps — name + handle |

> Required fields (**Tech Stack**, **Domain**, **Repository Structure**, **Environment**) must be filled before using any skill — routing depends on this context.

### Step 3 — Replace sample test cases

`.claude/test-cases/` contains placeholder patterns only. Replace with the project's real test cases before using `/eng-test` or `/eng-deploy`:

```
.claude/test-cases/
├── unit.md          ← replace with project's unit test checklist
├── integration.md   ← replace with integration test scenarios
├── e2e.md           ← replace with E2E scenarios
├── perf.md          ← replace with SLA targets (latency, throughput)
├── security.md      ← replace with project-specific threat model
└── sanity-prod.md   ← replace with post-deploy sanity checks
```

### Step 4 — Configure deploy skill

Edit `.claude/skills/eng-deploy/SKILL.md` — fill in the `## TODO` section at the bottom:

```
## TODO (ปรับตาม project)
- deploy command สำหรับ staging   → e.g. gh workflow run deploy.yml -f env=staging
- deploy command สำหรับ production → e.g. gh workflow run deploy.yml -f env=prod
- เวลา monitoring หลัง deploy      → e.g. 15 นาที
```

### Step 5 — Restart and use

```
# Restart Claude Code, then:
/flow
```

Examples:
```
/flow แก้บัค ABC-123
/flow สร้าง feature ใหม่: user profile page
/flow hotfix: production มีปัญหา order ไม่บันทึก
/flow ปรับปรุง: optimize query ใน dashboard
```

Or call a skill directly without `/flow`:
```
/eng-code fix bug per ticket ABC-123
/eng-review PR #42
/eng-deploy
```

### Step 6 — Pull standard updates later

When the template repo updates skills, sync to project without overwriting customized files:

```bash
cp -r team-pluton-skills/.claude/skills/   my-project/.claude/skills/
cp -r team-pluton-skills/.claude/commands/ my-project/.claude/commands/

# ⚠️ Do NOT copy over:
#   test-cases/  — project has its own real test cases
#   CLAUDE.md    — project-specific context already filled in
```
```

With:

```markdown
---

## How to Use in Your Project

→ [Setup Guide](https://github.com/SkillLane/team-pluton-skills/wiki/Setup-Guide)
```

- [ ] **Step 3: Verify changes**

```bash
grep -n "## How to Use in Your Project" "docs/AI Agent Flow.md"
grep -n "Setup-Guide" "docs/AI Agent Flow.md"
grep -n "### Step 1 — Copy files into project repo" "docs/AI Agent Flow.md"
wc -l "docs/AI Agent Flow.md"
```

Expected:
- `## How to Use in Your Project` still present (as stub section)
- `Setup-Guide` wiki link found
- `### Step 1 — Copy files into project repo` NOT found
- Line count reduced from ~552 to ~465

- [ ] **Step 4: Commit**

```bash
git add "docs/AI Agent Flow.md"
git commit -m "docs(ai-agent-flow): remove How to Use section — link to Wiki/Setup-Guide"
```

---

## Task 6: Wiki/Home.md — Trim to Navigation Hub

**Files:**
- Modify: `/tmp/team-pluton-skills.wiki/Home.md`

Note: The Wiki is a separate git repo cloned at `/tmp/team-pluton-skills.wiki/`. Changes here must be committed and pushed separately.

- [ ] **Step 1: Verify old content exists**

```bash
grep -n "## Principles\|## Quick Start\|## Usage" /tmp/team-pluton-skills.wiki/Home.md
```

Expected: all three headings found.

- [ ] **Step 2: Replace intro/Principles/Quick Start/Usage with one-liner**

Replace this block (from the `![Version]` badge line through the end of `## Usage`):

```markdown
![Version](https://img.shields.io/badge/version-1.0.4-blue)

Template repo สำหรับ Pluton team — ประกอบด้วย AI agent flow, skill files, และ test case sample patterns

> repo นี้ไม่มี source code ของระบบใดๆ มีแต่ skill structure สำหรับ copy เข้า project จริง

## Principles

- **AI-Agnostic** — skill files เขียนให้ AI ทุกตัวอ่านและทำตามได้ ไม่ผูกกับ AI ตัวใดตัวหนึ่ง
- **Sample ไม่ใช่ Project** — `test-cases/` เป็น pattern ตัวอย่าง แต่ละ project แทนที่ด้วยของจริงเอง

## Quick Start

```bash
# 1. copy skills เข้า project
cp -r team-pluton-skills/.claude/ <your-project>/.claude/
cp team-pluton-skills/CLAUDE.md   <your-project>/CLAUDE.md

# 2. กรอก CLAUDE.md ของ project
# 3. แทนที่ sample test cases ด้วย test cases จริงของ project
# 4. restart AI assistant แล้วใช้ /flow ได้เลย
```

## Usage

```
/flow แก้บัค ABC-123
/flow สร้าง feature ใหม่: user profile
/flow hotfix: prod พัง order ไม่บันทึก
/flow ปรับปรุง: optimize dashboard query
```
```

With:

```markdown
Template repo สำหรับ Pluton team — ดู overview ทั้งหมดได้ที่ [GitHub Repo](https://github.com/SkillLane/team-pluton-skills)
```

- [ ] **Step 3: Verify changes**

```bash
grep -n "## Principles\|## Quick Start\|## Usage" /tmp/team-pluton-skills.wiki/Home.md
grep -n "GitHub Repo" /tmp/team-pluton-skills.wiki/Home.md
grep -n "## Wiki Pages" /tmp/team-pluton-skills.wiki/Home.md
```

Expected:
- `## Principles`, `## Quick Start`, `## Usage` NOT found
- `GitHub Repo` link found
- `## Wiki Pages` still present

- [ ] **Step 4: Commit and push wiki**

```bash
cd /tmp/team-pluton-skills.wiki
git add Home.md
git commit -m "docs(wiki/home): slim to navigation hub — link to repo README for overview"
git push origin master
cd -
```

Expected output: `master -> master` push confirmation.

---

## Self-Review Checklist

After completing all 6 tasks, verify end-to-end:

- [ ] `README.md` has Quick Start + 3 Setup-Guide links, no Getting Started Steps 1-5
- [ ] `CONTRIBUTING.md` has link to `docs/skill-writing-guide.md` in Steps 4 and 7, no inline skeleton or checklist items
- [ ] `docs/skill-writing-guide.md` opens with link to CONTRIBUTING.md, ends with link to CONTRIBUTING.md, no Who Writes What table or Workflow steps
- [ ] `docs/README.md` has Reading Order (intact) + 3 one-line link sections
- [ ] `docs/AI Agent Flow.md` ends with `## How to Use in Your Project → [Setup Guide](...)`
- [ ] `Wiki/Home.md` has one-liner + `## Wiki Pages` + `## Latest Release` + `## References` only
