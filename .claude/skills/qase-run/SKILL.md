---
name: qase-run
description: >
  Use when a QA runs the Qase Test plan of one Pyrite ticket (PYR-xxx): /qase-run <number> or
  "run test plan PYR-xxx". Covers the Test run, one mp4 per case on Drive, results in Qase, Test Status
  in the TC sheet, pass report + Jira comment + Done, or bug questions.
  Do NOT use for: writing TCs (/tc-pyr), other projects, filing bugs (/pyr-bug-report).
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
- [ ] TCs checked against the ticket's AC/EC before the run; any mismatch told and sent to `/tc-pyr xxx update`, run started only after it.
- [ ] Card comments read before the run; behaviour-changing ones shown; a contradiction handled like a mismatch; none used as a verdict.
- [ ] Each video shows the mouse pointer, a visible click ripple, a bottom caption bar (step text + path) and 1 s more per step (video-evidence.md "Mouse, clicks and pace"; checked on one frame at a click).
- [ ] Each video's circles follow video-evidence.md "Circle the result" (checked on one frame per video).
- [ ] API case: its mp4 shows the API request + response and the web page with the same data, both circled, no token on screen; result line says `API + web`.
- [ ] Videos in `QASE_RUN_VIDEO_FOLDER/PYR-xxx` (one folder); earlier videos untouched; names `<Test Title>`, `(1)` …; each result has its own new link.
- [ ] Column K = final Qase result of every run case; nothing else changed.
- [ ] Pass: every case result has its Drive video link before any Jira comment or Done (link missing → nothing posted, card stays Testing, user told); public link opens; one Success-panel comment (read back); Done only if all passed.
- [ ] Failed: failed-only link shown and answered before any bug; bugs via `/pyr-bug-report` (its closing checks passed).
- [ ] Blocked / skipped asked; unanswered reported `ไปเทสเอง`, card still Testing.
- [ ] ThaID count shown first; consumed rows reported by E-mail / Role; `Account Test` only read; no secret in any video, result or file.

## Steps

### Step 1 — Find the plan

1. Key = `PYR-<number>`. Missing → ask `PYR-?`. Non-PYR key → refuse in one line.
2. `GET /plan/Pyrite?limit=100&offset=…`, page through; match a title equal to `PYR-xxx` or starting with `PYR-xxx ` (with the space).
3. No plan → stop: `ไม่พบ Test plan ของ PYR-xxx`, point to `/tc-pyr xxx`. Never create a plan here.
4. `GET /plan/Pyrite/{id}`; list its cases (id, Test Title, Type) in plan order.
5. **Check the TCs against the ticket before the run** (the ticket is the only source; prototype never). Fetch the card once: AC/EC and details (Jira compact view plus the description). Compare with the plan's cases: (a) every in-scope AC/EC has a case; (b) each case's Test Title, Test Data, Steps and Expected say what the ticket says (rule, value, message, role); (c) no case tests something the ticket no longer has. Items cut by the tc-pyr scope rules (listed cuts, other-card, DB-only; pyr.md "Scope check") are not gaps. All match → say `TC ตรงกับ ticket` in one line and go on. Any mismatch → **stop before Step 2**: list each (AC/EC or Test Title, ticket says, TC says) and tell the user `TC ไม่ตรงกับ ticket → update TC ก่อนรัน`, hand it to `/tc-pyr xxx update` (its own gate and Approve apply; this skill edits no TC or plan). No run, no video, no result until the update is done; then re-read the plan (step 4), re-check once and start. Not updated → do not run, say so. Read only; no Jira or Qase write.
6. **Read the card's comments before the run** (`listJiraIssueComments`, one read, newest first; skip our own A.2 pass comments with the report link). Keep the ones from the PO, BA or dev that change or clarify a behaviour (rule, wording, scope, new or removed case); ignore chatter. None → say nothing. Some → show them in chat as short lines (author, date, gist), mapped to the plan's cases they touch. A comment that contradicts a case's Expected → **tell the user** which comment and which case (`คอมเมนต์ของ <author> ขัดกับ Expected ของ <Test Title> → update TC ก่อนรัน`), then hand the update to `/tc-pyr xxx update` (its own gate and Approve still apply; this skill edits no TC or plan itself). Same stop as step 5: the run starts only after the update is done and the plan re-read (step 4). A comment never decides pass / fail: the TC's Expected stays the judge. Read only; no Jira write.

### Step 2 — Test run

- **Run title = the plan title, character for character.**
- Active run with that title (`GET /run/Pyrite?search=PYR-xxx&status=active`, exact match) → reuse, continue only cases without a result. Missing → `POST /run/Pyrite` `{"title", "plan_id", "milestone_id"}`. Never two open runs with one title.
- **Milestone = the story's sprint.** The card's active sprint (several → latest) ends with `-S<NN>`; take the number without leading zeros (`S05` → 5); find the Qase milestone whose title ends with `Sprint <N>` (`GET /milestone/Pyrite?search=Sprint <N>`, whole-word, so `Sprint 5` never matches `Sprint 15`). No sprint, no `S<NN>`, or zero / several matches → ask once; never create a milestone. A reused run with another or no milestone is reported, not changed.
- Verify run case count = plan case count. Report run id + `https://app.qase.io/run/Pyrite/{run_id}`. Never complete or abort the run unless the user says.

## Test accounts — before Step 3

Read [references/accounts.md](references/accounts.md): `Account Test` tab (read only, never edited), pick by Role / ThaID, plan ThaID use first.

### Step 3 — Run each case

Recording: [references/video-evidence.md](references/video-evidence.md). Real UI steps, Expected per step, no shortcut through an API (same as the `testing-ticket-workflow` skill). A case that checks an API records **both** the API page (request + response) and the web page showing the same data, per video-evidence.md "API cases". Per case, in plan order:

1. Read Precondition, Test Data, Steps, Expected (Qase; the TC sheet holds the same).
2. Record an mp4 of the whole case, file name = Test Title + `.mp4`. **At each Expected, judge it (step 3) before you circle it in the video**, as video-evidence.md "Circle the result" says.
3. Judge each step against Expected: `passed`, `failed`, `blocked` (env / data / precondition) or `skipped`. Judge only against the TC's Expected (from the ticket), never the prototype.
4. Before `failed`, re-run once and rule out data / environment; keep the final attempt's video (ThaID exception: accounts.md rule 4).
5. **Store in Drive:** root `QASE_RUN_VIDEO_FOLDER` (`Config`; missing → ask once) → subfolder `PYR-xxx` (exact; reuse, else create; never two). List it first: new name `<Test Title>.mp4`; taken → keep the old file and use `(1)`, `(2)` … = highest + 1. Google Drive connector only; upload fails → say so, stop that case; never change sharing. Link = `webViewLink` of the file just uploaded; note the file name for the report.
6. **Record the result:** `POST /result/Pyrite/{run_id}` `{"case_id", "status", "comment", "time_ms"}` with `status` = `passed` / `failed` / `blocked` / `skipped` and `comment` = one or two plain lines of what was seen (for `failed`: which step, what differed).
7. **Attach the Drive link to that result** (the `webViewLink` from item 5, on its own line at the end of `comment`; send it in the same POST, or update the result if it went without). A case is not done until its result carries its own Drive link.
8. Read the results back once per run: every case has a result and its own Drive link. **Jira (Step 4) starts only after this read-back passes.**

### Step 3b — Test Status in the Drive TC sheet

After the run (and after any re-run in Step 4): sheet = `TC` column of the ticket's `Summary` row (missing → ask once). Match rows by Test Title (column D, exact; not found → report, leave it; never guess by position). Write **only column K**: `PASSED` / `FAILED` / `BLOCKED` / `SKIPPED`; not run → empty. No other column, format or text. Latest result wins. Read K back once.

### Step 4 — Close the run

Only after Step 3 item 8 (every result recorded and its Drive link attached). Per [references/close.md](references/close.md): ask about blocked / skipped first. **A** all passed → public report, one Success-panel Jira comment, Done. **B** any failed → failed-only dashboard link, ask `บัคจริงไหม หรือต้องการข้อมูลเพิ่มเพื่อทดสอบ?` per case; `บัคจริง` → `/pyr-bug-report xxx <bug seen>`.

## Rules

- MUST name the run like the plan, set the sprint milestone, name each mp4 like its Test Title, and put the link of the file just uploaded in every result.
- MUST NOT mark a case passed without running its steps; a DB-only step → `blocked`, reported for `/tc-pyr xxx update`.
- MUST ask about blocked / skipped and failed cases before any Jira change; bugs only via `/pyr-bug-report`, never on your own. A case result without its Drive video link → no Jira comment and no status change until it is attached. Done only when every case passed and none is blocked / skipped; the only Jira comment is the A.2 pass comment.
- MUST NEVER edit the `Account Test` tab; MUST plan ThaID use and never burn one on a re-run without asking.
- MUST NOT delete or overwrite an earlier video (only exception: video-evidence.md "Hygiene").
- MUST NOT write the token or any password anywhere. MUST NOT edit TCs or the plan (the only sheet write is column K); a TC that looks wrong → report it, route to `/tc-pyr xxx update`.
- Questions to the PO or others carry a source label (`AC_xx:`, `EC_xx:`, `Business Rule: <name>`; several → each); none → do not ask. Same text in chat and any post; never an unlabelled question.
- Long run → one line of done / left; no step narration.
- **Lean reads (tokens only; never skip a check):** Jira in the default compact view plus only the custom fields the step needs, never `view: full`; Qase responses piped through `jq` to the fields the step uses (`id`, `title`, `status`, …); Drive folder lists with names and ids only; Sheets read only the rows and columns the step needs; read back only what was just written; never re-read a file or response already in context.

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
