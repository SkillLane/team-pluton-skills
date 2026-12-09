# Video evidence (mp4 only) — qase-run

Recording rules for `/qase-run`. Storing is in SKILL.md step 3.5. (`test-task` keeps its own copy with its own store rule.)

## Environment
- Headless only. Sequential runs, at most 2 workers. No claude-in-chrome extension (low-RAM machine).
- Environment URL, VPN note and accounts: Tracking sheet (`Config` and `Account Test` tabs, read only). Never print a password or show it on screen in a recording.
- Log in **before** recording (reuse a Playwright `storageState` file in the scratchpad) so no login form appears in a video.

## Record
- One video per Qase case: start at the first step, stop after the last Expected Result is visible. No idle waiting, no setup outside the case; cut nothing inside it.
- Playwright `recordVideo` writes `.webm`; convert:
  `ffmpeg -y -i in.webm -c:v libx264 -pix_fmt yuv420p -movflags +faststart out.mp4`
  No `ffmpeg` → stop and tell the user to install it. Only `.mp4` is delivered (no webm, gif or screenshots as the result).
- File name = the Test Title + `.mp4`; replace only `/`.

## Hygiene
- A video must not show a password, token or personal data that is not test data. If an uploaded one does, it is the **only exception** to "never delete an earlier video": tell the user, move that file to Drive trash, re-record, and upload under the same naming rule. Never leave it shared.
- Local temp files stay in the scratchpad and are deleted after upload.
