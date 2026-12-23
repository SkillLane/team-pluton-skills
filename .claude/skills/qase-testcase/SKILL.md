---
name: qase-testcase
description: >
  Use when the user wants to import, migrate or bulk-create manual test cases in Qase.io (app.qase.io) from Excel, CSV or a Google Sheet, e.g. "import เทสเคสเข้า Qase", "แปลง test case เป็น Qase", "นำเข้า test case จาก Google Sheet".
  Triggered by /qase-testcase.
  Covers: converting a sheet to Qase format, creating suites and sub suites, filling custom fields (cf_N), skipping or replacing cases that already exist, writing Qase case ids (MAP-123) into a result sheet.
  Do NOT use for: creating test runs or posting results (use /qase-create-test-run).
---

# qase-testcase — Qase test case import

ใช้สำหรับนำ test case แบบ manual จาก Excel / CSV / Google Sheet เข้า Qase project อย่างปลอดภัย ทุกการเขียนทำผ่านสคริปต์ที่ผ่านการทดสอบแล้วใน `scripts/` (Python 3.8+, standard library; `.xlsx` ต้องมี `openpyxl`) ห้ามเขียนคำสั่ง API หรือสร้าง CSV เอง ตอบเป็นภาษาของผู้ใช้

**How to run every command:** from the user's working folder (the folder that holds `.env`), with the script's absolute path: `python3 <skill-dir>/scripts/<script>.py ...`. Reports are written to `./out/` there.

## Usage

```
/qase-testcase <test cases path> <Qase project URL or code>
```

## สกิลนี้ทำอะไรบ้าง

- ถาม 3 คำถาม (path, project, replace หรือไม่) และอธิบายว่าเคสซ้ำคืออะไร Yes ทับอะไรบ้าง
- แปลง Excel / Google Sheet ที่ยังไม่ใช่รูปแบบ Qase ด้วย `convert_to_qase.py`
- dry run แบบออฟไลน์ แล้ว `--check` แบบอ่านอย่างเดียว ซึ่งบอกชื่อและ Qase id ของทุกเคสที่จะถูกข้ามหรือแทนที่
- หยุดถามผู้ใช้ก่อนเขียน แล้ว `--apply` สร้าง suite / sub suite, ส่งเคสเป็น batch และแปลง label ของ `cf_N` เป็น option id ของ project
- รายงานผลรายไฟล์และรายเคสพร้อม Qase id
- (ถ้าต้องการ) ใส่ Qase id ลงคอลัมน์ `TC ID` ของชีตผลทดสอบ เพื่อใช้กับ `/qase-create-test-run`

## Acceptance Criteria

- [ ] Nothing is written to Qase before the user has said yes to the `--check` output of the same command, or confirmed an earlier summary that a fresh `--check` matches
- [ ] The duplicate policy is passed explicitly (`--on-duplicate skip` or `replace`), never left to the script default
- [ ] Every write goes through `scripts/`; no hand-written API calls
- [ ] The reply reports created / replaced / skipped / failed per file, the skipped or replaced cases by name and Qase id, fields left unset, the report path and the project link
- [ ] The token is never asked for in chat, put on a command line, written to a file, or read from `.env`

## Steps

### 1. Ask these 3 questions first

Ask exactly these lines, each with its example, and wait (skip a line only if the user already answered it in this conversation):

```
Test cases path:  <folder of .csv/.json files, one file, or a Google Sheet>     e.g. /path/to/testcases
Project path:     <Qase project URL or code>                                     e.g. https://app.qase.io/project/MAP
Is replace new value from existing test: <Yes | No>                              e.g. No
```

| Answer | Passed as |
|---|---|
| Test cases path | first argument of `import_to_qase.py` for a folder (every `.csv` / `.json`, in file-name order), a `.csv` or a `.json`. An `.xlsx`, or a sheet or CSV not in the Qase flat layout, goes through step 2 and the import then uses `out/qase-cases.json`. Never pass the `out/` folder or `out/qase-import.csv` (UI-importer format) |
| Project path | `--project` (URL or code; the script extracts the code and keeps its case; upper case is tried when Qase does not find it) |
| Replace? | **No** = `--on-duplicate skip`, **Yes** = `--on-duplicate replace`. Always pass it; the script's own default is `skip`. Anything other than yes/no: ask again |

Tell the user in two sentences what a duplicate is and what Yes does, because they confirm based on it:
- A duplicate is a case in the same suite with the same title (ignoring case and extra spaces) and either the same `Original ID` (when the file has an `id` column) or no `Original ID` line at all, such as a case written by hand in Qase; a row without an id matches any same-title case there.
- With **Yes**, every field the file sends overwrites that field in Qase as a whole (steps, tags, ...). When the file has an `id` column the description is always sent, starting with `Original ID: <id>`, so a description written in Qase is replaced even if the file's description cell is empty. Empty cells in other columns are not sent.

### 2. Get a CSV or JSON

Skip when the files already have the Qase flat layout `id,title,suite,sub_suite,description,preconditions,type,layer,status,automation,tags,steps_actions,steps_result,cf_N`.
- Google Sheet: write the tab to `<name>.csv` in the working folder (Google Sheets connection + Python's `csv` module, or the user downloads it as CSV). Import it directly if it has the flat layout; otherwise convert it as below.
- Excel / other columns: `python3 <skill-dir>/scripts/convert_to_qase.py <source> --out-dir out [--sheet "<tab>"] [--mapping mapping.json]` -> `out/qase-cases.json`, `out/qase-import.csv`, `out/conversion-report.json`. Show the user `Unmapped columns` and the warnings; if an important column is unmapped, write `mapping.json` (`references/column-mapping.md`).

### 3. Dry run (offline, no token)

`python3 <skill-dir>/scripts/import_to_qase.py "<path>" --project "<code>" --on-duplicate <skip|replace>`. Shows per file the case count, target suite and problems. Compare the case count with the rows in the file: **CSV rows with an empty title are dropped without a warning**, so tell the user about any gap. Problems that block the import (invalid file, unknown `cf_N` label at check time) must be fixed in the file by the user; tell them which rows, do not edit their files yourself.

### 4. Check (read-only, needs the token)

Same command plus `--check`. Prints the project title, suites to reuse / create, per file the cases to create / replace / skip, and the name and Qase id of each case that will be replaced or skipped (up to 30 on screen; only when it says there are more, open `out/import-plan.json` for the rest). It also validates every `cf_N` label against the project's options.

### 5. 🔴 Checkpoint - stop and ask

Show the user: project title and code, the duplicate policy, the per-file numbers, the replaced/skipped case names (all of them from `out/import-plan.json` when there are more than 30), and the warnings. Ask "Import into <title> (<code>)?" and wait for yes. Writing cannot be undone by this skill (there is no delete). For a first import into a real project, offer a trial. Folder input: `--check` then `--apply` with `--only <part of one file name>`, the user checks it in Qase, then the full import gets its own `--check` and yes (with `skip`, the trial cases are skipped as duplicates if their rows have a suite). A single file (including `out/qase-cases.json`) ignores `--only`, so its trial is the same commands into a test project the user names.

If the user already confirmed a check summary earlier ("I reviewed it, import now"), skip the dry run: re-run `--check`, and if it matches what they confirmed, go straight to step 6 in the same turn; if anything differs, show the difference and ask.

### 6. Apply

Same command with `--apply` instead of `--check`. Preflights all files (nothing is written if one is invalid), creates missing suites (same-named ones under the same parent are reused), sends cases in batches, retries 429 and failed reads (a POST that gets a 5xx is not sent again), isolates rejected rows, prints every case's action and Qase id (up to 30 lines) and writes them all to `out/import-report.json`.

### 7. Report

Straight from the `--apply` output (open the JSON report only for more than 30 cases): created / replaced / skipped / failed per file (with Qase's reasons), the skipped or replaced cases by name and id, fields left unset, the report path and `https://app.qase.io/project/<CODE>`.

### 8. Optional - Qase ids into a result sheet

Needed by `/qase-create-test-run`; columns `Qase suite` as `Suite > Sub suite`, `TC ID`, `Test title`: `python3 <skill-dir>/scripts/map_sheet_ids_to_qase.py "<sheet.csv>" --project "<code>"` (read-only, prints "Rows to look at"), then the same with `--write` after the user has seen that list (backs up the sheet, rewrites only `TC ID`, writes `<sheet>.qase_id_report.csv`). Matching happens inside the sheet's `Qase suite`; unmatched rows keep their old value. Re-run after importing into another project: ids differ per project.

## When something fails

| Output | Do this |
|---|---|
| `QASE_API_TOKEN is not set` | Stop. Ask the user to add `QASE_API_TOKEN=<token>` to `.env` in the working folder (first check that `.gitignore` lists `.env`; if not, the user adds it before saving the token; an `export` only works if done before the agent session started), then re-run `--check` |
| `Cannot open project` / HTTP 401, 403, 404 | 401: token wrong or revoked. 403: the token's role cannot write this project. 404: wrong project code. Tell the user; nothing was written at `--check` |
| `cf_N '<label>' is not an option of ...` / `custom field id N not found` | Show the allowed labels the script printed; the user fixes the cells (or the column is another field id in this project: rename `cf_N`) |
| `failed N` with a reason (422) | Show the reasons. After the user fixes those rows, `--check` again with the same policy, show what is left and get a yes before `--apply` (with `skip` only the missing cases are created, with `replace` the failed replacements are sent again) |
| `STOPPED EARLY` | The problem is systematic. Show the reason and example payload; after the fix, `--check` again and get a yes before `--apply` (created suites are reused) |
| `... was not sent again` | Qase may have saved that batch before the error. Never re-run `--apply` straight away: `--check` with the same policy shows which cases now exist (with `skip` they are skipped), show it and get a yes. Cases with no suite are never matched as duplicates: check them in Qase first |
| `Qase API error: HTTP 401/403/404` during `--apply` | Some suites or cases may already exist and no report was written. Fix the token or role, then `--check` with the user's policy to see what is left, and ask before `--apply` |
| `<sheet>.backup_before_qase_id.csv already exists` | A second `--write`: ask the user to move the old backup away, then re-run |
| `No module named openpyxl` | Ask the user to `pip install openpyxl` or to export the sheet as CSV; do not install packages yourself |

## Do Not

- NEVER ask for the token in chat, put it on a command line, write it to a file, or read, print or grep `.env` **เพราะ** the token is a secret and anything in chat or files can leak. If the user pastes a token, do not use it; tell them to revoke it in Qase (Profile -> API tokens), create a new one, keep it in `.env`, and not to paste tokens in chat.
- NEVER run `--apply` without the user's yes to the `--check` output of the same command (or to an earlier summary it matches, step 5) **เพราะ** this skill cannot delete what it writes.
- NEVER import into a project the user did not name **เพราะ** the project code decides where every case lands.
- NEVER rely on the script's default duplicate policy **เพราะ** the default is `skip`, so the user's Yes to replace would be silently ignored.

## Known limits

Attachments, images, shared steps, Gherkin and parameters are not imported. A title over 255 characters is shortened with `…` and the full title kept at the top of the description. Duplicates are looked up only in the target suite, so importing into another folder creates new cases, and rows with no suite (and no `--parent-suite-id`) go to the project root and are never checked: re-running them creates copies. Free-plan rate limit is 150 requests/minute (large imports just take longer). The scripts' tests use a local fake of the API, so a real-project trial is still worth it.

## References (open when needed)

- `references/column-mapping.md` - writing `mapping.json`, step format (`1 text`, `-` placeholders), suite columns, `cf_N` columns.
- `references/qase-api.md` - endpoints, payloads, custom field options, error codes; read when Qase rejects a field.
- `references/qase-csv-format.md` - Qase's own CSV format, for the Qase UI importer route.
- Other flags: `--parent-suite-id <id>` (suites under an existing suite), `--send-status` (only if the workspace uses Qase's standard case statuses), `--cf-empty "<label>"` (default option for empty `cf_N` cells, e.g. a required field), `--no-id-in-description` (only if the user asks; duplicates then match on title alone), `--batch-size`, `--report`, `--env-file`, `--base-url`.

## Next

| สถานะ | Next Step |
|-------|-----------|
| Cases imported and a result sheet needs a test run | step 8 to map the ids, then → `/qase-create-test-run` |
| Import blocked by problems in the files | the user fixes the rows, then back to step 3 |
| Test cases still need to be written from a story | → `/eng-qa-tc-fe-prep` |
