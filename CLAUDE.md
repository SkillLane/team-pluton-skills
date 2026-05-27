# [Project Name] — Claude Context

> Copy this file to your project root and fill in all TODO sections before using /flow

## Tech Stack
<!-- TODO: Fill in tech stack -->
- Frontend:
- Backend:
- Database:
- Infrastructure:
- CI/CD:

## Domain
<!-- TODO: Describe the business domain and key concepts -->

## Repository Structure
<!-- TODO: Describe key directories -->

## Conventions
<!-- TODO: Describe naming, code style, patterns used -->
- Branch naming:
- Commit message:
- PR convention: ใช้ `.github/PULL_REQUEST_TEMPLATE.md` เป็น format บังคับ — ทุก PR ต้องมี What / Why / Changes / Type of Change / Testing / Checklist

## PR Convention (Claude must follow)

ทุกครั้งที่รัน `gh pr create` MUST ใช้ format จาก `.github/PULL_REQUEST_TEMPLATE.md`:

```
## What
<อธิบายว่าทำอะไร>

## Why
<อธิบายว่าทำไม — ปัญหาที่แก้ / เหตุผลที่ทำ>

## Changes
| File | สิ่งที่เปลี่ยน |
|------|--------------|
| path/to/file | อธิบาย |

## Type of Change
- [ ] Bug fix
- [ ] Enhancement (non-breaking)
- [ ] Breaking change
- [ ] Documentation only

## Testing
- [ ] <checklist สิ่งที่ต้องตรวจก่อน merge>

## Checklist
- [ ] ไม่กระทบ skill / component ที่ไม่ได้อยู่ใน scope
- [ ] ไม่มี breaking change ที่ไม่ได้แจ้ง
- [ ] ถ้าแก้ SKILL.md — body content สอดคล้องกับ AI Agent Flow
```

NEVER เปิด PR โดยไม่มี section ครบทั้ง 6 (What / Why / Changes / Type of Change / Testing / Checklist)

## Environment
<!-- TODO: Describe environments -->
- Staging:
- Production:
- Local dev:

## Key Contacts
<!-- TODO: Team members and roles -->
