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
| `eng-system-design/SKILL.md` | `/eng-design` | Engineer (Senior) | Architecture design |
| `eng-coding/SKILL.md` | `/eng-code` | Engineer | Coding + self-review |
| `eng-test/SKILL.md` | `/eng-test` | Engineer / QA | Test case management |
| `eng-pr-review/SKILL.md` | `/eng-review` | Engineer (Senior) | PR review |
| `eng-deploy/SKILL.md` | `/eng-deploy` | Engineer / DevOps | Deploy pipeline |
| `eng-hotfix/SKILL.md` | `/eng-hotfix` | Engineer (Senior) | Hotfix pipeline |
| `eng-security/SKILL.md` | `/eng-security` | Engineer / Security | Security checklist |
| `flow-guide/SKILL.md` | `/flow` | **Team consensus** | Meta flow — ห้ามแก้คนเดียว |

**test-cases/*.md** — เป็น sample pattern ใน template repo ทุกคนแก้ได้ แต่ห้ามใส่ project-specific content

---

## วิธีแก้ไข Skill

### 1. อ่าน Skill Writing Guide ก่อน

อ่าน [`docs/skill-writing-guide.md`](docs/skill-writing-guide.md) ให้เข้าใจ:
- Skill ที่ดีต้องมีอะไร (5 ส่วน)
- AI-agnostic checklist
- Quality checklist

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
- [ ] ไม่แก้ไฟล์ที่ไม่เกี่ยวข้อง
- [ ] ไม่มี project-specific content

### 5. สร้าง PR

```bash
git push -u origin feat/<skill-name>-enhance
gh pr create --title "feat(skills): enhance <skill-name>" --body "..."
```

**PR ต้องมี:**
- สรุปสิ่งที่เปลี่ยน
- ผ่าน checklist ไหน / ยังไม่ผ่านอะไร
- (optional) ผล dry-run กับ AI

### 6. Review + Merge

- PR ต้องมีอย่างน้อย 1 reviewer
- reviewer ตรวจ AI-agnostic checklist + quality checklist
- merge แล้ว → แจ้งทีมใน channel

---

## กฎสำคัญ

### ห้ามทำ

- ❌ แก้ skill โดยตรงใน project repo → แก้ที่ template repo นี้เสมอ
- ❌ ใส่ project-specific content (URL, endpoint, deploy command จริง)
- ❌ แก้ `flow-guide/SKILL.md` โดยไม่ผ่าน team consensus
- ❌ ลบ/เปลี่ยน command name โดยไม่แจ้งทีม (กระทบ project ที่ใช้อยู่)
- ❌ commit ตรงเข้า main

### ทำได้เลย

- ✅ เพิ่มเนื้อหาใน skill ที่ตัวเองรับผิดชอบ
- ✅ แก้ typo / ปรับคำอธิบายให้ชัดขึ้น (แต่ก็ต้อง PR)
- ✅ เพิ่ม sample test case pattern ใน test-cases/
- ✅ เพิ่ม template / checklist ใน skill ของตัวเอง

---

## วิธี Sync Template ไป Project

หลัง merge เข้า main ใน template repo แล้ว แต่ละ project ดึง update:

```bash
# copy skills + commands (ไม่ copy test-cases ทับ)
cp -r team-pluton-skills/.claude/skills/   <project>/.claude/skills/
cp -r team-pluton-skills/.claude/commands/ <project>/.claude/commands/
```

> ⚠️ **ไม่ copy `test-cases/` ทับ** — แต่ละ project มี test cases จริงของตัวเองแล้ว
> ⚠️ **ไม่ copy `CLAUDE.md` ทับ** — แต่ละ project กรอก context เฉพาะ project แล้ว
