# team-pluton-skills

Template repo สำหรับ Pluton team — ประกอบด้วย AI agent flow, skill files, และ test case sample patterns

> **หมายเหตุ:** repo นี้ไม่มี source code ของระบบใดๆ มีแต่ skill structure สำหรับ copy เข้า project จริง

## แผนงาน

ดูแผนการพัฒนา template repo นี้ได้ที่ [2026-05-12 Template Repo Completion Plan](https://github.com/SkillLane/team-pluton-skills/blob/main/docs/plans/2026-05-12-template-repo-completion.md)

## หลักการ

- **AI-Agnostic** — skill files เขียนให้ AI ทุกตัวอ่านและทำตามได้ (Claude Code, Cursor, Copilot, Gemini ฯลฯ)
- **Sample ไม่ใช่ Project** — `test-cases/` เป็น pattern ตัวอย่าง แต่ละ project แทนที่ด้วยของจริงเอง

## โครงสร้าง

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
    │       ├── rollback-template.md
    │       └── monitoring-checklist.md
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

## วิธีใช้กับ Project ใหม่ (ครั้งแรก)

```bash
# 1. copy skills เข้า project
cp -r team-pluton-skills/.claude/ <your-project>/.claude/
cp team-pluton-skills/CLAUDE.md   <your-project>/CLAUDE.md

# 2. กรอก CLAUDE.md ของ project
#    - Tech stack, Domain, Conventions, Environment

# 3. แทนที่ sample test cases ด้วย test cases จริงของ project
#    - ลบตัวอย่างใน test-cases/*.md ออก
#    - ใส่ test cases จริง: unit, integration, e2e, sanity-prod ฯลฯ

# 4. กรอก eng-deploy/SKILL.md
#    - deploy commands จริงของ project
#    - เวลา post-deploy monitoring

# 5. restart AI assistant แล้วใช้ /flow ได้เลย
```

## วิธีอัปเดต Standard ในภายหลัง

```bash
# แก้ที่ repo นี้ก่อน → push → แต่ละ project ดึง update มา
cp -r team-pluton-skills/.claude/skills/   <your-project>/.claude/skills/
cp -r team-pluton-skills/.claude/commands/ <your-project>/.claude/commands/

# ⚠️ ไม่ copy test-cases/ ทับ — แต่ละ project มี test cases จริงของตัวเองแล้ว
# ⚠️ ไม่ copy CLAUDE.md ทับ — กรอก context เฉพาะ project แล้ว
```

## การใช้งาน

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

## ร่วมพัฒนา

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

## อ้างอิง

- [Confluence: Team AI Agent Flow & Project Repository Structure](https://skilllane.atlassian.net/wiki/x/CIC20w)
- [Wiki](https://github.com/SkillLane/team-pluton-skills/wiki)
