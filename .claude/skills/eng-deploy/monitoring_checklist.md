# Post-Deploy Monitoring Checklist

รันหลัง deploy production ทุกครั้ง — monitor อย่างน้อย N นาที (TODO: กำหนดตาม project)

## Signals for Immediate Rollback

ถ้าเห็นสัญญาณใดต่อไปนี้ → **rollback ทันที อย่ารอ**

- [ ] error rate สูงผิดปกติเทียบกับ baseline ก่อน deploy
- [ ] p99 latency พุ่งเกิน threshold ที่กำหนด
- [ ] sanity test ไม่ผ่าน
- [ ] มี exception ใหม่ที่ไม่เคยเห็นมาก่อนใน logs
- [ ] downstream service (payment, notification ฯลฯ) ตอบสนองผิดปกติ

## Metrics ที่ต้อง Watch

### Application Health
- [ ] HTTP 5xx error rate: เป้า < ?% (TODO: กำหนดตาม project)
- [ ] HTTP 4xx rate: ไม่ควรพุ่งหลัง deploy (อาจหมายถึง API contract เปลี่ยน)
- [ ] Response time p99: เป้า < ?ms

### Infrastructure
- [ ] CPU usage: ไม่ควรพุ่งผิดปกติหลัง deploy
- [ ] Memory: ไม่มี leak (ไม่ขึ้นต่อเนื่องโดยไม่หยุด)
- [ ] Database connection pool: ไม่ exhausted

### Business Metrics (ถ้ามี)
- [ ] <!-- TODO: เพิ่ม business metric ที่สำคัญสำหรับ project นี้ -->
  - เช่น: จำนวน order ต่อนาที, จำนวน login สำเร็จ

## Log Patterns ที่ต้องตรวจ

```bash
# TODO: ปรับ command ให้ตรงกับ logging system ของ project

# ดู errors ใหม่หลัง deploy
# grep "ERROR" <log-source> | grep -v "<known-errors>"

# ดู exception types ใหม่
# grep "Exception\|Error\|FATAL" <log-source> | sort | uniq -c | sort -rn
```

## Timeline

| เวลาหลัง deploy | ตรวจอะไร |
|----------------|---------|
| 0-5 นาที | sanity test, error rate, p99 latency |
| 5-15 นาที | business metrics, log patterns |
| 15-N นาที | ยืนยัน stability ก่อนถือว่า done |

## TODO สำหรับ Project นี้

- [ ] กำหนด monitoring duration (N นาที)
- [ ] กำหนด error rate threshold
- [ ] กำหนด latency threshold
- [ ] เพิ่ม business metrics ที่เกี่ยวข้อง
- [ ] ใส่ link ไปยัง dashboard / log tool จริง
