# team-pluton-skills

Template repo สำหรับ Pluton team — ประกอบด้วย AI agent flow, skill files, และ test case templates

> **หมายเหตุ:** repo นี้ไม่มี source code ของระบบใดๆ มีแต่ `.claude/` structure สำหรับ copy เข้า project จริง

## โครงสร้าง

```
team-pluton-skills/
├── CLAUDE.md                          ← placeholder — กรอก context ของ project ก่อนใช้
└── .claude/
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
    └── test-cases/
        ├── unit.md
        ├── integration.md
        ├── security.md
        ├── perf.md
        ├── e2e.md
        └── sanity-prod.md
```

## วิธีใช้กับ Project ใหม่ (ครั้งแรก)

```bash
# 1. copy .claude/ เข้า project จริง
cp -r team-pluton-skills/.claude/ <your-project>/.claude/
cp team-pluton-skills/CLAUDE.md <your-project>/CLAUDE.md

# 2. กรอก CLAUDE.md ของ project นี้
#    - Tech stack, Domain, Conventions, Environment

# 3. ปรับ test-cases/ ให้ตรงกับ project
#    - เพิ่ม test cases จริงใน unit.md, integration.md, e2e.md ฯลฯ

# 4. ปรับ eng-deploy/SKILL.md
#    - กรอก deploy commands จริง
#    - กำหนดเวลา post-deploy monitoring

# 5. restart Claude Code แล้วใช้ /flow ได้เลย
```

## วิธีอัปเดต Standard ในภายหลัง

```bash
# แก้ที่ repo นี้ก่อน → push → แต่ละ project ดึง update มา
cp -r team-pluton-skills/.claude/skills/   <your-project>/.claude/skills/
cp -r team-pluton-skills/.claude/commands/ <your-project>/.claude/commands/

# ⚠️ ไม่ copy test-cases/ ทับ — แต่ละ project ปรับเองแล้ว
```

## การใช้งาน

```
/flow แก้บัค ABC-123
/flow สร้าง feature ใหม่: user profile
/flow hotfix: prod พัง order ไม่บันทึก
/flow ปรับปรุง: optimize dashboard query
```

## อ้างอิง

- [Confluence: Team AI Agent Flow & Project Repository Structure](https://skilllane.atlassian.net/wiki/x/CIC20w)
