# เริ่มต้นที่นี่

คู่มือสำหรับทีมที่จะเข้ามาช่วยกันเขียนและดูแล skill files ในระบบนี้

---

## Reading Order

### All Roles — Read First

1. **[AI Agent Flow](AI%20Agent%20Flow.md)** — ภาพรวมทั้งระบบ: flow ทำงานยังไง, command มีอะไรบ้าง, แต่ละ step เชื่อมกันอย่างไร

2. **[Skill Writing Guide](skill-writing-guide.md)** — วิธีเขียน SKILL.md ที่ดี: format, checklist, ตัวอย่าง good/bad

### QA — อ่านเพิ่ม

3. **[Test Cases Guide](test-cases-guide.md)** — วิธีเขียนและดูแลไฟล์ test cases ทั้ง 6 ประเภท

---

## Who Owns What

| Role | Skills ที่รับผิดชอบ | ไฟล์ตัวอย่างที่ควรอ่าน |
|------|---------------------|------------------------|
| **PO / BA** | `flow-guide`, `pm-prd`, `pm-plan-phase`, `pm-issue` | `.claude/skills/pm-prd/SKILL.md` |
| **Software Engineer** | `eng-system-design`, `eng-coding`, `eng-pr-review`, `eng-deploy`, `eng-hotfix`, `eng-security` | `.claude/skills/eng-coding/SKILL.md` |
| **QA** | `eng-test` + `test-cases/*.md` ทั้งหมด | `.claude/skills/eng-test/SKILL.md` |

---

## Repo Structure

```
team-pluton-skills/
│
├── docs/                        ← คุณอยู่ที่นี่
│   ├── README.md
│   ├── AI Agent Flow.md
│   ├── skill-writing-guide.md
│   └── test-cases-guide.md
│
└── .claude/
    ├── commands/                ← slash commands (1:1 กับ skill)
    │   ├── flow.md              → /flow
    │   ├── pm-prd.md            → /pm-prd
    │   └── ...
    │
    ├── skills/                  ← ไฟล์ SKILL.md ของแต่ละ command
    │   ├── pm-prd/SKILL.md
    │   ├── eng-coding/SKILL.md
    │   └── ...
    │
    └── test-cases/              ← รายการ test cases แยกตาม type
        ├── unit.md
        ├── integration.md
        └── ...
```

---

## How to Write a New Skill

```
1. อ่าน AI Agent Flow.md → เข้าใจว่า skill นั้นอยู่ใน flow ตรงไหน
2. อ่าน Skill Writing Guide → รู้ format และ checklist
3. เปิดไฟล์ตัวอย่างของ role ตัวเอง → ดู structure จริง
4. เขียน SKILL.md ของ skill ที่รับผิดชอบ
5. ตรวจ AI-agnostic checklist + quality checklist
6. สร้าง PR → review → merge
```

> ⚠️ แก้ skill ที่ template repo นี้เท่านั้น — ห้ามแก้โดยตรงใน project repo
