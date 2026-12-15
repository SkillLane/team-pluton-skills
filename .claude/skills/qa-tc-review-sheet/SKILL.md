---
name: qa-tc-review-sheet
description: >
  Use when a QA engineer wants an existing test case sheet (Google Sheet / .xlsx) reviewed against its ticket
  and wants the suggested fixes and missing TCs delivered inside a reviewed copy of the sheet.
  Triggered by /qa-tc-review-sheet, "review TC แล้วเสนอ fix ในชีท", or a Change Request whose TCs must be checked
  against the old feature.
  Covers: a 12-point QA checklist, side-by-side "(แก้ไข)" fix columns with changed text in bold red, Severity /
  Review Checks / Review Issue columns, missing TCs as highlighted rows, a Review Summary tab, and for CRs a
  Change Impact tab (old vs new rules, code changes and callers, regression TCs to update or re-run).
  Do NOT use for: a report-only review with traceability matrix (use /eng-qa-tc-review), drafting a TC set
  from scratch (use /eng-qa-tc-fe-prep or /eng-qa-tc-api-prep), or executing tests (use /eng-qa-testing-ticket).
---

# qa-tc-review-sheet — TC Review Sheet

ใช้สำหรับ review Test Case ที่เขียนไว้แล้วเทียบกับ ticket แล้วส่งผลเป็น **ชีทสำเนาใหม่** ที่มีข้อความแก้ไขวางข้างของเดิม พร้อม TC ที่ขาด โดยไม่แตะไฟล์ต้นฉบับ

ทำไมไม่แก้ทับ: TC ต้นฉบับอาจ align กับลูกค้ามาแล้ว เจ้าของ TC ต้องเห็น diff ระหว่างของเดิมกับข้อเสนอ เลือกใช้เอง และ revert ได้เสมอ

## Usage

```
/qa-tc-review-sheet <ลิงก์ Google Sheet หรือไฟล์ .xlsx> <ticket key หรือ requirement> [ลิงก์ ticket เดิม / TC regression / PR diff]
```

ตัวอย่าง:

```
/qa-tc-review-sheet <ลิงก์ชีท TC login> เทียบ <JIRA-KEY>
/qa-tc-review-sheet <ลิงก์ชีท TC> ของ CR <JIRA-KEY> เทียบ feature เดิม <OLD-KEY> + TC regression <ลิงก์ชีท> + PR <ลิงก์ PR>
```

## สกิลนี้ทำอะไรบ้าง

- โหลดชีท TC และ requirement จาก ticket แล้วแตกเป็น AC / business rule พร้อมระบุ high-risk area
- (เฉพาะ CR หรือ ticket ที่ link ไป feature เดิม) เทียบ rule เดิมกับใหม่ อ่าน diff หาจุดที่เปลี่ยนและผู้เรียกใช้ แล้วสรุปว่า TC เดิมตัวไหนต้องแก้หรือรันซ้ำ
- ตรวจเชิงกลไก (ID, คำกำกวม, verb, placeholder) แล้ว review เนื้อหาทีละ TC ตาม checklist 12 ข้อ
- เขียน fix เป็นข้อความเต็มช่อง และเขียน TC ที่ขาดครบ 12 คอลัมน์
- สร้างชีทสำเนาด้วยสคริปต์ [build_review_sheet.py](scripts/build_review_sheet.py): คอลัมน์ `(แก้ไข)` ติดขวาคอลัมน์เดิม ส่วนที่เปลี่ยนเป็นตัวหนาสีแดง, คอลัมน์ Severity / Review Checks / Review Issue, แถว TC ใหม่สีวนิลา, แท็บ Review Summary และแท็บ Change Impact
- ส่งชีทผลลัพธ์ (อัปโหลดเป็น Google Sheet ไฟล์ใหม่ในโฟลเดอร์เดิม หรือส่งไฟล์ .xlsx) พร้อมสรุปสั้นในแชท

## Acceptance Criteria

- [ ] ไฟล์ต้นฉบับไม่ถูกแก้หรืออัปโหลดทับ และทุก cell ของ TC เดิมในชีทผลลัพธ์มีค่าเท่าเดิม ยกเว้น Test Status ที่ล้างเป็นค่าว่าง
- [ ] ทุก TC ในชีทมี Severity (Critical / Major / Minor / Pass) และทุก finding มีหมายเลข check + คอลัมน์ + ปัญหาสั้นใน Review Checks คู่กับคำอธิบายใน Review Issue ข้อเดียวกัน
- [ ] ทุก finding ที่แก้ได้มี fix เป็นข้อความเต็มช่องในคอลัมน์ `(แก้ไข)` และ fix ผ่านกฎการเขียน TC ใน [REFERENCE.md](REFERENCE.md)
- [ ] output ของสคริปต์มี `unmatched_ids` และ `unknown_fix_columns` เป็นรายการว่าง
- [ ] ทุก AC / BR อยู่ใน Coverage Map พร้อมสถานะ Covered / Partial / GAP และ GAP ทุกข้อมี TC ใหม่ หรือมีเหตุผลที่ไม่เขียน
- [ ] หลังเพิ่ม TC ใหม่ จำนวน Negative + Edge ≥ Happy path และทุก field ที่มี limit มี boundary ครบ (min-1, min, min+1, max-1, max, max+1, ค่าว่าง)
- [ ] ไม่มีคอลัมน์ `(แก้ไข)` ของ Comments/Notes และ Test Status
- [ ] (ถ้าทำ Change Impact) แท็บ Change Impact มีครบ 5 ส่วน และทุกแถวผลกระทบมีป้ายความมั่นใจ `จาก code` หรือ `อนุมานจาก req`
- [ ] ถ้าไม่มี requirement ให้เทียบ สรุปแจ้งชัดว่าไม่ได้ตรวจ Coverage (#1) และ Correctness (#11) และไม่ได้เขียน TC ใหม่

## Steps

ไม่ต้องหยุดถามระหว่างทางถ้า input ครบ (ชีท + ticket หรือ requirement) ข้อสงสัยด้าน requirement ให้รวมไว้เป็น "คำถามถึง BA/ลูกค้า" ในผลลัพธ์ หยุดถามเฉพาะเมื่อเปิดไฟล์ไม่ได้ หรือหาแท็บที่มี header `Test Case ID` ไม่เจอ

### 1. เตรียมพื้นที่ทำงานและสคริปต์

- สร้างโฟลเดอร์ทำงานแยกเฉพาะงานนี้ เช่น `review_<ชื่อไฟล์>_<timestamp>/` เพื่อไม่ให้ไฟล์ชนกับงานอื่น
- คัดลอก [scripts/build_review_sheet.py](scripts/build_review_sheet.py) มาไว้ในโฟลเดอร์นั้น **ใช้ตามต้นฉบับ ห้ามเขียนใหม่** เพราะสคริปต์คุมเรื่องที่พลาดง่าย (ตำแหน่งคอลัมน์, diff ตัวแดง, สี, ล้าง Test Status, แปลง rich text ให้ Google Sheets แสดงได้)
- ตรวจว่ามี Python 3 และ library `openpyxl` ถ้าไม่มี ขออนุญาตผู้ใช้ก่อนติดตั้ง

### 2. รับ input

- **Google Sheet:** อ่านชื่อไฟล์และโฟลเดอร์ที่ไฟล์อยู่ แล้วดาวน์โหลดเป็น `.xlsx` (export) เซฟเป็น `original.xlsx` เพราะ export ได้ style, ความกว้างคอลัมน์ และทุกแท็บครบ ซึ่งการอ่านเป็นข้อความไม่มี
- **ไฟล์ .xlsx ที่แนบมา:** คัดลอกมาทำงาน ไม่แก้ไฟล์ต้นฉบับ
- **ticket:** อ่าน description, AC, comments (มัก clarify rule สำคัญ), subtasks และ issue links
- ถ้าไม่มี ticket แต่ผู้ใช้วาง requirement มา ให้ใช้ข้อความนั้น ถ้าไม่มีเลย ให้ review คุณภาพ TC ได้ แต่ข้าม #1, #11 และ step 6
- ถ้าเข้าถึงชีทหรือ ticket ผ่าน connector ไม่ได้ ขอให้ผู้ใช้แนบไฟล์ .xlsx หรือวาง requirement แทน

### 3. สรุป requirement เป็น AC list

แตกเป็น `AC1, AC2, …` และ `BR1, …` (ถ้า ticket ไม่ได้ใส่เลขไว้ ให้ตั้งเองและบอกว่าตั้งเอง) จดว่า AC ไหนอยู่ใน high-risk area (auth/authz, data loss, payment, PII, business rule ซ้อน, integration, high-traffic) เพราะ gap ตรงนั้นมีน้ำหนักมากกว่า

### 4. Change Impact (เฉพาะงานที่แก้ feature เดิม)

ทำเมื่อ ticket เป็น Change Request / Improvement, มี issue link ไปยัง ticket ของ feature เดิม, ผู้ใช้แนบ TC regression หรือ diff/PR, หรือขอให้เทียบกับของเดิม ถ้าเป็น feature ใหม่ล้วนและไม่มีข้อมูลเหล่านี้ ให้ข้าม step นี้

ขอบเขตมีคำถามเดียว: *TC ชุดนี้ครอบคลุมสิ่งที่เปลี่ยนและผลกระทบต่อของเดิมแล้วหรือยัง* ไม่ใช่การ review คุณภาพ code หรือหา bug ใน code ทุกข้อสรุปต้องจบที่ TC (cover แล้ว / TC ใหม่ / TC เดิมต้องแก้หรือรันซ้ำ)

**A. Feature เดิม vs ใหม่**
- อ่าน ticket เดิมจาก issue links (เฉพาะที่เป็น feature เดียวกัน) และ TC regression ที่ผู้ใช้ให้มา (อ่านอย่างเดียว ไม่แก้ ไม่อัปโหลดทับ)
- ทำตารางทีละ rule: เดิม → ใหม่ → ประเภท `เพิ่ม / เปลี่ยน / ลบ / คงเดิม` → TC ที่ cover
- rule ที่ **เปลี่ยน** ต้องมี TC ทั้งค่าใหม่และขอบรอบค่าใหม่ (เช่น 5→3 ครั้ง ต้องมี 2 ครั้งไม่ล็อก และ 3 ครั้งล็อก)
- TC ในชุดใหม่ที่ยังใช้ค่าเดิม = finding #11 ระดับ Critical
- rule ที่ **คงเดิม** แต่อยู่ใกล้จุดที่แก้ → ชี้ TC เดิมที่ต้องรันซ้ำ ไม่ต้องเขียนใหม่

**B. จุดที่ code เปลี่ยน → เส้นทางที่กระทบ (ถ้ามีข้อมูล code)**
- แหล่งข้อมูลตามลำดับ: PR/commit ที่ผูกกับ ticket, ผลค้นผู้เรียกใช้ (callers) ของไฟล์/ฟังก์ชันที่แก้ใน repository ของ project, หรือ diff ที่ผู้ใช้แนบ
- ถ้าเข้าถึง code ไม่ได้ ขอ diff หรือรายชื่อไฟล์ที่แก้ **ครั้งเดียว** ถ้าไม่มีให้ทำต่อจาก requirement และแจ้งว่า "ไม่ได้วิเคราะห์จาก code"
- อ่าน diff เพื่อหา *สิ่งที่ต้องเทส*:
  - ค่าคงที่/เงื่อนไขที่เปลี่ยน → boundary ใหม่
  - ข้อความหรือค่าที่แสดงผลเปลี่ยน → Expected ของ TC เดิมที่ต้องแก้
  - ไฟล์ shared/common/util ที่ถูกแก้ → ทุกหน้าที่ใช้คือ feature ที่อาจกระทบ (จุดที่ regression หลุดบ่อยที่สุด)
  - ฟังก์ชันที่เปลี่ยน signature หรือค่า default → caller เดิมยังทำงานเหมือนเดิมไหม
  - endpoint/flow ใหม่ → ต้องมี TC ทั้ง happy และ negative (หมดอายุ, ใช้ซ้ำ, สิทธิ์)
  - side effect ใหม่ (audit log, email, notification) → มี TC ยืนยันอย่างน้อย 1 ตัว
- ทุกแถวผลกระทบใส่ความมั่นใจ `จาก code` หรือ `อนุมานจาก req` เพื่อให้ผู้ใช้รู้ว่าข้อไหนควรถาม dev ยืนยัน

**C. ผลที่นำไปใช้ต่อ**
- gap → TC ใหม่ (`"check": 12`) ต่อท้ายชีทที่ review; TC ของ feature อื่นใช้ prefix ของ feature นั้น
- TC เดิม (regression) ใส่ในแท็บ Change Impact พร้อม action: `ต้องแก้ Expected` / `ต้องแก้ Test Data` (ใส่ค่าใหม่ให้) / `รันซ้ำ` / `เลิกใช้` (บอกว่าแทนด้วย TC ไหน)
- feature ที่ตรวจแล้วไม่กระทบ → บันทึกพร้อมเหตุผล

### 5. ตรวจเชิงกลไก แล้ว review เนื้อหาตาม checklist

ตรวจเชิงกลไกทุกแถวก่อน (อ่านไฟล์ด้วยโปรแกรม ไม่ไล่ด้วยตา):
- ID ไม่ตรง `TC-[A-Z]+-\d{3}` หรือซ้ำ, Test Title ซ้ำ, คอลัมน์มาตรฐานขาด, ช่องบังคับว่าง (Module, Title, Steps, Expected)
- Expected มีคำกำกวม (ถูกต้อง, ปกติ, เหมาะสม, ตามที่ควรจะเป็น, ทำงานได้, OK, สำเร็จแบบลอยๆ) ยกเว้นคำในเครื่องหมายคำพูดที่เป็นข้อความบนจอ
- Steps/Expected ไม่เป็น numbered list, step ขึ้นต้นด้วย verb อังกฤษ, step มีหลาย action, expected ปนใน step
- Test Data เป็น placeholder (valid xxx, test123, ข้อมูลที่ถูกต้อง) ยกเว้นค่า BVA ที่ระบุความยาวชัด
- Precondition ไม่ระบุบัญชี/role หรือหน้าเริ่มต้น, มี emoji หรือ prefix `[UI]` `[DB]` `[API]`, Test Result Link / Linked Bug มีค่าค้าง

ผลเชิงกลไกเป็นวัตถุดิบ ตรวจทานทุกข้อก่อนใช้ แล้วอ่าน TC ทุกแถวตาม checklist (หมายเลขนี้ใช้ในคอลัมน์ Review Checks):

| # | Check | ถามตัวเองว่า |
|---|-------|-------------|
| 1 | Coverage | AC/BR ไหนไม่มี TC? TC ไหน cover AC ไม่ครบ? |
| 2 | Risk coverage | high-risk area มี TC หนาแน่นกว่า low-risk ไหม? |
| 3 | Technique | field ที่มี limit มี BVA ครบ 6 จุด + ค่าว่าง? rule หลายเงื่อนไขมี Decision Table? state มี invalid transition? |
| 4 | Negative/Edge ≥ Happy | นับจริง ถ้าไม่ถึง → เขียน TC เพิ่ม |
| 5 | Atomic | 1 TC ทดสอบ 1 เรื่อง? ถ้าไม่ → บอกว่าควรแตกเป็นอะไร |
| 6 | Reproducible | Precondition มี role/บัญชี + หน้าเริ่มต้น + data? Test Data เป็นค่าจริง? step ระบุ element ชัด? |
| 7 | Independent | พึ่งผลของ TC อื่นโดยไม่ระบุใน Precondition? |
| 8 | Format | คอลัมน์ครบ, ID ไม่ซ้ำ, numbered list, Test Result Link / Linked Bug ว่าง |
| 9 | Browser scope | TC ที่ขึ้นกับ browser ระบุใน Title/Notes? |
| 10 | ภาษา & Ambiguity | ไม่มีคำกำกวม, verb ไทย, ภาษาทางการ, ไม่มี emoji/prefix |
| 11 | Correctness | Expected ขัด requirement ไหม? data อยู่ใน partition ที่ Title อ้างจริงไหม? |
| 12 | Change Impact | (เฉพาะเมื่อทำ step 4) rule ที่เปลี่ยน/เพิ่มมี TC ครบ? feature ที่ใช้ code ร่วมมี TC รันซ้ำ? |

- **ไม่ review** Comments/Notes (พื้นที่โน้ตของผู้เขียน อ่านเป็นบริบทได้) และ Test Status (สคริปต์ล้างเป็นค่าว่างให้)
- Owner ที่มีค่าอยู่แล้วไม่นับเป็น finding
- ปัญหาระดับชุด (TC ซ้ำ, ควรแตก, data ไม่ realistic, non-functional ที่ควรมี) ใส่เป็นข้อเสนอใน Review Summary

Severity ของ TC = ระดับที่หนักที่สุดของ finding ใน TC นั้น:

| Severity | เกณฑ์ |
|----------|-------|
| **Critical** | Expected ขัด requirement, execute ไม่ได้, ทดสอบผิด partition/ผิดเรื่อง → ผล pass/fail จะผิด |
| **Major** | Expected กำกวม, reproduce ไม่ได้, ไม่ atomic, expected ปนใน step → tester ตัดสินผลต่างกัน |
| **Minor** | ภาษา, format, meta tag, ID, verb อังกฤษ → ไม่กระทบผล แต่ยังไม่พร้อมส่งลูกค้า |
| **Pass** | ไม่มีอะไรต้องแก้ (ใส่ไว้ให้เห็นว่าตรวจแล้ว) |

เขียนแต่ละ TC เป็น findings (1 finding = 1 ปัญหา: `check`, `column`, `summary` ≤ 10 คำ, `issue` อธิบายเต็ม) และ `fix` = **ข้อความเต็มทั้งช่องที่แก้แล้ว** โดยเริ่มจากข้อความเดิมแล้วแก้เฉพาะจุด เพราะสคริปต์ diff กับของเดิม ถ้าเขียนใหม่ทั้งก้อนจะแดงทั้งช่องและเทียบไม่ได้ ถ้า requirement ไม่ระบุพอจะแก้ ให้เขียนตาม assumption แล้วต่อท้าย `(TBC: รอยืนยันจาก BA)` และใส่คำถามในสรุป รูปแบบ JSON ดูใน [REFERENCE.md](REFERENCE.md#reviewjson)

### 6. เขียน TC ที่ขาด

- จาก gap ใน #1 / #3 / #4 / #11 / #12 เขียน TC ใหม่ครบ 12 คอลัมน์ตามกฎใน [REFERENCE.md](REFERENCE.md#กฎการเขียน-tc)
- ID ต่อจากเลขสุดท้ายของ module นั้นในชีท รูปแบบ `TC-[MODULE]-NNN` 3 หลัก
- Test Status / Test Result Link / Linked Bug / Owner เว้นว่าง
- Comments/Notes ของ TC ใหม่: meta tags + `Covers ACn` + `[Review: NEW - <เหตุผลสั้น>]`
- ให้น้ำหนัก high-risk ก่อน แต่ต้องทำให้ Negative + Edge ≥ Happy และ boundary ครบทุก field ที่มี limit

### 7. สร้างชีทผลลัพธ์

- เขียน `review.json` ใส่ **ทุก TC** รวมตัวที่ Pass, `new_tcs`, `summary_sections` 5 ส่วน และ (ถ้าทำ step 4) `extra_tabs` ชื่อ Change Impact 5 ส่วน ตามโครงใน [REFERENCE.md](REFERENCE.md#reviewjson)
- รันสคริปต์:

```
python3 build_review_sheet.py original.xlsx review.json "[Review] <ชื่อเดิม> - <YYYY-MM-DD>.xlsx"
```

- ตรวจ output ของสคริปต์: `unmatched_ids` และ `unknown_fix_columns` ต้องว่าง (ชื่อคอลัมน์ใน fix ต้องตรงกับ header)
- เปิดไฟล์ผลลัพธ์อ่านกลับว่า cell ต้นฉบับไม่เปลี่ยน
- ถ้าแก้ไฟล์ผลลัพธ์ด้วยโปรแกรมอื่นหลัง build ต้องเรียกฟังก์ชัน `convert` ในสคริปต์ซ้ำ ไม่อย่างนั้นตัวแดงจะหายเมื่อเปิดใน Google Sheets

### 8. ส่งผลลัพธ์และสรุป

- **input เป็น Google Sheet:** อัปโหลดเป็นไฟล์ใหม่ชื่อ `[Review] <ชื่อเดิม> - <YYYY-MM-DD>` ในโฟลเดอร์เดียวกับต้นฉบับ ให้แปลงเป็น Google Sheet แล้วส่งลิงก์ ห้าม update หรือ overwrite ไฟล์ต้นฉบับ
- **input เป็น .xlsx หรืออัปโหลดไม่ได้:** ส่งไฟล์ .xlsx ให้ผู้ใช้
- ตัวแดงในคอลัมน์ `(แก้ไข)` แสดงใน Google Sheets และ Excel แต่ preview บางตัวไม่แสดงสีบางส่วนของข้อความ ถ้าผู้ใช้มองไม่เห็นให้แนะนำเปิดใน Google Sheets
- สรุปในแชทตาม Output Template ด้านล่าง

## Output Template

ข้อความถึงผู้ใช้ใช้ภาษาเดียวกับที่ผู้ใช้ใช้ สรุปสั้น รายละเอียดอยู่ในชีท

```markdown
## ผล Review — <ชื่อชีท> (<ticket key>)
ลิงก์: <Review Sheet>

- TC เดิม N ตัว: Critical a | Major b | Minor c | Pass d
- TC ใหม่ที่เสนอ: m ตัว (cover AC…)
- Coverage: x/y AC — GAP: <AC ที่ยังขาด>
- Negative+Edge : Happy = ก่อน p:q → หลัง p':q'
- (ถ้าทำ Change Impact) rule ที่เปลี่ยน x ข้อ — GAP y | feature อื่นที่กระทบ: … | TC เดิมต้องแก้ a ตัว, รันซ้ำ b ตัว

### ต้องแก้ก่อนส่งลูกค้า (Critical/Major ≤ 10 แถว)
| TC ID | Issue | Suggested Fix (ย่อ) |
|-------|-------|---------------------|

### คำถามถึง BA/ลูกค้า
1. …
```

ชีท TC ในไฟล์ผลลัพธ์:

```
Test Case ID | Module / Feature | Test Title | Test Title (แก้ไข) | ... | Expected Result | Expected Result (แก้ไข) | ... | Comments/Notes | Severity | Review Checks | Review Issue
```

## Do Not

- NEVER แก้ อัปโหลดทับ หรือเปลี่ยนชื่อไฟล์ต้นฉบับ (ทั้งชีท TC และ TC regression) **เพราะ** คำมั่นหลักของสกิลนี้คือไม่แตะของเดิม และเจ้าของ TC ต้อง revert ได้เสมอ
- NEVER เขียนสคริปต์สร้างชีทขึ้นใหม่หรือแก้สคริปต์ **เพราะ** layout, สี และ diff จะไม่เหมือนกันทุกครั้ง และตัวแดงอาจหายใน Google Sheets
- NEVER เขียน fix เป็นข้อความใหม่ทั้งก้อนเมื่อแก้แค่บางจุด **เพราะ** diff จะแดงทั้งช่องและผู้ใช้เทียบไม่ได้
- NEVER เขียน finding หรือ fix ให้ Comments/Notes และ Test Status **เพราะ** เป็นพื้นที่โน้ตของผู้เขียนและช่องกรอกตอน execute
- NEVER หา Minor มาใส่ให้ TC ที่ดีแล้ว **เพราะ** noise ทำให้ issue จริงจมหาย
- NEVER แต่ง TC ใหม่เมื่อไม่มี requirement ให้เทียบ **เพราะ** จะเป็นการเดา behavior ให้เป็นข้อเสนอในสรุปแทน
- NEVER ลงโทษ TC เพราะ requirement เองมีปัญหา (ขัดกันเอง, ขาด non-functional) **เพราะ** นั่นเป็นเรื่องของ requirement ให้ flag เป็นคำถามในสรุป
- NEVER review คุณภาพ code หรือรายงาน bug จาก diff ในขั้น Change Impact **เพราะ** ขอบเขตคือ TC ครอบคลุมสิ่งที่เปลี่ยนหรือยังเท่านั้น
- NEVER ระบุผลกระทบโดยไม่มีป้ายความมั่นใจ **เพราะ** ผู้ใช้ต้องแยกข้อเท็จจริงจาก code ออกจากการอนุมาน
- NEVER ติดตั้ง library โดยไม่ขออนุญาตผู้ใช้ **เพราะ** เป็นการเปลี่ยนเครื่องของผู้ใช้

## Next

| สถานะ | Next Step |
|-------|-----------|
| เจ้าของ TC แก้ตาม fix แล้ว อยากตรวจซ้ำ | → `/qa-tc-review-sheet` (รอบใหม่บนชีทที่แก้แล้ว) |
| ต้องการรายงาน traceability แบบ report-only ส่งทีม | → `/eng-qa-tc-review` |
| TC พร้อมแล้ว เริ่มทดสอบ ticket | → `/eng-qa-testing-ticket` |
| ไม่มีชุด TC เลย ต้องเขียนใหม่ทั้งชุด | → `/eng-qa-tc-fe-prep` หรือ `/eng-qa-tc-api-prep` |
| มีคำถามถึง BA/ลูกค้าค้างอยู่ | → รอคำตอบ แล้วรัน `/qa-tc-review-sheet` ซ้ำ |
