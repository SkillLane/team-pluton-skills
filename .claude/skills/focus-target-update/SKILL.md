---
name: focus-target-update
description: >
  Use when a QA reports their own daily Focus-work target result in the team Discord Target channel.
  Triggered by /focus-target-update [date] (date like 17-Nov; default today), or when the user says อัปเดตเป้า,
  แจ้งเป้าวันนี้, ตอบเป้า, ส่งเป้า, รายงานเป้า or update target.
  Covers: reading the day's Target rows from the Focus work Google Sheet (read only), collecting the user's own
  evidence from Jira and Discord review threads, judging each row, showing a draft, and posting one message only
  after the user approves.
  Do NOT use for: writing any Google Sheet, reporting other people's columns, creating Target rows, or the daily
  stand-up note.
---

# focus-target-update — Focus target update

ใช้สำหรับรายงานผลเป้า Focus work รายวันของ QA คนเดียว (ตัวผู้ใช้เอง) ลงช่อง Target ใน Discord ของทีม
โดยอ่านแถวเป้าจากชีต (อ่านอย่างเดียว) เก็บหลักฐานจาก Jira และเธรดรีวิวใน Discord ตัดสินทีละแถว แล้วโพสต์หลังผู้ใช้ Approve

## Usage

```
/focus-target-update [date]
```

ตัวอย่าง:

```
/focus-target-update            # วันนี้
/focus-target-update 17-Nov     # วันที่ระบุ
อัปเดตเป้าวันนี้
```

Talk to the user in Thai. Team values (sheet, channels, Jira fields, reviewer handles, team rules) live in
[references/team-config.md](references/team-config.md); browser recipes A–C for Discord live in
[references/discord-recipes.md](references/discord-recipes.md) — use them only when no Discord connection is
available; with a connection, read and post the same channel ids directly.

## สกิลนี้ทำอะไรบ้าง

- หาว่าเป็นใครและรายงานวันไหน (เวลาไทย) พร้อมเตือนเรื่องเส้นตายตอบผล (`Reply deadline` ใน team-config)
- อ่านแถว Target ของวันนั้นจากชีต Focus work (อ่านอย่างเดียว) แล้วแยก N และชนิดของแต่ละแถว
- เก็บหลักฐานของผู้ใช้เองจาก Jira (TC done / TC reviewed / RTT / test done) และเธรดรีวิว TC ใน Discord
  พร้อมตัดการ์ดที่เคยรายงานไปแล้ว
- ตัดสินแต่ละแถว (ได้ตามเป้า / บางส่วน / ไม่ได้ตามเป้า / ยังยืนยันไม่ได้) และผลรวม
- แสดงตารางหลักฐาน + ร่างข้อความ + gaps แล้วหยุดรอ Approve
- โพสต์ข้อความเดียวลงเธรดของหัวหน้าหรือช่อง Target หลัง Approve — ไม่เขียนชีต ทีมกรอกเอง

## Acceptance Criteria

- [ ] Sheet column found by the `QA - <Full Name>` header; identity never guessed
- [ ] Every Target row of the day appears in the draft in sheet order with `(<ได้>/<เป้า>)` and a mark (or `(?/<เป้า>)`
      when a feeding source failed; optional rows with no work omitted)
- [ ] Every counted card traces to a Jira change or a Discord reply by/to the user inside the window, counted once per row
- [ ] Every failed source shows as "ยังยืนยันไม่ได้" / in the gaps, never as `0` or ❌
- [ ] No sheet or Jira write; no Discord post or edit before the user approves the exact text
- [ ] After posting: the message is verified in the channel or thread and its link is reported

## Steps

### 0. Who and which day

1. Get the current date and time in the team time zone (team-config `Time zone`). Day = today unless the user names one (`17-Nov`). Window = that day 00:00–24:00 in that time zone.
2. Identity: the full name the user gave in this chat wins; else the Jira connection's current-user info → full name (it may come as a nickname form like `Somchai (Nick, ชื่อเล่น)`: the first word is the first name — match the `QA - <FirstName> …` header). Neither gives a name → 🛑 ask for it once, never guess. Sheet column = header `QA - <Full Name>`; post header = first name + day (`<FirstName> <d Mon>`). Column not found → 🛑 STOP, show the `QA - …` headers and ask which is theirs.
3. Time gate (team-config Team rules):
   - Before the `Reply deadline` today → note to the user: "ผลอาจยังไม่ครบ ต้องโพสต์ก่อน <Reply deadline>".
   - After the `Reply deadline`, or a past day → put a ⚠️ warning at the top of the reply: no retroactive updates are taken and the cell may already read the team's `Late value`. Still build the full draft; post it only if the user explicitly says to post after seeing the warning.

### 1. Target rows

Read the range in team-config from the sheet. Read fails → 🛑 STOP, tell the user the sheet could not be read, draft nothing (no targets known, no fallback to A/B). Keep rows whose `Date` equals the day. Parse N from the Target text: "อย่างน้อยคนละ 3 ใบ" → 3; a range "1-2 ใบ" → **lower bound 1** (say so in the step 5 table). A Target cell can have several lines: the **first line** is the row title (parse N and "ถ้ามี" from it; a title ending "ถ้ามี" is optional). Later lines like `- <Project A> <nickname A><nickname B>` / `- <Project B> <user nickname>` assign projects to people: count only cards of the project whose line names the user (first name or nickname from identity); no line names the user → count every project.

Row kinds: **Clear RTT** · **Testing ticket** (same evidence as Clear RTT: a ticket the user finished testing) · **TC Prep** (TC done / sent to review) · **Review TC** (the user reviewed someone else's TC) · **TC Prep และส่งรีวิวให้ผ่าน** (prepared **and** review passed). A title with "(เพิ่มเติม)" is an extra row of the same kind: own bullet, filled only with cards not already counted in the main row.

**No rows for the day** → never create rows. 🛑 STOP and ask, in one message, which basis to use:
- (A) the targets of the latest earlier day that has rows — quote that day and its rows with their numbers (read from the sheet, never from memory);
- (B) report-only: finished work with no `(ได้/เป้า)`, no ✅/⚠️/❌, no overall verdict.

Recommend (A); recommend (B) instead when the lead's post for the day (read it first: step 2 Target channel (a)) says no target was set (e.g. "วันนี้ไม่ได้ตั้งเป้าหมาย"). Build nothing further until the user answers. Non-interactive run (no one can answer in this session) → prepare only the (B) draft, say the verdict waits for the A/B choice, and ask A/B in the step 5 checkpoint.

### 2. Evidence (inside the window — read in the order below)

**Target channel** (recipe A, read only): (a) the lead's post for the day — its text and whether it has a thread; not found → gaps "ไม่พบโพสต์หัวหน้า" and ask where to post in the step 5 question. (b) The user's own messages back to 5 working days. Discord handle = their `author` username (only display names readable → use the display name that matches the first name), never the header text (`<FirstName> <d Mon>`); none found → ask once before judging Discord (c). A card is new only if its state is new (e.g. Testing → Done); same card, same state already reported on an **earlier** day → drop it and list it in the gaps. The user's own post for the day being reported never counts as "already reported": a re-run corrects that post (recipe C). Channel read failed → keep every card and list "เช็คซ้ำไม่ได้: KEYs" in the gaps.

**Jira** — JQL: `"QA Owner[People]" = currentUser() AND updated >= "<start>" ORDER BY updated DESC` (no upper bound: `updated` keeps only the latest change, so a card touched again after a past day would be missed; the changelog decides the window). Open each hit with its changelog and the fields `summary,status,issuetype,comment,<both TC Status ids>,<Test Result Approval id>`; keep changes authored by the user inside the window. JQL error → Jira source = `failed`. Opening one hit fails → that card's state is unknown: leave it out of the count, list "อ่านไม่ได้: KEY" in the gaps, and treat its row as fed by a failed source.

| Evidence | Jira signal (field ids: team-config › Jira) | Post line text |
|---|---|---|
| TC Prep | `TC Status` → `DONE`, or a comment by the user inside the window containing a table with a TC ID column | `TC = Done` (+ ` ส่งรีวิว <reviewer> แล้ว` if a review thread exists) |
| TC passed review | `TC Status` → `QA REVIEWED` / `QA-REVIEWED` | `TC = Reviewed` |
| RTT cleared | `Test Result Approval by QA` → `PASSED` / `FAILED` / `SKIPPED` | `Test done = Pass` / `Fail` / `Skip` |
| RTT cleared / test story done | status → Done by the user (no approval change) | `Test done = Done` |
| Test finished, card moves on | status from TESTING → a later status (e.g. DEPLOYING, READY TO DEPLOY) by the user, approval unchanged | `Test done = <new status, Title Case>` |
| Review TC (Discord (c) below) | — | `Reviewed` |

**Discord review threads** (recipe A): count (a) threads the user opened to send a TC for review → TC Prep "ส่งรีวิว"; (b) a reviewer's "Reviewed" / ผ่าน / approved on the user's thread → review passed; (c) threads opened by someone else whose request mentions the user (@handle or name) and that the user answered "Reviewed" → **Review TC**; request text not readable but the user answered "Reviewed" → count it and list "mention ไม่ได้ตรวจ: <thread>" in the gaps. "Reviewing" alone = started, not done. Name reviewers by the Reviewer handles table in team-config. Record each reply's Thai time; a reply after the `Reply deadline` still counts for its day but goes to the gaps as late.

**Card type** for every card: Jira `issuetype` (open the card by a key taken from a thread title). Resolve it before drafting. Still unknown (type lookup failed; the count is unaffected) → put the card line directly under the row bullet with no sub-group, and list "type unknown: KEY" in the gaps.

**Source status:** for each source (sheet, Jira, review threads, Target channel) record `ok` (answered; an empty list is a real 0) or `failed` (error, Bad Request, thread would not open).

### 3. Verdict per row

Count = distinct cards (or untitled threads) of the row's kind; for "ส่งรีวิวให้ผ่าน" only TCs both prepared and passed review.

| Count | Value | Post mark |
|---|---|---|
| ≥ N | Fully Meet Expectation | ✅ ได้ตามเป้า |
| 1 … N−1 | Partially - Meet expectation | ⚠️ ได้ตามเป้าบางส่วน |
| 0 (all sources ok) | Not Meet expectation | ❌ ไม่ได้ตามเป้า |
| a feeding source failed and count < N | — | ยังยืนยันไม่ได้ |
| optional row, no work | blank | row omitted |

Overall: every judged row ✅ → **ได้ตามเป้าทั้งหมด**; no ✅ and no ⚠️ → **ไม่ได้ตามเป้า**; otherwise → **ได้ตามเป้าบางส่วน**. Any row "ยังยืนยันไม่ได้" → append "(รอยืนยัน <row>)" to the overall line.

### 4. Draft

One message: header line, then one bullet per Target row in sheet order, titled with the row's Target text, `(<ได้>/<เป้า>)` and its mark. Under it `- Story` / `- Bug` sub-groups (omit empty ones); one card per line as a masked link `[KEY](<Card link from team-config>)` + the post line text from the step 2 table. A review thread with no card id → its title as plain text, no link. A row with no evidence → `- ไม่มีงาน`. A row fed by a failed source ("ยังยืนยันไม่ได้") → `(?/<เป้า>)` with no mark, list only the cards found, never `- ไม่มีงาน`. Full example: Output Template below.

Report-only (basis B): header `<FirstName> <d Mon>: งานที่เสร็จวันนี้`, one bullet per kind that has finished work, titled with the kind name only (`Clear RTT`, `TC Prep`, `Review TC`); omit kinds with none (no `- ไม่มีงาน`), same sub-groups, no ratios, no marks.

### 5. 🛑 CHECKPOINT — show and wait

In chat, show:
1. Table `แถวเป้า | เป้า | ได้ | หลักฐาน (key · เวลาไทย · ลิงก์) | ผล` — line by line the same as the draft. Basis B: `กลุ่มงาน | การ์ด | ประเภท | หลักฐาน (เวลาไทย · ลิงก์)`. Links are short masked text, never a bare URL: `[PROJ-1040 thread](https://discord.com/channels/…)`, `[PROJ-1010](<Card link>)`.
2. The full draft text.
3. Gaps: every failed source, every item step 2 sends to the gaps, and the exact destination (lead's thread URL or the channel).
4. The question: "Approve ให้โพสต์ไหม หรือจะแก้ตรงไหน" — plus the A/B choice or the destination when step 1 or 2 deferred it here.

Apply requested edits and show the full draft again.

### 6. Post (only after Approve)

Post to the destination shown at the checkpoint: the lead's thread if it has one, else a new channel message (recipe B). Correcting the user's own post of the day → recipe C, after showing old text and new text side by side and getting Approve. Post nowhere else.

| Failure | Do |
|---|---|
| Tab not on the chosen channel/thread right before sending | Abort, re-open the dedicated tab, start recipe B again |
| Discord tab crashed | Reload the tab, read the box, continue from recipe B step 3 |

Then report: short Thai note — verdict per row, items "ยังยืนยันไม่ได้", the Discord message link as `[โพสต์เป้า](url)` (or "ยังไม่ได้โพสต์"), and that the sheet is left for the team to fill.

## Output Template

Discord post (basis A; `<Card link>` from team-config, here with the placeholder host):

```
<FirstName> 3 Dec: ได้ตามเป้าบางส่วน
- Clear RTT อย่างน้อยคนละ 1-2 ใบ (2/1) — ✅ ได้ตามเป้า
  - Story
    - [PROJ-1010](https://<JIRA_HOST>/browse/PROJ-1010) Test done = Pass
  - Bug
    - [PROJ-1022](https://<JIRA_HOST>/browse/PROJ-1022) Test done = Done
- TC Prep อย่างน้อยคนละ 3 ใบ (2/3) — ⚠️ ได้ตามเป้าบางส่วน
  - Story
    - [PROJ-1031](https://<JIRA_HOST>/browse/PROJ-1031) TC = Done
    - [PROJ-1033](https://<JIRA_HOST>/browse/PROJ-1033) TC = Done ส่งรีวิว <reviewer> แล้ว
- Review TC อย่างน้อยคนละ 3 ใบ (3/3) — ✅ ได้ตามเป้า
  - Story
    - [PROJ-1040](https://<JIRA_HOST>/browse/PROJ-1040) Reviewed
    - [PROJ-1041](https://<JIRA_HOST>/browse/PROJ-1041) Reviewed
  - Review TC หน้า dashboard ใหม่ Reviewed
```

Final note to the user (after step 6):

```
ผลรายแถว: Clear RTT ✅ · TC Prep ⚠️ · Review TC ✅
ยังยืนยันไม่ได้: <row หรือ "ไม่มี">
[โพสต์เป้า](<Discord message link>)   ← หรือ "ยังไม่ได้โพสต์"
ชีตไม่ได้แก้ ทีมกรอกเอง
```

## Do Not

- NEVER write the Google Sheet or Jira, or pick a team-side value such as the `Late value` (team-config) **เพราะ** QA has no edit rights; the team fills the sheet from the Discord reply
- NEVER post or edit a Discord message before the user approves the exact text — "อัปเดต" in the request is not an Approve **เพราะ** posts are public to the team; a wrong verdict cannot be taken back quietly
- NEVER turn a failed source into `0` or ❌ **เพราะ** a failed read is "ยังยืนยันไม่ได้" (step 2 Source status)
- NEVER invent a target number **เพราะ** verdicts must trace to a Target row or to a basis the user chose
- NEVER count one card twice in a row (TC `DONE` + its review thread = 1), or count a thread not addressed to the user as Review TC **เพราะ** it inflates the ratio
- NEVER add a reason / "เพราะ" line to the post **เพราะ** the user does not post reasons unless asked; open questions belong in the checkpoint gaps

## Next

คำสั่ง `/eng-qa-*` ด้านล่างอยู่ใน pack `qa` ไม่ได้มากับ `pm-eng` — ติดตั้งด้วย `scripts/install-to-project.sh <project> --pack qa` (หรือ `--pack all`)

| สถานะ | Next Step |
|-------|-----------|
| โพสต์แล้ว | จบ — ทีมกรอกผลลงชีตเอง |
| ยังไม่ได้โพสต์ / มีแถว "ยังยืนยันไม่ได้" | แก้ source ที่ล้ม แล้วรัน `/focus-target-update` ซ้ำก่อน `Reply deadline` |
| แถว Review TC ยังไม่ถึงเป้า (ต้องติดตั้ง pack `qa` ด้วย) | → `/eng-qa-tc-review` |
| แถว Clear RTT / Testing ticket ยังไม่ถึงเป้า (ต้องติดตั้ง pack `qa` ด้วย) | → `/eng-qa-testing-ticket` หรือ `/eng-qa-retest-bug` |
| แถว TC Prep ยังไม่ถึงเป้า (ต้องติดตั้ง pack `qa` ด้วย) | → `/eng-qa-tc-fe-prep` หรือ `/eng-qa-tc-api-prep` |
