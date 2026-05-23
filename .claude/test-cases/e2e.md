# E2E Test Cases

test cases ระดับ end-to-end — ทดสอบ user flows จริงผ่าน browser บน staging

## Quality Criteria

- [ ] ครอบคลุม critical user journeys ทั้งหมด
- [ ] ทดสอบ happy path และ common error paths
- [ ] รันบน staging environment จริง
- [ ] ไม่ flaky (ผ่านสม่ำเสมอ ไม่ขึ้นกับ timing)

## Sample Patterns (ลบแล้วแทนที่ด้วย test cases จริงของ project)

### [Login → Dashboard — ตัวอย่าง]

| # | Step | Action | Expected | Priority |
|---|------|--------|----------|----------|
| 1 | เปิดหน้า login | navigate ไป /login | เห็น form email + password | 0 |
| 2 | กรอก credential ผิด | email=`<test-email>`, password=WRONG | เห็น error message, ยังอยู่หน้า login | 0 |
| 3 | กรอก credential ถูก | email=`<test-email>`, password=`<test-password>` | redirect ไป /dashboard | 0 |
| 4 | เห็น dashboard | — | header, เมนู, content โหลดครบ | 0 |

**Pass Criteria:** user เห็น dashboard พร้อม content หลัง login สำเร็จ

### [CRUD Item — ตัวอย่าง]

| # | Step | Action | Expected | Priority |
|---|------|--------|----------|----------|
| 1 | เปิดหน้า list | navigate ไป /<resources> | เห็นรายการ items (หรือ empty state) | 0 |
| 2 | กดสร้างใหม่ | กดปุ่ม "สร้าง" / "เพิ่ม" | เห็น form สร้าง item | 0 |
| 3 | กรอกข้อมูลครบแล้ว submit | กรอกทุก required field แล้วกด submit | เห็น success message, item ใหม่อยู่ใน list | 0 |
| 4 | แก้ไข item | กดแก้ไข item ที่เพิ่งสร้าง → เปลี่ยนค่า → save | เห็นค่าที่อัปเดตใน list | 1 |
| 5 | ลบ item | กดลบ item → confirm | item หายจาก list | 1 |

**Pass Criteria:** สร้าง / อ่าน / แก้ / ลบ item ได้ครบจบ flow

### [Search → View Detail — ตัวอย่าง]

| # | Step | Action | Expected | Priority |
|---|------|--------|----------|----------|
| 1 | เปิดหน้า search | navigate ไป /<resources> | เห็น search bar | 1 |
| 2 | ค้นหาด้วย keyword ที่มีผล | พิมพ์ keyword ใน search bar | เห็นผลลัพธ์ที่ตรงกับ keyword | 1 |
| 3 | ค้นหาด้วย keyword ที่ไม่มีผล | พิมพ์ keyword ที่ไม่มีข้อมูล | เห็น empty state / "ไม่พบผลลัพธ์" | 2 |
| 4 | กดดู detail | กดที่ item ในผลลัพธ์ | เห็นหน้า detail ของ item นั้น | 1 |

**Pass Criteria:** ค้นหาและเปิดดู detail ได้สำเร็จ

### [Error Recovery — ตัวอย่าง]

| # | Step | Action | Expected | Priority |
|---|------|--------|----------|----------|
| 1 | เปิด form สร้าง item | navigate ไป /<resources>/new | เห็น form | 1 |
| 2 | กรอกข้อมูลไม่ครบแล้ว submit | กรอกเฉพาะบาง field แล้วกด submit | เห็น validation error ที่ field ที่ขาด | 1 |
| 3 | แก้ข้อมูลให้ครบแล้ว submit อีกครั้ง | กรอก field ที่ขาดแล้วกด submit | สร้างสำเร็จ, ข้อมูลที่กรอกก่อนหน้าไม่หาย | 1 |

**Pass Criteria:** user แก้ไข validation error แล้ว submit ใหม่ได้โดยไม่ต้องกรอกใหม่ทั้งหมด

### [Form Validation UX — ตัวอย่าง]

| # | Step | Action | Expected | Priority |
|---|------|--------|----------|----------|
| 1 | กรอก email ผิด format | พิมพ์ "abc" ใน field email แล้ว blur | เห็น inline error ที่ field นั้น | 2 |
| 2 | กรอก email ถูก format | แก้เป็น "user@example.com" | error หายไป | 2 |
| 3 | required field ว่าง | ไม่กรอก required field แล้ว submit | focus ไปที่ field แรกที่ว่าง พร้อม error message | 1 |
| 4 | submit สำเร็จหลังแก้ error | กรอกครบทุก field ถูกต้องแล้ว submit | สำเร็จ, ไม่มี error ค้าง | 1 |

**Pass Criteria:** validation errors แสดงชัดเจน หายเมื่อแก้ไข และไม่ block submit เมื่อ input ถูกต้อง

> **หมายเหตุ:** ตัวอย่างข้างต้นเป็น sample pattern — แทนที่ด้วย user journey จริงของ project

## How to Run

```bash
# TODO: กรอก command สำหรับ project นี้
# เช่น: pnpm playwright test --project=chromium
```

## Environment

- Target: staging
- Browser: <!-- TODO: chromium / firefox / webkit -->
- Base URL: <!-- TODO: staging URL -->
