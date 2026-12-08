---
name: qase-run
description: >
  Use when a QA runs the Qase Test plan of one Pyrite Jira ticket (PYR-xxx) by hand-driven headless Playwright.
  Triggered by /qase-run <number> or "run test plan PYR-xxx".
  Covers: creating the Qase Test run named like the plan, one mp4 per case on Drive, results in Qase with the video
  link, Test Status in the Drive TC sheet, and closing the run: public report link + Jira comment + Done, or bug
  questions, bug creation and Block by priority.
  Do NOT use for: writing TCs (use /tc-pyr), testing a ticket by AC/EC without a plan (use /test-task), tickets of
  another project, or filing a bug on its own (use /eng-qa-create-bug).
---

# qase-run — รัน Test plan ของ ticket Pyrite ใน Qase

ใช้สำหรับรัน Qase Test plan ของ `PYR-xxx` ทีละ case ด้วยมือ (Playwright แบบ headless) อัด mp4 ต่อ case ลง Drive
บันทึกผลใน Qase พร้อมลิงก์วิดีโอ แล้วปิดงานตามผล: ผ่านทั้งหมดโพสต์ report สาธารณะใน Jira และย้ายการ์ดเป็น Done,
ถ้ามี failed ให้ถามผู้ใช้ก่อนว่าเป็นบั๊กจริงไหม แล้วเปิดบั๊กตาม priority
ต้องติดตั้ง pack `qa` ก่อน (ใช้ `create-bug-workflow` เปิดบั๊ก)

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
- มี failed: แสดงลิงก์ dashboard เฉพาะ failed ถามบัคจริงไหม เปิดบั๊กตาม priority (High/Highest → `Blocks` + Block, Low/Medium → `Relates to`)

**Session start:** follow `references/session-start-context.md` (from the `qa` pack, `.claude/references/`).

## Acceptance Criteria

Follow `references/qa-closing-shared.md`, plus:

- [ ] Run milestone matches the story's sprint (`S<NN>` → `Sprint <N>`); run title equals plan title; run case count equals plan case count.
- [ ] Videos are in the Drive subfolder `PYR-xxx` under `QASE_RUN_VIDEO_FOLDER` (one folder, reused if it existed); earlier videos are untouched; new ones are named `<Test Title>`, `(1)`, `(2)` …
- [ ] Every case run has a result, and the link of its own new file in its actual result.
- [ ] Column K of the Drive TC sheet equals the final Qase result of every case that ran; nothing else in the sheet changed.
- [ ] Public report link opens; pass comment posted once in the exact format inside a Success info panel (read back); card is Done only if every case passed.
- [ ] Failed cases: the user was shown the failed-only link and answered before any bug; each bug has Sprint, Parent, an empty Description and the link by Priority (Low / Medium `Relates to`, High / Highest `Blocks`); Qase status + actual result (bug link, plus mp4 for High / Highest) match the table; the story is Block only for High / Highest.
- [ ] Blocked / skipped cases were asked about; unanswered ones are reported as `ไปเทสเอง` and the card is still Testing.
- [ ] ThaID count shown before the run; no-ThaID cases used none; consumed rows reported by E-mail / Role.
- [ ] The `Account Test` tab was only read, never changed.
- [ ] Accounts came from `Account Test` (Dev rows, matched by Role); no secret or password in any video, result or file.

## Steps

### Step 1 — Find the plan

1. Key = `PYR-<number>`. Number missing → ask one line `PYR-?`. Non-PYR key → refuse, one line.
2. `GET /plan/Pyrite?limit=100&offset=…` (page through). Match the plan whose title equals `PYR-xxx` or starts with `PYR-xxx ` (with the space).
3. No plan → stop: `ไม่พบ Test plan ของ PYR-xxx` and point to `/tc-pyr xxx`. Never create a plan here.
4. Read the plan (`GET /plan/Pyrite/{id}`); list its cases (id, Test Title, Type) in plan order.

### Step 2 — Test run

- **Run title = the Test plan title, character for character** (`PYR-783 <ticket name>`).
- Look for an active run with that title (`GET /run/Pyrite?search=PYR-xxx&status=active`, exact title match). Found → reuse it (continue only cases without a result). Missing → `POST /run/Pyrite` with `{"title": <plan title>, "plan_id": <plan id>, "milestone_id": <id>}`. Never two runs with the same title open at once.
- **Milestone = the story's sprint.** Read the Jira card's sprint (the active one; several → the latest). Its name ends with `-S<NN>` (e.g. `xxxx xxx-S05`): take the number without leading zeros (`S05` → 5). In Qase project Pyrite find the milestone whose title ends with `Sprint <N>` (e.g. `xxxxxx- Sprint 5`; `GET /milestone/Pyrite?search=Sprint <N>`, match the whole `Sprint <N>`, so `Sprint 5` never matches `Sprint 15`). Create the run with `"milestone_id": <id>` in the same `POST /run/Pyrite`. Card has no sprint, the name has no `S<NN>`, or no / several milestones match → ask once; never create a milestone, never guess. A reused run that has a different or no milestone is reported, not changed, and no second run is made.
- Verify the run holds the same case count as the plan. Report run id and link `https://app.qase.io/run/Pyrite/{run_id}`.
- Do not complete or abort the run on your own. Leave it active for review unless the user says to complete it.

## Test accounts — read before Step 3

Logins for the run come from the tab **`Account Test`** of the Tracking sheet (the same sheet as Step 3b / `Config`; missing → ask once, never guess). Layout: row 1 = title, row 2 = header `URL | Env. | ThaID | E-mail | Password | Role | Remark`, data from row 3 (columns A-G).

**FORBIDDEN: never edit the account file.** The `Account Test` tab (and the whole accounts sheet) is read-only for this skill: no write, no append, no delete, no format change, no note, no mark, no comment, in any step, even when the user's account is spent or wrong. Only read. Anything that looks wrong → say it in chat.

1. Read the tab once at the start of the run. Keep only rows with `Env.` = `Dev`.
2. Pick the row by what the case needs: `Role` (the actor in the Precondition / Test Data, e.g. Admin, Learner), `ThaID` for ThaID-login cases, `Remark` for limits (read it; a row marked unusable / reserved is skipped). `URL` = the site to open: use it as the target for that case (`Qase.io` and `Prototype` rows are not the app under test).
3. No row fits the case's role → the case is `blocked` with the reason `ไม่มีบัญชี <Role> ใน Account Test`; never create or borrow an account on your own.
4. The password is read from the sheet at login time and typed into the page by Playwright only. It never goes into chat, report, Qase result, Drive, video text, repo or logs. Refer to an account by its `E-mail` / `Role` only. Do not record a frame showing a password in clear text.
5. A login that fails with the sheet's account: re-read the row once, retry once, then `blocked` and say which account (E-mail only).

### ThaID is limited — plan before running

A ThaID in `Account Test` can be used by **one** registration / ThaID-bound action; the sheet holds few. Auth / register / invite / ThaID-verify plans can burn all of them. So:

1. **Count first.** Before the first case, go through the plan and mark each case as **uses ThaID** (a real registration, ThaID login / confirm, create-user with a ThaID that the system will store) or **no ThaID** (validation, error message, UI state, duplicate / invalid input, expired / used link). Count the first group against the Dev rows with a ThaID that `Remark` does not mark used. Show the user one line: `ใช้ ThaID <n> เคส / มีให้ใช้ <m>`.
2. **Spend as few as possible.** Cases that need no ThaID must not take one from the sheet; a negative case uses an obviously invalid value typed for the case (wrong length, wrong checksum, letters), never someone's real ID. Chain cases: one successful registration's account is reused for every later case that only needs a registered user (login, invite, status). Order the run: no-ThaID cases first, ThaID cases last, one ThaID per distinct happy path.
3. **Short of ThaIDs** (`n` > `m`) → ask once, before running, which ThaID cases to run (list their Test Titles). No answer → run the cases that fit, the rest are `skipped` and reported `ไปเทสเอง: <Test Title>`; never reuse a spent ThaID, never invent one.
4. **No rerun that burns another ThaID without asking.** Step 3.4 "re-run once" does not apply to a case that consumed a ThaID: ask the user first (one line, which case, how many ThaIDs are left).
5. **Report usage.** At the end, in chat, list which sheet rows were consumed by E-mail / Role (never the number) so the user can mark them in the sheet. This skill never writes the `Account Test` tab (forbidden, see Test accounts).

### Step 3 — Run each case

Rules, environment and recording: [references/video-evidence.md](references/video-evidence.md). Execution rules (real UI steps, Expected per step, no shortcut through an API): same as the `testing-ticket-workflow` skill.

For every case in plan order:

1. Read the case: Precondition, Test Data, Steps, Expected Result (from Qase; the Drive TC sheet is the same data).
2. Record an mp4 of the whole case (video-evidence.md). **File name = the case's Test Title** + `.mp4`.
3. Judge per step against Expected Result: `passed`, `failed`, `blocked` (environment / data / precondition prevents the run) or `skipped` (not run).
4. Before recording `failed`, re-run once and rule out data / environment causes; keep the video of the final attempt. Exception: a case that consumed a ThaID is not re-run without asking (see "ThaID is limited").
5. **Store the mp4 in Drive** (this skill's own rule; video-evidence.md "Store" is for `/test-task`) and get the link of that exact file:
   1. Root = Drive folder `QASE_RUN_VIDEO_FOLDER` from the `Config` tab (missing → ask once, never guess).
   2. **Folder per ticket run:** look in the root for a subfolder named `PYR-xxx` (exact name). Found → use it. Missing → create it. Never two folders with one name.
   3. **Name the file after the Test Title** (replace only `/`): the first video is `<Test Title>.mp4`. If that name already exists in the folder, **keep the old file** (never delete or replace it) and upload as `<Test Title>(1).mp4`, then `(2)`, `(3)` … = the highest number found + 1. List the folder first to find it.
   4. Use the Google Drive connector. Upload fails → say so and stop that case; never use another host. Do not change sharing on your own.
   5. The link is the `webViewLink` of **the file just uploaded** (not the folder, not an older version).
   6. Put that link in the case's result (step 6) and note the file name in the report.
6. Post the result: `POST /result/Pyrite/{run_id}` with
   `{"case_id": …, "status": "passed|failed|blocked|skipped", "comment": "<actual result>\n<Drive mp4 link>", "time_ms": …}`.
   The **actual result** text = one or two plain lines of what was seen, then the link on its own line. For `failed`, say which step and what differed. A link only, with no text, is not enough.
7. Re-read the result (`GET /result/Pyrite/{run_id}` or the run page) once per run and confirm every case has a result and a link.

Closing the run (public report, Jira comment, bugs, card status) is Step 4.

### Step 3b — Update Test Status in the Drive TC sheet

After the cases are run (and again after any re-run in Step 4), write each case's result into **column K `Test Status`** of the ticket's Drive TC sheet, so the sheet matches Qase.

1. **Find the sheet:** the ticket's row in the `Summary` tab of the Tracking sheet, column `TC` (the Drive TC sheet link; the sheet sits in the Drive subfolder `PYR-xxx` under `DRIVE_FOLDER`). Missing → ask once, never guess.
2. **Match rows by Test Title** (column D = the Qase case title, exact). A case whose title is not found → report it and leave that row alone; never guess by position.
3. **Value:** `passed` → `PASSED`, `failed` → `FAILED`, `blocked` → `BLOCKED`, `skipped` → `SKIPPED` (the column's dropdown values). A case that was not run keeps K empty.
4. Write **only column K** of the matched rows. No other column, no format change, no TC text change. Read K back once: every run case shows its value.
5. Latest result wins: a case re-run in Step 4 gets its K updated to the new result. K must end equal to the final Qase result of every case.

### Step 4 — Close the run: public report, Jira, bugs

Runs after Step 3b, once every case has a result or was resolved in "Blocked / skipped" below. Jira work uses the Atlassian MCP (`discover` for operations not in the tool list; `getTransitionsForJiraIssue` before any transition, and use the transition whose name matches; no match → ask). The card is the ticket `PYR-xxx`, expected in status **Testing**.

**Blocked / skipped cases.** For every case that is `blocked` or `skipped` and whose cause you do not know, **ask the user** (one line per case, labelled with the case's AC/EC / Test Title, options inline). An answer that unblocks it → re-run that case. **No answer → skip the case**, say `ไปเทสเอง: <Test Title>` in the report. If any case stays skipped / blocked, **do not touch Jira**: no comment, no transition; the card stays in **Testing**.

**A. Every case passed**
1. Open the run in Qase and turn **Share report → Public link** on. Prefer the API (`PATCH /run/Pyrite/{run_id}/public` with `{"status": true}`, result holds the public `url`); if the call fails, do it in the run's dashboard page in the browser and copy the link. Already public → reuse its link. The link must open to the report: check it once.
2. Post one Jira comment on `PYR-xxx` (first read the card's comments: if a comment with this public link exists, skip it). The text goes **inside an info panel of type Success** (green):
   ```
   Test on dev: Passed
   Test run on Qase: Link <public report link>
   ```
   (`Link` is written as a hyperlink to the public report.) No other text, no secrets.
   **Panel:** send the body as an ADF document with one `panel` node, `attrs.panelType` = `success`, the two lines as paragraphs inside it (the Atlassian comment tool's ADF / rich format, not Markdown). Read the comment back and check the node is a `panel` with `panelType` `success`. If the tool can only send plain Markdown, say so and ask; do not post it unpanelled. Any failure comment from this skill uses `panelType` `error` the same way (Step 4B posts none today).
3. Transition the card to **Done**. Post the comment first, then transition; if either fails, say which and stop.

**B. Any case failed (the run is done but has failed results)**
1. Do **not** post to Jira yet. Build the link of the run dashboard **filtered to status Failed**: open the run dashboard (`https://app.qase.io/run/Pyrite/dashboard/{run_id}`), set the Status filter to Failed in the page and copy the address bar URL, so the filter is in the link.
2. Show the user that link and, per failed case, one line: Test Title, the step that failed, what differed from Expected, its video link. Ask once per case: **`บัคจริงไหม หรือต้องการข้อมูลเพิ่มเพื่อทดสอบ?`** with the options `บัคจริง` / `ไม่ใช่บัค (ผมตรวจพลาด)` / `ต้องการข้อมูลเพิ่ม`.
   - `ต้องการข้อมูลเพิ่ม` → ask what is needed, get the answer, re-run the case (step 3), update its result.
   - `ไม่ใช่บัค` → re-run the case once with the user's correction, update its result.
   - `บัคจริง` → open a bug (below). No answer → treat as unresolved: no bug, no Jira change, tell the user to check it themselves, card stays in **Testing**.
3. **Priority first.** Per `บัคจริง` case, settle the bug's Priority (Low / Medium / High / Highest) from the impact; propose one in the question above and let the user correct it. Priority decides link, Qase status and story status (table below).
4. **Open the bug** with the `create-bug-workflow` skill (its own confirm-before-create still applies). **Leave the Description empty**: no description text in the bug (title, Priority, Sprint, Parent and the link only; steps / evidence live in the Qase result). Always set:
   - **Title** = `[<Project>][<Area>][<Feature>] <what is wrong>`. `<Project>` = the site code from the `Config` tab (key `BUG_PROJECT_CODE`; one code per site). Then 1-2 more brackets, outer to inner, as the Qase suite / ticket names them (e.g. `[Admin][User Management]`, `[Security/Auth]`, `[Credits and Grades]`, `[Register][Learner]`). No space between brackets, one space before the text. The text is one line of the observed wrong behaviour in Thai (ticket terms, UI labels in quotes, error codes stay exact), e.g. `[NCBS][Admin][User Management] ระบบไม่สามารถค้นหาข้อมูลด้วย 'ชื่อผู้ใช้งาน' ได้`, `[NCBS][Security/Auth] Register Learner ไม่ได้ API sign-up ตอบกลับ 500 Internal Server Error`. No `Bug:` / `[Bug]` prefix, no ticket key, no expected-result sentence.
   - **Sprint** = the current sprint: the card's own sprint if it is active, otherwise the active sprint of the card's board. Cannot tell → ask.
   - **Parent** = the epic that fits the bug best (default: the card's own epic). Not sure → ask.
   - **Link work** and **Qase status** by Priority:

     | Priority | Link work item (bug → story) | Qase case status | Actual result in Qase | Story `PYR-xxx` |
     |---|---|---|---|---|
     | Low / Medium | `Relates to` the story | `passed`, or `passed with minor issue` if that status exists in Qase | bug link | not Block; follows Step 4A (see 6) |
     | High / Highest | `Blocks` the story | `failed` | bug link + Drive mp4 link (the `.mp4` of the failing run) | transition to **Block** |

     Check the exact link type name with `getIssueLinkTypes` before linking; no type named `Relates to` / `Blocks` → ask, never pick another.
   One bug per real failure; never a second bug for the same case.
5. **Update the Qase result** of the case after the bug exists (`POST /result/Pyrite/{run_id}` again, latest wins): status per the table, actual result = what was seen + bug link on its own line (+ the mp4 link on its own line for High / Highest; for Low / Medium keep the mp4 link too if already there). Re-read it once. Update column K of the Drive TC sheet to match (Step 3b: `passed` → `PASSED`, `failed` → `FAILED`).
6. **Close the story.**
   - Any High / Highest bug → transition `PYR-xxx` to **Block** (the transition named Block / Blocked). No pass comment while such a bug is open.
   - Only Low / Medium bugs (every other case passed, none skipped / blocked) → no Block; those cases count as passed for Step 4A (public report, pass comment, Done). The bug links stay on the story via `Relates to`.

## Rules

- MUST start every question to the PO or anyone else with its source label: `AC_xx:`, `EC_xx:` or `Business Rule: <name>` (several sources: list each; none, e.g. prototype only: `Prototype: <screen>`). Same text in chat, gate and any post. Never ask an unlabelled question.
- MUST run only steps a QA can do with the UI and DevTools. A case whose step needs the database is `blocked` with the reason; never skip the step or reach the DB. Report it for `/tc-pyr xxx update`.
- MUST update column K `Test Status` of the Drive TC sheet from the Qase results (Step 3b), only that column, rows matched by Test Title.
- MUST set the run's milestone to the one matching the story's sprint (`S<NN>` → `Sprint <N>`) when creating it.
- MUST name the run exactly like the Test plan.
- MUST name each video exactly like its Test Title; mp4 only.
- MUST put the Drive mp4 link of the file just uploaded into the actual result (comment) of every case that was run.
- MUST NOT delete or overwrite an earlier video: a repeat run adds `(1)`, `(2)` … to the file name.
- MUST NOT mark a case passed without running its steps.
- MUST ask about every blocked / skipped case whose cause is unknown; no answer = skip it, tell the user to test it by hand, leave the card in Testing.
- MUST show the failed-only dashboard link and ask `บัคจริงไหม หรือต้องการข้อมูลเพิ่มเพื่อทดสอบ?` before opening any bug. Never open a bug on your own.
- MUST set Sprint (current), Parent (best-fit epic, ask if unsure) on every bug and leave its Description empty. MUST title it `[Project][Area][Feature] <what is wrong>` (Step 4B.4).
- MUST link by Priority: Low / Medium → `Relates to` the story, Qase `passed` (or `passed with minor issue`), bug link in the actual result, story NOT moved to Block. High / Highest → `Blocks` the story, Qase `failed`, bug link + Drive mp4 link in the actual result, story moved to Block.
- MUST move the card to Done only when every case passed and none was skipped / blocked.
- MUST NEVER edit the account file / `Account Test` tab: read only, no write of any kind.
- MUST plan ThaID use before running (count, order, reuse, ask when short) and MUST NOT burn a second ThaID on a rerun without asking.
- MUST take test accounts from the `Account Test` tab (Dev rows, by Role) and MUST NOT write the token or any password in Qase, Drive, video, repo or chat.
- MUST NOT edit TCs or the plan here (the only sheet write is column K). A TC that looks wrong → report it, route to `/tc-pyr xxx update`.
- The only Jira comment from this skill is the Step 4A pass comment, in a Success info panel. No other comment.
- If the run starts to take long, say how many cases are done / left in one line; do not narrate each step.

## Working principles (pstack)

- **prove-it-works:** a result is recorded only from a run of the real steps, with the video as proof; read the results back once per run (step 3.7).
- **test-behavior-not-implementation:** judge each step by what the screen or DevTools Network shows against Expected, never by internals.
- **make-operations-idempotent:** one active run per plan title; a rerun continues only cases without a result.
- **boundary-discipline:** the token comes from `QASE_API_TOKEN` only and never reaches a video, result or chat.

## Language

Explain, ask and answer in Thai, always (questions, options, reports, confirmations). Code, commands, paths, error text and ticket terms stay exact. Text that a skill posts or writes (TC content, Jira comment, Discord messages, Qase results) follows the format and language that skill defines, not this rule.

## Report (chat, short)

Run id + link, counts (passed / failed / blocked / skipped), failed list with Test Title, anything not run and why, the public report link, the Jira comment / bug links, the card's new status, and `ไปเทสเอง: …` for any case left to the user.

## Do Not

- NEVER แก้แท็บ `Account Test` หรือชีตบัญชีทั้งไฟล์ **เพราะ** เป็นข้อมูลกลางของทีม (อ่านอย่างเดียว)
- NEVER เขียน token หรือ password ลง Qase, Drive, วิดีโอ, repo หรือแชท **เพราะ** ข้อมูลรั่ว
- NEVER บันทึก case ว่า passed โดยไม่ได้รันขั้นตอนจริง **เพราะ** ผลจะไม่มีหลักฐาน
- NEVER เปิดบั๊กก่อนผู้ใช้ตอบ `บัคจริง` **เพราะ** บัคซ้ำหรือบัคที่ไม่ใช่บัคทำให้ทีมเสียเวลา
- NEVER ลบหรือเขียนทับวิดีโอเดิม **เพราะ** เป็นหลักฐานของรอบก่อน

## Next

| สถานะ | Next Step |
|-------|-----------|
| ผ่านทุก case, การ์ด Done | → จบงาน |
| มีบั๊ก High / Highest, การ์ด Block | → dev แก้ แล้ว `/eng-qa-retest-bug` |
| TC ผิดหรือขาด | → `/tc-pyr <number> update` แล้ว `/qase-run <number>` ใหม่ |
