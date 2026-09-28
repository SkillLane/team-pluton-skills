---
name: pm-issue
description: >
  Use when creating tickets/issues for engineers.
  Triggered by /pm-issue, after phase plan approval (Feature path),
  or directly from /flow with work type = Improvement.
  Each ticket is a Jira card with all 8 sections — Pending Item, Reference UI,
  Requirement Description, Key Feature, Precondition, Business Rules, Exceptional Case,
  Acceptance Criteria — plus type, priority and dependencies, and must fit in 1-2 days.
  Do NOT use for PRD writing (use /pm-prd) or phase planning (use /pm-plan).
---

# pm-issue — สร้าง Ticket / Issue

ใช้เมื่อต้องแตกงานออกเป็น ticket ที่ engineer รับไปทำได้ โดยแต่ละ ticket เขียนเป็น Jira card ครบทุก section
พร้อม copy เข้า Jira New Editor

## Usage

```
/pm-issue <งานที่ต้องแตก ticket หรือชื่อ feature>
```

ตัวอย่าง:

```
/pm-issue แตก ticket สำหรับ phase 1 ของ notification system
/pm-issue สร้าง improvement ticket: optimize dashboard query
```

## สกิลนี้ทำอะไรบ้าง

- รับ scope จาก phase plan, PRD (UC) หรือ improvement request แล้วถามข้อมูลที่ยังขาด
- แตกงานออกเป็น tickets ที่ทำได้ใน 1-2 วัน และเลือก Type (Story / Task) ต่อ ticket
- generate Jira card ครบทุก section พร้อม priority + dependencies
- cross-check กับ PRD เมื่อมี แล้ว present draft ให้ user review
- ขอ user approve แล้วบันทึกไฟล์ ก่อนส่งต่อ `/eng-code` หรือ `/eng-design`

---

## Project Configuration — กรอกก่อนใช้งานครั้งแรก

skill นี้เป็น template กลาง ไม่ผูกกับโปรเจกต์ใด แต่ละโปรเจกต์กำหนดค่าเหล่านี้
ใน `CLAUDE.md` ของโปรเจกต์ตัวเอง (หัวข้อ "PM Skill Configuration")

| Placeholder | ความหมาย |
|-------------|---------|
| `<CARD_OUTPUT_DIR>` | โฟลเดอร์เก็บ card ที่ approve แล้ว เช่น `jira-cards/` |
| `<STATUS_REFERENCE>` | เอกสารอ้างอิงสถานะของโปรเจกต์ (ถ้ามี) — ดู "Domain Status Reference" |

> ถ้าโปรเจกต์ยังไม่กำหนดค่าใด ให้ถามผู้ใช้ก่อนเริ่มเขียน อย่าเดา

## เลือก Story หรือ Task — ตรวจก่อนเสมอ

ก่อนเริ่มเขียนแต่ละ ticket ต้องตัดสินก่อนว่าเป็น **Story** หรือ **Task** แล้วใส่ใน field `Type` ของ card
(ใช้ template เดียวกันทั้งสองแบบ)

| เงื่อนไข | Type |
|---------|-----|
| function ใหม่ที่ยังไม่มีในระบบ | **Story** |
| improve ที่กระทบหลายหน้า / หลาย flow / เปลี่ยน behavior หลายจุด | **Story** |
| ปรับเพิ่มเติมเล็กน้อยจาก behavior เดิม **และ** AC ไม่เกิน 8 ข้อ | **Task** |

งาน bug ใช้ `/eng-qa-create-bug` ไม่ใช่สกิลนี้ · ถ้า ticket ใดมี AC เกิน 8 ข้อ หรือเกิน 1-2 วัน ให้แตกเป็นหลาย ticket แล้วระบุ Dependencies ระหว่างกัน

## Acceptance Criteria

- [ ] แต่ละ ticket ครบทุก 8 section ของ Jira card (Layout / Integration Requirement เป็นช่องเสริม ใส่ `N/A` ได้)
- [ ] ขนาด ticket เหมาะสม (ทำได้ใน 1-2 วัน)
- [ ] ระบุ Type, Priority และ Dependencies
- [ ] Requirement Description เขียนเป็น User Story **ภาษาอังกฤษ** (As a / I would like / so that)
- [ ] Acceptance Criteria มีอย่างน้อย 3 AC ครอบคลุม happy path + validation + edge case
- [ ] Business Rules ครอบคลุม validation, constraints, และ post-action behavior
- [ ] **EC และ AC ไม่มีรายการซ้ำกัน** — scenario เดียวกันปรากฏใน section เดียวเท่านั้น ถ้า EC ทั้งหมดซ้ำกับ AC ให้ระบุ `Exceptional Case: N/A`
- [ ] ถ้าโปรเจกต์มี `<STATUS_REFERENCE>` และ feature เกี่ยวกับสถานะ → ชื่อ status, label ปุ่ม, modal behavior ต้องตรงกับเอกสารนั้น
- [ ] output format เป็น plain text + แยก Acceptance Criteria เป็นตารางสำหรับ Jira New Editor
- [ ] ผู้ใช้ approve แล้ว

## Steps

### 1. รับ scope และถามข้อมูลเพิ่มเติม

รับ scope จาก phase plan, PRD (UC) หรือ improvement request แล้วถามสิ่งที่จำเป็น:

- **User Role** — ใครใช้ feature นี้? (เช่น Admin, Student, Teacher, Reviewer)
- **Platform / System** — อยู่ใน system ไหน?
- **Feature Type** — ประเภทของ feature? (Form / List / Dashboard / Report / Notification / Other)
- **Figma URL** — มี link design ไหม? (ใส่ N/A ถ้าไม่มี)
- **Context เพิ่มเติม** — มี precondition หรือ dependency ที่ต้องรู้ไหม?

> ถ้า user ให้ข้อมูลมาแล้วบางส่วน ถามเฉพาะส่วนที่ยังขาด อย่าถามซ้ำ
> ถ้า user แนบ PRD หรือเอกสาร Use Case มาแล้ว ให้อ่านและ generate card ได้เลย

### 2. ร่าง Ticket — Jira Card ครบทุก section

สร้าง card ตาม template ด้านล่าง โดยอนุมานข้อมูลจาก scope + context ที่ได้รับ

สร้าง card ตาม template ด้านล่าง โดยอนุมานข้อมูลจาก feature name + context ที่ได้รับ

**Output format: plain text** (รองรับ Jira New Editor — ไม่ใช้ wiki markup เช่น `{color}`, `{panel}`, `||header||`)

```
Type: Story | Task
Priority: P0 | P1 | P2
Estimate: <story points หรือ วัน>
Dependencies: <ticket อื่นที่ต้องเสร็จก่อน หรือ N/A>

Pending Item: N/A

Reference UI: <Figma URL หรือ N/A>

Requirement Description: as a <User Role>, I would like to <action> so that <benefit>.

Key Feature:
- <feature ย่อย 1 — UI component หรือ interaction หลัก>
- <feature ย่อย 2>
- <feature ย่อย N>

Precondition:
- <เงื่อนไขที่ต้องเป็นจริงก่อน user ทำ action นี้ได้>

Business Rules:
- <rule 1 — validation, constraint, หรือ behavior ของระบบ>
- <rule 2>
- <rule N>

Layout: N/A

Integration Requirement: N/A
```

**Exceptional Case :**

| No. | Description | Expected Result |
|-----|-------------|-----------------|
| EC_01 | <action หรือเงื่อนไขที่ trigger edge case> | <ผลลัพธ์ที่ระบบต้องแสดง/จัดการ> |
| EC_02 | <action หรือเงื่อนไขที่ trigger edge case> | <ผลลัพธ์ที่ระบบต้องแสดง/จัดการ> |
| EC_0N | <action หรือเงื่อนไขที่ trigger edge case> | <ผลลัพธ์ที่ระบบต้องแสดง/จัดการ> |

**Acceptance Criteria :**

| No. | Description | Expected Result |
|-----|-------------|-----------------|
| AC_01 | <action ที่ user ทำ> | <ผลลัพธ์ที่ระบบต้องแสดง> |
| AC_02 | <action ที่ user ทำ> | <ผลลัพธ์ที่ระบบต้องแสดง> |
| AC_0N | <action ที่ user ทำ> | <ผลลัพธ์ที่ระบบต้องแสดง> |

**แนวทาง generate แต่ละ section — แบ่งหน้าที่ให้ชัดเจน ไม่ซ้ำกัน:**

| Section | เก็บอะไร | ไม่ต้องเก็บอะไร |
|---------|---------|----------------|
| Key Feature | UI component, ปุ่ม, ฟีเจอร์ที่ user เห็นและใช้งาน — ระบุเป็น **noun/feature** ไม่ใช้ลูกศร (→) และไม่เขียนเป็น flow หรือ sequence | Logic, constraint, permission rule ของระบบ, การเชื่อมโยงระหว่างหน้า |
| Precondition | Login state, role ที่ต้องมีก่อนเข้า flow | Permission logic, Business Rule, behavior ของระบบ |
| Business Rules | Logic ทั้งหมด — status → behavior, permission, transition | สิ่งที่บอกไปแล้วใน Key Feature หรือ Precondition |
| Exceptional Case | Error / boundary ที่ระบบต้องรับมือ **เท่านั้น** และไม่ใช่ happy path | Behavior ปกติที่ BR บอกแล้ว, scenario ที่ซ้ำกับ AC |
| Acceptance Criteria | Happy path + validation ที่ QA ทดสอบได้จริง | กรณีที่ซ้ำกับ EC แล้ว |

> **หลักสำคัญ:** ถ้าข้อมูลชิ้นเดียวกันปรากฏใน 2 section → เลือกเก็บใน section ที่เหมาะที่สุดแค่ที่เดียว

**Anti-overlap Checklist — ตรวจ 4 จุดนี้ก่อน output ทุกครั้ง:**

| จุดที่มักซ้ำ | Rule |
|------------|------|
| **Permission logic** (เช่น Guest ใช้ action บางอย่างไม่ได้) | → เก็บใน **BR เท่านั้น** ไม่ใส่ Key Feature หรือ Precondition |
| **Status → ข้อความ/behavior** | → เก็บใน **BR เท่านั้น** เป็น sub-bullet ใต้ main bullet — EC ไม่ list ซ้ำ |
| **Access block** (เช่น status หนึ่ง → 403) | → เก็บใน **BR + EC** ไม่พูดถึงใน Key Feature หรือ Precondition |
| **EC ≈ AC** (scenario เดียวกัน expected behavior) | → เก็บใน **AC เท่านั้น** ลบออกจาก EC |

**Business Rules — Format ที่ถูกต้อง (bullet + sub-bullet):**

ใช้ bullet list ธรรมดา ไม่ต้องแยกเป็น BR#1, BR#2 และถ้า rule มี sub-case (เช่น status หลายตัว)
ให้ใช้ sub-bullet เยื้องเข้าไป

**ข้อห้ามใน Business Rules:**
- ❌ ไม่ระบุรายละเอียด modal — ไม่เขียนว่า "แสดง modal พร้อมข้อความ..." หรือ "modal มีปุ่ม..."
  ระบุแค่ว่า "ต้องยืนยันก่อนดำเนินการ"
- ❌ ไม่ใช้ภาษาที่ซับซ้อนโดยไม่จำเป็น — ใช้คำที่เข้าใจง่ายและตรงไปตรงมา

> ตัวอย่างด้านล่างใช้ชื่อสถานะสมมติเพื่อแสดง **รูปแบบการเขียน** เท่านั้น
> ชื่อสถานะจริงให้ยึดตาม `<STATUS_REFERENCE>` ของโปรเจกต์

```
Business Rules:
- หน้ารายการหลักแสดงเฉพาะ <PUBLISHED_STATE> — ผู้ใช้เข้า Detail จากที่นี่ได้เฉพาะ state นี้
- URL ตรง (Direct URL) → เข้าถึงได้ทุก status ยกเว้น <PRIVATE_STATE>
- <PRIVATE_STATE> → ระบบ return 403 Forbidden ทุก role รวมถึงเจ้าของ
- ทุก status ที่ไม่ใช่ <PUBLISHED_STATE> → แสดง Detail page พร้อมข้อความประจำ status นั้น
  - <STATE_A> → <ข้อความ A>
  - <STATE_B> → <ข้อความ B>
- Guest (ไม่ Login): ดู Detail ได้เฉพาะ <PUBLISHED_STATE> — action ที่ต้อง login ถูก disable
- ผู้ใช้ที่ Login: action ทั้งหมดใช้งานได้ปกติ
- เจ้าของเนื้อหา: ดู Detail ได้ทุก status ยกเว้น <PRIVATE_STATE>
```

**Precondition — เขียนแค่ 3 อย่างนี้:**
- Login state ของแต่ละ role (Login แล้ว / ไม่ต้อง Login)
- Role ที่เกี่ยวข้อง
- Entry point ที่เข้ามายัง feature นี้ได้

> ห้ามใส่ permission logic หรือ behavior ของระบบลงใน Precondition — ให้เก็บใน BR

**EC — เขียนเฉพาะ 2 ประเภทนี้:**
1. **Hard block** ที่ระบบต้องคืน error
2. **Direct URL access to restricted status** — เข้า URL ตรงของ content ที่ไม่ได้เผยแพร่

> Expected Result ใน EC ต้องระบุข้อความจริงตาม status เสมอ ห้ามเขียนแค่ "แสดงข้อความตาม status"
> ข้อความประจำแต่ละ status ดูจาก `<STATUS_REFERENCE>` ของโปรเจกต์

**กฎ EC vs AC — ตรวจก่อน output ทุกครั้ง:**

ก่อน output ทุกครั้ง ต้องตรวจสอบ EC กับ AC ทีละคู่:

| EC นี้ควรอยู่ที่ไหน? | เกณฑ์ตัดสิน |
|---------------------|------------|
| **เก็บใน EC** | เป็น error / boundary / system ต้องรับมือ และ AC ยังไม่ครอบคลุม |
| **ย้ายไป AC** | QA ทดสอบได้จริง เป็น expected behavior ปกติ |
| **ลบออก** | ซ้ำกับ AC ทุกประการ — scenario เดียวกัน ผลลัพธ์เดียวกัน |

> ถ้า EC ทั้งหมดซ้ำกับ AC → ระบุ `Exceptional Case: N/A` แทน

**Pattern สำหรับปุ่มที่เปลี่ยนตาม state ของผู้ใช้:**

ถ้าปุ่มดำเนินการหลักเปลี่ยนข้อความตามสถานะของผู้ใช้ (เช่น ยังไม่เริ่ม / กำลังทำ / ทำเสร็จแล้ว)
ให้ทำตาราง mapping `สถานะ → ชื่อปุ่ม` ไว้ที่เดียว แล้วใช้ชื่อปุ่มชุดนั้นให้สอดคล้องกัน
ทั้งใน Key Feature, Business Rules, EC และ AC

> ชื่อปุ่มจริงเป็น project-specific — กำหนดใน `<STATUS_REFERENCE>` หรือถาม user

**Pattern สำหรับ Upload / File flow:**

| กรณี | วิธีเขียน |
|------|----------|
| File type validation — ไฟล์ต่าง type มี error message ต่างกัน | แยก AC ตาม type |
| File size validation — ไฟล์ต่าง type แต่ error message เหมือนกัน | ยุบเป็น AC เดียว |
| Thumbnail validation (size + type) | แยก 2 AC: เกิน size limit / ผิด type |
| Auto-generate ถ้าไม่ใส่ (เช่น Thumbnail) | ไม่ต้องมี AC — BR ระบุ behavior ครอบแล้ว |
| Accept Consent modal | KF: ระบุ UI component, BR: logic การยืนยันก่อนส่ง, EC: ปิด/ยกเลิก modal โดยไม่ยืนยัน |
| ปุ่ม Disable vs แสดง warning | ต้องเลือกอย่างเดียว — ถ้า BR บอก disable แต่ AC บอก warning ขัดแย้งกัน ต้อง confirm ก่อน generate |
| Network drop / Resume Upload | KF: ระบุ UI feature, EC: behavior เมื่อเครือข่ายหลุด — ไม่ต้องมี BR ซ้ำ |
| Audit Log (backend-only) | ระบุใน BR เท่านั้น — ไม่ต้องมี AC (mark "Integration TC — out-of-scope FE manual") |
| Metadata required/optional | ระบุใน BR ว่า field ไหน require/optional — KF ใส่ "(ไม่บังคับ)" ต่อท้ายชื่อ field ที่ optional |

**Domain Status Reference (สำหรับโปรเจกต์ที่มี status lifecycle):**

ถ้าโปรเจกต์กำหนด `<STATUS_REFERENCE>` ไว้ และ feature เกี่ยวกับสถานะของ entity
ให้อ่านเอกสารนั้นก่อน generate เพื่อให้ข้อมูลต่อไปนี้ถูกต้องและ consistent:

| สิ่งที่ต้อง sync กับ `<STATUS_REFERENCE>` |
|------------------------------------------|
| ชื่อ Status (ต้องตรงทั้ง EN และ label ภาษาท้องถิ่น) |
| Status transition flow — สถานะปลายทางของแต่ละ action |
| Label ปุ่มของแต่ละ transition |
| Modal behavior — action ใดต้องยืนยันก่อน |
| เงื่อนไขการลบ — status ใดลบได้/ไม่ได้ |

> ถ้าโปรเจกต์ไม่มีเอกสารนี้ ให้ถาม user แล้วสรุปเป็นตาราง mapping ใน card แทน
> **ห้ามแต่งชื่อ status หรือ label ขึ้นเอง**

**Expected Result ใน EC/AC ให้กระชับ อ่านง่าย:**
- ❌ "ระบบแสดง warning modal พร้อมข้อความว่าผู้ใช้ที่ลงทะเบียนแล้วจะเข้าใช้งานไม่ได้ชั่วคราวและมีปุ่มยืนยัน"
- ✅ "แสดง warning modal ระบุผลกระทบก่อนยืนยัน"


### 3. Review กับ PRD ก่อน Present

**ทุกครั้งก่อน present draft ให้ user — ถ้ามี PRD ที่เกี่ยวข้อง ต้อง cross-check ก่อนเสมอ**

ถ้า user แนบ PRD มา หรือระบุ Epic/UC ที่เกี่ยวข้อง ให้อ่าน PRD แล้วตรวจสอบ:

| จุดที่ต้อง cross-check | สิ่งที่ตรวจ |
|----------------------|------------|
| Business Rules | BR ใน card ตรงกับ PRD ไหม มีข้อไหนขาดหรือขัดแย้ง |
| Precondition | เงื่อนไขก่อน action ตรงกับ PRD ไหม |
| Status / Flow | Status transition ใน card ตรงกับ Business Flow ใน PRD ไหม |
| EC / AC | มี scenario ใน PRD ที่ card ยังไม่ครอบคลุมไหม |
| Actor | Role ที่ระบุใน card ตรงกับ Actor ใน PRD ไหม |

**Output ของการ review — แสดงก่อน present draft เสมอ:**

```
## PRD Cross-check

✅ ตรงกัน: <สรุปสิ่งที่ตรงกัน>

⚠️ พบความไม่ตรง:
| # | Section | ใน Card | ใน PRD | การตัดสินใจ |
|---|---------|--------|--------|------------|
| 1 | BR#X | <ข้อความใน card> | <ข้อความใน PRD> | ใช้ PRD / รอ confirm |

📋 สิ่งที่เพิ่มจาก PRD:
- <BR / EC / AC ที่ PRD มีแต่ card ยังขาด>
```

> ถ้าไม่มี PRD แนบมา:
> - เส้นทาง Feature (มาจาก `/pm-plan`) → ระบุใน output ว่า "ไม่มี PRD อ้างอิง — กรุณาแนบ PRD เพื่อ cross-check" แล้วรอ user
> - เส้นทาง Improvement (มาจาก `/flow` ตรง ไม่มี PRD) → ระบุใน output ว่า "Improvement — ไม่มี PRD อ้างอิง" แล้วทำต่อได้

### 4. Present Draft และรับ Feedback

แสดง card ให้ user review พร้อมถามว่า:
- มี section ไหนต้องปรับ?
- มี Business Rule หรือ AC ที่ขาดหายไปไหม?
- ต้องการเพิ่ม Integration Requirement หรือ Layout ไหม?

รับ feedback และปรับแก้จนกว่า user จะ approve

### 5. Output สุดท้าย + บันทึกไฟล์

**5.1 แสดง card ครบทุก section**
- **Exceptional Case :** และ **Acceptance Criteria :** แสดงเป็น heading ตัวหนา ตามด้วย
  Markdown table 3 คอลัมน์ (No. / Description / Expected Result) ทันที
- ไม่มี bullet list นำหน้า EC/AC ไม่มีเส้นคั่น `---` ระหว่างหัวข้อ
- แนบคำแนะนำท้าย card:
  > "สำหรับ Jira New Editor: คลิก `+` ใน toolbar → เลือก Table → สร้าง 3 คอลัมน์
  > (No. / Description / Expected Result) แล้ว copy ข้อมูลแต่ละ cell ลงไป"

**5.2 บันทึกไฟล์ .txt อัตโนมัติ**

หลัง user approve แล้ว ให้บันทึก card เป็นไฟล์ .txt ทันที:

- **Path:** `<CARD_OUTPUT_DIR>/<JIRA_ID>_<feature-name>.txt`
  - ถ้าไม่รู้ JIRA_ID → ใช้ `DRAFT_<feature-name>.txt`
  - ถ้าโฟลเดอร์ยังไม่มี → สร้างโฟลเดอร์ก่อน
- **เนื้อหาในไฟล์:** card ทั้งหมดตามที่ approve รวม PRD cross-check result ไว้ด้านบน
- **Format หัวไฟล์:**
  ```
  Generated: <วันที่วันนี้>
  Jira ID: <JIRA_ID หรือ DRAFT>
  PRD Reference: <ชื่อ PRD ที่ใช้ cross-check หรือ N/A>
  ---
  <card content>
  ```
- แจ้ง user ว่าบันทึกไฟล์ที่ไหน

## Do Not

- NEVER ข้ามขั้นตอนการถามข้อมูล **เพราะ** card ที่ generate โดยไม่รู้ role หรือ platform จะไม่ตรงบริบท — ยกเว้นมี PRD/Use Case แนบมาแล้ว
- NEVER เขียน Requirement Description เป็นภาษาอื่นหรือรูปแบบอื่น **เพราะ** ต้องเป็น User Story ภาษาอังกฤษ (As a / I would like / so that) ตาม standard ของทีม
- NEVER ใช้ Jira wiki markup (`{color}`, `{panel}`, `||header||`) ใน output **เพราะ** Jira New Editor ไม่ render และจะแสดงเป็น raw text
- NEVER ซ้ำเนื้อหาระหว่าง section **เพราะ** ทำให้ card อ่านยากและ maintain ยาก — เลือกเก็บใน section ที่เหมาะที่สุดแค่ที่เดียว
- NEVER เขียน EC ที่ซ้ำกับ AC **เพราะ** scenario เดียวกันต้องปรากฏใน section เดียวเท่านั้น — ให้ลบออกหรือย้ายไป AC แล้ว set `Exceptional Case: N/A` ถ้าไม่มี EC จริง
- NEVER ใช้ชื่อ Status, label ปุ่ม หรือ modal behavior ที่ขัดกับ `<STATUS_REFERENCE>` **เพราะ** จะทำให้ engineer implement ผิดและ QA ทดสอบผิด spec
- NEVER แต่งชื่อ status หรือ transition ขึ้นเอง **เพราะ** สถานะเป็น domain fact ของโปรเจกต์ ต้องมาจากเอกสารอ้างอิงหรือ user เท่านั้น
- NEVER เขียน Expected Result ยาวเกินไป **เพราะ** อ่านยากใน Jira table — ให้กระชับและชัดเจน
- NEVER ใช้ลูกศร (→) หรือเขียน Key Feature เป็น flow/sequence **เพราะ** Key Feature ควรระบุ feature/component ที่มีอยู่บนหน้า ไม่ใช่ขั้นตอน
- NEVER ระบุรายละเอียด modal ใน Business Rules **เพราะ** engineer รู้ว่า modal ทำอะไร — ระบุแค่ว่า action ใดต้องยืนยันก่อน
- NEVER ออก card ทันทีโดยไม่ให้ user review **เพราะ** card ที่ผิดจะสร้าง confusion ให้ engineer
- NEVER ข้าม PRD cross-check (Step 3) เมื่อมี PRD **เพราะ** card ที่ไม่ตรง PRD จะทำให้ engineer implement ผิด spec — ถ้าไม่มี PRD ต้องแจ้ง user ก่อนเสมอ (ยกเว้นเส้นทาง Improvement ที่ระบุใน output ว่าไม่มี PRD)

## Next

หลัง approve → ส่งต่อให้ `/eng-code` หรือ `/eng-design` (กรณี feature ใหญ่) · feature ใหญ่ที่ยังไม่แบ่ง phase → `/pm-plan`

เกณฑ์ตัดสิน scope ต่อ ticket:

| Scope | เกณฑ์ | Next Step |
|-------|-------|-----------|
| ใหญ่ | แก้ ≥ 3 ไฟล์ **หรือ** มี API endpoint ใหม่ **หรือ** เปลี่ยน schema/data model | → `/eng-design` |
| เล็ก | แก้ < 3 ไฟล์, ไม่มี API ใหม่, ไม่เปลี่ยน schema | → `/eng-code` |
