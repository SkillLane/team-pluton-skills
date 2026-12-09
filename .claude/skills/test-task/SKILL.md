---
name: test-task
description: >
  Use when a QA tests one Pyrite Jira card (PYR-xxx) by its AC/EC on the dev environment.
  Triggered by /test-task <PYR-xxx | number> or "test card PYR-xxx".
  Covers: planning one test per AC/EC, a short plan table with Approve, headless Playwright with one mp4 per AC_xx /
  EC_xx, a Jira comment of mp4 links in a Success/Error panel, and moving the card (Passed → Done, Failed → In Progress).
  Do NOT use for: tickets of another project (use /eng-qa-testing-ticket), writing TCs (use /tc-pyr), running a Qase
  Test plan (use /qase-run), or filing bugs (use /eng-qa-create-bug).
---

# test-task — ทดสอบการ์ด Pyrite ตาม AC/EC

ใช้สำหรับทดสอบการ์ด `PYR-xxx` หนึ่งใบตาม AC/EC บน dev: วางแผนเป็นตารางสั้น รอ Approve แล้วรัน Playwright แบบ headless
อัด mp4 ต่อ AC/EC คอมเมนต์ผลใน Jira และย้ายการ์ดตามผล
ต้องติดตั้ง pack `qa` ก่อน

## Usage

```
/test-task <PYR-xxx | number>
```

ตัวอย่าง:

```
/test-task 783
/test-task PYR-783
```

ตอบ ถาม และรายงานเป็นภาษาไทย ค่าของทีม (reviewer, Drive folder, บัญชีทดสอบ) อยู่ในแท็บ `Config` และ `Account Test` ของ tracking sheet

## สกิลนี้ทำอะไรบ้าง

- อ่านการ์ดจาก Jira (ticket คือแหล่งเดียว ไม่ใช้ prototype) ตัดรายการนอกขอบเขต แล้ววางแผนทดสอบหนึ่งแถวต่อ AC/EC
- แสดงตารางแผนสั้นๆ ในแชทและหยุดรอ Approve ก่อนเริ่มทดสอบ
- รันทีละแถวด้วยขั้นตอน UI จริง อัด mp4 ชื่อตาม ID (`AC_01.mp4`) อัปโหลด Drive
- โพสต์ Jira comment เป็น bullet ลิงก์ mp4 ใน Success/Error panel แล้วย้ายการ์ด (Passed → Done, Failed → In Progress)

**Session start:** follow `references/session-start-context.md` (from the `qa` pack, `.claude/references/`).

## Acceptance Criteria

Follow `references/qa-closing-shared.md`, plus:

- [ ] Plan table was approved before the first test.
- [ ] One mp4 per row, named by its ID, link opens (checked once).
- [ ] Comment matches the Passed / Failed format, in the right panel (Success / Error, read back); right people tagged.
- [ ] Card status matches the result.

## Steps

### Step 1 — Ticket and plan

1. Key = `PYR-<number>`. Missing → ask one line `PYR-?`. Non-PYR key → refuse, one line.
2. Read the Jira card: summary, AC/EC, business rules, other details, assignee, status, comments. The ticket is the only source; the prototype is an illustration and is not used (team decision). Figma / PRD only if linked; absent = absent, never ask (as in `tc-pyr` references/pyr.md "Ticket review").
3. Scope check: apply `tc-pyr` references/pyr.md "Scope check" (section "ไม่อยู่ใน ticket นี้:"). AC/EC listed in "ไม่อยู่ใน ticket นี้:" are cut (not planned, no question). AC/EC that exceed the ticket but are not listed are **not planned**; list them as short bullets under the plan table (`ต้องถาม PO`, each starting with its AC/EC) and test them only if the user includes them at Approve.
3b. Also cut (not planned, no question): items whose behavior the details give to **another card** (a named `PYR-yyy`), and items only the **database** could show (QA has no DB access). Show them as one-line FYI `ตัดแล้ว` bullets under the plan table.
4. Plan one test per in-scope AC and EC (`AC_01`, `EC_01`, … exactly as the ticket labels them). Anything in business rules or details that adds behavior and has no AC/EC → extra planned rows, marked `extra`.

### Step 2 — Show the plan, wait for Approve (always)

Show a **short table in chat**, nothing else long:

| ID | What to check (one line) | Source |
|---|---|---|
| AC_01 | … | AC |
| EC_01 | … | EC |
| X_01 | … | business rule (extra) |

Under the table, the `ต้องถาม PO` bullets (if any), one line: environment, and open points if any. Then ask once: `Approve / แก้ไข?`

- **Approve** → start testing.
- **แก้ไข** → change the table, show it again, ask again.
- **No approval = no test.** Silence or a question is not approval. Approval for one card never covers another.

### Step 3 — Test

Rules, environment, recording: [references/video-evidence.md](references/video-evidence.md). Real UI steps, no shortcut through an API for the action under test.

For each planned row, in plan order:

1. Run it, record **one mp4**, file name exactly the row ID: `AC_01.mp4`, `EC_02.mp4` (extra rows: `X_01.mp4`).
2. Judge `Passed` or `Failed`. Before `Failed`, re-run once and rule out data / environment causes. Keep the video of the final attempt.
3. Upload the mp4 to Drive and get its link (video-evidence.md, "Store").
4. Blocked by environment / VPN / account (not a product result): stop that row, do not record Passed or Failed, say so in chat and ask.

### Step 4 — Report in Jira, move the card

Needs the reviewer list and Drive folder from the Tracking sheet `Config` tab (keys `QA_REVIEWERS` = e-mails, `VIDEO_FOLDER`). Missing → ask once. Mention people with Jira accountIds (look up by e-mail with `lookupJiraAccountId`); never write e-mails in plain text in the comment.

The comment is **bullets with `.mp4` links only** (no screenshots, no long prose), and the whole text goes **inside an info panel**: type **Success** (green) when all Passed, type **Error** (red) when any Failed. Send the body as an ADF document with one `panel` node (`attrs.panelType` = `success` or `error`) holding the bullets; mentions are mention nodes inside the panel. Read the comment back and check the `panelType`. If the comment tool can only send plain Markdown, say so and ask; do not post it unpanelled.

**All Passed**
```
Test on dev: Passed
• AC_01: <mp4 link>
• AC_02: <mp4 link>
• EC_01: <mp4 link>
need review results: @reviewer1 @reviewer2 @reviewer3
```
Then transition the card to **Done**.

**Any Failed**
```
Test Failed
• AC_02: <mp4 link of the failing run>
• (every other row as a bullet with its mp4 link, Passed or Failed)
@assignee
```
Tag the card's assignee (accountId from the card). Transition the card back to **In Progress**. Say in the first line of each failed bullet which row failed (`AC_02 Failed:`), still with the mp4 link only as evidence.

Post the comment first, then transition. If either call fails, say which and stop; do not retry blindly. Report in chat: counts, comment link, new status.

## Rules

- MUST start every question to the PO or anyone else with its source label: `AC_xx:`, `EC_xx:` or `Business Rule: <name>` (several sources: list each; none: do not ask, the ticket is the only source). Same text in chat, gate and any post. Never ask an unlabelled question.
- MUST plan only checks a QA can do with the UI and DevTools; no DB step.
- MUST show the plan table and get Approve before any test starts.
- MUST name videos `AC_xx` / `EC_xx` (`X_xx` for extra), mp4 only.
- MUST post bullets with mp4 links only, inside a Success panel (all Passed) or an Error panel (any Failed); no screenshots or webm.
- MUST move the card: Passed → Done, Failed → In Progress. Never Done with any Failed row.
- MUST NOT test or post for a card the user did not name in the command.
- MUST NEVER edit the `Account Test` tab or its sheet: read only, no write of any kind (no append, delete, format, note or mark).
- MUST read the card's comments before posting: if a comment with the same mp4 links already exists, skip the post and say so (one comment per run, never a duplicate).
- MUST NOT write passwords, tokens or e-mails of reviewers into the comment text, repo or chat. Videos must not show them.
- MUST NOT file bugs automatically; for Failed, ask once whether to hand it to `/eng-qa-create-bug`.
- The PYR rule "no Jira comment" belongs to `tc-pyr` (TC prep). Here the Jira comment is the deliverable.

## Working principles (pstack)

- **prove-it-works:** Passed only from a recorded run of the real steps; check once that each mp4 link opens before posting.
- **test-behavior-not-implementation:** judge by what the user sees; no DB, no API shortcut for the action under test.
- **never-block-on-the-human:** one plan table and one Approve; no question the card already answers.
- **boundary-discipline:** reviewers and folder come from `Config`; no password, token or e-mail in the comment, video or chat.

## Language

Explain, ask and answer in Thai, always (questions, options, reports, confirmations). Code, commands, paths, error text and ticket terms stay exact. Text that a skill posts or writes (TC content, Jira comment, Discord messages, Qase results) follows the format and language that skill defines, not this rule.

## Do Not

- NEVER เริ่มทดสอบก่อนผู้ใช้ Approve ตารางแผน **เพราะ** Approve ของการ์ดหนึ่งไม่ครอบคลุมการ์ดอื่น
- NEVER ย้ายการ์ดเป็น Done เมื่อมีแถว Failed **เพราะ** ผลจะขัดกับสถานะจริง
- NEVER เขียน password, token หรืออีเมลของ reviewer ลงคอมเมนต์ วิดีโอ หรือแชท **เพราะ** ข้อมูลรั่ว
- NEVER เปิดบั๊กอัตโนมัติ **เพราะ** ต้องถามผู้ใช้ก่อนทุกครั้ง

## Next

| สถานะ | Next Step |
|-------|-----------|
| Passed ทั้งหมด การ์ด Done | → ผู้รีวิวตรวจผลตามคอมเมนต์ |
| Failed การ์ดกลับ In Progress | → ถ้าผู้ใช้ยืนยัน `/eng-qa-create-bug` |
