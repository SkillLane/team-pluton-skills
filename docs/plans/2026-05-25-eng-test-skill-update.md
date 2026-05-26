# eng-test Skill Update Plan

> **For agentic workers:** Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** ปรับ `eng-test` SKILL.md ให้สอดคล้องกับ [AI Agent Flow workflow](../AI%20Agent%20Flow.md) — ครอบคลุม Universal Pattern, call contexts, test types ที่ถูกต้อง, loop-back routing และ intake question

**Files affected:**
- `.claude/skills/eng-test/SKILL.md`
- `.claude/commands/eng-test.md`

---

## Gap Analysis

| # | Gap | รายละเอียด |
|---|-----|-----------|
| 1 | ไม่ follow Universal Pattern | SKILL.md ไม่มี Plan → Confirm → Execute loop ที่ workflow กำหนดให้ทุก step ต้องมี |
| 2 | `security` test type ซ้ำซ้อน | Workflow ใช้ `/eng-security` (skill แยก) ใน deploy pipeline แต่ SKILL.md ยังมี security เป็น test type ของตัวเอง — ต้องระบุด้วยว่า `test-cases/security.md` เป็นของ `/eng-security` ไม่ใช่ eng-test |
| 3 | ไม่มี call context awareness | `eng-test` ถูกเรียกจาก 4 จุด (Coding Loop / Deploy Pipeline / Hotfix / Post-deploy) แต่ SKILL.md ไม่แยก behavior ตาม context โดยเฉพาะ Hotfix expedited mode |
| 4 | Loop-back routing ผิดและไม่ครบ | (a) integration/perf/e2e fail → workflow กำหนดให้ loop กลับ Coding Loop แล้ว re-deploy staging แต่ SKILL.md แค่บอก route กลับ `/eng-code`; (b) e2e pass → SKILL.md ให้ eng-test ถาม "deploy prod?" แต่ workflow กำหนดให้ decision นี้อยู่ใน eng-deploy; (c) unit fail ใน Hotfix context → ต้องกลับ `/eng-code (expedited)` ไม่ใช่ normal mode |
| 5 | ไม่มี intake question | ถ้าผู้ใช้พิมพ์ `/eng-test` โดยไม่ระบุ test type → ควรถาม ไม่ใช่เดาหรือ error |
| 6 | Command file ไม่ sync | `.claude/commands/eng-test.md` ยังมี security ในตาราง test types และ "What AI Does" ไม่ตรงกับ modes ใหม่ |

---

## Action Plan

<table>
  <thead>
    <tr>
      <th width="220">Phase</th>
      <th>No.</th>
      <th>Action</th>
      <th>Expected Outcome</th>
      <th align="center">Status</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td valign="top"><strong>Phase 1</strong><br><small>Universal Pattern</small></td>
      <td>1</td>
      <td>

เพิ่ม Universal Pattern section ใน SKILL.md ให้ Steps ปฏิบัติตาม Plan → Confirm → Execute loop:
- **Plan:** เสนอ test cases ที่จะเพิ่ม/แก้/ลบ พร้อมเหตุผล
- **Confirm:** รอ user approve ก่อนเสมอ (ห้าม execute ก่อน confirm)
- **Execute:** รัน test suite หลัง approve
- Loop กลับ Plan ถ้า user ขอแก้

</td>
      <td>SKILL.md มี Plan → Confirm → Execute structure ที่ชัดเจน ตรงกับ Universal Pattern ของ workflow</td>
      <td align="center">☐</td>
    </tr>
    <tr>
      <td valign="top"><strong>Phase 2</strong><br><small>Intake Question</small></td>
      <td>2</td>
      <td>

เพิ่ม intake question ที่ต้นของ Steps: ถ้าไม่ระบุ test type มา → ถามผู้ใช้ก่อนเสมอ:

```
"รัน test type ไหนครับ?"
① unit        — หลัง coding, ก่อน review
② integration — หลัง deploy staging
③ perf        — หลัง integration ผ่าน
④ e2e         — หลัง perf ผ่าน
⑤ sanity      — หลัง deploy prod
```

</td>
      <td>ไม่มี case ที่ `eng-test` ทำงานโดยไม่รู้ว่ากำลังรัน test type ไหน</td>
      <td align="center">☐</td>
    </tr>
    <tr>
      <td valign="top"><strong>Phase 3</strong><br><small>Test Types & Security</small></td>
      <td>3</td>
      <td>

แก้ Test Types table:
- **ลบ** `security` ออกจาก test types ของ `eng-test`
- เพิ่ม note/redirect: "security ใช้ `/eng-security` (แยก skill) — `test-cases/security.md` เป็นของ `/eng-security` ไม่ใช่ eng-test ห้ามลบไฟล์นั้น"
- คง 5 types ที่เหลือ: unit / integration / perf / e2e / sanity

</td>
      <td>Test types ตรงกับ workflow — ไม่มี overlap กับ `/eng-security` และ ownership ของ test-cases/security.md ชัดเจน</td>
      <td align="center">☐</td>
    </tr>
    <tr>
      <td valign="top"><strong>Phase 4</strong><br><small>Call Context & Hotfix Mode</small></td>
      <td>4</td>
      <td>

เพิ่ม **Call Context** section อธิบาย 4 modes ที่ `eng-test` ถูกเรียก:

| Context | Mode | Behavior |
|---------|------|----------|
| Coding Loop | Normal | unit only — manage + review + run |
| Deploy Pipeline | Normal | integration → perf → e2e ตามลำดับ |
| Hotfix | **Expedited** | unit only — ข้ามขั้น manage/review cycle เพื่อความเร็ว |
| Post-deploy | Normal | sanity — ตรวจ critical paths บน prod |

**Hotfix expedited mode:** เมื่อ context = Hotfix → รัน unit tests ทันทีโดยไม่ต้องผ่าน test case manage/review cycle ยาว

</td>
      <td>SKILL.md แยก behavior ตาม context ได้ถูกต้อง — Hotfix ไม่ช้าเพราะ manage cycle</td>
      <td align="center">☐</td>
    </tr>
    <tr>
      <td valign="top"><strong>Phase 5</strong><br><small>Loop-back Routing</small></td>
      <td>5</td>
      <td>

แก้ "จัดการผลลัพธ์ / Next" section ให้ routing ตรงกับ workflow ครบทุก case:

**Unit fail (Coding Loop context):**
- → route กลับ `/eng-code` (normal)

**Unit fail (Hotfix context):**
- → route กลับ `/eng-code` **(expedited)**

**Integration / perf / e2e fail:**
- → route กลับ Coding Loop (`/eng-code`) แก้ code
- → re-deploy staging (ผ่าน `/eng-deploy`)
- → รัน test type นั้นใหม่

**e2e pass:**
- → รายงาน "e2e ผ่าน" แล้วส่งต่อ deploy pipeline
- ❌ **ห้าม** eng-test ถาม "deploy prod?" เอง — decision นั้นเป็นของ `eng-deploy`

**Sanity fail:**
- → critical issue → วนกลับ Hotfix flow

</td>
      <td>Loop-back routing ถูกต้องครบทุก test type และ context — ไม่มีการ route ผิด step หรือ overlap กับ eng-deploy</td>
      <td align="center">☐</td>
    </tr>
    <tr>
      <td valign="top"><strong>Phase 6</strong><br><small>Self-review & Merge</small></td>
      <td>6</td>
      <td>

- อ่านทบทวน SKILL.md ที่แก้แล้วทั้งไฟล์ตั้งแต่ต้นจนจบ
- ตรวจว่าครอบคลุมทุก gap ใน Gap Analysis ด้านบน
- Commit และ merge ไฟล์นี้ (plan doc) เข้า main ทันที
- เปิด PR สำหรับ SKILL.md ที่แก้แล้ว

</td>
      <td>Plan doc อยู่ใน main, SKILL.md อยู่ใน PR พร้อม review</td>
      <td align="center">☐</td>
    </tr>
  </tbody>
</table>

---

## Reference

- Workflow: [`docs/AI Agent Flow.md`](../AI%20Agent%20Flow.md)
- Current skill: [`.claude/skills/eng-test/SKILL.md`](../../.claude/skills/eng-test/SKILL.md)
- Command: [`.claude/commands/eng-test.md`](../../.claude/commands/eng-test.md)
