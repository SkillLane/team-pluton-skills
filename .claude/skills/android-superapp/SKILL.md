---
name: android-superapp
description: >
  Use when a Jira ticket must be tested on a web app that runs inside a SuperApp on an Android emulator (AVD).
  Triggered by /android-superapp, "test on Android emulator" or "เทสบน emulator".
  Covers: device preflight, WebView-safe driving, one clip per AC, clip check, Drive upload with name + size read-back, Jira comment draft.
  Do NOT use for desktop/browser runs (/eng-qa-testing-ticket), retest after a fix (/eng-qa-retest-bug), TC writing (/eng-qa-tc-fe-prep, /eng-qa-tc-api-prep) or filing bugs (/eng-qa-create-bug).
---

# android-superapp — ทดสอบ ticket บน SuperApp (Android emulator)

ใช้สำหรับทดสอบ ticket ผ่านเว็บแอปที่เปิดในแอป SuperApp บน Android emulator แล้วส่งคลิปหลักฐานรายข้อ AC ขึ้น Drive
สกิลนี้ไม่แทน `testing-ticket-workflow` — intake, ขั้นยืนยันแผน, AC/EC coverage, verdict และขั้น Jira ยังเป็นของ
`testing-ticket-workflow` (pack `qa`) สกิลนี้เพิ่มกติกาเรื่องอุปกรณ์ การอัด และการอัปโหลด
ดู [references/android-superapp.md](references/android-superapp.md)

## Usage

```
/android-superapp <ticket key หรือลิงก์การ์ด>
```

ต้องติดตั้ง pack `qa` ด้วย (ใช้ `testing-ticket-workflow` และ `references/` ของ pack นั้น)

## สกิลนี้ทำอะไรบ้าง

- ตรวจความพร้อมของเครื่อง: `adb`, emulator, และตัวช่วยใน `tools/superapp-test/` ผ่านเทสต์ของมันเอง
- ทำ intake ตาม `testing-ticket-workflow` Phase A พร้อมถามช่องเพิ่มของ SuperApp (AVD, บัญชี ไม่ใส่รหัสผ่าน, ปลายทางหลักฐาน, นโยบายไฟล์ซ้ำ, สไตล์คลิป)
- ทำแผนและรอยืนยัน — ไม่อัดอะไรก่อนผู้ใช้ยืนยัน
- รันทดสอบตามกติกาอุปกรณ์ → preflight → input ต้องห้าม → วิธีขับ → อัด/ตรวจคลิป → test data
- อัปโหลดคลิปทีละไฟล์ อ่านกลับชื่อ + ขนาดไฟล์เทียบกับไฟล์ในเครื่อง
- ร่าง Jira comment ให้ผู้ใช้โพสต์เอง

## Acceptance Criteria

- [ ] ทุก AC มีคลิปหนึ่งชุด และระบุว่าผลมาจากการวัดหรือจากแถบเฟรม
- [ ] ข้อที่ทำบนเครื่องนี้ไม่ได้ (คีย์บอร์ด, DOM) เป็น BLOCKED พร้อมเหตุผล ไม่ใช่ PASSED
- [ ] เปิดแถบเฟรมของทุกคลิปแล้วสะอาด จำนวนข้อมูลไม่เปลี่ยน คืนค่า device settings แล้ว ไม่มี `screenrecord` ค้าง
- [ ] ผลอ่านกลับจากปลายทางตรงทั้งชื่อและขนาดไฟล์ (ถ้าปลายทางไม่ใช่ `none`)
- [ ] สิ่งที่ดูเหมือน defect ถูกรายงานให้เจ้าของงานเท่านั้น ไม่ถูกเปิดโดยสกิลนี้

## Steps

### 1. ตรวจความพร้อม (วัด ไม่เดา)

| ตรวจ | วิธี | ถ้าไม่ผ่าน |
|---|---|---|
| มี `testing-ticket-workflow` | สกิลอยู่ในรายการ | หยุด แจ้งให้ติดตั้ง pack `qa` |
| `adb` ใน PATH | `adb version` | หยุด |
| emulator ทำงานอยู่ | `adb devices` เห็น `emulator-*` อย่างน้อยหนึ่งเครื่อง | ขอให้ผู้ใช้เปิด AVD — ไม่เปิดเครื่องที่ผู้ใช้ไม่ได้ระบุ |
| ตัวช่วยผ่านเทสต์ | `node tools/superapp-test/superapp_test.test.js` จบด้วย exit 0 | หยุด — ตัวช่วยที่ไม่ผ่านเทสต์คำตอบที่รู้ไม่ถูกเชื่อ |
| OCR / แถบเฟรม (macOS, ไม่บังคับ) | มีไบนารี `ocr` และ `frames` ที่คอมไพล์แล้ว | ไปต่อ แต่ระบุว่าข้อไหนจะเป็น BLOCKED |

### 2. Intake

ทำ `testing-ticket-workflow` Phase A และถามช่องเพิ่ม ([§1 ของกติกา](references/android-superapp.md#1-intake--extra-fields-ask-once-in-the-phase-a-message))
ในข้อความเดียวกัน: ชื่อ AVD, บัญชี (ไม่ใส่รหัสผ่าน), ปลายทางหลักฐาน (โฟลเดอร์ Drive หรือ `none`), นโยบายไฟล์ซ้ำ, สไตล์คลิป
ค่าจริง (package, host, โฟลเดอร์) มาจากผู้ใช้หรือ guide ของ workspace ตัวเอง — ห้ามเขียนลง repo

### 3. แผนและยืนยัน

ทำตาม Phase B–C ของ `testing-ticket-workflow` แผนระบุชื่อไฟล์คลิปรายข้อ (`{KEY}_AC_{nn}_{slug}.mp4`)
และ AC ที่จะเป็น BLOCKED บนเครื่องนี้ ไม่อัดอะไรก่อนผู้ใช้ยืนยัน

### 4. รัน

ใช้กติกาตามลำดับ: อุปกรณ์ (§2) → preflight (§3) → input ต้องห้าม (§4) → วิธีขับ (§5, §5b) → อัดและตรวจคลิป (§6) → test data (§7)
ใช้ตัวช่วยใน `tools/superapp-test/` กับทุกการตัดสินใจที่มันครอบคลุม แทนการคิดเอง

### 5. อัปโหลดและอ่านกลับ

§8: หนึ่งไฟล์ต่อหนึ่งการอัปโหลด อ่านกลับชื่อ + ขนาด byte เทียบไฟล์ในเครื่อง ไฟล์ซ้ำจัดการตามที่ intake ตัดสิน
(ไฟล์เก่าลงถังขยะ ไม่ลบถาวร) ข้ามขั้นนี้เมื่อปลายทางเป็น `none`

### 6. รายงาน

ปิดด้วย review gate (§10) และรายงานของ `testing-ticket-workflow` ถ้าผู้ใช้ขอแก้หลังส่ง ใช้ revision loop (§9)

## Do Not

- NEVER กดปุ่ม back ของแอป / `KEYCODE_BACK` หรือ `ESC` **เพราะ** ปิดมินิแอปทั้งตัวหรือฟอร์มโดยไม่มีคำเตือน ข้อมูลและ session หาย (บังคับด้วย `guard.js`)
- NEVER พิมพ์รหัสผ่านหรือ `input text` บนหน้า login **เพราะ** ผู้ใช้ล็อกอินเอง — เจอหน้า login ให้หยุด
- NEVER แตะเครื่องที่ busy หรือที่ intake ไม่ได้ระบุ **เพราะ** หนึ่งเครื่องมีผู้ขับได้คนเดียว
- NEVER ส่งคลิปที่ยังไม่เปิดตรวจ หรือบอกว่าผ่านจากหน้าจอที่แสดงข้อมูลโดยไม่ยืนยัน session ด้วย API **เพราะ** เคยมีหน้าเก่าแสดงข้อมูลทั้งที่ทุก request คืน 401
- NEVER เปิดบั๊กเอง **เพราะ** เจ้าของงานเป็นผู้ตัดสิน — รายงานให้ดูแล้วถามก่อน
- NEVER เขียน package name, host, id โฟลเดอร์ หรืออีเมลบัญชีจริงลง repo **เพราะ** ใช้ placeholder (`{APP_PKG}` `{WEB_HOST}` `{DESTINATION}` `{TEST_ACCOUNT}`) และเก็บค่าจริงนอก repo

## Next

| สถานะ | Next Step |
|-------|-----------|
| ทุก AC ได้ผล + คลิปส่งแล้ว | → ผู้ใช้โพสต์ Jira comment ที่ร่างไว้เอง |
| พบสิ่งที่ดูเหมือน defect | → รายงานให้เจ้าของงาน แล้วถามก่อนเปิดด้วย `/eng-qa-create-bug` |
| ต้องแก้ผลหลังส่งคลิป | → revision loop (§9) |
| แก้ ticket ที่ fix แล้ว | → `/eng-qa-retest-bug` |
