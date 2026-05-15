# flow-guide — Meta Skill: ระบบ AI Agent Flow

skill นี้อธิบายภาพรวมของระบบทั้งหมด ให้ AI อ่านก่อนทุกครั้งที่รับคำสั่ง `/flow`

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

## Universal Pattern (ทุก step ใช้ pattern นี้)

```
1. ทำความเข้าใจคำสั่ง
   │ อ่าน input ที่ได้รับ
   │ ระบุว่าต้องการอะไร / ขอบเขตคืออะไร
   │ เชื่อมกับ context (CLAUDE.md, โค้ด, ticket)
   │ ถ้าไม่มีข้อมูลพอ → ไป step 2
   │ ถ้าชัดเจนพอ → ข้ามไป step 3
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

**Fallback:** ถ้า classify ไม่ได้ → ถามผู้ใช้ให้ชี้ชัดก่อน route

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
