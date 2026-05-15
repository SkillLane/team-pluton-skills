# [DRAFT] Team AI Agent Flow & Project Repository Structure — Base Standard

> ⚠️ **หน้านี้ยังอยู่ในสถานะ Draft** — เนื้อหายังอยู่ระหว่างการออกแบบและรับ feedback ยังไม่ใช่มาตรฐานของทีม

Flow นี้คือแนวทางกลางเบื้องต้นของทีม สำหรับใช้เป็น base ในการพัฒนาซอฟต์แวร์ตั้งแต่ต้นน้ำถึงปลายน้ำ ครอบคลุมทุก role ตั้งแต่ PM, Engineer, ไปจนถึง QA

ในทางปฏิบัติ flow นี้จะถูกนำไปฝังไว้ใน `.claude/skills/` ของแต่ละ project repo และปรับแต่งให้เหมาะสมกับ tech stack, test strategy, และ deploy process ของ project นั้นๆ โดยเฉพาะ ทีมสามารถเพิ่ม step, ปรับเกณฑ์ผ่าน/ไม่ผ่าน, หรือปรับ test type ได้ตามความเหมาะสม โดยยังคง pattern และ loop structure ของ base flow นี้ไว้

---

## Team AI Agent Flow

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  ทางเข้าเดียว คือ /flow  →  ถามประเภทงาน → route ไปจุดที่ถูกต้อง
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

universal pattern (ทุก step)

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

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  ทางเข้าตามประเภทงาน
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  Feature       Improvement    Bug Fix       Hotfix
  (แผนใหม่)     (ปรับปรุง)     (บัคในแผน)    (prod พัง)
     │               │              │              │
     ▼               ▼              ▼              ▼
 [ /pm:prd ]   [ /pm:issue ]  [ /eng:coding ]  ตัดสินใจ:
  ไม่ผ่าน↩      ไม่ผ่าน↩       ไม่ผ่าน↩      rollback ก่อน
  ผ่าน           ผ่าน            ผ่าน          หรือแก้เลย?
     │               │              │              │
     ▼               │              │         ┌────┴────┐
 [/pm:plan-phase]    │              │      rollback   แก้เลย
  ไม่ผ่าน↩          │              │      ทันที         │
  ผ่าน              │              │         │          ▼
     │               │              │      prod     [/eng:coding]
     ▼               │              │      stable   (expedited)
 [ /pm:issue ]       │              │         │      ไม่ผ่าน↩
  ไม่ผ่าน↩          │              │         │       ผ่าน
  ผ่าน              │              │         ▼          ▼
     │               │              │      แก้ใน   จัดการ unit
     ├─ feature ใหญ่ ─┤              │      staging  test cases
     │               │              │         │      ไม่ผ่าน↩
     ▼               │              │         │       ผ่าน
[/eng:system-design] │              │         │   [unit test]
  ไม่ผ่าน↩          │              │         │    ไม่ผ่าน↩
  ผ่าน              │              │         │       ผ่าน
     │               │              │         │   [/eng:pr-review]
     ▼ ◄─────────────┘              │         │   (expedited)
     │                              │         │    ไม่ผ่าน↩
     ▼ ◄────────────────────────────┘         │       ผ่าน
     │                                        │   merge to main
     │                                        │       │
     │                                        └──→ [deploy prod]
     │                                                 │
     │                                          [จัดการ sanity
     │                                           test cases]
     │                                           ไม่ผ่าน↩
     │                                           ผ่าน
     │                                          [sanity test]
     │                                          ไม่ผ่าน↩
     │                                           ผ่าน
     │                                    [post-deploy monitoring]
     │                                      alert ──→ Hotfix ↩
     │                                         │ ไม่มี alert
     │                                         ▼
     │                                       ✅ done

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Coding → Unit Test → Review → Merge
  (Feature / Improvement / Bug Fix)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

      ▼
[ /eng:coding ]
      │ ไม่ผ่าน↩
      │ ผ่าน
      ▼
จัดการ unit test cases
(สร้าง / แก้ไข / ลบ)
      │ ไม่ผ่าน review ↩
      │ ผ่าน
      ▼
[ unit test ]
      │ ไม่ผ่าน ──→ [ /eng:coding ] ↩
      │ ผ่าน
      ▼
[ /eng:pr-review ]
      │ ไม่ผ่าน ──→ [ /eng:coding ] ↩
      │ ผ่าน
      ▼
  merge to main

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Deploy Pipeline  [ /eng:deploy ]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

      │
      ▼
[deploy staging]
      │ fail ──→ แก้ infra/config ↩
      │ สำเร็จ
      │
      │ ◄──────────────────────────────────────────┐
      ▼                                            │ re-deploy staging
จัดการ integration test cases                     │
(สร้าง / แก้ไข / ลบ)                             │
      │ ไม่ผ่าน review ↩                          │
      │ ผ่าน                                       │
      ▼                                            │
[integration test]                                │
      │ ไม่ผ่าน                                   │
      │   └──→ แก้ code หรือ test script           │
      │              │                             │
      │         unit test ไม่ผ่าน↩                │
      │              │ ผ่าน                        │
      │         pr-review ไม่ผ่าน↩                │
      │              │ ผ่าน                        │
      │         merge ───────────────────────────→ ┘
      │ ผ่าน
      ▼
จัดการ security test cases
(สร้าง / แก้ไข / ลบ)
      │ ไม่ผ่าน review ↩
      │ ผ่าน
      ▼
[security test]
      │ ไม่ผ่าน
      │   └──→ แก้ code หรือ test script           │
      │              │                             │
      │         unit test ไม่ผ่าน↩                │
      │              │ ผ่าน                        │
      │         pr-review ไม่ผ่าน↩                │
      │              │ ผ่าน                        │
      │         merge ───────────────────────────→ ┘
      │ ผ่าน
      ▼
จัดการ perf test cases
(สร้าง / แก้ไข / ลบ)
      │ ไม่ผ่าน review ↩
      │ ผ่าน
      ▼
[perf test]
      │ ไม่ผ่าน
      │   └──→ แก้ code หรือ test script           │
      │              │                             │
      │         unit test ไม่ผ่าน↩                │
      │              │ ผ่าน                        │
      │         pr-review ไม่ผ่าน↩                │
      │              │ ผ่าน                        │
      │         merge ───────────────────────────→ ┘
      │ ผ่าน
      ▼
จัดการ e2e test cases
(สร้าง / แก้ไข / ลบ)
      │ ไม่ผ่าน review ↩
      │ ผ่าน
      ▼
[e2e test]
      │ ไม่ผ่าน
      │   └──→ แก้ code หรือ test script           │
      │              │                             │
      │         unit test ไม่ผ่าน↩                │
      │              │ ผ่าน                        │
      │         pr-review ไม่ผ่าน↩                │
      │              │ ผ่าน                        │
      │         merge ───────────────────────────→ ┘
      │ ผ่าน
      ▼
เด้งถามผู้ใช้: "deploy prod?"
      │
      ├─── ไม่ ──→ จบ
      │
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
จัดการ sanity test cases
(สร้าง / แก้ไข / ลบ)
      │ ไม่ผ่าน review ↩
      │ ผ่าน
      ▼
[sanity test]
      │ ไม่ผ่าน ──→ [Hotfix path]
      │ ผ่าน
      ▼
[post-deploy monitoring — watch N นาที]
      │ มี alert ──→ [Hotfix path]
      │ ไม่มี alert
      ▼
    ✅ done
```

### ตัวอย่างการใช้งาน

```
ผู้ใช้พิมพ์: /flow แก้บัค ABC-123

        ▼
  ทำความเข้าใจคำสั่ง
  - ประเภทงาน: Bug Fix
  - target: ticket ABC-123
  - อ่าน context จาก ticket + codebase

        ▼
  ถ้ายังไม่ครบ → ถาม
  เช่น "ABC-123 คือ bug อะไร reproduce ยังไง?"
  ถ้าครบแล้ว → ข้ามได้เลย

        ▼
  route เข้า Bug Fix path โดยอัตโนมัติ
  แล้วเดิน flow ตั้งแต่ /eng:coding ไปจนถึง ✅ done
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
    │   ├── flow.md                  → /flow  (master entry)
    │   ├── pm.md                    → /pm    (PM orchestrator)
    │   └── eng.md                   → /eng   (Eng orchestrator)
    │
    ├── skills/
    │   │
    │   ├── flow-guide/              → meta skill (อธิบายระบบทั้งหมด)
    │   │   └── SKILL.md
    │   │
    │   ├── pm-prd/
    │   │   └── SKILL.md
    │   ├── pm-plan-phase/
    │   │   └── SKILL.md
    │   ├── pm-issue/
    │   │   └── SKILL.md
    │   │
    │   ├── eng-system-design/
    │   │   └── SKILL.md
    │   ├── eng-coding/
    │   │   └── SKILL.md
    │   ├── eng-pr-review/
    │   │   └── SKILL.md
    │   └── eng-deploy/
    │       ├── SKILL.md
    │       └── rollback-template.md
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

## How to Use Team AI Skills in Your Project

### Step 1 — สร้าง Template Repo

สร้าง GitHub repo ใหม่ชื่อ `team-pluton-skills` (ไม่มี code ของระบบงานใดๆ)

```
team-pluton-skills/
├── CLAUDE.md                ← placeholder รอให้แต่ละ project กรอก
└── .claude/
    ├── commands/
    │   ├── flow.md
    │   ├── pm.md
    │   └── eng.md
    ├── skills/
    │   ├── flow-guide/SKILL.md
    │   ├── pm-prd/SKILL.md
    │   ├── pm-plan-phase/SKILL.md
    │   ├── pm-issue/SKILL.md
    │   ├── eng-system-design/SKILL.md
    │   ├── eng-coding/SKILL.md
    │   ├── eng-pr-review/SKILL.md
    │   └── eng-deploy/SKILL.md
    └── test-cases/
        ├── unit.md
        ├── integration.md
        ├── security.md
        ├── perf.md
        ├── e2e.md
        └── sanity-prod.md
```

เขียน SKILL.md แต่ละตัวตาม flow ที่ออกแบบไว้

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

Claude จะเดิน flow ตั้งแต่ต้นน้ำถึงปลายน้ำตาม SKILL.md ที่กำหนดไว้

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
