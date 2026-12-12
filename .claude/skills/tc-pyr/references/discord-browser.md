# Discord through the browser (tc-pyr)

Every Discord write of `tc-pyr` (create thread, question post, `Passed` reply) goes through the user's own logged-in Chrome with the Claude in Chrome extension (`mcp__claude-in-chrome__*`; load the tools in one ToolSearch call). No webhook, no bot token, no Discord MCP: anyone on the team who is logged in to Discord in Chrome can run it.

## Rules for every post
1. **Ask before every post, always. Never post on your own.** Immediately before each send, show the exact text and the target (channel or thread) in chat and ask in Thai: `โพสต์ใน Discord ไหม? (ใช่ / ไม่)`. Only a clear `ใช่` to that question sends it. The gate Approve, an earlier `ใช่`, and silence do not count, and approval for one post never covers another. `ไม่` or no answer → do not send; give the text as ready-to-paste.
2. Start with `tabs_context_mcp`, then open the target in a **new tab** (`tabs_create_mcp`). Never reuse a tab, never touch the user's other Discord tabs.
3. Login page or "no access" instead of the channel → stop. Say so in one line and give the text as ready-to-paste. Never ask for or type a Discord password.
4. Do not trigger browser dialogs (alert / confirm). If the box already holds a draft on load, tell the user what it is and do not overwrite it without their OK.
5. Type the approved text into the box first (do not press Enter or **Post** yet), read the box back, ask rule 1's question, then send. Type with real input (click the box, then the extension's `type` / key actions; line break = shift+Enter). Do not fill the editor with JavaScript: Discord's editor goes out of sync and Enter sends nothing.
6. Mentions: write `<@id>` from the `Config` tab. If `Config` holds a username, type `@username`, wait for the suggestion list and pick the exact match; the box must show a mention chip. Not exactly one match → ask once for the `<@id>`. A plain-text name is never posted as if it were a mention.
7. **Prove it posted** (prove-it-works): after sending, read the page text and confirm a message with the approved first line exists in the target channel or thread. For a new thread, read the tab URL: `https://discord.com/channels/<guild_id>/<thread_id>` is the thread link to save. Not visible → reload once and look again. **Never send twice** to get a message to appear.
8. Before creating a thread, make it idempotent: the `Discord Thread` cell of the ticket's row, and the forum list of the QA channel, must not already hold a post titled `PYR-xxx …`. Found → show the link, create nothing.
9. Leave the tab open, tell the user its position. Failure at any step → say which step, give the text as ready-to-paste, stop.

## Create thread (QA channel is a Forum)
1. Open `DISCORD_QA_CHANNEL`. Click **New Post**.
2. Title = the thread name; body = the first message (reviewer mention first). Click **Post**.
3. Verify and save the thread link (rule 7).

## Question post
Open `DISCORD_QUESTION_CHANNEL`, type `<PO_MENTIONS> มี comment <comment link>`, press Enter, verify.

## Passed reply
Open the thread link from the ticket's `Discord Thread` cell, type `Passed`, press Enter, verify the reply is in that thread.

Status: the browser steps are not yet proven live for the Forum **New Post** form. Watch the first real run and correct this file where the page differs.
