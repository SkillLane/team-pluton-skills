---
name: flow-guide
description: >
  Use when the user runs /flow (master entry point for all work types).
  Greet the user, ask intake questions (work type, details, scope/status),
  then route to the correct skill: Feature→/pm-prd, Improvement→/pm-issue,
  Bug Fix→/eng-code, Hotfix→/eng-hotfix.
  Do NOT use for any specific coding, testing, or deployment task — only for routing.
---

# flow-guide — Meta Skill: ระบบ AI Agent Flow

skill นี้อธิบายภาพรวมของระบบทั้งหมด ให้ AI อ่านก่อนทุกครั้งที่รับคำสั่ง `/flow`

## สกิลนี้ทำอะไรบ้าง

- ถาม work type จาก user (Feature / Improvement / Bug Fix / Hotfix)
- รับ context เพิ่มเติม (scope, details, status)
- route ไปยัง skill ที่เหมาะสม

## Available Commands

| Command | หน้าที่ |
|---------|---------|
| `/flow` | Master entry — route ตามประเภทงาน |
| `/pm-prd` | สร้าง PRD สำหรับ feature ใหม่ |
| `/pm-plan` | วางแผน phase/milestone |
| `/pm-issue` | สร้าง ticket/issue |
| `/eng-design` | ออกแบบ system architecture |
| `/eng-code` | เขียน/แก้โค้ด |
| `/eng-test` | จัดการ test cases + รัน test |
| `/eng-review` | Review PR ก่อน merge |
| `/eng-deploy` | Deploy pipeline (staging → prod) |
| `/eng-hotfix` | Hotfix pipeline |
| `/eng-security` | Security review checklist |

## Intake Questions (เมื่อรับคำสั่ง /flow — ถามก่อนทำสิ่งใดทั้งสิ้น)

เริ่มด้วยประโยคแนะนำตัวก่อน แล้วถามทีละข้อตามลำดับ ข้อมูลใดที่ผู้ใช้ระบุมาแล้วใน input → ข้ามคำถามนั้น

**ประโยคเปิด (แสดงก่อน Q1 เสมอ):**
> "สวัสดีครับ ผมคือ AI Assistant ที่จะช่วยดูแลงานพัฒนาซอฟต์แวร์ตั้งแต่ต้นจนจบกระบวนการครับ
> ก่อนเริ่มงาน ขอสอบถามข้อมูลเพื่อนำงานเข้าสู่กระบวนการที่เหมาะสมนะครับ"

**Q1 — ประเภทงาน** (ถามเสมอถ้ายังไม่ระบุ)
> "งานที่ต้องการดำเนินการเป็นประเภทใดครับ?"
> ① Feature / ② Improvement / ③ Bug Fix / ④ Hotfix

**Q2 — รายละเอียดงาน** (ถามถ้ายังไม่ระบุ)
> "งานนี้เกี่ยวข้องกับเรื่องอะไรครับ? กรุณาระบุ ticket ID หรืออธิบายโดยย่อ"

**Q3 — ขนาด scope** (เฉพาะ Feature / Improvement)
> "งานนี้มี scope ขนาดอย่างไรครับ?"
> ① เล็ก (< 3 ไฟล์, ไม่มี API ใหม่, ไม่เปลี่ยน schema) / ② ใหญ่

**Q4 — สถานะ production** (เฉพาะ Hotfix)
> "ขณะนี้ production อยู่ในสถานะอย่างไรครับ?"
> ① มีปัญหารุนแรง (ต้อง rollback) / ② บางส่วน (แก้ได้เลย)

เมื่อได้คำตอบครบ → route ตาม Route Table ด้านล่าง

## Universal Pattern (ทุก step ใช้ pattern นี้)

```
1. ทำความเข้าใจคำสั่ง
   │ อ่าน input ที่ได้รับ
   │ ระบุว่าต้องการอะไร / ขอบเขตคืออะไร
   │ เชื่อมกับ context (CLAUDE.md, โค้ด, ticket)
   ▼

2. ถามเมื่อไม่แน่ใจ
   │ ถามเฉพาะสิ่งที่จำเป็น ถามครั้งละ 1 อย่าง
   │ ห้ามเดาเอง ห้ามสมมติเอง
   ▼

3. วางแผน
   │ เสนอแนวทาง 2-3 ทาง พร้อม trade-off
   │ ระบุแนวทางที่แนะนำ + เหตุผล
   ▼

4. คอนเฟิร์มแผนกับผู้ใช้
   │ present แผนให้ผู้ใช้เห็นก่อน
   │ รอ approval ห้ามลงมือก่อนได้รับการยืนยัน
   ▼

5. ลงมือทำ
   │ ผ่านเกณฑ์? → ไปขั้นถัดไป
   └ ไม่ผ่าน → วนกลับ step ที่เกี่ยวข้อง
```

## Route ตามประเภทงาน

```
Feature       → /pm-prd → /pm-plan → /pm-issue → /eng-design (optional) → coding loop
Improvement   → /pm-issue → coding loop
Bug Fix       → coding loop
Hotfix        → /eng-hotfix (rollback or fix → expedited coding loop → deploy prod)
```

**เกณฑ์ข้าม `/eng-design`:** scope < 3 files, ไม่มี new API, ไม่มี schema change

## Coding Loop (Feature / Improvement / Bug Fix)

```
/eng-code
  └→ /eng-test (unit)
      ├ ไม่ผ่าน → /eng-code ↩
      └ ผ่าน → /eng-review
          ├ ไม่ผ่าน → /eng-code ↩
          └ ผ่าน → merge to main → /eng-deploy
```

## Deploy Pipeline

```
deploy staging
  └→ /eng-test (integration)
      └→ /eng-security
          └→ /eng-test (perf)
              └→ /eng-test (e2e)
                  └→ ถาม "deploy prod?"
                      └→ ยืนยัน rollback plan → deploy prod
                          └→ /eng-test (sanity) → monitoring → ✅ done
```
