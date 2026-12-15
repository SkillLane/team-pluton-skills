# qa-tc-review-sheet — Reference

รายละเอียดที่ [SKILL.md](SKILL.md) อ้างถึง: รูปแบบ `review.json`, หน้าตาชีทผลลัพธ์ และกฎการเขียน TC ที่ใช้กับข้อความในคอลัมน์ `(แก้ไข)` และ TC ใหม่

## review.json

ไฟล์นี้เป็นสัญญาเดียวระหว่างผู้ review กับสคริปต์ [build_review_sheet.py](scripts/build_review_sheet.py)

```json
{
  "sheet": "<ชื่อแท็บที่มี TC (ไม่ใส่ก็ได้ สคริปต์หาแท็บที่มี header 'Test Case ID' เอง)>",
  "source_title": "<ชื่อไฟล์เดิม>",
  "jira": "<JIRA-KEY>",
  "reviewer": "<ชื่อผู้ review>",
  "date": "<YYYY-MM-DD>",
  "reviews": [
    {"tc_id": "TC-LOGIN-003", "severity": "Critical",
     "findings": [
       {"check": 11, "column": "Test Steps", "summary": "จำนวนครั้งไม่ตรง AC3 (3 vs 5)",
        "issue": "Step 4 ทำซ้ำรวม 3 ครั้ง แต่ AC3 กำหนดล็อกเมื่อผิด 5 ครั้ง ถ้าระบบทำตาม req TC นี้จะ Fail ทั้งที่ระบบถูก"},
       {"check": 10, "column": "Expected Result", "summary": "มีเงื่อนไขที่ req ไม่ได้ระบุ",
        "issue": "ข้อ 4 \"ปุ่มถูก disable\" ไม่มีใน AC3 เป็น assumption ของผู้เขียน"}],
     "fix": {"Test Steps": "<ข้อความใหม่ทั้งช่อง>", "Expected Result": "<ข้อความใหม่ทั้งช่อง>"}},
    {"tc_id": "TC-LOGIN-004", "severity": "Pass", "findings": [], "fix": {}}
  ],
  "new_tcs": [
    {"Test Case ID": "TC-LOGIN-009", "Module / Feature": "...", "Test Title": "...", "Precondition": "...",
     "Test Data": "...", "Test Steps": "...", "Expected Result": "...", "Test Status": "",
     "Test Result Link": "", "Linked Bug (if any)": "", "Owner": "", "Comments/Notes": "...",
     "check": 1, "gap": "AC6 ยังไม่มี TC", "reason": "<เหตุผลเต็ม>"}
  ],
  "summary_sections": [
    {"title": "Coverage Map", "columns": ["AC", "รายละเอียด", "Risk", "TC เดิม", "TC ใหม่", "สถานะ"], "rows": [["AC1", "...", "High", "TC-LOGIN-001", "", "Covered"]]}
  ],
  "extra_tabs": [
    {"name": "Change Impact", "sections": [{"title": "...", "note": "(ไม่ใส่ก็ได้)", "columns": ["..."], "rows": [["..."]]}]}
  ]
}
```

- `check` = หมายเลข checklist 1–12 สคริปต์แปลงเป็นชื่อเต็ม เช่น `[#11 Correctness - ตรงกับ requirement]`
- `column` ต้องตรงกับ header ในชีท
- `summary` สั้น ≤ 10 คำ บอกว่าผิดอะไร (ไม่ซ้ำชื่อ check) · `issue` = ตรงไหน + ผิดอย่างไร + ผลต่อการ test
- `fix` ใส่ `""` เมื่อต้องการให้ช่องว่าง สคริปต์จะแสดง `[เว้นว่าง - ลบค่าเดิมออก]`
- ถ้ามี TC ID ซ้ำในชีท ใส่ `"row": <เลขแถว>` ใน review นั้น
- ถ้าต้องแตก TC: finding บอกเหตุผล, fix ของ TC เดิมเหลือเรื่องเดียว, ส่วนที่แตกออกไปอยู่ใน `new_tcs`

### summary_sections ที่ต้องมี

1. **Coverage Map** — `AC | รายละเอียด | Risk | TC เดิม | TC ใหม่ | สถานะ (Covered/Partial/GAP)`
2. **Checklist Result** — `# | Check | สถานะ (OK/WARN/FAIL) | หมายเหตุ`
3. **Type Breakdown** — `Type | ก่อน review | หลังเพิ่ม TC ใหม่` (นับเฉพาะชุดที่ review ไม่รวม TC regression)
4. **ข้อเสนอระดับชุด** — `ประเภท (ซ้ำ/ควรแตก/Data/Non-functional) | TC ที่เกี่ยว | ข้อเสนอ`
5. **คำถามถึง BA/ลูกค้า** — `# | Quote req | ทำไมต้องถาม | ตัวเลือก A/B` (ถ้ามี)

### แท็บ Change Impact (เมื่อทำ step 4)

1. **แหล่งข้อมูลที่ใช้** — `แหล่ง | รายละเอียด (ticket key / PR / ไฟล์) | หมายเหตุ` รวมสิ่งที่เข้าถึงไม่ได้
2. **Feature เดิม vs ใหม่** — `# | Rule | เดิม (อ้างอิง) | ใหม่ (อ้างอิง) | ประเภท | TC ที่ cover | สถานะ`
3. **จุดที่ Code เปลี่ยน → ผลกระทบ** — `ไฟล์/ฟังก์ชัน | สิ่งที่เปลี่ยน | ใช้โดย (หน้าจอ/flow) | Feature ที่อาจกระทบ | ความมั่นใจ (จาก code/อนุมาน) | TC ที่ cover`
4. **TC เดิม (regression) ที่ต้องดำเนินการ** — `TC ID เดิม | Test Title | Action | เหตุผล | ค่าใหม่ (Expected/Test Data ถ้าต้องแก้)`
5. **Feature ที่ตรวจแล้วไม่กระทบ** — `Feature | เหตุผลที่ไม่กระทบ | หลักฐาน`

## ชีทผลลัพธ์

- คอลัมน์ `(แก้ไข)` แทรกติดขวาคอลัมน์เดิม เฉพาะคอลัมน์ที่มี fix อย่างน้อย 1 TC; cell ที่มี fix เป็นสีวนิลา ส่วนที่ต่างจากของเดิมเป็นตัวหนาสีแดง
- เนื้อ TC เดิมคงค่าและ style เดิม ยกเว้น Test Status ที่ถูกล้างเป็นค่าว่าง
- ไม่มีคอลัมน์ `Comments/Notes (แก้ไข)` และ `Test Status (แก้ไข)`
- Severity มีสีตามระดับ (Critical แดง / Major ส้ม / Minor ม่วงอ่อน / Pass เขียว); TC ใหม่ต่อท้ายชีททั้งแถวสีวนิลา Severity = `New TC`
- Review Checks: `1. [#11 Correctness - ตรงกับ requirement] Test Steps: <summary>` คู่กับ Review Issue ข้อ 1
- Freeze header + คอลัมน์ ID และเปิด filter
- แท็บ Review Summary: จำนวนตาม Severity, วิธีอ่าน, checklist อ้างอิง และ summary_sections
- สคริปต์แปลง rich text เป็น shared strings ให้อัตโนมัติ เพราะ Google Sheets ทิ้งสีของ inline string

## กฎการเขียน TC

### 12 Columns

`Test Case ID | Module / Feature | Test Title | Precondition | Test Data | Test Steps | Expected Result | Test Status | Test Result Link | Linked Bug (if any) | Owner | Comments/Notes`

- Test Status, Test Result Link, Linked Bug, Owner → เว้นว่าง (กรอกตอน execute)
- Type ไม่ใช่คอลัมน์แยก เป็น meta tag ใน Comments/Notes

### ภาษา

1. ภาษาเขียนทางการ กระชับ ไม่ใช้ภาษาพูด
2. Action verb ใน Test Steps เป็นภาษาไทย: คลิกปุ่ม, กรอก, เลือก, เข้าสู่หน้า, ตรวจสอบ, เปิด, ปิด, อัปโหลด, เลื่อน, รอ
3. ศัพท์เทคนิคที่ไม่มีคำไทยชัด (URL, API, token, Dashboard) คงอังกฤษได้ แต่กริยาและคำเชื่อมเป็นไทย
4. ห้ามคำกำกวมใน Expected: ถูกต้อง, ปกติ, เหมาะสม, ตามที่ควรจะเป็น, ทำงานได้, OK, สำเร็จ (ลอยๆ)
5. ห้าม emoji, คำอวย, prefix `[UI]` `[DB]` `[API]`

### Test Case ID

`TC-[MODULE ย่อ]-[NNN]` อักษรใหญ่ 3–6 ตัว หนึ่ง module ใช้ prefix เดียว ถ้าชีทมี convention อยู่แล้ว ยึดของชีท

### Test Title

`[สิ่งที่ทดสอบ] + [เงื่อนไข/ข้อมูล/สถานะ] + [role/browser ถ้าจำเป็น]`
- ดี: `เข้าสู่ระบบด้วยรหัสผ่านที่ไม่ถูกต้อง ครบ 5 ครั้ง แล้วระบบล็อกบัญชี`
- ไม่ดี: `ทดสอบ Login`, `Test case 1`

### Precondition (numbered list)

1. บัญชี/role ที่ใช้ (เช่น "เข้าสู่ระบบด้วยบัญชีสิทธิ์ Admin: qa.admin+001@example.com" หรือ "ยังไม่เข้าสู่ระบบ")
2. หน้าจอเริ่มต้น
3. ข้อมูลที่ต้องมีอยู่ก่อน
4. สถานะของ object (ถ้าขึ้นกับ state)
5. browser/device/feature flag (ถ้าเจาะจง)

### Test Data — ค่าจริงเสมอ

- ค่าเริ่มต้น (ถ้า project ไม่กำหนดเป็นอย่างอื่น): Email `test+001@example.com`, Phone `0900000001`–`0900000099`, ชื่อไทย `ทดสอบ ระบบ001`, ชื่ออังกฤษ `Test User001`, รหัสผ่านที่ผ่าน rule `Test@1234`
- ห้าม "valid email", "test123", "xxx", "ข้อมูลที่ถูกต้อง"
- ค่า BVA ระบุค่าจริงพร้อมความยาว เช่น รหัสผ่าน `"Test@12"` (7 ตัวอักษร)
- ค่ายาวมากเขียนแบบสร้างซ้ำได้ เช่น `"ทดสอบ ระบบ" + "ก" x 90 (รวม 100 ตัวอักษร)`
- field ความยาวตายตัว (เช่น เบอร์โทร 10 หลัก) ทดสอบ N-1, N, N+1 และค่าว่าง

### Test Steps

```
1. เข้าสู่หน้า /login
2. กรอก "test+001@example.com" ในช่อง Email
3. กรอก "Test@1234" ในช่อง Password
4. คลิกปุ่ม "เข้าสู่ระบบ"
```

1 step = 1 action, ระบุ element ชัด, ไม่ใส่ expected ใน step

### Expected Result (numbered list map กับ step ที่มีผลสังเกตได้)

```
1. ระบบแสดงหน้า "เข้าสู่ระบบ" พร้อมช่อง Email และ Password
4. ระบบพาไปยังหน้า Dashboard และแสดงชื่อ "Test User001" ที่มุมขวาบน
```

ระบุสิ่งที่เห็นได้จริง: ข้อความ (quote ตรงตัว), URL ปลายทาง, สถานะปุ่ม, ค่าที่แสดง, ค่าใน DB, API response · 1 ข้อ = 1 ผลลัพธ์

### Comments/Notes

`[Priority: P1] [Type: Negative] [Technique: BVA] Covers AC2. <notes อื่น>`
- Priority: P1–P4 · Type: Functional / UI / Negative / Boundary / Security / Compatibility / Usability / State · Technique: EP / BVA / DT / ST / UC
- TC ใหม่จาก review เพิ่ม `[Review: NEW - <เหตุผล>]`
- TC ที่ควร automate: `[Automation: Recommended - <เหตุผล>]`
