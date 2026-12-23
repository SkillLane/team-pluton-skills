# Drive TC sheet format (PYR)

Read at the write steps only: create step 8, update step 3, review fixes. Applies to every TC sheet this skill creates or updates. The template (`TC_TEMPLATE`, Config key; tab `PRY-xx TC`) keeps its colors, borders, header text, the 15 columns and the dropdowns (Test Case Type, Test Status, PO/BA - TC Review Status); the settings below replace its wrapping and set the widths. Apply them to the whole used range (header row and every TC row), in one `batchUpdate`, after the rows are written.

- **Column K `Test Status` and column M `Remark`: empty until a test is run (team rule).** On create and on every added row: no value, no `null` text, no `TO DO`, no `-`, no note, no mark. On **create**, a K value the template left behind is cleared. On `update` / review fixes the skill never writes K or M: changed and added rows stay empty there, and a result a run already wrote in K on an existing row is left untouched. K is filled only by a test run: `/qase-run` (Step 3b) or `/tc-pyr xxx run` (execute.md); M is never written by any skill. Read K and M back once after writing: every created or added row shows both empty (the K dropdown stays on the cell), and every other row shows the K value it had before.
- **Review and every later fix use this same format (team rule).** After any change from `review`, `update` or `updateTCSheet`, re-apply everything in this file to the whole used range, and make every **added** row look like a template body row: same 15 columns, thin grey borders (`#B7B7B7`) on every cell, the dropdown validation of its column, column N `PO/BA - TC Review Status` = `TO DO` (the template's default), K and M empty. Header row, its fill colors (blue-grey A-M, yellow N-O) and the frozen row 1 stay as in the template. Read one changed row and one added row back and compare with a template row (font, wrap, alignment, borders, dropdowns, widths). Never resize a column (widths come only from the table below), never change the template's header text.
- **Font:** `Calibri` 10 on every cell (header included). Header bold; body not bold.
- **Wrap:** `WRAP` on every cell (the template's body rows are `OVERFLOW_CELL`: change them).
- **Alignment:** every row vertical `TOP`; header horizontal `CENTER`. Body horizontal `CENTER` for `Test Case Type`, `QA Owner` and `PO/BA - TC Review Status`; everything else left.
- **Column widths (px)** = the template's widths, set explicitly, no auto-fit (auto-fit makes long text columns thousands of pixels wide):

| A Test Case ID | B Mapping with AC in ticket | C Module / Feature | D Test Title | E Test Case Type | F Precondition | G Test Data | H Test Step |
|---|---|---|---|---|---|---|---|
| 100 | 155 | 164 | 274 | 169 | 302 | 302 | 302 |

| I Expected Result | J QA Owner | K Test Status | L Linked Bug | M Remark | N PO/BA - TC Review Status | O PO/BA - Feedback |
|---|---|---|---|---|---|---|
| 302 | 158 | 207 | 146 | 229 | 100 | 100 |

  Template with other columns: keep these widths for columns that match by header, give any other column 150; never under 80 or over 320. If the template's widths change, the template wins: read them from its column metadata and update this table.
- **Row heights:** after the widths, `autoResizeDimensions` on the TC rows (dimension `ROWS`). Read one multi-line row back: if its height is one line (about 21 px), set each row by hand: lines × 15 + 8 px, where lines = the largest, over the row's cells, of the sum of ROUNDUP(characters in a line / ((column width − 10) / 7)) over its lines. Header row 32 px. Freeze row 1.
- **Check before reporting:** read font, wrap and widths back from one header cell, one body row and the column metadata; report `Calibri 10, wrap, widths set` or what differs. Hand-set row heights are estimates: say so.
