---
name: eng-pr-review
description: >
  Use when reviewing a pull request before merging.
  Triggered by /eng-review or after unit tests pass in the coding loop.
  Covers: correctness, readability, architecture, security, performance, verdict (Approved / Changes Requested).
  Do NOT use for writing code (use /eng-code) or running tests (use /eng-test).
---

# eng-pr-review — PR Review

ใช้สำหรับ review PR ก่อน merge เพื่อให้แน่ใจว่า code มีคุณภาพและไม่ทำของเดิมมีปัญหา

## สกิลนี้ทำอะไรบ้าง

- อ่าน PR description และ ticket เพื่อเข้าใจ context
- ตรวจ correctness + logic + edge cases
- ตรวจ readability + architecture
- ตรวจ security + performance เบื้องต้น
- ออก verdict: Approved หรือ Changes Requested

## Acceptance Criteria

- [ ] code ตรงกับ acceptance criteria
- [ ] ไม่มี logic error หรือ edge case ที่ขาด
- [ ] ไม่มี security issue เบื้องต้น
- [ ] test coverage เพียงพอ
- [ ] ไม่มี breaking change ที่ไม่ได้แจ้ง
- [ ] commit messages ชัดเจน

## Steps

### 1. อ่าน PR description และ ticket

ตรวจว่า PR แก้ปัญหาที่ ticket ระบุจริง

### 2. Review code

ตรวจในแต่ละมิติ:

**Correctness**
- Logic ถูกต้องตาม requirements มั้ย?
- Edge cases ครบมั้ย?

**Readability**
- ชื่อ variable / function / component สื่อความหมายมั้ย?
- มี comment ที่ไม่จำเป็นมั้ย?

**Architecture**
- ใช้ pattern ที่ถูกต้องสำหรับ project นี้มั้ย?
- ทำให้ codebase ยุ่งยากขึ้นโดยไม่จำเป็นมั้ย?

**Security**
- มี input validation ที่ boundary มั้ย?
- ไม่มี secret / credential ใน code มั้ย?

**Performance**
- มี N+1 query หรือ expensive operation ที่ไม่จำเป็นมั้ย?

### 3. สรุปผล

```markdown
## PR Review Summary

**Verdict:** ✅ Approved | ❌ Changes Requested

### Issues (ต้องแก้ก่อน merge)
- <issue 1>

### Suggestions (ไม่บังคับ)
- <suggestion 1>
```

## Next

- ผ่าน → merge to main → `/eng-deploy`
- ไม่ผ่าน → ส่งกลับ `/eng-code`
