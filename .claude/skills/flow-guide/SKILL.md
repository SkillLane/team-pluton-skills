# flow-guide — Meta Skill: ระบบ AI Agent Flow

skill นี้อธิบายภาพรวมของระบบทั้งหมด ให้ Claude อ่านก่อนทุกครั้งที่รับคำสั่ง `/flow`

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
Feature       → /pm:prd → /pm:plan-phase → /pm:issue → /eng:system-design → coding loop
Improvement   → /pm:issue → coding loop
Bug Fix       → /eng:coding → unit test → /eng:pr-review → merge
Hotfix        → ตัดสินใจ rollback หรือแก้เลย → expedited coding → /eng:pr-review → deploy prod
```

## Coding Loop (Feature / Improvement / Bug Fix)

```
/eng:coding
  └→ จัดการ unit test cases
      └→ unit test
          ├ ไม่ผ่าน → /eng:coding ↩
          └ ผ่าน → /eng:pr-review
              ├ ไม่ผ่าน → /eng:coding ↩
              └ ผ่าน → merge to main → /eng:deploy
```

## Deploy Pipeline

```
deploy staging
  └→ integration test → security test → perf test → e2e test
      └→ เด้งถาม "deploy prod?"
          └→ ยืนยัน rollback plan → deploy prod
              └→ sanity test → post-deploy monitoring → ✅ done
```
