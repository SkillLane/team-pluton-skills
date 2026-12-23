---
name: tc-pyr
description: >
  Use when a QA prepares, updates or reviews the test cases of one Pyrite ticket (PYR-xxx):
  /tc-pyr <number> [update | review | run], "เขียน TC PYR-xxx", updateTCSheet. Covers TCs from AC/EC,
  HTML draft gate, Qase cases + Test plan, Drive TC sheet, tracking sheet, sign-offs.
  Do NOT use for: other projects, TC review without PYR rules (/eng-qa-tc-review), bugs, retest or test data.
---

# tc-pyr — เตรียม TC ของ ticket Pyrite

ใช้สำหรับเตรียม test case ของ ticket Pyrite หนึ่งใบ (`PYR-xxx`) ตั้งแต่เขียน TC จาก AC/EC, ให้ผู้ใช้ Approve จาก HTML draft,
สร้างใน Qase + Test plan + Drive TC sheet + tracking sheet, ไปจนถึง review และ sync ทุกที่ให้ตรงกัน
ต้องติดตั้ง pack `qa` ก่อน (สกิลนี้ใช้ `tc-fe-prep-workflow`, `tc-api-prep-workflow`, `tc-review-workflow` เป็นฐาน)

## Usage

```
/tc-pyr <number> [update | review | run]
```

ตัวอย่าง:

```
/tc-pyr 783            # เขียน TC ของ PYR-783
/tc-pyr 783 update     # sync Qase → Test plan → Drive sheet → tracking sheet
/tc-pyr 783 review     # review TC เทียบ ticket (ไม่ใช้ prototype)
/tc-pyr 783 run        # รัน TC ด้วยมือจากชีต
```

ตอบ ถาม และรายงานเป็นภาษาไทย ค่าของทีม (tracking sheet, Drive folder, reviewer, channel) อยู่ในแท็บ `Config` ของ tracking sheet
ไม่เก็บในไฟล์สกิล

## สกิลนี้ทำอะไรบ้าง

- อ่าน ticket จาก Jira (ticket คือแหล่งเดียว ไม่เปิด prototype) ตัดรายการนอกขอบเขต (ไม่อยู่ใน ticket / card อื่น / ต้องใช้ DB) แล้วเขียน TC ที่ QA รันได้ด้วย UI + DevTools
- ตรวจ draft ด้วย `scripts/check_tc.py` แล้วแสดง HTML draft รอ Approve ก่อนเขียนอะไรออกภายนอก
- หลัง Approve: สร้าง TC ใน Qase → Test plan `PYR-xxx <ticket name>` → Drive TC sheet → tracking sheet → Jira web link → `TC Status` → เธรด Discord
- `review`: เทียบ TC กับ ticket อย่างเดียว รายงาน Good / Need Improve แล้วเสนอแก้ รอ Approve ก่อนอัปเดต
- `update`: sync Qase, Test plan, Drive sheet และ tracking sheet ให้เหมือนกันทุกที่

**Session start:** follow `references/session-start-context.md` (from the `qa` pack, `.claude/references/`).

## Acceptance Criteria

Follow `references/qa-closing-shared.md` (from the `qa` pack), plus:

- [ ] Create: `Ticket Detail Status` was `Details Provided` before any write (else stopped and sent to the PO).
- [ ] Key from the command; ticket the only source (prototype not opened); wording from the ticket; gaps in the gate.
- [ ] Scope check done; listed and other-card items cut without questions; questions labelled.
- [ ] `check_tc.py` said `clean`; no DB step; HTML draft approved before any write.
- [ ] Output follows pyr.md (Type values, ID, wording, order).
- [ ] Sheet per sheet-format.md: K and M empty on every created or added row (read back), a K result already on an existing row left as it was; review / update fixes re-applied the `TC_TEMPLATE` format.
- [ ] One plan `PYR-xxx <ticket name>` with exactly the ticket's cases; Qase, plan, sheet and tracking row match.
- [ ] Create: `TC Status` `IN PROGRESS` while working, `DONE` at sign-off; every TC file one Jira Web link; one thread `PYR-xxx <Jira name>` with one reviewer who is not the creator.
- [ ] Review: column F and `TC Status` `QA-REVIEWED`; reply `Reviewed` after fixes, else `Passed`, matched the approved text.
- [ ] Every Discord post through the browser, asked right before, confirmed text, URL read back; Jira comment and Discord question post only after ใช่.
- [ ] Nothing posted outside the definition of done and sign-offs; no secret written.

## Steps

### Step 1 — Read the command

| Input | Job | Read |
|---|---|---|
| `/tc-pyr 783` or `PYR-783` | **create** (Step 2) | [pyr.md](references/pyr.md); [sheet-format.md](references/sheet-format.md) at step 8; [signoff.md](references/signoff.md) at steps 9-11 |
| `/tc-pyr 783 update` or `updateTCSheet` | **update** (Step 3) | pyr.md; sheet-format.md at step 3 |
| `/tc-pyr 783 review` | **review** (Step 2b) | pyr.md + [review.md](references/review.md); sheet-format.md if fixes; signoff.md at step 5 |
| `/tc-pyr 783 run` | **run** | [execute.md](references/execute.md); pyr.md only for its "Definition of done" if needed |
| Number missing | — | Ask one line: `PYR-?` |
| Another project's key | — | Refuse in one line |

Open a reference only when its step comes. The profile's rules override generic workflow defaults where they differ.

### Step 2 — Create (default job)

1. Announce: `Using **tc-pyr** → PYR-783 · create.`
2. **Details gate (first, create only):** fetch only the card's `Ticket Detail Status` (`customfield_11200`). Not `Details Provided` (`Pending Details`, empty) → **stop**: say in Thai `ticket ยังไม่ Details Provided ให้คุยกับ PO ก่อนค่ะ` with the current value; write nothing (no TC, no `TC Status`, no Qase / sheet / Discord). Run again after the PO has set it to `Details Provided`.
   Then fetch the ticket (summary = **ticket name**, AC/EC, Jira link). Run pyr.md "Ticket review" and "Scope check": cut listed, other-card and DB-only items (FYI `ตัดแล้ว` lines for the gate); beyond-scope AC/EC become labelled PO questions. Read the `Account Test` tab (pyr.md "Test accounts", read only) for the roles the TCs need.
   **Pick-up:** read the card's `TC Status`. `TO DO` → set `IN PROGRESS` (`editJiraIssue`, `fields: {"TC Status": {"value": "IN PROGRESS"}}`; only this field, no status change, no comment), read back once. Other value → leave it, say it in one line. Create only.
3. Reuse check (pyr.md "Reuse rule"). Update in place; never duplicate.
4. Write the TCs with the `tc-fe-prep-workflow` skill (UI) or the `tc-api-prep-workflow` skill (API / Swagger), followed completely, pyr.md as overlay (wording from the ticket only, QA-executable). Save `PYR-783-tc-draft.json`, run `python3 -I scripts/check_tc.py PYR-783 <file>`, fix every line until `clean`.
5. **Review gate (HTML).** Local file `PYR-783-tc-draft.html` (scratchpad, not published), opened for the user. Shows: key + name; `ตัดแล้ว` and `ไม่มีบัญชี` FYI lines; TC count per Type; every TC in final order (ID, Title, Type, Precondition, Test Data, Steps, Expected); a section **ต้องถาม PO** (labelled questions, include / exclude per beyond-scope item; no TC until included); the sign-off actions (`TC Status` = `DONE`, thread name, random reviewer, exact first message); planned targets (Qase suite, Jira web links with file name + URL, plan title `PYR-783 <ticket name>`, Drive folder, tracking row). Ask once: `Approve / แก้ไข?`
   - **Approve** → step 6. Nothing was written to Qase, Drive or the tracking sheet before this.
   - **แก้ไข** → change the draft, regenerate, ask again. Silence or a question is not approval.
6. Create the TCs in Qase project Pyrite.
7. Create / update the Test plan `PYR-783 <ticket name>` with exactly these cases (pyr.md "Qase Test plan"); verify the count.
8. Drive subfolder + TC sheet per sheet-format.md (K and M empty); update the tracking row.
9. Jira web links (signoff.md).
10. Create sign-off (signoff.md): `TC Status` = `DONE`, then the Discord thread, asked right before posting. Stop at the first failure and say which step failed.
11. Question comment (signoff.md), only if PO questions are open.
12. Stop at the definition of done (pyr.md). No CSV attach.

### Step 2b — Review

1. Announce: `Using **tc-pyr** → PYR-783 · review.`
2. Load the TCs (Qase suite / Drive sheet) and the ticket (AC/EC, rules, "ไม่อยู่ใน ticket นี้:"). The prototype is not opened.
3. Run the `tc-review-workflow` skill with review.md.
4. Report Good vs Need Improve in chat, short, findings quoted, questions labelled. Nothing written yet.
5. **Sign-off gate (always).** One HTML gate, one question:
   - the **fix proposal**, only if TCs can fix a finding: changed / added / removed rows marked with their finding; PO findings listed, not changed;
   - the **sign-off actions**: Summary column F, Jira `TC Status`, the exact Discord reply: `Reviewed` when fixes are applied, else `Passed` (signoff.md "Review sign-off").
   Ask once: `Approve / แก้ไข?`
   - **Approve** → in order, stopping at the first failure and saying which: (a) fixes → Step 3 for all four places, sheet per sheet-format.md (whole sheet re-applied, added rows like template rows, K and M never written); (b) column F = `QA-REVIEWED`; (c) Jira `TC Status` = `QA-REVIEWED`; (d) the reply (`Reviewed` after fixes, else `Passed`) in the existing thread, asked right before. Do not ask for Approve again.
   - **แก้ไข** → change, regenerate, ask again. No approval = no write, no post.
6. Report: what was updated, column F, `TC Status`, the `Reviewed` / `Passed` reply link, open PO questions.

### Step 3 — Update (full sync, always all four)

Show the changed TCs in the same HTML gate (changed / added / removed marked) and wait for **Approve** (an Approve from review step 5 counts; never ask twice). Then in order, no skipping:

1. **Qase TCs** — change / add / remove in place (same ids; reorder by overwriting slots).
2. **Test plan** — re-sync cases and title; verify count.
3. **Drive TC sheet** — same rows, IDs renumbered `TC-01…` after sorting, sheet-format.md re-applied; changed and added rows read back against a template row. Never write K or M (a K result from `/qase-run` on an existing row stays).
4. **Tracking sheet** — the ticket's row (TC count, links, status).

One report line per step. A failed step → say which, not done. All four must end identical.

## Rules

- MUST take the ticket key from the command; never guess it.
- MUST show the HTML gate and get explicit Approve before the first write to Qase, Drive or the tracking sheet (create, update, review fixes).
- MUST follow pyr.md for source (ticket only, never the prototype), wording, scope, labels and format; sheet-format.md for every sheet write (create, update and review never write K or M; only `run` writes K, per execute.md).
- MUST create or update the Test plan after every create / update, and keep Qase cases, plan, sheet and tracking row identical.
- MUST write TCs a QA runs with UI and DevTools only; no PO question for test data.
- MUST NEVER edit the `Account Test` tab or its sheet; read it only, never column E (Password).
- MUST ask before every Discord post, right before sending, with exact text and target; post only on a clear `ใช่`, through the browser only ([discord-browser.md](references/discord-browser.md)): no webhook, bot token or Discord MCP.
- `TC Status` is set to `IN PROGRESS` only at pick-up; Discord, column F and `TC Status` `DONE` / `QA-REVIEWED` only in the two sign-offs, after Approve.
- MUST NOT write secrets (Qase token, passwords) anywhere. Token only from `QASE_API_TOKEN`.
- MUST NOT invent a rule the profile lacks: ask once and propose the answer for the profile.
- No Playwright automation in this flow unless asked. Read Jira and `Config` once per run; read back every write (Qase count, sheet format, Jira link, Discord URL).
- **Lean reads (tokens only; never skip a check):** Jira in the default compact view plus only the custom fields the step needs (e.g. `TC Status`), never `view: full`; Qase list / search responses piped through `jq` to the fields the step compares (`id`, `title`, …); Sheets read only the range the step needs (the ticket's `Summary` row, `Account Test` columns A-D and F-G); Discord one page-text read per check, screenshots only where discord-browser.md asks; read back only the field or cell just written; never re-read a file or response already in context.

## Communication

Thai always for explaining, asking and reporting; code, paths, errors and ticket terms exact; posted text follows its own format. One question per turn, one line, options inline, no preamble. One gate; never ask what the profile, ticket, `Config` or an earlier answer gives. Report in a few lines (counts, Qase suite, plan, sheet links, open issues); no recap, no offers of follow-up work; tables only for decisions. Brevity is for chat, not for TC content.

## Refusal-first

| Request | Do |
|---|---|
| Another project's key or no key | Refuse another project in one line; ask for the number otherwise |
| Review without PYR rules | `/eng-qa-tc-review`; PYR rules → `/tc-pyr 783 review` |
| Jira comment | Only the approved question comment, or when the user asks explicitly |
| Bug, retest, test data | `/eng-qa-create-bug`, `/eng-qa-retest-bug`, `/eng-qa-test-data-prep` |

## Do Not

- NEVER เขียนลง Qase, Drive, tracking sheet หรือโพสต์ Discord ก่อนผู้ใช้ Approve **เพราะ** ย้อนกลับยาก (Web link ลบไม่ได้, เธรด Discord ซ้ำได้)
- NEVER เปิด เทียบ หรืออ้าง prototype **เพราะ** PO และทีมตัดสินว่า ticket คือแหล่งเดียว (prototype เป็นภาพประกอบ)
- NEVER เขียนคอลัมน์ K `Test Status` และ M `Remark` ของ Drive TC sheet ตอน create / update / review **เพราะ** K เป็นผลเทสจาก `/qase-run` หรือ `/tc-pyr <number> run` เท่านั้น และ M ไม่มีใครเติม
- NEVER เขียน token หรือ password ลงชีต Qase Jira repo หรือแชท **เพราะ** ข้อมูลรั่ว
- NEVER เขียน TC ที่ต้องใช้ฐานข้อมูล **เพราะ** QA ไม่มีสิทธิ์ DB

## Next

| สถานะ | Next Step |
|-------|-----------|
| TC สร้างเสร็จและมีเธรดรีวิวแล้ว | → ผู้รีวิวรัน `/tc-pyr <number> review` |
| TC ผ่านรีวิว (`QA-REVIEWED`) | → `/qase-run <number>` |
| ต้องแก้ TC | → `/tc-pyr <number> update` |
