# Team notice draft — Helix skills now sync automatically

Status: draft, not sent (owner sends it; sending needs the owner's go-ahead).

---

**[team-pluton-skills] QA skill จาก helix ซิงก์อัตโนมัติแล้ว**

ตั้งแต่ 13 Nov 2026 repo `team-pluton-skills` ดึง release ใหม่ของ helix เข้ามาเองทุกวัน (workflow `helix-sync.yml`) พร้อมอัปเดตเอกสาร (README, ONBOARDING, skill-sources, qa pack, changelog) ในการเปลี่ยนแปลงเดียวกัน ตอนนี้อยู่ที่ helix v1.5.197

สิ่งที่เปลี่ยนสำหรับทุกคน:
- ได้ skill QA เวอร์ชันล่าสุดโดยไม่ต้องรอใคร import มือ · มีคำสั่งใหม่ `/eng-qa-tc-change-format`
- `test-data-prep` และ `review-result` มาจาก helix แล้ว (ไม่ใช่ ols-qa)
- ตาราง skill ในเอกสารสร้างจาก manifest — ห้ามแก้มือ (CI `check-drift` จะ fail) ใช้ `python3 scripts/gen-docs.py`
- อยากแก้เนื้อหา skill ที่ import มา → แก้ที่ helix ต้นทาง หรือเพิ่มกฎใน `scripts/import/rewrite-map.tsv`
- ถ้า release ไหนมีปัญหา ดูหัวข้อ "Helix sync → Rollback" ใน docs/ONBOARDING.md

รายละเอียด: docs/sdd/helix-sync/spec.md
