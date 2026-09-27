---
name: pm-prd
description: >
  Use when creating a Product Requirements Document (PRD) for a new feature.
  Triggered by /pm-prd or when routed from /flow with work type = Feature.
  Covers: problem statement, user stories, acceptance criteria, success metrics, user approval.
  Do NOT use for bug fixes, improvements, or planning phases.
---

# pm-prd — สร้าง PRD

ใช้เมื่อต้องการสร้าง Product Requirements Document สำหรับ feature ใหม่

## Usage

```
/pm-prd <feature description>
```

ตัวอย่าง:

```
/pm-prd feature: user สามารถ download ใบเสร็จย้อนหลัง 3 เดือน
/pm-prd สร้าง notification system สำหรับแจ้ง payment status
```

## สกิลนี้ทำอะไรบ้าง

- รับ feature idea จาก user
- เขียน problem statement + user stories
- เขียน acceptance criteria + success metrics
- ขอ user approve ก่อนส่งต่อ `/pm-plan`

## Acceptance Criteria

- [ ] มี problem statement ที่ชัดเจน
- [ ] มี user stories หรือ acceptance criteria ครบ
- [ ] ระบุ scope ว่า in / out of scope
- [ ] มี success metrics
- [ ] ผู้ใช้ approve แล้ว

## Steps

### 1. รับ input
- feature คืออะไร?
- user ที่ได้รับผลกระทบคือใคร?
- ปัญหาที่ต้องแก้คืออะไร?

ถามเฉพาะข้อที่ยังไม่มีคำตอบ ก่อนเริ่มร่าง PRD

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

present PRD ให้ผู้ใช้ review และ approve ก่อนส่งต่อไป `/pm-plan`

## Next

หลัง approve → `/pm-plan`
