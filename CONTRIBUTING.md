# Contributing Guide

วิธีร่วมเขียนและปรับปรุง skill files ใน template repo นี้

---

## Ownership Table

แต่ละ skill มี role ที่รับผิดชอบเขียน/ปรับปรุงเนื้อหา:

| Skill File | Command | Owner (Role) | หมายเหตุ |
|------------|---------|-------------|---------|
| `pm-prd/SKILL.md` | `/pm-prd` | Product | PRD template + pre-questions |
| `pm-plan-phase/SKILL.md` | `/pm-plan` | Product | Phase planning |
| `pm-issue/SKILL.md` | `/pm-issue` | Product | Ticket/issue template |
| `eng-system-design/SKILL.md` | `/eng-design` | Software Engineer | Architecture design |
| `eng-coding/SKILL.md` | `/eng-code` | Software Engineer | Coding + self-review |
| `eng-test/SKILL.md` | `/eng-test` | QA | Test case management |
| `eng-pr-review/SKILL.md` | `/eng-review` | Software Engineer | PR review |
| `eng-deploy/SKILL.md` | `/eng-deploy` | Software Engineer | Deploy pipeline |
| `eng-hotfix/SKILL.md` | `/eng-hotfix` | Software Engineer | Hotfix pipeline |
| `eng-security/SKILL.md` | `/eng-security` | Software Engineer | Security checklist |
| `flow-guide/SKILL.md` | `/flow` | **Team consensus** | Meta flow — ห้ามแก้คนเดียว |

**test-cases/*.md** — เป็น sample pattern ใน template repo ทุกคนแก้ได้ แต่ห้ามใส่ project-specific content

---

## How to Edit a Skill

### 1. อ่าน Skill Writing Guide ก่อน

อ่าน [`docs/skill-writing-guide.md`](docs/skill-writing-guide.md) ให้เข้าใจ:
- Skill ที่ดีต้องมีอะไร (5 ส่วน)
- AI-agnostic checklist
- Quality checklist

> **สร้าง skill ใหม่?** ใช้ [`docs/SKILL_TEMPLATE.md`](docs/SKILL_TEMPLATE.md) เป็น starting point — copy แล้วแทนที่ `<...>` placeholder ทั้งหมด

### 2. สร้าง Branch

```bash
git checkout main
git pull origin main
git checkout -b feat/<skill-name>-enhance
```

### 3. แก้ไข SKILL.md

- แก้เฉพาะ skill ที่ตัวเองรับผิดชอบ
- ถ้าต้องแก้ skill ของคนอื่น → tag owner ใน PR
- ถ้าต้องแก้ `flow-guide/SKILL.md` → ต้อง discuss กับทีมก่อน

### 4. ตรวจ Checklist ก่อน PR

- [ ] ผ่าน AI-agnostic checklist (ดูใน skill-writing-guide.md)
- [ ] ผ่าน Quality checklist (ดูใน skill-writing-guide.md)
- [ ] SKILL.md มี section `## สกิลนี้ทำอะไรบ้าง` อยู่บนสุด (หลัง H1 + description)
- [ ] ไม่แก้ไฟล์ที่ไม่เกี่ยวข้อง
- [ ] ไม่มี project-specific content

### 5. สร้าง PR

```bash
git push -u origin feat/<skill-name>-enhance
gh pr create --title "feat(skills): enhance <skill-name>" --body "..."
```

**PR ต้องมีครบ 6 section ตาม [`.github/PULL_REQUEST_TEMPLATE.md`](.github/PULL_REQUEST_TEMPLATE.md) — ขาด section ใด section หนึ่งไม่ได้:**

| Section | เนื้อหา |
|---------|---------|
| `## What` | อธิบายว่าทำอะไร (list หรือตารางก็ได้) |
| `## Why` | เหตุผล / ปัญหาที่แก้ / เหตุผลที่ทำ |
| `## Changes` | ตารางไฟล์ที่เปลี่ยนและสิ่งที่เปลี่ยน |
| `## Type of Change` | เลือก: Bug fix / Enhancement / Breaking change / Documentation only |
| `## Testing` | checklist สิ่งที่ต้องตรวจก่อน merge |
| `## Checklist` | ✓ ไม่กระทบ skill/component นอก scope · ✓ ไม่มี breaking change ที่ไม่แจ้ง · ✓ ถ้าแก้ SKILL.md — body สอดคล้องกับ AI Agent Flow |

### 6. Review + Merge

- **@thitichaya ต้องเป็น reviewer ทุก PR — mandatory, ขาดไม่ได้**
- PR ต้องมีอย่างน้อย 1 reviewer (นับ @thitichaya ได้)
- reviewer ตรวจ AI-agnostic checklist + quality checklist
- merge แล้ว → แจ้งทีมใน channel

---

## Rules

### Don't

- ❌ แก้ skill โดยตรงใน project repo → แก้ที่ template repo นี้เสมอ
- ❌ ใส่ project-specific content (URL, endpoint, deploy command จริง)
- ❌ แก้ `flow-guide/SKILL.md` โดยไม่ผ่าน team consensus
- ❌ ลบ/เปลี่ยน command name โดยไม่แจ้งทีม (กระทบ project ที่ใช้อยู่)
- ❌ commit ตรงเข้า main

### Allowed

- ✅ เพิ่มเนื้อหาใน skill ที่ตัวเองรับผิดชอบ
- ✅ แก้ typo / ปรับคำอธิบายให้ชัดขึ้น (แต่ก็ต้อง PR)
- ✅ เพิ่ม sample test case pattern ใน test-cases/
- ✅ เพิ่ม template / checklist ใน skill ของตัวเอง

---

## Syncing Template to Project

หลัง merge เข้า main ใน template repo แล้ว แต่ละ project ดึง update:

```bash
# copy skills + commands (ไม่ copy test-cases ทับ)
cp -r team-pluton-skills/.claude/skills/   <project>/.claude/skills/
cp -r team-pluton-skills/.claude/commands/ <project>/.claude/commands/
```

> ⚠️ **ไม่ copy `test-cases/` ทับ** — แต่ละ project มี test cases จริงของตัวเองแล้ว
> ⚠️ **ไม่ copy `CLAUDE.md` ทับ** — แต่ละ project กรอก context เฉพาะ project แล้ว
