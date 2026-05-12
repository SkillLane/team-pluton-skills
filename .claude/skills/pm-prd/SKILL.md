# pm-prd — สร้าง PRD

ใช้เมื่อต้องการสร้าง Product Requirements Document สำหรับ feature ใหม่

## เกณฑ์ผ่าน

- [ ] มี problem statement ที่ชัดเจน
- [ ] มี user stories หรือ acceptance criteria ครบ
- [ ] ระบุ scope ว่า in / out of scope
- [ ] มี success metrics
- [ ] ผู้ใช้ approve แล้ว

## ขั้นตอน

### 1. รับ input
- feature คืออะไร?
- user ที่ได้รับผลกระทบคือใคร?
- ปัญหาที่ต้องแก้คืออะไร?

### 2. ร่าง PRD

```markdown
## Problem Statement
<อธิบายปัญหาที่ต้องแก้>

## Goals
- <goal 1>
- <goal 2>

## Non-Goals
- <สิ่งที่ไม่ทำใน scope นี้>

## User Stories
- As a <user>, I want <action> so that <benefit>

## Acceptance Criteria
- [ ] <criterion 1>
- [ ] <criterion 2>

## Success Metrics
- <metric 1>
- <metric 2>
```

### 3. คอนเฟิร์มกับผู้ใช้

present PRD ให้ผู้ใช้ review และ approve ก่อนส่งต่อไป `/pm:plan-phase`

## ถัดไป

หลัง approve → `/pm:plan-phase`
