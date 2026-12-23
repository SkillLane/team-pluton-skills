# Pyrite (PYR-xxx) profile — core

Applies to every ticket with key `PYR-xxx`. Read by `tc-pyr` for create, update and review (not for `run`). Other parts load only at the step that needs them: [sheet-format.md](sheet-format.md) (sheet writes), [signoff.md](signoff.md) (Jira web link, Discord, question comment), [review.md](review.md) (review job).

## Targets
- Qase project: https://app.qase.io/project/Pyrite — API project code `Pyrite` (not `PYR` / `PYRITE`), base `https://api.qase.io/v1`.
- Qase token: env `QASE_API_TOKEN` (each person creates a personal API token in Qase account settings and exports it), header `Token: $QASE_API_TOKEN`. Never print, copy or store the value. Empty or 401 → tell the user to create and export their token; never ask them to paste it.
- Tracking sheet ("Pyrite QA"): the one entry point. Its link is team-private, not in this repo; each person gives it once and keeps it in memory or local notes. Missing → ask once.
- Drive output folder and TC sheet template: `Config` tab of the Tracking sheet (Key / Value), keys `DRIVE_FOLDER`, `TC_TEMPLATE`. Missing → ask once; never guess a link.
- Prototype: **not a source** (team decision). Never opened, compared or cited. The `PROTOTYPE_*` keys and the `PYR_PROTOTYPE_PASSWORD` login stay for people to look by hand; the password is never written anywhere.

## Create flow and sync
1. Write the TCs (rules below), create them in Qase project Pyrite (suite per feature, e.g. Authentication › Register).
2. In the Drive folder create subfolder `PYR-xxx` with the TC sheet copied from the template, formatted per [sheet-format.md](sheet-format.md).
3. Create or update the Qase Test plan ("Qase Test plan").
4. Update the tracking sheet row. Qase cases, plan, sheet and any CSV stay identical.

**Reuse rule:** before creating anything, look for an existing Drive subfolder `PYR-xxx` + sheet, Qase cases / suite and Test plan for the ticket. Found → update in place (same ids / links). Create only what is missing.

**`updateTCSheet`:** after a review or change, update all four in order: Qase TCs → Test plan → Drive TC sheet → tracking sheet. Ticket ambiguous → confirm.

**Definition of done (create):** Qase cases + Test plan + Drive sheet + tracking sheet, every TC file a Jira Web link, Jira `TC Status` = `DONE`, Discord thread created and its link saved ([signoff.md](signoff.md)). Then report and stop. No CSV attached to Jira. A Jira comment only when the user answers ใช่ to the question comment; setting `TC Status` is not a comment.

## Ticket review (before writing TCs)
**Source rule (PO + whole team): the ticket details are the only source of truth** for behavior, rules, flow, wording and scope. The prototype is an illustration only; Figma UI follows later. Never open, walk, compare or cite the prototype: no finding, question, "from prototype" mark or "ticket vs prototype" mismatch. A detail only the prototype shows does not exist for the TCs.

**Wording rule:** every button name and other UI text (labels, messages, headings) in a TC (Title, Precondition, Test Data, Steps, Expected) comes from the ticket only, exactly as written. A button or text the ticket does not name → describe the action in the ticket's words and add a `ticket ไม่ระบุชื่อปุ่ม …` line under "ต้องถาม PO" in the gate; never borrow a name.

1. **Ticket:** description, AC/EC, business rules, notes, links. Flow, step order and elements come from it too; what it does not give is a gap, never filled from the prototype or a guess.
2. **Figma / PRD:** review against them only if linked. Not linked = absent: never ask, write "no Figma / no PRD" in the pre-draft review only (never in the sheet). Figma that disagrees with the ticket → mismatch for the PO, no winner.
3. **Findings:** gaps inside the ticket (contradicting AC/EC, a rule without a value or limit, an unnamed button or text, an AC/EC with no visible result) become PO questions in the gate, each with its source label. Do not ask separately.
4. Execution env comes from `Config` / memory.

### Scope check (AC/EC outside this ticket)
Every PYR ticket has a section **"ไม่อยู่ใน ticket นี้:"** listing work of other cards. Check every AC and EC:

1. Read that section. Missing → say so in one line, judge scope from summary and description only.
2. **Listed items are cut, no questions:** no TC, not asked, not in the sheet. FYI line in the gate: `ตัดแล้ว: AC_03 (ของ PYR-xxx)`. Partial match → keep the in-scope part.
3. **Other cards named in the details are cut too.** A sentence in description, AC/EC, rules or notes that names another card (another `PYR-xxx` or a Jira link) gives that behavior to that card: no TC, no question, not in the sheet; FYI `ตัดแล้ว: <ย่อ> (อ้าง PYR-yyy)`. Cut only that part. Context-only mentions ("ดูเพิ่ม PYR-yyy", "ต่อจาก PYR-yyy") cut nothing. `check_tc.py` fails a TC that names another PYR key.
4. **Beyond scope (not listed):** an AC/EC whose behavior, screen or flow the summary and description do not cover, or that belongs to another feature, becomes a PO question with include / exclude in the gate; no TC until included. Excluded items are not written in the sheet; they stay in the FYI lines and the chat report (`AC_03 excluded: ask PO`). PO later says in scope → add via `/tc-pyr xxx update`.

### Source label
Every question to the PO or anyone else starts with the label of the ticket item it comes from and quotes the ticket's wording: `AC_03: เกิน scope? <สั้นๆ> — ขอ PO ยืนยันว่าอยู่ในการ์ดนี้ไหม`, `EC_02: ticket ไม่ระบุชื่อปุ่ม … — ขอ PO ระบุ`, or `Business Rule: <name>: …`. Several items → list each label. No source in the ticket → no question. Same text in chat, gate and any post. Never an unlabelled question.

## Qase Test plan
Always, one per ticket, never shared between tickets.
- **Title:** `PYR-xxx <ticket name>` (key, one space, Jira summary exactly). Never the key alone.
- **Description:** the Jira link, one line. **Cases:** every case id of the ticket in final TC order, nothing else.
- **API:** (1) find: `GET /plan/Pyrite?limit=100&offset=…`, page through, match a title equal to `PYR-xxx` or starting with `PYR-xxx ` (with the space, so PYR-78 never matches PYR-783); (2) missing → `POST /plan/Pyrite` `{"title","description","cases":[ids]}`; (3) found → `PATCH /plan/Pyrite/{id}` with the full body (`cases` replaces the list; also fixes a renamed title); never a second plan; (4) verify `GET /plan/Pyrite/{id}`: case count = TC count; report id and `https://app.qase.io/plan/Pyrite/{id}`.
- Any later case change re-syncs the plan in the same run. A plan is not a run: never start a run or set results.

## TC format rules
- **Test Case ID:** `TC-01`, `TC-02`, … (ask only past 99). Qase has no ID field.
- **Test Case Type** (sheet column; Qase custom field id 4, option ids 1-4): `Happy Path` (positive flow), `Failure Scenario` (rejected / invalid input, error), `Edge Case` (boundary, limit, unusual condition), `Exceptional Case` (unexpected state, system exception). Never Core/Edge (another project's types).
- **Ordering:** Happy Path → Failure Scenario → Edge Case → Exceptional Case, AC/EC order inside a type, IDs renumbered after sorting. Qase cannot set position: reorder by overwriting existing case slots, never delete + recreate.
- **Test Data / Test Step / Expected Result:** equal item count, numbered 1, 2, 3 without gaps, no `-` placeholder lines. Merge or split steps so each has its own data and expected; a count that truly cannot match is flagged, not padded.
- **Test Title** starts with "ตรวจสอบ", says what is checked, never the expected result.
- **Precondition, Test Data:** short sentences, one idea per line.
- **Style (every field):** natural semi-formal Thai. No special symbols or unusual characters (no emoji, arrows, decorative bullets, odd quotes or decorative brackets); plain numbers and normal punctuation only.
- **Glossary:** keep the ticket's English terms (checkbox, badge, dropdown, permission, scope, role, account, login, tab, filter, status); no glossary-vs-ticket questions; the term table is shown for information.

## QA-executable TCs (no DB access)
QA cannot read or write the database. Every TC runs end to end in the app and browser and is judged by what the user can observe.
- **Steps:** UI actions (click, type, select, upload), address bar, DevTools (Network, Application, Console, device toolbar, offline, block request), the team's test accounts. Never a DB query, direct write, seeding script or "ตรวจใน DB".
- **Expected:** visible text, state, navigation or count, or a status code / response field in Network that the ticket names. Never "ข้อมูลถูกบันทึกใน DB": write the visible effect (reload, reopen, value still there).
- Errors and rare states are triggered from the browser (offline, blocked request, narrow window), not the server.
- Each step names the account, the click and what to look at, in plain Thai.
- **Test Data:** the value or kind of account as the ticket says. Never ask the PO for test data or accounts.
- **Account:** name it by its `Role` from the `Account Test` tab (below), not by e-mail.
- **Only the DB can show it** (job, cron, log, migration, stored value with no screen or Network trace): no TC, no question; FYI `ตัดแล้ว: AC_xx (ตรวจ DB ไม่ได้)` and in the report `AC_xx: ตรวจ DB ไม่ได้ (QA ไม่มีสิทธิ์)`; nothing in the sheet.
- Before the gate: draft to `PYR-xxx-tc-draft.json` (scratchpad), run `python3 -I scripts/check_tc.py PYR-xxx <file>` (ID, Type order, Title, equal numbered counts, no `-`, no special symbol, no DB wording, no other card). Fix every line; show the gate only on `clean`. `--selftest` proves it still fails on bad input.

## Test accounts (`Account Test`, read only)
Supporting data for create, update, review and run. The ticket still decides the behavior; the tab only says which accounts exist.
- **Source:** tab `Account Test` of the Tracking sheet. Row 1 title, row 2 header `URL | Env. | ThaID | E-mail | Password | Role | Remark`, data from row 3. Read columns A-D and F-G only; never read column E (Password). Read once per run. Tab missing → go on without it and say so in one line.
- **FORBIDDEN: never edit the tab or the sheet.** No write, append, delete, format, note or comment, even if an account is spent or wrong. Say problems in chat.
- **Use:** Precondition and Test Data name the account by `Role` exactly as the tab writes it, and the Env. when the ticket's flow needs one. Pick accounts that fit the ticket (role, ThaID yes / no).
- **Never in a TC, sheet, Qase, Jira or Discord:** password, ThaID number, e-mail. The gate may list the matching E-mail / Role for the user's information only.
- **No row for a role the TC needs:** keep the TC (the ticket rules), add the FYI line `ไม่มีบัญชี <Role> ใน Account Test` to the gate and the report. Never a PO question; never create or borrow an account.
