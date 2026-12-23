---
name: pyr-close-thread
description: >
  Use when a QA closes the Discord review thread they opened for one Pyrite ticket (PYR-xxx) after a reviewer
  replied Passed, Approved or Reviewed in it: /pyr-close-thread <number>, "ปิดเธรด PYR-xxx", "ปิดเทรด".
  Finds the thread from the tracking sheet, checks it is ours, reads the comments, closes it, reads it back.
  Do NOT use for: creating the thread, the question post or our own review reply (/tc-pyr), bugs (/pyr-bug-report), other projects.
---

# pyr-close-thread — ปิดเธรด Discord หลังผู้รีวิวตอบ

ใช้ปิดเธรดรีวิว TC ของ ticket `PYR-xxx` ที่เราเปิดไว้ใน Discord **เฉพาะเมื่อผู้รีวิวตอบแล้ว** ด้วย `Passed`, `Approved` หรือ `Reviewed`
ไม่โพสต์อะไรในเธรด คำปิดคือคอมเมนต์ของผู้รีวิว ใช้ Chrome ที่ login Discord ไว้ผ่าน Claude in Chrome เหมือน `/tc-pyr`

## Usage

```
/pyr-close-thread <number>
```

ตัวอย่าง:

```
/pyr-close-thread 783
```

ตอบ ถาม และรายงานเป็นภาษาไทย ลิงก์เธรดอยู่ในคอลัมน์ `Discord Thread` ของแท็บ `Summary` ใน tracking sheet (อ่านอย่างเดียว)

Discord ผ่าน browser ตาม [tc-pyr discord-browser.md](../tc-pyr/references/discord-browser.md) (rules 2-4, 7, 9): new tab, read back after the write. Closing is not a post: rules 1 and 5 do not apply, so do not ask. No webhook, bot token or Discord MCP.

## Acceptance Criteria
Follow `references/qa-closing-shared.md` (from the `qa` pack), plus:
- [ ] Not ours or already closed → skipped silently; nothing closed, nothing posted.
- [ ] Thread came from the `Discord Thread` cell, is named `PYR-xxx …` and was started by the user's own account.
- [ ] A reviewer (not the user, not a bot) wrote `Passed`, `Approved` or `Reviewed` with no negation or `Failed` / `Rejected` in that comment or a later reviewer comment; word, author and time shown.
- [ ] Page read back after closing: the thread shows closed / archived.
- [ ] Nothing else written: no reply, no sheet, Jira or Qase write.

## Steps

1. **Find the thread:** `Discord Thread` cell of the ticket's row on the `Summary` tab of the Tracking sheet. Empty or no row → stop and say so; never search for or close a thread by title alone.
2. **Check it is ours:** open the thread in a new tab. The name must be `PYR-xxx …` and the starter message must be from the user's own account. Another person's thread → skip it silently, never close it.
3. **Already closed / archived** (the thread page shows it) → skip it: no report, no message, nothing else.
4. **Read the comments** (page text). Look for a comment from someone **other than the user** that contains `Passed`, `Approved` or `Reviewed` as a whole word (any case). The word may stand alone, be combined (`Reviewed passed`), or sit on the last line of a longer comment such as a list of TC fixes; read the whole comment, not only its first line. Show the word, who wrote it and when.
   - Found → go on. More than one → use the latest, then read every reviewer comment **after** it.
   - A negation next to the word (`not passed`, `ไม่ผ่าน`, `ยังไม่ approved`) or `Failed` / `Rejected` in the same comment **or in any later reviewer comment** → do not close; show the comment and ask the user.
   - Not found → stop: `ยังไม่มีคอมเมนต์ Passed / Approved / Reviewed ในเธรด`, close nothing. The user's own comments and bot messages never count.
5. **Close:** one reviewer word is enough, close right away without asking (the user's `/pyr-close-thread` is the request; a closed thread can be reopened). Use the thread menu to close / archive it, then read the page back: the thread shows closed / archived. Menu item not found or still open → say which step; do not retry blindly.
6. Report (only when steps 2-3 did not skip the thread): reviewer, word, thread link, closed or not.

## Rules
- MUST close only a thread that is ours, is in the Tracking sheet, and holds a reviewer's `Passed` / `Approved` / `Reviewed` comment.
- MUST NOT close when step 2, 3 or 4 fails (steps 2 and 3: skip silently); every check passes → close without asking.
- Only write: the close. No reply, no sheet, Jira or Qase write.
- **Lean reads (tokens only; never skip a check):** on `Summary` read the `Ticket No.` column, then only that ticket's row; one page-text read of the thread for steps 2-4 and one after closing; screenshots only when a menu item is not found.

Status: close step not yet proven live (2026-12-14); correct this file where the Discord page differs.

## Do Not

- NEVER ปิดเธรดที่ไม่ได้มาจากช่อง `Discord Thread` หรือไม่ใช่ของผู้ใช้ **เพราะ** อาจปิดเธรดของคนอื่น
- NEVER นับคอมเมนต์ของผู้ใช้เองหรือ bot เป็นคำปิด **เพราะ** การปิดต้องมาจากผู้รีวิว
- NEVER ปิดเมื่อคอมเมนต์มีคำปฏิเสธหรือ `Failed` / `Rejected` **เพราะ** ผู้รีวิวยังไม่ผ่าน
- NEVER โพสต์ตอบในเธรด หรือเขียน sheet / Jira / Qase **เพราะ** สกิลนี้ปิดเธรดอย่างเดียว

## Next

| สถานะ | Next Step |
|-------|-----------|
| ปิดเธรดแล้ว | → `/qase-run <number>` เมื่อพร้อมรัน Test plan |
| ยังไม่มีคอมเมนต์ผู้รีวิว | → รอผู้รีวิว แล้วเรียก `/pyr-close-thread <number>` ใหม่ |
