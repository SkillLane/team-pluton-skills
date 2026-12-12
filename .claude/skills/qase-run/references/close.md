# Close the run — qase-run

Read at Step 4. Every case has a result. Jira via the Atlassian MCP (`discover` for missing operations; `getTransitionsForJiraIssue` before any transition, no matching name → ask). The card `PYR-xxx` is expected in **Testing**.

**Blocked / skipped with unknown cause** → ask one line per case (AC/EC or Test Title, options inline). Unblocked → re-run. No answer → `ไปเทสเอง: <Test Title>`, and while any case stays blocked / skipped: no Jira comment, no transition, card stays **Testing**.

## A. Every case passed
1. Public report: `PATCH /run/Pyrite/{run_id}/public` `{"status": true}` (fails → turn on Share report → Public link in the dashboard). Reuse an existing link. Open it once.
2. Read the card's comments; none with this link → one comment, an ADF document with one `panel` node `panelType` `success` holding two paragraphs:
   ```
   Test on dev: Passed
   Test run on Qase: Link <public report link>
   ```
   (`Link` hyperlinked; nothing else, no secrets). Read it back: a `panel` with `success`. Tool cannot send ADF → say so and ask; never post unpanelled.
3. Transition to **Done**, after the comment. Either fails → say which, stop.

## B. Any case failed
1. No Jira post yet. Copy the run dashboard URL (`https://app.qase.io/run/Pyrite/dashboard/{run_id}`) with the Status filter set to Failed.
2. Show that link and per failed case: Test Title, failed step, difference, video link. Ask per case: **`บัคจริงไหม หรือต้องการข้อมูลเพิ่มเพื่อทดสอบ?`** (`บัคจริง` / `ไม่ใช่บัค (ผมตรวจพลาด)` / `ต้องการข้อมูลเพิ่ม`).
   - `ต้องการข้อมูลเพิ่ม` → get it, re-run (Step 3), update. `ไม่ใช่บัค` → re-run once with the correction, update.
   - No answer → no bug, no Jira change, user checks it; card stays **Testing**.
   - `บัคจริง` → hand over to **`/pyr-bug-report xxx <bug seen>`** with story, run id, case, what was seen and the mp4 link. That skill owns every bug rule (Priority, title, link, Qase status, column K, Block).
3. After it returns: a High / Highest bug leaves the story in **Block** with no pass comment. Only Low / Medium bugs, every other case passed and none blocked / skipped → the Low / Medium cases count as passed: close with A.
