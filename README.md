# team-pluton-skills

Template repo สำหรับ Pluton team — ประกอบด้วย AI agent flow, skill files, และ test case sample patterns

> **หมายเหตุ:** repo นี้ไม่มี source code ของระบบใดๆ มีแต่ skill structure สำหรับ copy เข้า project จริง

## หลักการ

- **AI-Agnostic** — skill files เขียนให้ AI ทุกตัวอ่านและทำตามได้ (Claude Code, Cursor, Copilot, Gemini ฯลฯ)
- **Sample ไม่ใช่ Project** — `test-cases/` เป็น pattern ตัวอย่าง แต่ละ project แทนที่ด้วยของจริงเอง

## โครงสร้าง

```
team-pluton-skills/
├── CLAUDE.md                          ← context placeholder (Claude Code entry point)
├── docs/
│   └── plans/                         ← implementation plans
└── .claude/                           ← Claude Code entry point (ดู AI Compatibility ด้านล่าง)
    ├── commands/
    │   ├── flow.md                    ← /flow  master entry
    │   ├── pm.md                      ← /pm    PM orchestrator
    │   └── eng.md                     ← /eng   Engineering orchestrator
    ├── skills/
    │   ├── flow-guide/SKILL.md        ← meta skill อธิบาย flow ทั้งหมด
    │   ├── pm-prd/SKILL.md
    │   ├── pm-plan-phase/SKILL.md
    │   ├── pm-issue/SKILL.md
    │   ├── eng-system-design/SKILL.md
    │   ├── eng-coding/SKILL.md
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

```
/flow แก้บัค ABC-123
/flow สร้าง feature ใหม่: user profile
/flow hotfix: prod พัง order ไม่บันทึก
/flow ปรับปรุง: optimize dashboard query
```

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
