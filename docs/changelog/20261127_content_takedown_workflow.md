# Content Takedown Workflow

## Update Summary

| วันที่ | รายละเอียดโดยสังเขป |
|--------|---------------------|
| 27/11/2026 | [drop the ols-qa upstream; import from Helix and manual-maker only](#2026-11-27--drop-the-ols-qa-upstream-import-from-helix-and-manual-maker-only) |
| 27/09/2026 | [import QA (helix + ols-qa) and Manual skill packs with per-pack installer [minor]](#2026-09-27--import-qa-helix--ols-qa-and-manual-skill-packs-with-per-pack-installer-minor) |

---

## 2026-11-27 — drop the ols-qa upstream; import from Helix and manual-maker only

**ประเภท:** added
**ผู้ทำ:** Thitic9203 + AI session

รายละเอียดสิ่งที่เปลี่ยน:

**`.claude/skills/content-takedown-workflow/SKILL.md`**
- (ดูรายละเอียดใน PR)

**เหตุผล:** feat(import): drop the ols-qa upstream; import from Helix and manual-maker only

PR: [#62](https://github.com/SkillLane/team-pluton-skills/pull/62) · Commit: `53b79b1`

---


## 2026-09-27 — import QA (helix + ols-qa) and Manual skill packs with per-pack installer [minor]

**ประเภท:** added
**ผู้ทำ:** Thitic9203 + AI session

รายละเอียดสิ่งที่เปลี่ยน:

**`.claude/skills/content-takedown-workflow/SKILL.md`**
- นำเข้าจาก `Thitic9203/ols-qa` @ `94a9882` ด้วย `scripts/import/import-upstream.sh` (ที่มา + สิ่งที่แก้: [skill-sources](../skill-sources.md))
- เรียกใช้ด้วย `/eng-qa-content-takedown`

**เหตุผล:** feat(qa,manual): import QA (helix + ols-qa) and Manual skill packs with per-pack installer [minor]

PR: [#27](https://github.com/SkillLane/team-pluton-skills/pull/27) · Commit: `a29a147`

---
