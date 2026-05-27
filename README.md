# team-pluton-skills

Template repo สำหรับ Pluton team — ประกอบด้วย AI agent flow, skill files, และ test case sample patterns

> **หมายเหตุ:** repo นี้ไม่มี source code ของระบบใดๆ มีแต่ skill structure สำหรับ copy เข้า project จริง

## Roadmap

ดูแผนการพัฒนา template repo นี้ได้ที่ [2026-05-12 Template Repo Completion Plan](https://github.com/SkillLane/team-pluton-skills/blob/main/docs/plans/2026-05-12-template-repo-completion.md)

## Principles

- **AI-Agnostic** — skill files เขียนให้ AI ทุกตัวอ่านและทำตามได้ (Claude Code, Cursor, Copilot, Gemini ฯลฯ)
- **Sample ไม่ใช่ Project** — `test-cases/` เป็น pattern ตัวอย่าง แต่ละ project แทนที่ด้วยของจริงเอง

## Structure

```
team-pluton-skills/
├── CLAUDE.md                          ← context placeholder (กรอกตาม project)
├── CONTRIBUTING.md                    ← วิธี contribute + ownership table
├── docs/
│   ├── AI Agent Flow.md               ← flow document หลัก
│   ├── skill-writing-guide.md         ← คู่มือเขียน SKILL.md
│   └── plans/                         ← implementation plans
└── .claude/
    ├── commands/                      ← 1 command = 1 slash command
    │   ├── flow.md                    → /flow          (master entry)
    │   ├── pm-prd.md                  → /pm-prd        (สร้าง PRD)
    │   ├── pm-plan.md                 → /pm-plan        (วางแผน phase)
    │   ├── pm-issue.md                → /pm-issue       (สร้าง ticket)
    │   ├── eng-design.md              → /eng-design     (system design)
    │   ├── eng-code.md                → /eng-code       (coding)
    │   ├── eng-test.md                → /eng-test       (test management)
    │   ├── eng-review.md              → /eng-review     (PR review)
    │   ├── eng-deploy.md              → /eng-deploy     (deploy pipeline)
    │   ├── eng-hotfix.md              → /eng-hotfix     (hotfix pipeline)
    │   └── eng-security.md            → /eng-security   (security review)
    ├── skills/
    │   ├── flow-guide/SKILL.md        ← meta skill อธิบาย flow ทั้งหมด
    │   ├── pm-prd/SKILL.md
    │   ├── pm-plan-phase/SKILL.md
    │   ├── pm-issue/SKILL.md
    │   ├── eng-system-design/SKILL.md
    │   ├── eng-coding/SKILL.md
    │   ├── eng-test/SKILL.md          ← NEW: test case management
    │   ├── eng-pr-review/SKILL.md
    │   ├── eng-security/SKILL.md
    │   ├── eng-hotfix/SKILL.md
    │   └── eng-deploy/
    │       ├── SKILL.md
    │       ├── ROLLBACK_TEMPLATE.md
    │       └── monitoring_checklist.md
    └── test-cases/                    ← ⚠️ sample patterns — แทนที่ด้วยของ project จริง
        ├── unit.md
        ├── integration.md
        ├── security.md
        ├── perf.md
        ├── e2e.md
        └── sanity-prod.md
```

## Slash Commands

| Command | หน้าที่ | Owner |
|---------|---------|-------|
| `/flow` | Master entry — route ตามประเภทงาน | Team |
| `/pm-prd` | สร้าง PRD สำหรับ feature ใหม่ | Product |
| `/pm-plan` | วางแผน phase/milestone | Product |
| `/pm-issue` | สร้าง ticket/issue | Product |
| `/eng-design` | ออกแบบ system architecture | Software Engineer |
| `/eng-code` | เขียน/แก้โค้ด | Software Engineer |
| `/eng-test` | จัดการ test cases + รัน test | QA |
| `/eng-review` | Review PR ก่อน merge | Software Engineer |
| `/eng-deploy` | Deploy pipeline (staging → prod) | Software Engineer |
| `/eng-hotfix` | Hotfix pipeline | Software Engineer |
| `/eng-security` | Security review checklist | Software Engineer |

## Getting Started

ทำครั้งเดียวเมื่อเริ่มใช้ใน project จริง

### Step 1 — Copy files into project repo

```bash
PROJECT=<path-to-your-project-repo>

cp -r .claude/          "$PROJECT/.claude/"
cp    CLAUDE.md         "$PROJECT/CLAUDE.md"
mkdir -p "$PROJECT/.github"
cp    .github/PULL_REQUEST_TEMPLATE.md "$PROJECT/.github/PULL_REQUEST_TEMPLATE.md"
```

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

### Step 5 — Restart Claude Code และเริ่มใช้

```bash
# restart Claude Code แล้วรัน
/flow
```

---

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

## Usage

ผ่าน `/flow` (แนะนำ):
```
/flow แก้บัค ABC-123
/flow สร้าง feature ใหม่: user profile
/flow hotfix: prod พัง order ไม่บันทึก
/flow ปรับปรุง: optimize dashboard query
```

เรียก skill ตรง:
```
/eng-code แก้ bug ตาม ticket ABC-123
/eng-review PR #42
/eng-deploy
/pm-prd feature: user download ใบเสร็จย้อนหลัง
```

## Contributing

อ่าน [CONTRIBUTING.md](CONTRIBUTING.md) สำหรับ:
- Ownership table (ใครเขียน skill ไหน)
- วิธี branch + PR
- Checklist ก่อน merge

อ่าน [docs/skill-writing-guide.md](docs/skill-writing-guide.md) สำหรับ:
- Skill ที่ดีต้องมีอะไร
- AI-agnostic checklist
- ตัวอย่าง good/bad

## AI Compatibility

เนื้อหา skill เหมือนกัน — entry point ต่างกันตาม AI:

| AI | Entry point | หมายเหตุ |
|----|------------|---------|
| Claude Code | `.claude/CLAUDE.md` + `.claude/commands/` | ใช้ได้ทันที |
| Cursor | `.cursor/rules/` | copy skill content เข้า rules |
| GitHub Copilot | `.github/copilot-instructions.md` | ใส่ flow summary |
| Gemini CLI | `GEMINI.md` | copy skill content เข้า GEMINI.md |

## References

- [Confluence: Team AI Agent Flow & Project Repository Structure](https://skilllane.atlassian.net/wiki/x/CIC20w)
- [Wiki](https://github.com/SkillLane/team-pluton-skills/wiki)
