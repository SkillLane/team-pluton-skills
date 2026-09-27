# Eng Security

## Update Summary

| วันที่ | รายละเอียดโดยสังเขป |
|--------|---------------------|
| 27/09/2026 | [merge 6 shadowed commands into their skills, cover every command in e2e](#2026-09-27--merge-6-shadowed-commands-into-their-skills-cover-every-command-in-e2e) |

---

## 2026-09-27 — merge 6 shadowed commands into their skills, cover every command in e2e

**ประเภท:** fixed
**ผู้ทำ:** Thitic9203 + AI session

รายละเอียดสิ่งที่เปลี่ยน:

**`.claude/skills/eng-security/SKILL.md`**
- เพิ่ม `## Usage` + ตัวอย่าง (ย้ายจาก `.claude/commands/eng-security.md`)
- When to Use: รันใน `/eng-deploy` หลัง integration test (ตรง frontmatter และ eng-deploy) แทน "ก่อน `/eng-deploy`"

**เหตุผล:** fix(pm-eng): merge 6 shadowed commands into their skills, cover every command in e2e

PR: [#28](https://github.com/SkillLane/team-pluton-skills/pull/28) · Commit: `9bc2e57`

---
