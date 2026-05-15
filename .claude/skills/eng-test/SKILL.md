# eng-test — Test Case Management & Execution

ใช้สำหรับจัดการ test cases (สร้าง / แก้ไข / ลบ) และรัน test suite ครอบคลุมทุก test type ใน flow

## เกณฑ์ผ่าน

- [ ] test cases สอดคล้องกับ code changes ล่าสุด (เพิ่ม/แก้/ลบตามที่เหมาะสม)
- [ ] test cases ผ่าน review จากผู้ใช้ (ถ้ามีการเปลี่ยนแปลง)
- [ ] test suite รันผ่านทั้งหมด
- [ ] ไม่มี test ที่ถูก skip โดยไม่มีเหตุผล

## Test Types

| Type | Test Cases File | เมื่อไหร่ | ทำอะไร |
|------|-----------------|----------|--------|
| `unit` | `test-cases/unit.md` | หลัง coding, ก่อน review | ตรวจ function/module level |
| `integration` | `test-cases/integration.md` | หลัง deploy staging | ตรวจ API/service interaction |
| `security` | `test-cases/security.md` | หลัง integration ผ่าน | ตรวจ OWASP top 10 |
| `perf` | `test-cases/perf.md` | หลัง security ผ่าน | ตรวจ response time, load |
| `e2e` | `test-cases/e2e.md` | หลัง perf ผ่าน | ตรวจ user flow end-to-end |
| `sanity` | `test-cases/sanity-prod.md` | หลัง deploy prod | ตรวจ critical paths บน prod |

## ขั้นตอน

### 1. รับ test type และ context

ระบุว่ากำลังรัน test type ไหน และ code changes ที่เกี่ยวข้องคืออะไร

### 2. อ่าน test cases ที่มีอยู่

อ่านไฟล์ test cases ของ type ที่ระบุ (เช่น `test-cases/unit.md`) และ code ที่เปลี่ยนแปลง

### 3. จัดการ test cases

ตรวจว่า test cases ยังครอบคลุม code changes หรือไม่:

- **สร้างใหม่** — ถ้ามี feature/behavior ใหม่ที่ยังไม่มี test cover
- **แก้ไข** — ถ้า behavior เปลี่ยน ทำให้ test เดิมไม่ตรง
- **ลบ** — ถ้า feature ถูกลบ ไม่มี code ให้ test แล้ว

### 4. review กับผู้ใช้

ถ้ามีการเปลี่ยนแปลง test cases → present ให้ผู้ใช้ review ก่อนรัน:

```markdown
## Test Cases Update

### เพิ่มใหม่
- <test case ใหม่ 1>: <อธิบายว่าทดสอบอะไร>

### แก้ไข
- <test case เดิม>: <อธิบายว่าเปลี่ยนอะไร เพราะอะไร>

### ลบ
- <test case ที่ลบ>: <อธิบายว่าลบเพราะอะไร>
```

### 5. รัน test suite

รัน test ตาม project test runner (ดูใน CLAUDE.md ของ project)

### 6. จัดการผลลัพธ์

**ผ่านทั้งหมด:**
- รายงานผล → ไป step ถัดไปตาม flow

**ไม่ผ่าน:**
- ระบุ test ที่ fail + error message
- วิเคราะห์ root cause:
  - ถ้า code ผิด → route กลับ `/eng-code` พร้อมระบุจุดที่ต้องแก้
  - ถ้า test case ผิด (test เขียนไม่ตรง behavior) → แก้ test case แล้วรันใหม่

## สิ่งที่ห้ามทำ

- ❌ skip test ที่ fail โดยไม่มีเหตุผล
- ❌ comment out test แทนที่จะแก้
- ❌ ปรับ threshold / assertion ให้หลวมขึ้นเพื่อให้ผ่าน
- ❌ mark test เป็น `xfail` / `skip` เพื่อหนีปัญหา

## ถัดไป

- **unit** ผ่าน → `/eng-review`
- **integration** ผ่าน → `/eng-security` (ใน deploy pipeline)
- **security** ผ่าน → `/eng-test perf`
- **perf** ผ่าน → `/eng-test e2e`
- **e2e** ผ่าน → ถามผู้ใช้ "deploy prod?"
- **sanity** ผ่าน → post-deploy monitoring → ✅ done
