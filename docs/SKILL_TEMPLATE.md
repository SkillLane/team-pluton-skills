---
name: <skill-name>
description: >
  Use when <trigger condition — what situation calls for this skill>.
  Triggered by /<skill-command> or when routed from <other skill>.
  Covers: <comma-separated list of what it does>.
  Do NOT use for: <what this skill does NOT handle — redirect to correct skill>.
---

# <skill-name> — <Title>

ใช้สำหรับ<คำอธิบายสั้นๆ ว่าทำอะไร>

## Usage

```
/<skill-name> <argument ที่รับ>
```

<!-- ชื่อ command = ชื่อโฟลเดอร์ skill → ไม่ต้องสร้าง .claude/commands/<skill-name>.md (skill โหลดตรง, validator [routing] fail ถ้าสร้าง) · ถ้าต้องการชื่อ command ต่างจาก skill จึงสร้างไฟล์ command แยก -->

## สกิลนี้ทำอะไรบ้าง

- <bullet 1 — ขั้นตอนแรกที่ทำ>
- <bullet 2>
- <bullet 3>
- <bullet N — ขั้นตอนสุดท้าย หรือ output ที่ส่งออก>

## Acceptance Criteria

- [ ] <เงื่อนไขที่ต้องครบก่อนถือว่า skill สำเร็จ>
- [ ] <...>

## Steps

### 1. <ชื่อ step แรก>

<คำอธิบาย step — ทำอะไร, ตรวจอะไร, ถามอะไร>

### 2. <ชื่อ step ถัดไป>

<คำอธิบาย>

### N. <ชื่อ step สุดท้าย — มักเป็น Confirm หรือ Output>

<คำอธิบาย>

## Do Not

- NEVER <สิ่งที่ห้ามทำ> **เพราะ** <เหตุผล>
- NEVER <...>

## Next

| สถานะ | Next Step |
|-------|-----------|
| <ผลลัพธ์ที่ 1> | → `/<skill>` |
| <ผลลัพธ์ที่ 2> | → `/<skill>` |
