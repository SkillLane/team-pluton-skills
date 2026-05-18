# Team AI Agent Flow & Project Repository Structure

<!-- doc-version: 31 -->

> [!NOTE]
> **Doc Version:** v31 · **Synced:** 18 May 2026, 10.41 PM · [Confluence page](https://skilllane.atlassian.net/wiki/spaces/PLUT/pages/3551952904)

> [!WARNING]
> **Draft** — Content is still being designed and collecting feedback. Not yet a team standard.

This flow is the team's initial base guideline for end-to-end software development, covering all roles from Product, Engineer, to QA.

In practice, this flow will be embedded in `.claude/` of each project repo and customized to fit the project's tech stack, test strategy, and deploy process. Teams can add steps, adjust pass/fail criteria, or modify test types as appropriate, while preserving the pattern and loop structure of this base flow.

---

## Table of Contents

- [Team AI Agent Flow](#team-ai-agent-flow)
  - [Slash Commands](#slash-commands)
  - [Universal Pattern](#universal-pattern-every-step)
  - [Work Types](#work-types)
  - [Coding Loop](#coding-loop)
  - [Deploy Pipeline](#deploy-pipeline)
  - [Usage Examples](#usage-examples)
- [Project Repository Structure](#project-repository-structure)
- [How to Use in Your Project](#how-to-use-in-your-project)

---

## Team AI Agent Flow

> Single entry point is `/flow` → greet → ask intake questions (work type, details, scope/status) → route to the correct step.
> Each step has its own slash command and can be called directly without going through `/flow`.

### Slash Commands

Each skill has a separate slash command. 1 command = 1 skill — can be called directly.

| Command | Skill | Purpose | When to Use |
|---------|-------|---------|-------------|
| `/flow` | `flow-guide` | Master entry — route by work type | Starting any new work |
| `/pm-prd` | `pm-prd` | Create PRD for new feature | Feature path |
| `/pm-plan` | `pm-plan-phase` | Plan phase/milestone | After PRD approved |
| `/pm-issue` | `pm-issue` | Create ticket/issue | After plan approved or Improvement |
| `/eng-design` | `eng-system-design` | Design system architecture | Large feature (new API, schema change, >3 files) |
| `/eng-code` | `eng-coding` | Write/edit code | All work types |
| `/eng-test` | `eng-test` | Manage test cases + run tests | After coding, before review |
| `/eng-review` | `eng-pr-review` | Review PR before merge | After tests pass |
| `/eng-deploy` | `eng-deploy` | Deploy pipeline (staging → production) | After merge to main |
| `/eng-hotfix` | `eng-hotfix` | Hotfix pipeline — urgent production fix | Production มีปัญหา |
| `/eng-security` | `eng-security` | Security review checklist | During review / before deploy |

### Universal Pattern (Every Step)

> Pattern นี้ใช้กับทุก step ในระบบ — เริ่มจากจุดเข้าใช้งาน `/flow` ไปจนถึงการส่งต่องานให้ skill ที่เหมาะสม

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  PHASE 1 — รับคำสั่ง /flow (Entry Point)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

ผู้ใช้งานพิมพ์ /flow
  │
  ▼
[แนะนำตัว]
  │ "สวัสดีครับ ผมคือ AI Assistant ที่จะช่วยดูแลงาน
  │  พัฒนาซอฟต์แวร์ตั้งแต่ต้นจนจบกระบวนการครับ
  │  ก่อนเริ่มงาน ขอสอบถามข้อมูลเพื่อนำงาน
  │  เข้าสู่กระบวนการที่เหมาะสมนะครับ"
  ▼

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  PHASE 2 — Intake Questions (ถามทีละข้อตามลำดับ)
  ข้ามได้เฉพาะข้อมูลที่ผู้ใช้งานระบุมาแล้วและชัดเจนพอเท่านั้น
  ถ้าระบุมาแล้วแต่ยังคลุมเครือ → ถามเพื่อขอความชัดเจนก่อนเสมอ
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

[Q1] ประเภทงาน — ถามเสมอถ้ายังไม่ระบุ
  │ "งานที่ต้องการดำเนินการเป็นประเภทใดครับ?"
  │   ① Feature     — งานใหม่จาก roadmap ที่ยังไม่เคยมี
  │   ② Improvement — ปรับปรุงหรือเพิ่มความสามารถให้ของที่มีอยู่แล้ว
  │   ③ Bug Fix     — แก้บัคที่วางแผนไว้ ไม่ด่วน
  │   ④ Hotfix      — production มีปัญหา ต้องแก้ด่วนทันที
  ▼
[Q2] รายละเอียดงาน — ถามถ้ายังไม่ระบุ
  │ "งานนี้เกี่ยวข้องกับเรื่องอะไรครับ?
  │  กรุณาระบุ ticket ID หรืออธิบายโดยย่อ"
  │  เช่น: ABC-123 / "login button ไม่ตอบสนองเมื่อรหัสผิด"
  ▼
[Q3] ขนาด scope — ถามเฉพาะ Feature / Improvement
  │ "งานนี้มี scope ขนาดอย่างไรครับ?"
  │   ① เล็ก — แก้ < 3 ไฟล์, ไม่มี API ใหม่, ไม่เปลี่ยน schema
  │   ② ใหญ่ — แก้ ≥ 3 ไฟล์ หรือ เพิ่ม API ใหม่ หรือ เปลี่ยน schema
  │  (ใช้ตัดสินใจว่าต้องผ่าน /eng-design ก่อนหรือไม่)
  ▼
[Q4] สถานะ production — ถามเฉพาะ Hotfix
  │ "ขณะนี้ production อยู่ในสถานะอย่างไรครับ?"
  │   ① มีปัญหารุนแรง — ผู้ใช้งานไม่สามารถใช้งานได้เลย ต้อง rollback ก่อน
  │   ② บางส่วน — ยังใช้งานได้บางส่วน สามารถแก้ไขได้ทันทีโดยไม่ต้อง rollback
  ▼

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  PHASE 3 — ข้อมูลครบ → จำแนกและส่งต่อ
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  ├─ ข้อมูลยังไม่ชัดเจน (ไม่ว่าจะระบุมาแล้วหรือไม่)
  │    → วนถามซ้ำจนได้คำตอบที่ชัดเจน ห้ามเดาเอง ห้ามดำเนินการต่อ ↩ (กลับ PHASE 2)
  │
  └─ ข้อมูลชัดเจนครบทุกข้อ
       ▼ ดำเนินการต่อใน PHASE 4 และดู section Work Types ด้านล่าง

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  PHASE 4 — Universal Pattern (ใช้ทุก step หลังจากนี้)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Plan
  │ เสนอแนวทาง 2-3 ทาง พร้อม trade-off
  │ ระบุแนวทางที่แนะนำ + เหตุผล
  ▼
Confirm with user
  │ นำเสนอแผนให้ผู้ใช้งานเห็นก่อนเสมอ
  │ รอการยืนยัน — ห้ามลงมือก่อนได้รับอนุมัติ
  ▼
Execute
  │
  ├─ ไม่ผ่านเกณฑ์ ──→ วนกลับ step ที่เกี่ยวข้อง
  │
  └─ ผ่านเกณฑ์ ──→ ดำเนินการใน step ถัดไป
```

---

### Work Types

| Type | Description | Starts At |
|------|-------------|-----------|
| **Feature** | New work from roadmap | `/pm-prd` |
| **Improvement** | Enhance existing functionality | `/pm-issue` |
| **Bug Fix** | Planned bug fix | `/eng-code` |
| **Hotfix** | Production มีปัญหา ต้องแก้ด่วน | `/eng-hotfix` |

```
  Feature       Improvement    Bug Fix       Hotfix
  (new work)    (enhance)      (planned)     (production มีปัญหา)
     │               │              │              │
     ▼               ▼              ▼              ▼
 [ /pm-prd ]   [ /pm-issue ]  [ /eng-code ]  [ /eng-hotfix ]
  fail↩          fail↩          fail↩          decide:
  pass            pass            pass          rollback or fix?
     │               │              │              │
     ▼               │              │         ┌────┴────┐
 [ /pm-plan ]        │              │      rollback   fix now
  fail↩             │              │      immediately    │
  pass              │              │         │          ▼
     │               │              │      production  [ /eng-code ]
     ▼               │              │      stable      (expedited)
 [ /pm-issue ]       │              │         │      fail↩
  fail↩             │              │         │       pass
  pass              │              │         ▼          ▼
     │               │              │      fix in   [ /eng-test ]
     ├─ large feature ─┤              │      staging  (unit only)
     │               │              │         │      fail↩
     ▼               │              │         │       pass
[ /eng-design ]      │              │         │   [ /eng-review ]
  fail↩             │              │         │   (expedited)
  pass              │              │         │    fail↩
     │               │              │         │       pass
     ▼ ◄─────────────┘              │         │   merge to main
     │                              │         │       │
     ▼ ◄────────────────────────────┘         └──→ [deploy production]
     │                                                 │
     │                                          [ /eng-test ]
     │                                          (sanity only)
     │                                           fail↩
     │                                           pass
     │                                    [post-deploy monitoring]
     │                                      alert ──→ /eng-hotfix ↩
     │                                         │ no alert
     │                                         ▼
     │                                       ✅ done
     │
     ▼ (continue with Coding Loop below)
```

**Skip criteria for `/eng-design`:** Can skip if scope < 3 files, no new API endpoint, no schema/data model change

---

### Coding Loop

> Used for Feature / Improvement / Bug Fix

```
      ▼
[ /eng-code ]
      │ fail↩
      │ pass
      ▼
[ /eng-test ] (unit)
      │ Manage test cases (create / edit / delete)
      │ Run unit test suite
      │ fail ──→ [ /eng-code ] ↩
      │ pass
      ▼
[ /eng-review ]
      │ fail ──→ [ /eng-code ] ↩
      │ pass
      ▼
  merge to main
      │
      ▼
  → proceed to Deploy Pipeline (/eng-deploy)
```

---

### Deploy Pipeline

> `/eng-deploy` — staging → tests → production

```
      ▼
[deploy staging]
      │ fail ──→ fix infra/config ↩
      │ success
      │
      │ ◄──────────────────────────────────────────┐
      ▼                                            │ re-deploy staging
[ /eng-test ] (integration)                       │
      │ Manage test cases → run                    │
      │ fail → fix code → /eng-test(unit)          │
      │       → /eng-review → merge ──────────→    ┘
      │ pass
      ▼
[ /eng-security ]
      │ fail → fix → /eng-test(unit)
      │       → /eng-review → merge ──────────→    ┘
      │ pass
      ▼
[ /eng-test ] (perf)
      │ fail → fix → /eng-test(unit)
      │       → /eng-review → merge ──────────→    ┘
      │ pass
      ▼
[ /eng-test ] (e2e)
      │ fail → fix → /eng-test(unit)
      │       → /eng-review → merge ──────────→    ┘
      │ pass
      ▼
Prompt user: "deploy production?"
      ├─── no ──→ done
      │ yes
      ▼
[Confirm rollback plan ready]
      │ not ready ──→ prepare rollback plan ↩
      │ ready
      ▼
[deploy production]
      │ fail ──→ rollback immediately → fix → retry
      │ success
      ▼
[ /eng-test ] (sanity)
      │ fail ──→ [ /eng-hotfix ]
      │ pass
      ▼
[post-deploy monitoring — watch N minutes]
      │ alert ──→ [ /eng-hotfix ]
      │ no alert
      ▼
    ✅ done
```

---

### Usage Examples

**Via `/flow` (recommended):**

```
/flow แก้บัค ABC-123
/flow สร้าง feature ใหม่: user profile page
/flow hotfix: production มีปัญหา order ไม่บันทึก
/flow ปรับปรุง: optimize query ใน dashboard
```

ตัวอย่าง: ผู้ใช้งานพิมพ์ `/flow แก้บัค ABC-123`

| Phase | สิ่งที่ AI ทำ |
|-------|--------------|
| 1. แนะนำตัว | แสดงข้อความต้อนรับ ขอสอบถามข้อมูลก่อนเริ่มงาน |
| 2. Q1 — ประเภทงาน | ระบุ "แก้บัค" มาแล้ว → จำแนกเป็น Bug Fix → ข้ามคำถามนี้ |
| 3. Q2 — รายละเอียด | ระบุ ABC-123 มาแล้ว → ถ้าชัดเจนพอ ข้ามได้ / ถ้าคลุมเครือ ถามเพิ่ม เช่น "ABC-123 คืออะไร? วิธีทำให้เกิดปัญหาอย่างไรครับ?" |
| 4. Route | ข้อมูลชัดเจนครบ → เข้า Bug Fix path → `/eng-code` → `/eng-test` → `/eng-review` → merge → `/eng-deploy` |

**Call skill directly (when you know what to do):**

```
/eng-code fix bug: login button not responding on wrong password
/eng-review PR #42
/eng-deploy
/pm-prd feature: user can download receipts from the past 3 months
/eng-security
```

---

## Project Repository Structure

```
my-project/                          ← project repo
│
├── src/                             ← production code
├── tests/                           ← test files
├── package.json
├── ...
│
├── CLAUDE.md                        ← project context (domain, stack, conventions)
│
└── .claude/
    ├── commands/
    │   ├── flow.md                  → /flow          (master entry)
    │   ├── pm-prd.md               → /pm-prd        (create PRD)
    │   ├── pm-plan.md              → /pm-plan        (plan phase)
    │   ├── pm-issue.md             → /pm-issue       (create ticket)
    │   ├── eng-design.md           → /eng-design     (system design)
    │   ├── eng-code.md             → /eng-code       (coding)
    │   ├── eng-test.md             → /eng-test        (test management)
    │   ├── eng-review.md           → /eng-review     (PR review)
    │   ├── eng-deploy.md           → /eng-deploy     (deploy pipeline)
    │   ├── eng-hotfix.md           → /eng-hotfix     (hotfix pipeline)
    │   └── eng-security.md         → /eng-security   (security review)
    │
    ├── skills/
    │   ├── flow-guide/SKILL.md     → meta skill (describes the entire system)
    │   ├── pm-prd/SKILL.md
    │   ├── pm-plan-phase/SKILL.md
    │   ├── pm-issue/SKILL.md
    │   ├── eng-system-design/SKILL.md
    │   ├── eng-coding/SKILL.md
    │   ├── eng-test/SKILL.md
    │   ├── eng-pr-review/SKILL.md
    │   ├── eng-deploy/
    │   │   ├── SKILL.md
    │   │   ├── rollback-template.md
    │   │   └── monitoring-checklist.md
    │   ├── eng-hotfix/SKILL.md
    │   └── eng-security/SKILL.md
    │
    └── test-cases/
        ├── unit.md
        ├── integration.md
        ├── security.md
        ├── perf.md
        ├── e2e.md
        └── sanity-prod.md
```

---

## How to Use in Your Project

### Step 1 — Prepare Template Repo

Repo `team-pluton-skills` คือ template repo (ไม่มี application code) ที่เก็บ skill ทั้งหมดของทีม ตรวจสอบว่า SKILL.md แต่ละไฟล์ถูกต้องและครบตาม flow ที่ออกแบบไว้

### Step 2 — Import to Real Project (First Time)

e.g. NDLP, NCBS repositories, etc.

```bash
# 1. Copy .claude/ into project
cp -r team-pluton-skills/.claude/ my-project/.claude/

# 2. Fill in project's CLAUDE.md
#    - Tech stack
#    - Domain
#    - Project conventions

# 3. Adjust test-cases/ for this project
#    - unit.md, integration.md, e2e.md, etc.

# 4. Restart Claude Code and start using /flow
```

### Step 3 — Use in Production

```
/flow แก้บัค ABC-123
/flow สร้าง feature ใหม่: user profile page
/flow hotfix: production มีปัญหา order ไม่บันทึก
/flow ปรับปรุง: optimize query ใน dashboard
```

Or call skill directly:

```
/eng-code fix bug per ticket ABC-123
/eng-review PR #42
/eng-deploy
```

AI will follow the flow defined in SKILL.md.

### Step 4 — Update Standard Later

```bash
# Edit in template repo → push
# Each project pulls the update

cp -r team-pluton-skills/.claude/skills/   my-project/.claude/skills/
cp -r team-pluton-skills/.claude/commands/ my-project/.claude/commands/

# ⚠️ Do NOT overwrite test-cases/
#    Each project has its own customized version
```

---

*Source: [Confluence — DRAFT Team AI Agent Flow & Project Repository Structure Base Standard](https://skilllane.atlassian.net/wiki/spaces/PLUT/pages/3551952904)*
