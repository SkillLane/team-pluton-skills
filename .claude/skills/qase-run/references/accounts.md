# Test accounts and ThaID — qase-run

Read before Step 3.

From the tab **`Account Test`** of the Tracking sheet (missing → ask once). Row 1 title, row 2 header `URL | Env. | ThaID | E-mail | Password | Role | Remark`, data from row 3 (A-G).

**FORBIDDEN: never edit the account file.** The tab and the whole sheet are read only in every step: no write, append, delete, format, note, mark or comment, even if an account is spent or wrong. Say problems in chat.

1. Read once at the start; keep `Env.` = `Dev` rows.
2. Pick by what the case needs: `Role` (actor in Precondition / Test Data), `ThaID` for ThaID cases, `Remark` limits (unusable / reserved rows skipped). `URL` = target site (`Qase.io` and `Prototype` rows are not the app under test).
3. No row for the role → case `blocked`: `ไม่มีบัญชี <Role> ใน Account Test`. Never create or borrow an account.
4. The password is read at login and typed by Playwright only; never in chat, report, Qase, Drive, video, repo or logs. Name accounts by E-mail / Role.
5. Login fails → re-read the row, retry once, then `blocked` (E-mail only).

## ThaID is limited — plan before running
One ThaID serves one registration / ThaID-bound action, and the sheet holds few.
1. **Count:** mark each case **uses ThaID** (real registration, ThaID login / confirm, create-user storing a ThaID) or **no ThaID** (validation, error, UI state, duplicate / invalid input, expired / used link). Compare with unused Dev ThaID rows; show `ใช้ ThaID <n> เคส / มีให้ใช้ <m>`.
2. **Spend least:** no-ThaID cases take none; negative cases type an obviously invalid value, never a real ID; reuse one registered account for later cases that only need a registered user; run no-ThaID cases first, one ThaID per distinct happy path.
3. **Short** (`n` > `m`) → ask once which ThaID cases to run (Test Titles). No answer → run what fits; the rest `skipped`, reported `ไปเทสเอง: <Test Title>`. Never reuse a spent ThaID or invent one.
4. A case that consumed a ThaID is never re-run without asking (which case, how many left).
5. At the end list consumed rows by E-mail / Role (never the number) for the user to mark; this skill never writes the tab.
