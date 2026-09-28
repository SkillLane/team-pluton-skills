# Manual Maker

## Update Summary

| วันที่ | รายละเอียดโดยสังเขป |
|--------|---------------------|
| 27/09/2026 | [import QA (helix + ols-qa) and Manual skill packs with per-pack installer [minor]](#2026-09-27--import-qa-helix--ols-qa-and-manual-skill-packs-with-per-pack-installer-minor) |

---

## 2026-09-27 — import QA (helix + ols-qa) and Manual skill packs with per-pack installer [minor]

**ประเภท:** added
**ผู้ทำ:** Thitic9203 + AI session

รายละเอียดสิ่งที่เปลี่ยน:

**`.claude/skills/manual-maker/SKILL.md`**
- นำเข้าจาก `Thitic9203/manual-maker` @ `ed9f311` ด้วย `scripts/import/import-upstream.sh` (ที่มา + สิ่งที่แก้: [skill-sources](../skill-sources.md))
- เรียกใช้ด้วย `/manual-maker` (เรียก skill ตรง ไม่มีไฟล์ command)
- ตัดชื่อแบบ plugin (`manual-maker:manual-section-writer` → `manual-section-writer`) · script resolver หา `.claude/skills/<skill>/scripts` ของ project ก่อน plugin cache

**เหตุผล:** feat(qa,manual): import QA (helix + ols-qa) and Manual skill packs with per-pack installer [minor]

PR: [#27](https://github.com/SkillLane/team-pluton-skills/pull/27) · Commit: `a29a147`

---
