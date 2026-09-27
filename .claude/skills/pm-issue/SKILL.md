---
name: pm-issue
description: >
  Use when creating tickets/issues for engineers.
  Triggered by /pm-issue, after phase plan approval (Feature path),
  or directly from /flow with work type = Improvement.
  Each ticket must have acceptance criteria and fit in 1-2 days.
  Do NOT use for PRD writing (use /pm-prd) or phase planning (use /pm-plan).
---

# pm-issue — สร้าง Ticket / Issue

ใช้เมื่อต้องแตกงานออกเป็น ticket ที่ engineer รับไปทำได้

## Usage

```
/pm-issue <งานที่ต้องแตก ticket>
```

ตัวอย่าง:

```
/pm-issue แตก ticket สำหรับ phase 1 ของ notification system
/pm-issue สร้าง improvement ticket: optimize dashboard query
```

## สกิลนี้ทำอะไรบ้าง

- รับ scope จาก phase plan หรือ improvement request
- แตกงานออกเป็น tickets ที่ทำได้ใน 1-2 วัน
- เขียน acceptance criteria + priority + dependencies ต่อ ticket
- ขอ user approve ก่อนส่งต่อ `/eng-code` หรือ `/eng-design`

## Acceptance Criteria

- [ ] แต่ละ ticket มี acceptance criteria ชัดเจน
- [ ] ขนาด ticket เหมาะสม (ทำได้ใน 1-2 วัน)
- [ ] ระบุ priority และ dependencies
- [ ] ผู้ใช้ approve แล้ว

## Steps

### 1. รับ scope

รับจาก phase plan หรือ improvement request

### 2. ร่าง Ticket

```markdown
## [TICKET-XXX] <ชื่องาน>

**Type:** Feature | Bug | Improvement | Chore
**Priority:** P0 | P1 | P2
**Estimate:** <story points หรือ วัน>

### Context
<ทำไมถึงต้องทำ ticket นี้>

### Acceptance Criteria
- [ ] <criterion 1>
- [ ] <criterion 2>

### Technical Notes
<hints สำหรับ engineer>

### Dependencies
- <ticket อื่นที่ต้องเสร็จก่อน>
```

### 3. คอนเฟิร์มกับผู้ใช้

present tickets ให้ review scope และ priority ก่อน approve

## Next

หลัง approve → ส่งต่อให้ `/eng-code` หรือ `/eng-design` (กรณี feature ใหญ่)

เกณฑ์ตัดสิน scope ต่อ ticket:

| Scope | เกณฑ์ | Next Step |
|-------|-------|-----------|
| ใหญ่ | แก้ ≥ 3 ไฟล์ **หรือ** มี API endpoint ใหม่ **หรือ** เปลี่ยน schema/data model | → `/eng-design` |
| เล็ก | แก้ < 3 ไฟล์, ไม่มี API ใหม่, ไม่เปลี่ยน schema | → `/eng-code` |
