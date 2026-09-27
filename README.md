# team-pluton-skills

![Version](https://img.shields.io/badge/version-1.0.6-blue)

Template repo สำหรับ Pluton team — ประกอบด้วย AI agent flow, skill files, และ test case sample patterns

> **หมายเหตุ:** repo นี้ไม่มี source code ของระบบใดๆ มีแต่ skill structure สำหรับ copy เข้า project จริง

## เริ่มต้นใช้งาน

คนใหม่เริ่มที่ [docs/ONBOARDING.md](docs/ONBOARDING.md) — setup 5 นาที, pack/คำสั่ง, งานที่ทำบ่อย, troubleshooting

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
├── scripts/
│   └── sync-cache.sh                  ← helper script สำหรับ sync skills เข้า project
├── docs/
│   ├── AI Agent Flow.md               ← flow document หลัก
│   ├── SKILL_TEMPLATE.md              ← template สำหรับสร้าง skill ใหม่
│   ├── skill-writing-guide.md         ← คู่มือเขียน SKILL.md
│   ├── test-cases-guide.md            ← คู่มือเขียน test cases
│   ├── changelog/                     ← changelog รายละเอียดต่อ skill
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
    │   ├── eng-test/
    │   │   ├── SKILL.md               ← test case management + execution
    │   │   ├── REFERENCE.md           ← glossary, coverage criteria, re-run policy
    │   │   └── scripts/               ← validate-test-cases.py, check-coverage.py, gen-report.sh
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
| `/eng-qa` | เมนู QA — เลือก workflow ด้านล่าง (QA pack) | QA |
| `/eng-qa-tc-fe-prep` | เตรียม FE test case จาก story (AC/EC) | QA |
| `/eng-qa-tc-api-prep` | เตรียม API test case จาก spec/Swagger | QA |
| `/eng-qa-tc-review` | รีวิวเอกสาร TC ที่มีอยู่เทียบ AC/EC | QA |
| `/eng-qa-testing-ticket` | ทดสอบ ticket ด้วย Playwright + เทียบ design | QA |
| `/eng-qa-retest-bug` | Retest bug หลัง dev แก้ | QA |
| `/eng-qa-create-bug` | เปิด bug บน Jira/GitHub หลังยืนยัน | QA |
| `/eng-qa-catch-ai` | ตรวจงานที่ส่งแล้วย้อนกลับถึงแหล่งอ้างอิง | QA |
| `/eng-qa-smoke-test` | Smoke test หลัง deploy (OLS) | QA |
| `/eng-qa-test-data-prep` | เตรียม/แก้ test data (OLS) | QA |
| `/eng-qa-review-result` | รีวิวผลทดสอบ + คลิปหลักฐานที่อัดไว้ | QA |
| `/eng-qa-content-takedown` | นำเนื้อหาที่เผยแพร่ออกจากการมองเห็นสาธารณะ (OLS) | QA |
| `/manual-maker` | ทำคู่มือผู้ใช้ end to end (Manual pack) | QA |
| `/screen-record` | อัดวิดีโอหน้าจอ MP4 ของ web flow (Manual pack) | QA |
| `/confluence-docs` | แทน mock ใน Confluence ด้วยข้อมูลจริง (Manual pack) | QA |

## Skill Packs

| Pack | มีอะไร | มาจาก |
|------|--------|-------|
| `pm-eng` | `/flow`, `pm-*`, `eng-*` + `test-cases/` | repo นี้ |
| `qa` | `/eng-qa` + 11 `eng-qa-*` · 12 skills · `references/`, `docs/`, `scripts/`, `skills/deprecated/` (ขั้นตอนเต็มของแต่ละ skill) | helix + ols-qa |
| `manual` | `/manual-maker`, `/screen-record`, `/confluence-docs` · 3 skills · 2 agents | manual-maker |

ที่มาและ commit ต้นทางของแต่ละไฟล์: [docs/skill-sources.md](docs/skill-sources.md) · repo นี้คือต้นแบบ — แก้ skill ที่นี่เท่านั้น

## Quick Start

ทำครั้งเดียวเมื่อเริ่มใช้ใน project จริง:

```bash
PROJECT=/path/to/your-project-repo

scripts/install-to-project.sh "$PROJECT" --pack all        # หรือเลือก: --pack qa · --pack manual · --pack pm-eng,qa
cp    CLAUDE.md         "$PROJECT/CLAUDE.md"
mkdir -p "$PROJECT/.github"
cp    .github/PULL_REQUEST_TEMPLATE.md "$PROJECT/.github/PULL_REQUEST_TEMPLATE.md"
```

จากนั้นกรอก `CLAUDE.md`, แทนที่ sample test cases, กรอก deploy config ใน `.claude/skills/eng-deploy/SKILL.md` แล้ว restart AI assistant

→ ขั้นตอนแบบละเอียดทุก step: [Setup Guide](https://github.com/SkillLane/team-pluton-skills/wiki/Setup-Guide)

## Updating the Standard

→ [Setup Guide → Updating the Standard](https://github.com/SkillLane/team-pluton-skills/wiki/Setup-Guide#updating-the-standard)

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

ใช้ [docs/SKILL_TEMPLATE.md](docs/SKILL_TEMPLATE.md) เป็นจุดเริ่มต้นเมื่อสร้าง skill ใหม่

## AI Compatibility

→ [Setup Guide → AI Compatibility](https://github.com/SkillLane/team-pluton-skills/wiki/Setup-Guide#ai-compatibility)

## References

- [Confluence: Team AI Agent Flow & Project Repository Structure](https://skilllane.atlassian.net/wiki/x/CIC20w)
- [Wiki](https://github.com/SkillLane/team-pluton-skills/wiki)
