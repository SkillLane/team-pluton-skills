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

รันตามลำดับ:

1. **Integration test** — ดู `.claude/test-cases/integration.md`
2. **Security test** — ดู `.claude/test-cases/security.md`
3. **Perf test** — ดู `.claude/test-cases/perf.md`
4. **E2E test** — ดู `.claude/test-cases/e2e.md`

แต่ละ test ที่ไม่ผ่าน:
- แก้ code หรือ test script
- ผ่าน unit test → ผ่าน pr-review → merge → re-deploy staging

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

## TODO (ปรับตาม project)

- [ ] กำหนด deploy command สำหรับ staging
- [ ] กำหนด deploy command สำหรับ production
- [ ] กำหนดเวลา monitoring หลัง deploy (นาที)
