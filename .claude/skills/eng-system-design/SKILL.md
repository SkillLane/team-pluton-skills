---
name: eng-system-design
description: >
  Use when designing system architecture before coding — required for large scope
  (≥3 files changed, new API endpoint, or schema/data model change).
  Triggered by /eng-design or when routed from /pm-issue with large scope.
  Covers: component diagram, API contract, data model, edge cases, trade-offs, user approval.
  Do NOT use for small-scope work (<3 files, no new API, no schema change) — go directly to /eng-code.
---

# eng-system-design — System Design

ใช้สำหรับ feature ใหญ่ที่ต้องออกแบบ architecture ก่อนลงมือ code

## สกิลนี้ทำอะไรบ้าง

- ตรวจสอบว่า scope ต้องออกแบบ architecture ก่อนหรือไม่
- ร่าง component diagram + data flow
- ออกแบบ API contract + data model
- ระบุ edge cases, trade-offs, failure scenarios
- ขอ user approve ก่อนส่งต่อ `/eng-code`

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

หลัง approve → `/eng-code`
