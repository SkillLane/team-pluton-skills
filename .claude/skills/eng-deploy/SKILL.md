---
name: eng-deploy
description: >
  Use when deploying from main branch to staging then production.
  Triggered by /eng-deploy or after PR is merged to main in the coding loop.
  Pipeline: deploy staging → integration test → security review → perf test → e2e test
  → confirm with user → deploy production → sanity test → monitoring.
  Do NOT use for hotfixes (use /eng-hotfix) or running standalone tests (use /eng-test).
---

# eng-deploy — Deploy Pipeline

ใช้สำหรับ deploy จาก main ไปยัง staging และ production

## Usage

```
/eng-deploy
```

## สกิลนี้ทำอะไรบ้าง

- deploy ไปยัง staging
- รัน integration → security → perf → e2e tests ตาม pipeline
- ขอ confirm จาก user ก่อน deploy production
- deploy ไปยัง production
- รัน sanity check + ตั้ง post-deploy monitoring

## Acceptance Criteria (Before Prod Deploy)

- [ ] deploy staging สำเร็จ
- [ ] integration test ผ่าน
- [ ] security test ผ่าน
- [ ] perf test ผ่าน
- [ ] e2e test ผ่าน
- [ ] rollback plan พร้อม
- [ ] ผู้ใช้ approve "deploy prod?" แล้ว

## Steps

### 1. Deploy Staging

```
deploy staging
  ├ fail → แก้ infra/config แล้วลอง deploy ใหม่
  └ success → ไปต่อ
```

### 2. รัน Test Suite บน Staging

รันตามลำดับ — แต่ละขั้นต้องผ่านก่อนจึงไปขั้นถัดไป:

1. **`/eng-test integration`** — ดู `.claude/test-cases/integration.md`
2. **`/eng-security`** — รัน security checklist skill (ไม่ใช่แค่อ่าน test cases) แล้วดู `.claude/test-cases/security.md` ประกอบ
3. **`/eng-test perf`** — ดู `.claude/test-cases/perf.md`
4. **`/eng-test e2e`** — ดู `.claude/test-cases/e2e.md`

แต่ละ step ที่ไม่ผ่าน → วนกลับ Coding Loop (`/eng-code` → unit test → review → merge → re-deploy staging)

### 3. ถาม "deploy prod?"

หลังทุก test ผ่าน ให้เด้งถามผู้ใช้ก่อนเสมอ — **ห้าม deploy prod อัตโนมัติ**

### 4. ยืนยัน Rollback Plan

ก่อน deploy prod ต้องตรวจว่า rollback plan พร้อม
ดู template ที่ `ROLLBACK_TEMPLATE.md`

### 5. Deploy Production

```
deploy prod
  ├ fail → rollback ทันที → แก้ → วนใหม่
  └ success → sanity test → post-deploy monitoring
```

### 6. Post-Deploy

- รัน sanity test — ดู `.claude/test-cases/sanity-prod.md`
- Monitor N นาที (TODO: กำหนด N ตาม project)
- มี alert → Hotfix path
- ไม่มี alert → ✅ done

## Next

| สถานะ | Next Step |
|-------|-----------|
| deploy staging fail | → แก้ infra/config → deploy staging ใหม่ |
| integration fail | → `/eng-code` → re-deploy staging → integration ใหม่ |
| security fail (Critical/High) | → `/eng-code` → re-deploy staging → `/eng-security` ใหม่ |
| perf fail | → `/eng-code` → re-deploy staging → perf ใหม่ |
| e2e fail | → `/eng-code` → re-deploy staging → e2e ใหม่ |
| ทุก test ผ่าน | → ถาม user "deploy prod?" → ยืนยัน rollback plan → deploy prod |
| deploy prod fail | → rollback ทันที → แก้ → deploy staging ใหม่ |
| sanity fail | → `/eng-hotfix` |
| monitoring alert | → `/eng-hotfix` |
| monitoring ผ่าน | → ✅ done |

## TODO (ปรับตาม project)

- [ ] กำหนด deploy command สำหรับ staging
- [ ] กำหนด deploy command สำหรับ production
- [ ] กำหนดเวลา monitoring หลัง deploy (นาที)
