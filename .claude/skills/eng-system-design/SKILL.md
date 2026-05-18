# eng-system-design — System Design

ใช้สำหรับ feature ใหญ่ที่ต้องออกแบบ architecture ก่อนลงมือ code

## Acceptance Criteria

- [ ] มี component diagram หรือ sequence diagram
- [ ] ระบุ API contract ที่สำคัญ
- [ ] ระบุ data model changes (ถ้ามี)
- [ ] ระบุ edge cases และ failure scenarios
- [ ] ผู้ใช้ approve แล้ว

## Steps

### 1. ทำความเข้าใจ requirements

อ่าน PRD และ tickets ที่เกี่ยวข้อง ระบุ:
- ส่วนที่ซับซ้อนหรือ unclear
- dependencies กับ system อื่น
- constraints (performance, security, scale)

### 2. ร่าง Design

```markdown
## Overview
<อธิบาย approach โดยรวม>

## Components
<diagram หรือ list ของ component ที่เกี่ยวข้อง>

## API Contract
<endpoint, request/response schema สำคัญ>

## Data Model
<schema changes หรือ new models>

## Sequence / Flow
<step-by-step flow หลัก>

## Edge Cases & Error Handling
<กรณีพิเศษและวิธีจัดการ>

## Trade-offs
<ทางเลือกที่พิจารณาและเหตุผลที่เลือกทางนี้>
```

### 3. คอนเฟิร์มกับผู้ใช้

present design ให้ review ก่อน approve

## Next

หลัง approve → `/eng:coding`
