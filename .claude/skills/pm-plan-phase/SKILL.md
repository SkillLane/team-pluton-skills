# pm-plan-phase — วางแผน Phase

ใช้เมื่อต้องการแตก PRD ออกเป็น phase และ milestone ที่ทำได้จริง

## Acceptance Criteria

- [ ] แต่ละ phase มีขอบเขตชัดเจน
- [ ] มี milestone และ timeline (ประมาณ)
- [ ] แต่ละ phase ส่ง value ได้ด้วยตัวเอง (shippable)
- [ ] ผู้ใช้ approve แล้ว

## Steps

### 1. รับ PRD ที่ approve แล้ว

อ่าน PRD และ identify งานหลักๆ

### 2. ร่าง Phase Plan

```markdown
## Phase 1 — <ชื่อ phase>
**Goal:** <อะไรที่ ship ได้ใน phase นี้>
**Scope:**
- <งาน 1>
- <งาน 2>
**Milestone:** <วันหรือ sprint>
**Dependencies:** <อะไรที่ต้องเสร็จก่อน>

## Phase 2 — <ชื่อ phase>
...
```

### 3. คอนเฟิร์มกับผู้ใช้

present phase plan ให้ผู้ใช้ review ลำดับและ scope ก่อน approve

## Next

หลัง approve → `/pm-issue` เพื่อแตก ticket แต่ละ phase
