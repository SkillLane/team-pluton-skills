# eng-test (QA Skill)

## 2026-05-23

**ประเภท:** changed
**ผู้ทำ:** thitichaya + AI session

ปรับปรุง SKILL.md และ test case templates ทุกประเภท:

**SKILL.md**
- เพิ่ม rule / prompt guidance สำหรับการเขียน test case ให้ครอบคลุมขึ้น
- ขยาย pattern ตัวอย่างให้ชัดเจน ใช้อ้างอิงได้ง่าย

**Test case templates**
- `e2e.md` — เพิ่ม sample patterns + ขยาย structure
- `integration.md` — เพิ่ม sample patterns + ขยาย structure
- `perf.md` — ปรับ pattern ให้ละเอียดขึ้น
- `security.md` — เพิ่ม patterns ใหม่ + ปรับโครงสร้าง
- `unit.md` — เพิ่ม patterns ใหม่
- `sanity-prod.md` — ปรับโครงสร้าง

**เหตุผล:** ยก skill คุณภาพ QA ให้ทีมใช้เป็น reference ได้ดีขึ้น ตาม completion plan Action #5

PRs: direct to main (355fd57, c52b379)
