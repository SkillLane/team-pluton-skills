# Team AI Agent Flow & Project Repository Structure

<!-- doc-version: 6 -->

> [!NOTE]
> **Doc Version:** v6 · **Synced:** 2026-05-15 09:17 UTC · **Confluence:** [page](https://skilllane.atlassian.net/wiki/spaces/PLUT/pages/3551952904)

> [!WARNING]
> **Draft** — เนื้อหายังอยู่ระหว่างการออกแบบและรับ feedback ยังไม่ใช่มาตรฐานของทีม

Flow นี้คือแนวทางกลางเบื้องต้นของทีม สำหรับใช้เป็น base ในการพัฒนาซอฟต์แวร์ตั้งแต่ต้นน้ำถึงปลายน้ำ ครอบคลุมทุก role ตั้งแต่ Product, Engineer, ไปจนถึง QA

ในทางปฏิบัติ flow นี้จะถูกนำไปฝังไว้ใน `.claude/` ของแต่ละ project repo และปรับแต่งให้เหมาะสมกับ tech stack, test strategy, และ deploy process ของ project นั้นๆ ทีมสามารถเพิ่ม step, ปรับเกณฑ์ผ่าน/ไม่ผ่าน, หรือปรับ test type ได้ตามความเหมาะสม โดยยังคง pattern และ loop structure ของ base flow นี้ไว้

---

## สารบัญ

- [Team AI Agent Flow](#team-ai-agent-flow)
  - [Slash Commands](#slash-commands)
  - [Universal Pattern](#universal-pattern-ทุก-step)
  - [ประเภทงาน](#ประเภทงาน)
  - [Coding Loop](#coding-loop)
  - [Deploy Pipeline](#deploy-pipeline)
  - [ตัวอย่างการใช้งาน](#ตัวอย่างการใช้งาน)
- [Project Repository Structure](#project-repository-structure)
- [วิธีใช้งานใน Project ของคุณ](#วิธีใช้งานใน-project-ของคุณ)

---

## Team AI Agent Flow

> ทางเข้าเดียว คือ `/flow` → ถามประเภทงาน → route ไปจุดที่ถูกต้อง
> แต่ละขั้นตอนมี slash command เป็นของตัวเอง สามารถเรียกตรงได้โดยไม่ต้องผ่าน `/flow`

### Slash Commands

ทุก skill มี slash command แยก 1 command = 1 skill — เรียกตรงได้ทันที

| Command | Skill | หน้าที่ | เมื่อไหร่ใช้ |
|---------|-------|---------|-------------|
| `/flow` | `flow-guide` | Master entry — route ตามประเภทงาน | เริ่มงานใหม่ทุกครั้ง |
| `/pm-prd` | `pm-prd` | สร้าง PRD สำหรับ feature ใหม่ | Feature path |
| `/pm-plan` | `pm-plan-phase` | วางแผน phase/milestone | หลัง PRD approved |
| `/pm-issue` | `pm-issue` | สร้าง ticket/issue | หลัง plan approved หรือ Improvement |
| `/eng-design` | `eng-system-design` | ออกแบบ system architecture | Feature ใหญ่ (new API, schema change, >3 files) |
| `/eng-code` | `eng-coding` | เขียน/แก้โค้ด | ทุกประเภทงาน |
| `/eng-test` | `eng-test` | จัดการ test cases + รัน test | หลัง coding, ก่อน review |
| `/eng-review` | `eng-pr-review` | Review PR ก่อน merge | หลัง test ผ่าน |
| `/eng-deploy` | `eng-deploy` | Deploy pipeline (staging → prod) | หลัง merge to main |
| `/eng-hotfix` | `eng-hotfix` | Hotfix pipeline — แก้ prod ด่วน | prod พัง |
| `/eng-security` | `eng-security` | Security review checklist | ระหว่าง review / ก่อน deploy |

### Universal Pattern (ทุก step)

```
ทำความเข้าใจคำสั่งจากผู้ใช้
  │ อ่าน input ที่ได้รับ
  │ ระบุว่าต้องการอะไร / ขอบเขตคืออะไร
  │ เชื่อมกับ context ของโปรเจ็ค (CLAUDE.md, โค้ด, ticket)
  │ ถ้าไม่มีข้อมูลพอ → ไป step 2
  │ ถ้าชัดเจนพอ → ข้ามไป step 3 ได้เลย
  ▼

ถามเมื่อไม่แน่ใจ
  │ ถามเฉพาะสิ่งที่จำเป็น ถามครั้งละ 1 อย่าง
  │ ห้ามเดาเอง ห้ามสมมติเอง
  │ ถามจนเข้าใจครบก่อนดำเนินการ
  ▼

วางแผน
  │ เสนอแนวทาง 2-3 ทาง พร้อม trade-off
  │ ระบุแนวทางที่แนะนำ + เหตุผล
  ▼

คอนเฟิร์มแผนกับผู้ใช้
  │ present แผนให้ผู้ใช้เห็นก่อน
  │ รอ approval ห้ามลงมือก่อนได้รับการยืนยัน
  ▼

ลงมือทำ
  │
ผ่านเกณฑ์? ──ไม่ผ่าน──→ วนกลับ step ที่เกี่ยวข้อง
  │ ผ่าน
  ▼ ไปขั้นถัดไป
```

---

### ประเภทงาน

| ประเภท | คำอธิบาย | เริ่มที่ |
|--------|----------|---------|
| **Feature** | งานใหม่จาก roadmap | `/pm-prd` |
| **Improvement** | ปรับปรุงของเดิม | `/pm-issue` |
| **Bug Fix** | บัคในแผน | `/eng-code` |
| **Hotfix** | prod พัง | `/eng-hotfix` |

```
  Feature       Improvement    Bug Fix       Hotfix
  (งานใหม่)     (ปรับปรุง)     (บัคในแผน)    (prod พัง)
     │               │              │              │
     ▼               ▼              ▼              ▼
 [ /pm-prd ]   [ /pm-issue ]  [ /eng-code ]  [ /eng-hotfix ]
  ไม่ผ่าน↩      ไม่ผ่าน↩       ไม่ผ่าน↩      ตัดสินใจ:
  ผ่าน           ผ่าน            ผ่าน          rollback หรือแก้?
     │               │              │              │
     ▼               │              │         ┌────┴────┐
 [ /pm-plan ]        │              │      rollback   แก้เลย
  ไม่ผ่าน↩          │              │      ทันที         │
  ผ่าน              │              │         │          ▼
     │               │              │      prod     [ /eng-code ]
     ▼               │              │      stable   (expedited)
 [ /pm-issue ]       │              │         │      ไม่ผ่าน↩
  ไม่ผ่าน↩          │              │         │       ผ่าน
  ผ่าน              │              │         ▼          ▼
     │               │              │      แก้ใน   [ /eng-test ]
     ├─ feature ใหญ่ ─┤              │      staging  (unit only)
     │               │              │         │      ไม่ผ่าน↩
     ▼               │              │         │       ผ่าน
[ /eng-design ]      │              │         │   [ /eng-review ]
  ไม่ผ่าน↩          │              │         │   (expedited)
  ผ่าน              │              │         │    ไม่ผ่าน↩
     │               │              │         │       ผ่าน
     ▼ ◄─────────────┘              │         │   merge to main
     │                              │         │       │
     ▼ ◄────────────────────────────┘         └──→ [deploy prod]
     │                                                 │
     │                                          [ /eng-test ]
     │                                          (sanity only)
     │                                           ไม่ผ่าน↩
     │                                           ผ่าน
     │                                    [post-deploy monitoring]
     │                                      alert ──→ /eng-hotfix ↩
     │                                         │ ไม่มี alert
     │                                         ▼
     │                                       ✅ done
     │
     ▼ (ต่อด้วย Coding Loop ด้านล่าง)
```

**เกณฑ์ข้าม `/eng-design`:** ข้ามได้ถ้า scope < 3 files, ไม่มี new API endpoint, ไม่มี schema/data model change

**Fallback:** ถ้า `/flow` classify ประเภทงานไม่ได้ → ถาม user ให้ชี้ชัดก่อน route

---

### Coding Loop

> ใช้กับ Feature / Improvement / Bug Fix

```
      ▼
[ /eng-code ]
      │ ไม่ผ่าน↩
      │ ผ่าน
      ▼
[ /eng-test ] (unit)
      │ จัดการ test cases (สร้าง / แก้ไข / ลบ)
      │ รัน unit test suite
      │ ไม่ผ่าน ──→ [ /eng-code ] ↩
      │ ผ่าน
      ▼
[ /eng-review ]
      │ ไม่ผ่าน ──→ [ /eng-code ] ↩
      │ ผ่าน
      ▼
  merge to main
```

---

### Deploy Pipeline

> `/eng-deploy` — staging → tests → prod

```
      ▼
[deploy staging]
      │ fail ──→ แก้ infra/config ↩
      │ สำเร็จ
      │
      │ ◄──────────────────────────────────────────┐
      ▼                                            │ re-deploy staging
[ /eng-test ] (integration)                       │
      │ จัดการ test cases → รัน                    │
      │ ไม่ผ่าน → แก้ code → /eng-test(unit)      │
      │          → /eng-review → merge ──────────→ ┘
      │ ผ่าน
      ▼
[ /eng-security ]
      │ ไม่ผ่าน → แก้ → /eng-test(unit)
      │          → /eng-review → merge ──────────→ ┘
      │ ผ่าน
      ▼
[ /eng-test ] (perf)
      │ ไม่ผ่าน → แก้ → /eng-test(unit)
      │          → /eng-review → merge ──────────→ ┘
      │ ผ่าน
      ▼
[ /eng-test ] (e2e)
      │ ไม่ผ่าน → แก้ → /eng-test(unit)
      │          → /eng-review → merge ──────────→ ┘
      │ ผ่าน
      ▼
เด้งถามผู้ใช้: "deploy prod?"
      ├─── ไม่ ──→ จบ
      │ ใช่
      ▼
[ยืนยัน rollback plan พร้อม]
      │ ไม่พร้อม ──→ เตรียม rollback plan ↩
      │ พร้อม
      ▼
[deploy prod]
      │ fail ──→ rollback ทันที → แก้ → วนใหม่
      │ สำเร็จ
      ▼
[ /eng-test ] (sanity)
      │ ไม่ผ่าน ──→ [ /eng-hotfix ]
      │ ผ่าน
      ▼
[post-deploy monitoring — watch N นาที]
      │ มี alert ──→ [ /eng-hotfix ]
      │ ไม่มี alert
      ▼
    ✅ done
```

---

### ตัวอย่างการใช้งาน

**ผ่าน `/flow` (แนะนำ):**

```
/flow แก้บัค ABC-123
/flow สร้าง feature ใหม่: user profile page
/flow hotfix: prod พัง order ไม่บันทึก
/flow ปรับปรุง: optimize query ใน dashboard
```

| ขั้นตอน | สิ่งที่ AI ทำ |
|--------|-----------------|
| 1. ทำความเข้าใจ | ระบุประเภทงาน = Bug Fix, target = ABC-123, อ่าน ticket + codebase |
| 2. ถามถ้าไม่ครบ | "ABC-123 คือ bug อะไร reproduce ยังไง?" |
| 3. Route อัตโนมัติ | เข้า Bug Fix path → `/eng-code` → `/eng-test` → `/eng-review` → merge |

**เรียก skill ตรง (กรณีรู้ว่าต้องทำอะไร):**

```
/eng-code แก้ bug: login button ไม่ response เมื่อ password ผิด
/eng-review PR #42
/eng-deploy
/pm-prd feature: user สามารถ download ใบเสร็จย้อนหลัง 3 เดือน
/eng-security
```

---

## Project Repository Structure

```
my-project/                          ← project repo
│
├── src/                             ← โค้ดระบบจริง
├── tests/                           ← test files จริง
├── package.json
├── ...
│
├── CLAUDE.md                        ← project context (domain, stack, conventions)
│
└── .claude/
    ├── commands/
    │   ├── flow.md                  → /flow          (master entry)
    │   ├── pm-prd.md               → /pm-prd        (สร้าง PRD)
    │   ├── pm-plan.md              → /pm-plan        (วางแผน phase)
    │   ├── pm-issue.md             → /pm-issue       (สร้าง ticket)
    │   ├── eng-design.md           → /eng-design     (system design)
    │   ├── eng-code.md             → /eng-code       (coding)
    │   ├── eng-test.md             → /eng-test       (test management)
    │   ├── eng-review.md           → /eng-review     (PR review)
    │   ├── eng-deploy.md           → /eng-deploy     (deploy pipeline)
    │   ├── eng-hotfix.md           → /eng-hotfix     (hotfix pipeline)
    │   └── eng-security.md         → /eng-security   (security review)
    │
    ├── skills/
    │   ├── flow-guide/SKILL.md     → meta skill (อธิบายระบบทั้งหมด)
    │   ├── pm-prd/SKILL.md
    │   ├── pm-plan-phase/SKILL.md
    │   ├── pm-issue/SKILL.md
    │   ├── eng-system-design/SKILL.md
    │   ├── eng-coding/SKILL.md
    │   ├── eng-test/SKILL.md       → NEW: test case management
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

## วิธีใช้งานใน Project ของคุณ

### Step 1 — สร้าง Template Repo

สร้าง GitHub repo ใหม่ชื่อ `team-pluton-skills` (ไม่มี code ของระบบงานใดๆ) แล้วเขียน SKILL.md แต่ละตัวตาม flow ที่ออกแบบไว้

### Step 2 — นำเข้า Project จริง (ครั้งแรก)

เช่น repository ของ NDLP, NCBS เป็นต้น

```bash
# 1. copy .claude/ เข้า project
cp -r team-pluton-skills/.claude/ my-project/.claude/

# 2. กรอก CLAUDE.md ของ project นี้
#    - Tech stack คืออะไร
#    - Domain คืออะไร
#    - Conventions ของ project

# 3. ปรับ test-cases/ ให้ตรงกับ project
#    - unit.md, integration.md, e2e.md ฯลฯ

# 4. restart Claude Code แล้วใช้ /flow ได้เลย
```

### Step 3 — ใช้งานจริง

```
/flow แก้บัค ABC-123
/flow สร้าง feature ใหม่
/flow hotfix prod พัง
```

หรือเรียก skill ตรง:

```
/eng-code แก้ bug ตาม ticket ABC-123
/eng-review PR #42
/eng-deploy
```

AI จะเดิน flow ตาม SKILL.md ที่กำหนดไว้

### Step 4 — อัปเดต Standard ในภายหลัง

```bash
# แก้ที่ template repo → push
# แต่ละ project ดึง update มา

cp -r team-pluton-skills/.claude/skills/   my-project/.claude/skills/
cp -r team-pluton-skills/.claude/commands/ my-project/.claude/commands/

# ⚠️ ไม่ copy test-cases/ ทับ
#    เพราะแต่ละ project ปรับเองแล้ว
```

---

*Source: [Confluence — DRAFT Team AI Agent Flow & Project Repository Structure Base Standard](https://skilllane.atlassian.net/wiki/spaces/PLUT/pages/3551952904)*
