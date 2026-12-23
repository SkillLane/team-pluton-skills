---
name: pyr-bug-report
description: >
  Use when a QA opens a bug for one Pyrite ticket (PYR-xxx) after a confirmed real failure:
  /pyr-bug-report <number> <bug seen>, "เปิดบัค PYR-xxx", or a handover from /qase-run. Covers Priority,
  title [Project][Area][Feature], empty Description, Sprint, Parent, link by Priority, Qase result, column K, Block.
  Do NOT use for: other projects (/eng-qa-create-bug), running the plan (/qase-run), TCs (/tc-pyr), retest.
---

# pyr-bug-report — เปิดบั๊กของ ticket Pyrite

ใช้สำหรับเปิดบั๊กหนึ่งรายการของ ticket `PYR-xxx` หลังผู้ใช้ยืนยันว่าเป็นบั๊กจริง: ตั้ง Priority, ตั้งชื่อตามรูปแบบทีม,
ปล่อย Description ว่าง, ใส่ Sprint และ Parent, ผูกกับ story ตาม Priority แล้วอัปเดตผลใน Qase และคอลัมน์ K ของ Drive TC sheet
ต้องติดตั้ง pack `qa` ก่อน (ใช้ `create-bug-workflow` สร้างบั๊ก)

## Usage

```
/pyr-bug-report <number> <bug seen>
```

ตัวอย่าง:

```
/pyr-bug-report 783 ค้นหาด้วยชื่อผู้ใช้งานไม่ได้
```

ตอบ ถาม และรายงานเป็นภาษาไทย ค่าของทีม (รหัสโปรเจกต์ใน title) อยู่ในแท็บ `Config` ของ tracking sheet

อินพุต: ตัวเลขของ ticket และข้อความบั๊กที่เห็น (ใช้เป็นข้อความ title และสิ่งที่เห็น; ไม่มี → ถาม) ใช้เหมือนกันทั้งเรียกเอง และเรียกจาก `/qase-run` Step 4B หลังผู้ใช้ตอบ `บัคจริง` Jira ผ่าน Atlassian MCP · Qase project `Pyrite` base `https://api.qase.io/v1` token จาก `QASE_API_TOKEN` เท่านั้น

## Acceptance Criteria
Follow `references/qa-closing-shared.md` (from the `qa` pack), plus:
- [ ] No earlier bug; Description empty; title `[Project][Area][Feature] <Thai>`; Sprint and Parent set.
- [ ] Root cause description filled with a likely cause (a guess is fine, "unknown" is not); browser version is the real one from the run, number only (`159.0.8154.59`).
- [ ] Link type (`getIssueLinkTypes` checked), Qase status, actual result and column K match the table (read back).
- [ ] Block only for High / Highest (read back).

## Steps

1. **Intake (per bug):** story, Qase run id, failed case (Test Title), seen vs Expected, the case's Drive mp4 link. Missing → ask one line each; no case or no video → never open from a guess. Judge "wrong" by the ticket and the TC's Expected only, never the prototype.
2. **Priority first:** propose Low / Medium / High / Highest from the impact; the user may correct it. Priority decides link, Qase status and story status (step 4).
3. **Create the bug** per [references/write.md](references/write.md) "Bug fields": earlier bug for the case → stop; Description empty; title, Sprint, Parent, Root cause, Web browser, link.
4. **Rules by Priority:**

| Priority | Link (bug → story) | Qase status | Actual result in Qase | Story |
|---|---|---|---|---|
| Low / Medium | `Relates to` | `passed`, or `passed with minor issue` if it exists | bug link | not Block; back to `/qase-run` Step 4A |
| High / Highest | `Blocks` | `failed` | bug link + Drive mp4 link of the failing run | **Block** |

5. **Qase and column K** per write.md.
6. **Story status** per write.md.

## Rules
- MUST act only after the user said `บัคจริง` (by hand too). MUST follow steps 3-4 exactly.
- The only writes: the bug, its link, Priority, the Qase result, column K, the Block transition. No Jira comment, no TC or plan edit, never a second bug for one case.
- MUST NEVER edit the `Account Test` tab; no token or password in Jira, Qase, Drive or chat.
- Thai for explaining, asking and reporting; code, paths, errors and ticket terms exact; the title follows write.md. Report: bug key + link, Priority, link type, Qase status, story status, anything left to the user.
- **Lean reads (tokens only; never skip a check):** Jira in the default compact view plus only the fields the step needs (`issuelinks`, the Root cause and browser custom fields), never `view: full`; `getIssueLinkTypes` once per run; Qase responses piped through `jq`; the sheet's K cell by its row only; read back only what was just written.

## Do Not

- NEVER เปิดบั๊กก่อนผู้ใช้ยืนยัน `บัคจริง` **เพราะ** บัคที่ไม่ใช่บัคทำให้ทีมเสียเวลา
- NEVER ใส่ข้อความใน Description **เพราะ** ขั้นตอนและหลักฐานอยู่ในผลของ Qase แล้ว
- NEVER ย้าย story เป็น Block เมื่อบั๊กเป็น Low / Medium **เพราะ** บั๊กเล็กไม่ควรหยุดการ์ด
- NEVER ตัดสินว่าอะไรผิดจาก prototype **เพราะ** ticket และ Expected Result ของ TC คือแหล่งเดียว (ทีมตัดสินแล้ว)
- NEVER เขียนแท็บ `Account Test` หรือเขียน token / password ลง Jira, Qase, Drive, แชท **เพราะ** ข้อมูลรั่ว

## Next

| สถานะ | Next Step |
|-------|-----------|
| บั๊ก Low / Medium | → กลับไป `/qase-run` Step 4A ถ้า case อื่นผ่านหมด |
| บั๊ก High / Highest, story Block | → dev แก้ แล้ว `/eng-qa-retest-bug` |
