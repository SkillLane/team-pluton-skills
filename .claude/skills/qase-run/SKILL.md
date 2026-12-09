---
name: qase-run
description: >
  Use when a QA runs the Qase Test plan of one Pyrite ticket (PYR-xxx): /qase-run <number> or
  "run test plan PYR-xxx". Covers the Test run, one mp4 per case on Drive, results in Qase, Test Status
  in the TC sheet, pass report + Jira comment + Done, or bug questions.
  Do NOT use for: writing TCs (/tc-pyr), AC/EC card tests (/test-task), other projects, filing bugs (/pyr-bug-report).
---

# qase-run — รัน Test plan ของ ticket Pyrite ใน Qase

ใช้สำหรับรัน Qase Test plan ของ `PYR-xxx` ทีละ case ด้วยมือ (Playwright แบบ headless) อัด mp4 ต่อ case ลง Drive
บันทึกผลใน Qase พร้อมลิงก์วิดีโอ แล้วปิดงานตามผล: ผ่านทั้งหมดโพสต์ report สาธารณะใน Jira และย้ายการ์ดเป็น Done,
ถ้ามี failed ให้ถามผู้ใช้ก่อนว่าเป็นบั๊กจริงไหม แล้วเปิดบั๊กตาม priority
ต้องติดตั้ง pack `qa` ก่อน (เปิดบั๊กผ่าน `/pyr-bug-report`)

## Usage

```
/qase-run <number>
```

ตัวอย่าง:

```
/qase-run 783     # รัน Test plan ของ PYR-783
```

ตอบ ถาม และรายงานเป็นภาษาไทย ต้องมี plan อยู่แล้ว (สร้างด้วย `/tc-pyr <number>`) สกิลนี้ไม่สร้าง plan เอง

## สกิลนี้ทำอะไรบ้าง

- หา Test plan ของ `PYR-xxx` ใน Qase แล้วสร้างหรือใช้ซ้ำ Test run ชื่อเดียวกับ plan (milestone = sprint ของ story)
- อ่านบัญชีทดสอบจากแท็บ `Account Test` (อ่านอย่างเดียว) และวางแผนการใช้ ThaID ที่มีจำกัดก่อนรัน
- รันทีละ case อัด mp4 ตั้งชื่อตาม Test Title อัปโหลดขึ้น Drive แล้วบันทึกผลใน Qase พร้อมลิงก์
- เขียน `Test Status` ลงคอลัมน์ K ของ Drive TC sheet ให้ตรงกับ Qase
- ผ่านทั้งหมด: เปิด public report โพสต์ Jira comment (Success panel) แล้วย้ายการ์ดเป็น Done
- มี failed: แสดงลิงก์ dashboard เฉพาะ failed ถามบัคจริงไหม เปิดบั๊กผ่าน `/pyr-bug-report` ตาม priority (High/Highest → `Blocks` + Block, Low/Medium → `Relates to`)

**Session start:** follow `references/session-start-context.md` (from the `qa` pack, `.claude/references/`).

## Acceptance Criteria

Follow `references/qa-closing-shared.md` (from the `qa` pack), plus:

- [ ] Run title = plan title; milestone = story sprint; case counts equal.
- [ ] Videos in `QASE_RUN_VIDEO_FOLDER/PYR-xxx` (one folder); earlier videos untouched; names `<Test Title>`, `(1)` …; each result has its own new link.
- [ ] Column K = final Qase result of every run case; nothing else changed.
- [ ] Pass: public link opens; one Success-panel comment (read back); Done only if all passed.
- [ ] Failed: failed-only link shown and answered before any bug; bugs via `/pyr-bug-report` (its closing checks passed).
- [ ] Blocked / skipped asked; unanswered reported `ไปเทสเอง`, card still Testing.
- [ ] ThaID count shown first; consumed rows reported by E-mail / Role; `Account Test` only read; no secret in any video, result or file.

## Steps

### Step 1 — Find the plan

1. Key = `PYR-<number>`. Missing → ask `PYR-?`. Non-PYR key → refuse in one line.
2. `GET /plan/Pyrite?limit=100&offset=…`, page through; match a title equal to `PYR-xxx` or starting with `PYR-xxx ` (with the space).
3. No plan → stop: `ไม่พบ Test plan ของ PYR-xxx`, point to `/tc-pyr xxx`. Never create a plan here.
4. `GET /plan/Pyrite/{id}`; list its cases (id, Test Title, Type) in plan order.

### Step 2 — Test run

- **Run title = the plan title, character for character.**
- Active run with that title (`GET /run/Pyrite?search=PYR-xxx&status=active`, exact match) → reuse, continue only cases without a result. Missing → `POST /run/Pyrite` `{"title", "plan_id", "milestone_id"}`. Never two open runs with one title.
- **Milestone = the story's sprint.** The card's active sprint (several → latest) ends with `-S<NN>`; take the number without leading zeros (`S05` → 5); find the Qase milestone whose title ends with `Sprint <N>` (`GET /milestone/Pyrite?search=Sprint <N>`, whole-word, so `Sprint 5` never matches `Sprint 15`). No sprint, no `S<NN>`, or zero / several matches → ask once; never create a milestone. A reused run with another or no milestone is reported, not changed.
- Verify run case count = plan case count. Report run id + `https://app.qase.io/run/Pyrite/{run_id}`. Never complete or abort the run unless the user says.

## Test accounts — before Step 3

From the tab **`Account Test`** of the Tracking sheet (missing → ask once). Row 1 title, row 2 header `URL | Env. | ThaID | E-mail | Password | Role | Remark`, data from row 3 (A-G).

**FORBIDDEN: never edit the account file.** The tab and the whole sheet are read only in every step: no write, append, delete, format, note, mark or comment, even if an account is spent or wrong. Say problems in chat.

1. Read once at the start; keep `Env.` = `Dev` rows.
2. Pick by what the case needs: `Role` (actor in Precondition / Test Data), `ThaID` for ThaID cases, `Remark` limits (unusable / reserved rows skipped). `URL` = target site (`Qase.io` and `Prototype` rows are not the app under test).
3. No row for the role → case `blocked`: `ไม่มีบัญชี <Role> ใน Account Test`. Never create or borrow an account.
4. The password is read at login and typed by Playwright only; never in chat, report, Qase, Drive, video, repo or logs. Name accounts by E-mail / Role.
5. Login fails → re-read the row, retry once, then `blocked` (E-mail only).

### ThaID is limited — plan before running
One ThaID serves one registration / ThaID-bound action, and the sheet holds few.

1. **Count:** mark each case **uses ThaID** (real registration, ThaID login / confirm, create-user storing a ThaID) or **no ThaID** (validation, error, UI state, duplicate / invalid input, expired / used link). Compare with unused Dev ThaID rows; show `ใช้ ThaID <n> เคส / มีให้ใช้ <m>`.
2. **Spend least:** no-ThaID cases take none; negative cases type an obviously invalid value, never a real ID; reuse one registered account for later cases that only need a registered user; run no-ThaID cases first, one ThaID per distinct happy path.
3. **Short** (`n` > `m`) → ask once which ThaID cases to run (Test Titles). No answer → run what fits; the rest `skipped`, reported `ไปเทสเอง: <Test Title>`. Never reuse a spent ThaID or invent one.
4. A case that consumed a ThaID is never re-run without asking (which case, how many left).
5. At the end list consumed rows by E-mail / Role (never the number) for the user to mark; this skill never writes the tab.

### Step 3 — Run each case

Recording: [references/video-evidence.md](references/video-evidence.md). Real UI steps, Expected per step, no shortcut through an API (same as the `testing-ticket-workflow` skill). Per case, in plan order:

1. Read Precondition, Test Data, Steps, Expected (Qase; the TC sheet holds the same).
2. Record an mp4 of the whole case, file name = Test Title + `.mp4`.
3. Judge each step against Expected: `passed`, `failed`, `blocked` (env / data / precondition) or `skipped`. Judge only against the TC's Expected (from the ticket), never the prototype.
4. Before `failed`, re-run once and rule out data / environment; keep the final attempt's video (ThaID exception above).
5. **Store in Drive:** root `QASE_RUN_VIDEO_FOLDER` (`Config`; missing → ask once) → subfolder `PYR-xxx` (exact; reuse, else create; never two). List it first: new name `<Test Title>.mp4`; taken → keep the old file and use `(1)`, `(2)` … = highest + 1. Google Drive connector only; upload fails → say so, stop that case; never change sharing. Link = `webViewLink` of the file just uploaded; note the file name for the report.
6. `POST /result/Pyrite/{run_id}` `{"case_id", "status", "comment": "<actual result>\n<Drive mp4 link>", "time_ms"}`. Actual result = one or two plain lines of what was seen (for `failed`: which step, what differed), then the link on its own line.
7. Read the results back once per run: every case has a result and its own link.

### Step 3b — Test Status in the Drive TC sheet

After the run (and after any re-run in Step 4): sheet = `TC` column of the ticket's `Summary` row (missing → ask once). Match rows by Test Title (column D, exact; not found → report, leave it; never guess by position). Write **only column K**: `PASSED` / `FAILED` / `BLOCKED` / `SKIPPED`; not run → empty. No other column, format or text. Latest result wins. Read K back once.

### Step 4 — Close the run

Every case has a result. Jira via the Atlassian MCP (`discover` for missing operations; `getTransitionsForJiraIssue` before any transition, no matching name → ask). The card `PYR-xxx` is expected in **Testing**.

**Blocked / skipped with unknown cause** → ask one line per case (AC/EC or Test Title, options inline). Unblocked → re-run. No answer → `ไปเทสเอง: <Test Title>`, and while any case stays blocked / skipped: no Jira comment, no transition, card stays **Testing**.

**A. Every case passed**
1. Public report: `PATCH /run/Pyrite/{run_id}/public` `{"status": true}` (fails → turn on Share report → Public link in the dashboard). Reuse an existing link. Open it once.
2. Read the card's comments; none with this link → one comment, an ADF document with one `panel` node `panelType` `success` holding two paragraphs:
   ```
   Test on dev: Passed
   Test run on Qase: Link <public report link>
   ```
   (`Link` hyperlinked; nothing else, no secrets). Read it back: a `panel` with `success`. Tool cannot send ADF → say so and ask; never post unpanelled.
3. Transition to **Done**, after the comment. Either fails → say which, stop.

**B. Any case failed**
1. No Jira post yet. Copy the run dashboard URL (`https://app.qase.io/run/Pyrite/dashboard/{run_id}`) with the Status filter set to Failed.
2. Show that link and per failed case: Test Title, failed step, difference, video link. Ask per case: **`บัคจริงไหม หรือต้องการข้อมูลเพิ่มเพื่อทดสอบ?`** (`บัคจริง` / `ไม่ใช่บัค (ผมตรวจพลาด)` / `ต้องการข้อมูลเพิ่ม`).
   - `ต้องการข้อมูลเพิ่ม` → get it, re-run (step 3), update. `ไม่ใช่บัค` → re-run once with the correction, update.
   - No answer → no bug, no Jira change, user checks it; card stays **Testing**.
   - `บัคจริง` → hand over to **`/pyr-bug-report xxx <bug seen>`** with story, run id, case, what was seen and the mp4 link. That skill owns every bug rule (Priority, title, link, Qase status, column K, Block).
3. After it returns: a High / Highest bug leaves the story in **Block** with no pass comment. Only Low / Medium bugs, every other case passed and none blocked / skipped → the Low / Medium cases count as passed: close with A.

## Rules

- MUST name the run like the plan, set the sprint milestone, and name each mp4 like its Test Title.
- MUST put the link of the file just uploaded in every run case's result; MUST NOT delete or overwrite an earlier video (only exception: video-evidence.md "Hygiene").
- MUST NOT mark a case passed without running its steps; a DB-only step → `blocked`, reported for `/tc-pyr xxx update`.
- MUST ask about blocked / skipped cases and failed cases before any Jira change; open bugs only via `/pyr-bug-report`, never on your own.
- MUST move the card to Done only when every case passed and none is blocked / skipped. The only Jira comment is the A.2 pass comment.
- MUST NEVER edit the `Account Test` tab; MUST plan ThaID use and never burn one on a re-run without asking.
- MUST NOT write the token or any password anywhere. MUST NOT edit TCs or the plan (the only sheet write is column K); a TC that looks wrong → report it, route to `/tc-pyr xxx update`.
- Questions to the PO or others carry a source label (`AC_xx:`, `EC_xx:`, `Business Rule: <name>`; several → each); none → do not ask. Same text in chat and any post; never an unlabelled question.
- Long run → one line of done / left; no step narration.

pstack: prove-it-works (results from real runs, video, read back) · test-behavior (screen / Network vs Expected) · idempotent (one active run per title, re-run continues) · boundary (token from env only).

## Language and report

Thai for explaining, asking and reporting; code, paths, errors and ticket terms exact; posted text follows its format. Report: run id + link, counts, failed Test Titles, video file names, what was not run and why, public link, Jira comment / bug links, the card's status, `ไปเทสเอง: …`.

## Do Not

- NEVER แก้แท็บ `Account Test` หรือชีตบัญชีทั้งไฟล์ **เพราะ** เป็นข้อมูลกลางของทีม (อ่านอย่างเดียว)
- NEVER เขียน token หรือ password ลง Qase, Drive, วิดีโอ, repo หรือแชท **เพราะ** ข้อมูลรั่ว
- NEVER บันทึก case ว่า passed โดยไม่ได้รันขั้นตอนจริง **เพราะ** ผลจะไม่มีหลักฐาน
- NEVER เปิดบั๊กก่อนผู้ใช้ตอบ `บัคจริง` **เพราะ** บัคซ้ำหรือบัคที่ไม่ใช่บัคทำให้ทีมเสียเวลา
- NEVER ลบหรือเขียนทับวิดีโอเดิม **เพราะ** เป็นหลักฐานของรอบก่อน (ข้อยกเว้นเดียว: วิดีโอที่มีข้อมูลลับ ดู `video-evidence.md` หัวข้อ Hygiene)

## Next

| สถานะ | Next Step |
|-------|-----------|
| ผ่านทุก case, การ์ด Done | → จบงาน |
| มี failed ที่ผู้ใช้ยืนยันว่าเป็นบั๊กจริง | → `/pyr-bug-report <number> <bug seen>` |
| มีบั๊ก High / Highest, การ์ด Block | → dev แก้ แล้ว `/eng-qa-retest-bug` |
| TC ผิดหรือขาด | → `/tc-pyr <number> update` แล้ว `/qase-run <number>` ใหม่ |
