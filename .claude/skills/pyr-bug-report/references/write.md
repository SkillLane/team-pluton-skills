# Writes — pyr-bug-report

Read at Steps 3, 5 and 6. Every write is read back once.

## Bug fields (Step 3)
Search the story's links first: a bug for this case already exists → stop and show it (one bug per case). Otherwise the `create-bug-workflow` skill (its confirm-before-create still applies), **Description empty**: fill only title, Priority, Sprint, Parent, the link, and the required Root cause and Web browser fields below; evidence lives in Qase.
- **Title** = `[<Project>][<Area>][<Feature>] <what is wrong>`. `<Project>` = the site code from the `Config` tab (key `BUG_PROJECT_CODE`; one code per site); then 1-2 brackets outer to inner as the Qase suite / ticket names them (`[Admin][User Management]`, `[Security/Auth]`, `[Credits and Grades]`, `[Register][Learner]`). No space between brackets, one space before the text: one line of the wrong behaviour in Thai (ticket terms, UI labels in quotes, error codes exact). E.g. `[<Code>][Admin][User Management] ระบบไม่สามารถค้นหาข้อมูลด้วย 'ชื่อผู้ใช้งาน' ได้`, `[<Code>][Security/Auth] Register Learner ไม่ได้ API sign-up ตอบกลับ 500 Internal Server Error`. No `Bug:` / `[Bug]`, no ticket key, no expected sentence.
- **Sprint** = the card's sprint if active, else the board's active sprint; unclear → ask.
- **Parent** = best-fit epic (default the card's epic); unsure → ask.
- **Link** bug → story, exact type name from `getIssueLinkTypes`; no `Relates to` / `Blocks` type → ask, never another.
- **Root cause description** (`customfield_11152`, required) = never "unknown" / "ไม่ทราบ" / "ยังไม่ทราบสาเหตุ" / empty. QA cannot see the code, so write a **likely cause** from what was seen (the wrong behaviour, the API status or error, the step where it broke, the ticket rule it violates), in Thai, 1-2 sentences, as a guess: `น่าจะเกิดจาก …` / `คาดว่า …`. Show this text in the create confirm; create only after the user confirms or edits it. E.g. `คาดว่า API sign-up ไม่ตรวจค่าว่างของฟิลด์ ทำให้ฝั่ง server error 500`. Pick **Root cause type** (`customfield_11804`) as the closest value to the guess.
- **Web browser version** (`customfield_11160`, required) = the real version of the browser that ran the case, never a guess or a placeholder. Read it from the run: Playwright `browser.version()` (e.g. `159.0.8154.59`) and write only the number, `159.0.8154.59`, no prefix. **Web browser name** (`customfield_11159`) = the closest option (Chromium → `Google Chrome`). Version cannot be read → ask, never invent.

## Qase and column K (Step 5)
`POST /result/Pyrite/{run_id}` again for the case (latest wins): status per the Priority table; actual result = what was seen + bug link on its own line (+ mp4 link on its own line for High / Highest; keep an existing mp4 link for Low / Medium). Then column K of the Drive TC sheet, row by Test Title, only that cell: `passed` → `PASSED`, `failed` → `FAILED`. Read back the Qase result and the K cell.

## Story status (Step 6)
- Any High / Highest → `getTransitionsForJiraIssue`, transition `PYR-xxx` to **Block** (Block / Blocked; no match → ask), read the status back. No pass comment while it is open.
- Only Low / Medium → no Block. Every other case passed and none blocked / skipped → those cases count as passed: hand back to `/qase-run` Step 4A (report, pass comment, Done); by hand → tell the user.
