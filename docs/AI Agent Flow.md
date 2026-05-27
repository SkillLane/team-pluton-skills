# Team AI Agent Flow & Project Repository Structure

<!-- doc-version: 1.1.1 -->

> [!NOTE]
> **Doc Version:** v1 · **Synced:** 27 May 2026, 1.49 PM · [Confluence page](https://skilllane.atlassian.net/wiki/spaces/PLUT/pages/3551952904)

> [!WARNING]
> **Draft** — Content is still being designed and collecting feedback. Not yet a team standard.

This flow is the team's initial base guideline for end-to-end software development, covering all roles from Product, Software Engineer and QA.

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
  │ ห้ามลงมือทำก่อนได้รับการยืนยัน
  │
  ├─ user ขอแก้แผน (ไม่เห็นด้วย / ต้องการปรับ)
  │    └──→ กลับ Plan ↩
  │         แก้ไขแผนตาม feedback ที่ได้รับ
  │         นำเสนอแผนใหม่ให้ user เห็นอีกครั้ง
  │         (วนซ้ำจนกว่า user จะอนุมัติ)
  │
  └─ user อนุมัติ
  ▼
Execute
  ├─ ไม่ผ่านเกณฑ์ ──→ loop กลับ step ปัจจุบัน ↩
  │                    (ดูเงื่อนไขเฉพาะใน Work Types / Coding Loop / Deploy Pipeline)
  └─ ผ่านเกณฑ์    ──→ ไปยัง step ถัดไป ▶
```

---

### Work Types

| Type | Description | Starts At |
|------|-------------|-----------|
| **Feature** | New work from roadmap | `/pm-prd` |
| **Improvement** | Enhance existing functionality | `/pm-issue` |
| **Bug Fix** | Planned bug fix | `/eng-code` |
| **Hotfix** | Production issue, requires urgent fix | `/eng-hotfix` |

#### Feature Path

```mermaid
%%{init: {'flowchart': {'curve': 'step'}} }%%
flowchart TD
    A(["จาก /flow — work type:\nFeature"]):::ends
    B["/pm-prd"]:::proc
    B_OK{"PRD approved?"}:::dec
    C["/pm-plan"]:::proc
    C_OK{"plan approved?"}:::dec
    D["/pm-issue"]:::proc
    D_OK{"issue approved?"}:::dec
    E{"scope?"}:::dec
    F["/eng-design"]:::proc
    F_OK{"design approved?"}:::dec
    G(["→ Coding Loop"]):::ends

    A --> B --> B_OK
    B_OK -->|"fail: PRD ถูก reject"| B
    B_OK -->|"pass: PRD approved"| C
    C --> C_OK
    C_OK -->|"fail: plan ถูก reject"| C
    C_OK -->|"pass: plan approved"| D
    D --> D_OK
    D_OK -->|"fail: issue ถูก reject"| D
    D_OK -->|"pass: issue approved"| E
    E -->|"large: ≥3 files / new API / schema change"| F
    E -->|"small: <3 files, no new API/schema"| G
    F --> F_OK
    F_OK -->|"fail: design ถูก reject"| F
    F_OK -->|"pass: design approved"| G

    classDef proc fill:#1565C0,stroke:#0D47A1,color:#ffffff
    classDef dec fill:#1565C0,stroke:#0D47A1,color:#ffffff
    classDef ends fill:#1976D2,stroke:#0D47A1,color:#ffffff
```

#### Improvement Path

```mermaid
%%{init: {'flowchart': {'curve': 'step'}} }%%
flowchart TD
    A(["จาก /flow — work type:\nImprovement"]):::ends
    B["/pm-issue"]:::proc
    B_OK{"issue approved?"}:::dec
    C(["→ Coding Loop"]):::ends

    A --> B --> B_OK
    B_OK -->|"fail: issue ถูก reject"| B
    B_OK -->|"pass: issue approved"| C

    classDef proc fill:#1565C0,stroke:#0D47A1,color:#ffffff
    classDef dec fill:#1565C0,stroke:#0D47A1,color:#ffffff
    classDef ends fill:#1976D2,stroke:#0D47A1,color:#ffffff
```

#### Bug Fix Path

```mermaid
%%{init: {'flowchart': {'curve': 'step'}} }%%
flowchart LR
    A(["จาก /flow — work type:\nBug Fix"]):::ends -->|"no PM step required"| B(["→ Coding Loop"]):::ends

    classDef ends fill:#1976D2,stroke:#0D47A1,color:#ffffff
```

#### Hotfix Path

```mermaid
%%{init: {'flowchart': {'curve': 'step'}} }%%
flowchart TD
    A(["จาก /flow — work type: Hotfix\nหรือจาก sanity fail\nหรือ monitoring alert"]):::ends
    B["/eng-hotfix: assess impact"]:::proc
    C{"production impact?"}:::dec
    D["rollback ไปยัง\nversion ก่อนหน้าที่ stable"]:::proc
    E["production กลับมา stable\n(ตามที่เป็นอยู่ใน version ก่อนหน้า)"]:::proc
    F["แก้ bug ผ่าน Coding Loop\n/eng-code → /eng-test (unit only)\n/eng-review → merge to main"]:::proc
    G["/eng-code (expedited)"]:::proc
    G_OK{"code ready?"}:::dec
    H["/eng-test (unit only)"]:::proc
    H_OK{"tests pass?"}:::dec
    I["/eng-review (expedited)"]:::proc
    I_OK{"PR approved?"}:::dec
    J["merge to main"]:::proc
    K["deploy production"]:::proc
    L["rollback production + fix code"]:::proc
    M["/eng-test (sanity)"]:::proc
    N["post-deploy monitoring"]:::proc
    O(["วนกลับ Hotfix flow\nเพื่อแก้ปัญหานี้"]):::ends
    P(["✅ done"]):::ends

    A --> B --> C
    C -->|"มีปัญหารุนแรง:\nผู้ใช้งานใช้ไม่ได้เลย"| D --> E --> F --> J
    C -->|"ใช้งานได้บางส่วน"| G
    G --> G_OK
    G_OK -->|"fail: code ยังไม่พร้อม"| G
    G_OK -->|"pass: code พร้อมส่ง test"| H
    H --> H_OK
    H_OK -->|"fail: test ไม่ผ่าน"| G
    H_OK -->|"pass"| I
    I --> I_OK
    I_OK -->|"fail: reviewer ขอแก้"| G
    I_OK -->|"pass: PR approved"| J
    J --> K
    K -->|"fail: deploy ล้มเหลว"| L --> K
    K -->|"success"| M
    M -->|"fail: critical issue"| O
    M -->|"pass"| N
    N -->|"alert: พบปัญหา"| O
    N -->|"no alert: ทุกอย่างปกติ"| P

    classDef proc fill:#1565C0,stroke:#0D47A1,color:#ffffff
    classDef dec fill:#1565C0,stroke:#0D47A1,color:#ffffff
    classDef ends fill:#1976D2,stroke:#0D47A1,color:#ffffff
```

**Skip criteria for `/eng-design`:** Can skip if scope < 3 files, no new API endpoint, no schema/data model change

---

### Coding Loop

> Used for Feature / Improvement / Bug Fix

```mermaid
%%{init: {'flowchart': {'curve': 'step'}} }%%
flowchart TD
    A(["จาก Work Types\nFeature / Improvement / Bug Fix"]):::ends
    B["/eng-code"]:::proc
    B_OK{"code ready?"}:::dec
    C["/eng-test (unit)\nManage + run tests"]:::proc
    C_OK{"tests pass?"}:::dec
    D["/eng-review"]:::proc
    D_OK{"PR approved?"}:::dec
    E["merge to main"]:::proc
    F(["→ Deploy Pipeline\n(/eng-deploy)"]):::ends

    A --> B --> B_OK
    B_OK -->|"fail: code ไม่สมบูรณ์ / ต้องแก้ใหม่"| B
    B_OK -->|"pass: code พร้อมส่ง test"| C
    C --> C_OK
    C_OK -->|"fail: test ไม่ผ่าน"| B
    C_OK -->|"pass: unit tests ผ่าน"| D
    D --> D_OK
    D_OK -->|"fail: reviewer ขอแก้"| B
    D_OK -->|"pass: PR approved"| E
    E --> F

    classDef proc fill:#1565C0,stroke:#0D47A1,color:#ffffff
    classDef dec fill:#1565C0,stroke:#0D47A1,color:#ffffff
    classDef ends fill:#1976D2,stroke:#0D47A1,color:#ffffff
```

---

### Deploy Pipeline

> `/eng-deploy` — staging → tests → production

```mermaid
%%{init: {'flowchart': {'curve': 'step'}} }%%
flowchart TD
    START(["จาก merge to main\n/eng-deploy called"]):::ends
    DS["deploy staging"]:::proc
    FIX_INFRA["fix infra/config"]:::proc
    RETRY_INFRA(["วนกลับ deploy staging"]):::ends
    IT["/eng-test (integration)\nManage + run"]:::proc
    RETRY_IT(["วนกลับ Coding Loop\nแล้ว deploy staging"]):::ends
    SEC["/eng-security"]:::proc
    RETRY_SEC(["วนกลับ Coding Loop\nแล้ว deploy staging"]):::ends
    PERF["/eng-test (perf)"]:::proc
    RETRY_PERF(["วนกลับ Coding Loop\nแล้ว deploy staging"]):::ends
    E2E["/eng-test (e2e)"]:::proc
    RETRY_E2E(["วนกลับ Coding Loop\nแล้ว deploy staging"]):::ends
    PROMPT{"deploy to\nproduction?"}:::dec
    HOLD(["✅ stop\nproduction deploy\non hold"]):::ends
    RB_CHK{"rollback plan\nready?"}:::dec
    PREP_RB["prepare rollback plan"]:::proc
    RETRY_RB(["วนกลับตรวจ\nrollback plan"]):::ends
    DP["deploy production"]:::proc
    RB_PROD["rollback production\n+ fix code"]:::proc
    RETRY_RB_PROD(["วนกลับ deploy staging\nหลัง rollback + fix"]):::ends
    SANITY["/eng-test (sanity)"]:::proc
    HOTFIX_S(["วนกลับ Hotfix flow\nเพื่อแก้ปัญหานี้"]):::ends
    MONITOR["post-deploy monitoring\n(watch N minutes)"]:::proc
    HOTFIX_M(["วนกลับ Hotfix flow\nเพื่อแก้ปัญหานี้"]):::ends
    DONE(["✅ done"]):::ends

    START --> DS
    DS -->|"success"| IT
    DS -->|"fail: deploy ล้มเหลว"| FIX_INFRA --> RETRY_INFRA
    IT -->|"pass"| SEC
    IT -->|"fail: test ไม่ผ่าน"| RETRY_IT
    SEC -->|"pass"| PERF
    SEC -->|"fail: security issue"| RETRY_SEC
    PERF -->|"pass"| E2E
    PERF -->|"fail: perf ต่ำกว่าเกณฑ์"| RETRY_PERF
    E2E -->|"pass"| PROMPT
    E2E -->|"fail: e2e ไม่ผ่าน"| RETRY_E2E
    PROMPT -->|"yes: พร้อม"| RB_CHK
    PROMPT -->|"no: ยังไม่พร้อม"| HOLD
    RB_CHK -->|"ready"| DP
    RB_CHK -->|"not ready"| PREP_RB --> RETRY_RB
    DP -->|"success"| SANITY
    DP -->|"fail: deploy ล้มเหลว"| RB_PROD --> RETRY_RB_PROD
    SANITY -->|"pass"| MONITOR
    SANITY -->|"fail: critical issue"| HOTFIX_S
    MONITOR -->|"no alert"| DONE
    MONITOR -->|"alert: พบปัญหา"| HOTFIX_M

    classDef proc fill:#1565C0,stroke:#0D47A1,color:#ffffff
    classDef dec fill:#1565C0,stroke:#0D47A1,color:#ffffff
    classDef ends fill:#1976D2,stroke:#0D47A1,color:#ffffff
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
    │   ├── eng-test/
    │   │   ├── SKILL.md
    │   │   ├── REFERENCE.md
    │   │   └── scripts/
    │   │       ├── validate-test-cases.py
    │   │       ├── check-coverage.py
    │   │       └── gen-report.sh
    │   ├── eng-pr-review/SKILL.md
    │   ├── eng-deploy/
    │   │   ├── SKILL.md
    │   │   ├── ROLLBACK_TEMPLATE.md
    │   │   └── monitoring_checklist.md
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

---

*Source: [Confluence — DRAFT Team AI Agent Flow & Project Repository Structure Base Standard](https://skilllane.atlassian.net/wiki/spaces/PLUT/pages/3551952904)*
