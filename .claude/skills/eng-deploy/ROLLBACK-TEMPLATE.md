# Rollback Plan Template

กรอก template นี้ก่อน deploy production ทุกครั้ง

---

## Deploy Info

- **Date:** <!-- YYYY-MM-DD -->
- **Deployer:**
- **Branch / Tag:**
- **Ticket(s):**

## What Changed

<!-- สรุปสั้นๆ ว่า deploy นี้เปลี่ยนอะไร -->

## Rollback Trigger Conditions

ให้ rollback ทันทีถ้า:
- [ ] <!-- condition 1, e.g., error rate > X% -->
- [ ] <!-- condition 2, e.g., p99 latency > X ms -->
- [ ] <!-- condition 3, e.g., sanity test ไม่ผ่าน -->

## Rollback Steps

```bash
# TODO: กรอก command จริงสำหรับ project นี้

# ตัวอย่าง
# git revert <commit> && git push
# หรือ
# deploy previous version tag
```

## Post-Rollback Verification

- [ ] sanity test ผ่านบน prod
- [ ] monitor 5 นาทีหลัง rollback
- [ ] แจ้ง team ว่า rollback แล้ว

## Contact

- On-call:
- Escalation:
