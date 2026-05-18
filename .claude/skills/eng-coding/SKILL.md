# eng-coding — Coding

ใช้สำหรับเขียนหรือแก้ code ตาม ticket / acceptance criteria

## Acceptance Criteria

- [ ] code ทำงานตาม acceptance criteria ครบ
- [ ] ไม่มี regression บน feature เดิม
- [ ] ผ่าน lint และ type check
- [ ] unit test cases อัปเดตแล้ว (เพิ่ม / แก้ / ลบตามที่เหมาะสม)

## Steps

### 1. อ่าน ticket และ context

- อ่าน acceptance criteria
- อ่าน code ที่เกี่ยวข้องใน repo
- ระบุ files ที่ต้องแก้

### 2. วางแผน implementation

เสนอ approach พร้อม trade-off และรอ approve ก่อน (ถ้างานใหม่หรือ non-trivial)

### 3. ลงมือ code

- แก้ทีละ concern ชัดเจน ไม่ปนหลายเรื่องใน commit เดียว
- ห้าม comment out code ทิ้งไว้
- ห้ามใช้ `any`, `// @ts-ignore`, `eslint-disable` โดยไม่มีเหตุผล
- ห้าม hardcode ค่าที่ควรอยู่ใน config / env

### 4. Self-review ก่อนส่ง

- อ่านทบทวน diff ทั้งหมด
- ตรวจ edge cases
- ตรวจว่าไม่ทำของเดิมมีปัญหา

## Next

หลังผ่าน → จัดการ unit test cases → `/test-cases/unit.md`
