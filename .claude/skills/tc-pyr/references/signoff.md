# Sign-offs (PYR): Jira web link, Discord, question comment

Read only at create steps 9-11 and review step 5. Every Discord post goes through the browser ([discord-browser.md](discord-browser.md)), is asked about right before sending (its rule 1: a gate Approve never covers a post) and is never sent twice for one ticket in one run. Browser not reachable → do the Jira / sheet steps, give the Discord text as ready-to-paste and say so; never another route. A missing `Config` key → ask once, never guess.

## Jira web link (create step 9)
After the Drive sheet and tracking row exist, before the create sign-off. Link **every TC file of the ticket** (the TC sheet(s) in its Drive subfolder `PYR-xxx`) to the Jira card as a **Web link**.
- Link text = the file name exactly as in Drive; URL = that file's Drive link.
- Tool: Atlassian `createJiraIssueRemoteIssueLink` (`discover` → `executeWrite`), inputs `issueIdOrKey`, `url`, `title`. Not a comment, attachment or URL field.
- **No duplicates:** first `listJiraIssueRemoteIssueLinks`; a URL already there is skipped (a Web link cannot be removed or edited through the tool). Say which were added and which existed.
- Shown in the HTML gate under planned targets and covered by its Approve. `/tc-pyr xxx update` adds a link only if its URL is missing.

## Discord thread link
The review thread is tracked on the `Summary` tab of the Tracking sheet, column `Discord Thread` (no such column → ask once which, proposing the first empty column after the last header). Format `https://discord.com/channels/<guild_id>/<thread_id>`, read from the tab URL after the thread is created; check both ids before saving.

## Create sign-off (create step 10)
After Approve and after Qase cases, Test plan, Drive sheet and tracking sheet were written. `Config` keys: `DISCORD_QA_CHANNEL`, one ready mention per QA member (`MENTION_<NAME>`, a `<@id>` or a username resolved as in discord-browser.md rule 6).

1. **Jira `TC Status` = `DONE`** (`editJiraIssue`, `fields: {"TC Status": {"value": "DONE"}}`). Only this field; no status change, no comment. Read back once.
2. **Discord thread in `DISCORD_QA_CHANNEL`** (thread in a text channel, discord-browser.md "Create thread"); save its link in `Discord Thread` and show it in the report.
   - **Name:** `PYR-xxx <Jira ticket name>` (summary exactly; trim to 100 characters only if longer).
   - **Body:**
     ```
     <one mention> need review tc
     TC: [Link](<Drive link of the ticket's TC sheet>)
     ```
   - **Reviewer: exactly one, picked at random** from the QA members with a `MENTION_` key, **never the creator** (the person running this skill, matched from the Atlassian user; no match → ask once). Use real randomness (`python3 -c "import random,sys; print(random.choice(sys.argv[1:]))" A B`). Picked when the gate is built, so the approved text is what is posted.
   - `Link` = the TC sheet in the `PYR-xxx` subfolder (same as the `TC` column of Summary).
   - Row already has a thread link → no second thread: say so, show it, skip. A thread made by hand is found as in discord-browser.md rule 8.
3. Name, reviewer and exact body are shown in the gate, then asked again right before posting.

## Question comment (create step 11)
Only if open PO questions remain after the create sign-off; none → skip silently. `Config`: `DISCORD_QUESTION_CHANNEL`, `PO_MENTIONS` (Discord), `PO_JIRA_ACCOUNT` (accountId, or e-mail resolved with `lookupJiraAccountId`).

1. Show the exact comment and Discord message, ask once: `comment ใน Jira ไหม? (ใช่ / ไม่)`. The answer covers the Jira comment only.
2. **ไม่** → post nothing; questions stay in chat.
3. **ใช่** → Jira comment on `PYR-xxx` (`addOrEditJiraIssueComment`): real PO mention on line 1, then one short bullet per question, each starting with its label:
   ```
   <PO mention> คำถามสำหรับ PO (TC prep)
   • AC_03: <คำถามสั้นๆ ได้ใจความ>
   • EC_02: <คำถามสั้นๆ ได้ใจความ>
   ```
   One sentence per bullet, only the ask; no quotes, background or option lists; only the PO mentioned; no secrets. Comment link = `<Jira site>/browse/PYR-xxx?focusedCommentId=<id>` (must contain the new id). Then, asked right before, post in `DISCORD_QUESTION_CHANNEL`: `<PO_MENTIONS> มี comment <comment link>`.
4. Post once per run (Jira comment and Discord message). Jira comment fails → no Discord post; say which step failed.

## Review sign-off (review step 5)
After Approve (and after the four-place update when there were fixes). Steps 1 and 2 always run. There is no PO post in this sign-off.

1. **Summary column F** of the row whose `Ticket No.` is `PYR-xxx` = `QA-REVIEWED`. Only that cell; column G stays.
2. **Jira `TC Status` = `QA-REVIEWED`** (`editJiraIssue`, `fields: {"TC Status": {"value": "QA-REVIEWED"}}`; the field accepts TO DO, IN PROGRESS, BLOCKED, DONE, QA-REVIEWED, PO/BA-REVIEWED, NOT REQUIRED). Only this field; no status, assignee or comment. Read back once.
3. **Reply in the existing thread** (discord-browser.md "Review reply"), link from `Discord Thread`. The reviewer fixed the TCs until they are OK (fixes applied in step (a)) → exactly `Reviewed`; no fixes needed → exactly `Passed`. Verify it is in that thread. Empty cell or thread cannot be opened → no new thread: say so and give the text. An archived thread is reopened by the post.
4. The reply text is shown in the gate and asked again right before posting. Fixes added or dropped after the gate → the word changes with them, shown again before posting.
