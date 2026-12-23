# Video evidence (mp4 only) — qase-run

Recording rules for `/qase-run`. Storing is in SKILL.md step 3.5.

## Environment
- Headless only. Sequential runs, at most 2 workers. No claude-in-chrome extension (low-RAM machine).
- Environment URL, VPN note and accounts: Tracking sheet (`Config` and `Account Test` tabs, read only). Never print a password or show it on screen in a recording.
- Log in **before** recording (reuse a Playwright `storageState` file in the scratchpad) so no login form appears in a video.

## Record
- One video per Qase case: start at the first step, pointer and clicks visible (see "Mouse, clicks and pace"), stop after the last Expected Result is visible and circled. No idle waiting, no setup outside the case; cut nothing inside it.
- Playwright `recordVideo` writes `.webm`; convert:
  `ffmpeg -y -i in.webm -c:v libx264 -pix_fmt yuv420p -movflags +faststart out.mp4`
  No `ffmpeg` → stop and tell the user to install it. Only `.mp4` is delivered (no webm, gif or screenshots as the result).
- File name = the Test Title + `.mp4`; replace only `/`.

## Mouse, clicks and pace
Headless recordings show no pointer, so the run draws one. Every video must show where the mouse is and every click:
- **Mouse pointer:** an arrow overlay (`position: fixed`, `pointer-events: none`, high `z-index`, no text) injected with `page.addInitScript` so it survives page loads. Before each click, hover or typing, move the real mouse to the element's centre in smooth steps (`page.mouse.move(x, y, { steps: 20 })`) and place the overlay at the same point, so the viewer sees the pointer travel to the target.
- **Click:** at every click, draw a ripple on the pointer (a ring that grows and fades, about 600 ms) and a brief press state on the pointer. Double click = two ripples. Use a neutral colour (blue `#2563EB`) so it is never mistaken for the green / red result circle.
- **Typing:** the pointer rests on the field and the field is focused (visible caret) while text goes in; the text itself is test data only.
- **Pace:** after each step's action, wait **1 s more** than the case needs (`page.waitForTimeout(1000)` after the action settles, before the next step), so every step can be followed. This is on top of the 2 s hold for the result circle. Do not slow the Playwright run globally (`slowMo`); pause per step only.
- **Caption bar (bottom of the video):** a bar fixed to the bottom edge (about 56 px high, dark background, light text, `pointer-events: none`, injected with the pointer overlay), updated at every step. Line 1 = the explanatory text: `<n>/<N>` plus the step in short Thai (what is being done or checked). Line 2 = the path: the page's URL **path only** (`location.pathname`, no host, no query string or hash); in an API view, `<METHOD> <endpoint path>`. All explanatory text and paths go in this bar, never over the page content, never inside the result circle. Before a click or circle, scroll the target so it sits above the bar (it must not cover the target or the circle). The bar shows no password, token, cookie, ID token or personal data that is not test data.
- The pointer and ripple are overlays only: they must not change the page, move anything or block a click, and are not drawn over a password, token or personal data that is not test data.

## Circle the result (green = pass, red = fail)
Every Expected Result check in the video is circled so the viewer sees what was judged:
- **Colour:** judge the check first, then draw. The screen matches Expected → **green** (`#16A34A`). It differs from Expected (a failed check, or a bug, even a Low / Medium one that leaves the case `passed`) → **red** (`#DC2626`). Colour follows what the screen shows, never what is hoped.
- **What to circle:** the element that shows the Expected Result (message, field, row, badge, page area), once per Expected, then keep it on screen about 2 s. At the end of the case, circle the deciding element once more: green for a passed case, red for a failed one. A failed case shows the red ring on the wrong behaviour, not on the whole page.
- **How:** an overlay injected into the page (`page.evaluate`), a `position: fixed` rounded box with a 3 px border in the colour, `pointer-events: none`, high `z-index`, placed from the element's `getBoundingClientRect()`. It must not move or resize anything on the page, carry no text and be removed right after the hold, before the next step. Never circle a password, token or personal data that is not test data.
- **Short-lived element** (toast, snackbar, auto-hiding alert): start waiting for it before the action that shows it (`locator.waitFor({ state: 'visible' })`), read its `getBoundingClientRect()` the moment it shows and draw the ring at once. The ring stays its full ~2 s even if the element hides first (the overlay is not tied to the element). Element never seen → the check is not proven: say so; never draw a ring on an empty spot.
- A re-run records a new video with its own rings; never recolour or edit an uploaded one.

## API cases: show the API page and the web page
A case that checks an API (a step calls an endpoint, or Expected names a response / data) shows **both** in its one mp4, so the viewer sees the data is real and the same on both sides:
1. **API page:** the page where the call is sent (the env's Swagger UI or API client the ticket / Config names; none named → ask once, never invent a URL). Show the request (method, URL, parameters) and the response (status code and body), then circle the response part that holds the Expected data.
2. **Web page:** the page that shows the same data to the user, reached by the normal UI steps, with the same value circled.
- Order follows the case's steps (call first, then check the page, or the reverse). Same rule for the circle colour: green = matches Expected, red = differs. A mismatch between the two pages (API says X, page shows Y) is a failed check: ring both red.
- One mp4 per case still; no separate screenshots as the result. Both views must be on screen long enough to read (about 2 s each, as for a ring).
- Never show the token, `Authorization` header, cookie or password on either page: authorise before recording, or crop the panel out of view. Response data that is not test data is not shown or is masked.
- A case with an API step but only one view in the video is not proven: re-record it. The Qase result line says which pages were shown (`API + web`).

## Hygiene
- A video must not show a password, token or personal data that is not test data. If an uploaded one does, it is the **only exception** to "never delete an earlier video": tell the user, move that file to Drive trash, re-record, and upload under the same naming rule. Never leave it shared.
- Local temp files stay in the scratchpad and are deleted after upload.
