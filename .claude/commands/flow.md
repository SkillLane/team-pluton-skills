# /flow — Master Entry Point

ทางเข้าเดียวสำหรับทุกประเภทงาน AI จะถาม intake questions ทันทีที่เรียกใช้ แล้วจึง route ไปยัง skill ที่ถูกต้อง

## Intake Questions (ถามทันทีเมื่อเรียก /flow)

เมื่อผู้ใช้เรียก `/flow` ให้เริ่มด้วยประโยคแนะนำตัวก่อน จากนั้นถามคำถามทีละข้อตามลำดับ **ก่อนทำสิ่งใดทั้งสิ้น**
ข้อมูลใดที่ผู้ใช้ระบุมาแล้วใน input → ข้ามคำถามนั้น ไม่ต้องถามซ้ำ

**ประโยคเปิด (แสดงก่อน Q1 เสมอ):**
> "สวัสดีครับ ผมคือ AI Assistant ที่จะช่วยดูแลงานพัฒนาซอฟต์แวร์ตั้งแต่ต้นจนจบกระบวนการครับ
> ก่อนเริ่มงาน ขอสอบถามข้อมูลเพื่อนำงานเข้าสู่กระบวนการที่เหมาะสมนะครับ"

**Q1 — ประเภทงาน** (ถามเสมอถ้ายังไม่ระบุ)
> "งานที่ต้องการดำเนินการเป็นประเภทใดครับ?"
> ① Feature — งานใหม่จาก roadmap ที่ยังไม่เคยมี
> ② Improvement — ปรับปรุงหรือเพิ่มความสามารถให้ของที่มีอยู่แล้ว
> ③ Bug Fix — แก้บัคที่วางแผนไว้ ไม่ด่วน
> ④ Hotfix — production มีปัญหา ต้องแก้ด่วนทันที

**Q2 — รายละเอียดงาน** (ถามถ้ายังไม่ระบุ)
> "งานนี้เกี่ยวข้องกับเรื่องอะไรครับ? กรุณาระบุ ticket ID หรืออธิบายโดยย่อ"
> ตัวอย่าง: ABC-123 / "login button ไม่ตอบสนองเมื่อรหัสผิด" / "เพิ่มหน้า user profile"

**Q3 — ขนาด scope** (ถามเฉพาะ Feature / Improvement)
> "งานนี้มี scope ขนาดอย่างไรครับ?"
> ① เล็ก — แก้ < 3 ไฟล์, ไม่มี API endpoint ใหม่, ไม่เปลี่ยน schema/data model
> ② ใหญ่ — แก้ ≥ 3 ไฟล์ หรือ เพิ่ม API ใหม่ หรือ เปลี่ยน data model / schema
> (ใช้ตัดสินใจว่าต้องผ่าน /eng-design ก่อนหรือไม่)

**Q4 — สถานะ production** (ถามเฉพาะ Hotfix)
> "ขณะนี้ production อยู่ในสถานะอย่างไรครับ?"
> ① มีปัญหารุนแรง — ผู้ใช้งานไม่สามารถใช้งานได้เลย ต้อง rollback ก่อน
> ② บางส่วน — ยังใช้งานได้บางส่วน สามารถแก้ไขได้ทันทีโดยไม่ต้อง rollback

เมื่อได้คำตอบครบแล้ว → route ไปยัง skill ที่ถูกต้องตาม Route Table ด้านล่าง

## Supported Work Types

| ประเภท | เมื่อใช้ | เริ่มที่ |
|--------|---------|---------|
| Feature | งานใหม่จาก roadmap | `/pm-prd` |
| Improvement | ปรับปรุงของเดิม | `/pm-issue` |
| Bug Fix | แก้บัคในแผน | `/eng-code` |
| Hotfix | prod มีปัญหา ต้องแก้ด่วน | `/eng-hotfix` |

## Universal Pattern (ทุก step)

1. ทำความเข้าใจคำสั่ง — อ่าน input, ระบุขอบเขต, เชื่อม context
2. ถามเมื่อไม่แน่ใจ — ถามครั้งละ 1 อย่าง ห้ามเดาเอง
3. วางแผน — เสนอ 2-3 ทาง พร้อม trade-off
4. คอนเฟิร์มแผน — รอ approval ก่อนลงมือ
5. ลงมือทำ — วน loop จนผ่านเกณฑ์

## Available Commands

| Command | หน้าที่ |
|---------|---------|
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
| `/eng-qa` | เมนู QA (QA pack) — TC FE/API prep, TC review, testing ticket, retest bug, create bug, catch-ai, smoke test, test data prep, review result, content takedown (`/eng-qa-<workflow>`) |

**Manual pack (แยกจาก QA):** `/manual-maker` ทำคู่มือผู้ใช้ · `/screen-record` อัดวิดีโอหน้าจอ · `/confluence-docs` แทน mock ใน Confluence ด้วยข้อมูลจริง

ติดตั้ง pack ลงโปรเจ็กต์: `scripts/install-to-project.sh <project-dir> --pack qa|manual|pm-eng|all` (จาก repo team-pluton-skills)

## Full Flow Reference

ดูรายละเอียด flow ทั้งหมดได้ที่ `.claude/skills/flow-guide/SKILL.md`
