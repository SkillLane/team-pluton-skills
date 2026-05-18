# Skill Writing Guide

คู่มือสำหรับเขียนและ review SKILL.md ใน template repo นี้

---

## ใครเขียนอะไร

| Role | Skills ที่รับผิดชอบ |
|------|---------------------|
| **PO / BA** | `flow-guide`, `pm-prd`, `pm-plan-phase`, `pm-issue` |
| **Software Engineer** | `eng-system-design`, `eng-coding`, `eng-pr-review`, `eng-deploy`, `eng-hotfix`, `eng-security` |
| **QA Lead** | `eng-test` + ไฟล์ `test-cases/*.md` ทั้งหมด |

> QA Lead ดูคู่มือเขียน test cases เพิ่มเติมได้ที่ [test-cases-guide.md](test-cases-guide.md)

---

## ตัวอย่าง SKILL.md ที่เขียนแล้ว

ก่อนเขียน skill ใหม่ ให้อ่านตัวอย่างจริงก่อนเสมอ:

| Role | ดูตัวอย่างที่ |
|------|--------------|
| PO / BA | `.claude/skills/pm-prd/SKILL.md`, `.claude/skills/pm-issue/SKILL.md` |
| Software Engineer | `.claude/skills/eng-coding/SKILL.md`, `.claude/skills/eng-deploy/SKILL.md` |
| QA Lead | `.claude/skills/eng-test/SKILL.md` |

---

## Skill ที่ดีต้องมี

ทุก SKILL.md ต้องมี 5 ส่วนนี้ครบ:

### 1. ชื่อ + คำอธิบาย (บรรทัดแรก)

```markdown
# eng-coding — Coding
ใช้สำหรับเขียนหรือแก้ code ตาม ticket / acceptance criteria
```

### 2. เกณฑ์ผ่าน (Acceptance Criteria)

AI ต้องรู้ว่า **งานเสร็จเมื่อไหร่** — ระบุเป็น checklist ที่ตรวจสอบได้

```markdown
## เกณฑ์ผ่าน
- [ ] code ทำงานตาม acceptance criteria ครบ
- [ ] ไม่มี regression บน feature เดิม
- [ ] unit test cases อัปเดตแล้ว
```

**เกณฑ์ที่ดี:**
- ตรวจสอบได้ (verifiable) — ไม่ใช่ "code ดี" แต่เป็น "lint ผ่าน"
- เฉพาะเจาะจง — ไม่ใช่ "test ครบ" แต่เป็น "test cover กรณีที่พัง"

### 3. ขั้นตอนชัดเจน (Steps)

AI ทำตามได้โดยไม่ต้องเดา — เรียงตามลำดับที่ต้องทำ

```markdown
## ขั้นตอน
### 1. อ่าน ticket และ context
### 2. วางแผน implementation
### 3. ลงมือ code
### 4. Self-review
```

### 4. ตัวอย่าง output (Template)

AI รู้ว่า output ที่ดีหน้าตาเป็นแบบไหน

```markdown
## Output Template
**Feature:** <ชื่อ feature>
**Status:** Draft | Review | Approved
### Problem Statement
<อธิบายปัญหา>
```

### 5. ถัดไป (Next Step)

AI รู้ว่าหลังเสร็จต้องไปไหน

```markdown
## ถัดไป
หลังผ่าน → `/eng-test` (unit)
```

---

## AI-Agnostic Checklist

ทุก skill **ต้อง**ผ่าน checklist นี้ก่อน merge:

- [ ] ไม่มีคำสั่ง tool เฉพาะ platform? (ไม่มี "use Bash tool", "use Edit tool", "กด Ctrl+K")
- [ ] ใช้ภาษากลาง? ("แก้ไขไฟล์", "รันคำสั่ง", "สร้างไฟล์" — ไม่ใช่ tool name)
- [ ] อธิบาย WHAT + WHY — ไม่ระบุ HOW ที่ขึ้นกับ AI?
- [ ] ไม่มี hardcoded project name, repo path, URL?
- [ ] ไม่มี test cases ที่อ้างอิง business logic จริงของ project ใด?

---

## Quality Checklist (ก่อน PR)

- [ ] มีเกณฑ์ผ่านชัดเจน?
- [ ] มี step-by-step ที่ AI ทำตามได้?
- [ ] มี output template หรือตัวอย่าง?
- [ ] มีลิงก์ "ถัดไป" ที่ถูกต้อง?
- [ ] ผ่าน AI-agnostic checklist?
- [ ] ทดสอบกับ AI จริงแล้ว (dry-run)?

---

## สิ่งที่ห้ามใส่ใน Skill (ของ template repo)

| ห้าม | เหตุผล | ทำแทน |
|------|--------|-------|
| test cases ที่อ้างอิง project จริง (URL, endpoint, business logic) | template ใช้ร่วมทุก project | ใส่ใน `test-cases/` เป็น sample pattern |
| hardcoded project name / repo path | project อื่นใช้ไม่ได้ | ใช้ placeholder: `<project-name>` |
| ค่า threshold ที่ต้อง project-specific | แต่ละ project ต่างกัน | ใส่ `TODO: กำหนดตาม project` |
| deploy commands จริง | แต่ละ project ต่างกัน | ใส่ `TODO: กำหนด deploy command` |

---

## ตัวอย่าง Good vs Bad

### Bad — tool-specific

```markdown
## ขั้นตอน
1. ใช้ Bash tool รัน `npm test`
2. ใช้ Edit tool แก้ไฟล์ src/index.ts
3. กด Ctrl+K เพื่อเปิด command palette
```

### Good — AI-agnostic

```markdown
## ขั้นตอน
1. รัน unit test suite ของ project
2. แก้ไขไฟล์ที่เกี่ยวข้องตาม acceptance criteria
3. ตรวจว่า lint และ type check ผ่าน
```

### Bad — ไม่มีเกณฑ์ผ่าน

```markdown
# eng-coding — Coding
## ขั้นตอน
1. อ่าน ticket
2. เขียน code
3. ส่ง review
```

### Good — มีเกณฑ์ผ่านชัดเจน

```markdown
# eng-coding — Coding
## เกณฑ์ผ่าน
- [ ] code ทำงานตาม acceptance criteria ครบ
- [ ] ไม่มี regression
- [ ] ผ่าน lint และ type check
## ขั้นตอน
1. อ่าน ticket และ context
2. วางแผน implementation + รอ approve
3. ลงมือ code
4. Self-review ก่อนส่ง
```

---

## Workflow สำหรับแก้ไข Skill

```
1. สร้าง branch จาก main
2. แก้ SKILL.md ที่ต้องการ
3. ตรวจ AI-agnostic checklist + quality checklist
4. (optional) dry-run กับ AI จริง
5. สร้าง PR → review โดยทีม
6. merge เข้า main
```

> ⚠️ **ห้ามแก้ skill โดยตรงใน project repo** — แก้ที่ template repo นี้ก่อนเสมอ แล้วค่อย sync ไป project
