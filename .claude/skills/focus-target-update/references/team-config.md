# Team config — QA "Focus work" targets

Team-wide values. Change them here, not in SKILL.md. Values in `<…>` are kept out of the repo: read them from `team-config.local.md` in this folder (same keys; never commit it: before saving, check that the project's `.gitignore` covers `.claude/skills/*/references/*.local.md`, and ask the user to add that line if it does not). File or key missing → ask the user once for the value and offer to save it there. Per-person values are not stored: the skill finds the user's own column by name (SKILL.md step 0).

## Target sheet (READ ONLY for QA)

| Key | Value |
|---|---|
| Spreadsheet id | `<TARGET_SHEET_ID>` |
| Tab | `<TARGET_TAB_NAME>` (gid `<TARGET_TAB_GID>`) |
| Range to read | `'<TARGET_TAB_NAME>'!A1:Z200` |
| Date column | header `Date`, values like `17-Nov-2026` |
| Target column | header `Target` |
| Person columns | header `QA - <Full Name>` (one per QA) |
| Values the team writes (reference only) | `Fully Meet Expectation` · `Partially - Meet expectation` · `Not Meet expectation` · `Late value` (Team rules below) |

## Discord (server `<DISCORD_SERVER_ID>`)

| Purpose | Channel | URL / id |
|---|---|---|
| **Post the result** | `<TARGET_CHANNEL_NAME>` (the lead may rename it daily) | `https://discord.com/channels/<DISCORD_SERVER_ID>/<TARGET_CHANNEL_ID>` |
| **Read review evidence** | `<REVIEW_CHANNEL_NAME>` (text channel; each review request is a thread) | channel id `<REVIEW_CHANNEL_ID>` |

## Team rules (set by the lead)

| Key | Value |
|---|---|
| Time zone | `Asia/Bangkok` (UTC+7) |
| Reply deadline | `18:00` in the time zone above, same day. No retroactive updates |
| Late value | `Not response by 6 PM` — what the team writes in the cell when no reply came before the deadline |

Other team rules:
- The lead's daily post says "ตอบในนี้": reply under that post's thread if it has one, otherwise post a new message in the channel.

## Reviewer handles

| Nickname | Discord handle |
|---|---|
| `<nickname> (<first name>)` | `<REVIEWER_HANDLE>` — one row per reviewer, from team-config.local.md |

## Jira (`<JIRA_HOST>`)

| Meaning | Field |
|---|---|
| QA owner | `"QA Owner[People]"` |
| TC Status | one field per Jira project — `<TC_STATUS_FIELD_PROJECT_A>` — `DONE`, `QA REVIEWED` · `<TC_STATUS_FIELD_PROJECT_B>` — `DONE`, `QA-REVIEWED` (fetch both; a card has only its project's field) |
| Test Result Approval by QA | `<TEST_RESULT_APPROVAL_FIELD>` — `PASSED` / `FAILED` / `SKIPPED` |
| Card link | `https://<JIRA_HOST>/browse/<KEY>` |
