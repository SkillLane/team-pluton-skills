#!/usr/bin/env python3
"""Build the review copy of a TC workbook: python build_review_sheet.py original.xlsx review.json output.xlsx"""
import difflib
import zipfile
import os
import json
import re
import sys
from collections import Counter
from copy import copy

from openpyxl import load_workbook
from openpyxl.cell.rich_text import CellRichText, TextBlock
from openpyxl.cell.text import InlineFont
from openpyxl.styles import Alignment, Border, Font, PatternFill, Side
from openpyxl.utils import get_column_letter

VANILLA = PatternFill("solid", fgColor="FFF3E5AB")      # suggestion / new content (vanilla)
FIX_HDR = PatternFill("solid", fgColor="FFE0C068")      # header of "(แก้ไข)" columns (darker vanilla)
REVIEW_HDR = PatternFill("solid", fgColor="FF9FC5E8")   # header of review columns
SUM_HDR = PatternFill("solid", fgColor="FFDAEEF3")
SEV_FILL = {
    "Critical": PatternFill("solid", fgColor="FFF4CCCC"),
    "Major": PatternFill("solid", fgColor="FFFCE5CD"),
    "Minor": PatternFill("solid", fgColor="FFD9D2E9"),   # lavender, so it does not clash with vanilla
    "Pass": PatternFill("solid", fgColor="FFD9EAD3"),
    "New TC": VANILLA,
}
SEV_ORDER = ["Critical", "Major", "Minor", "Pass", "New TC"]
WRAP = Alignment(wrap_text=True, vertical="top")
BOLD = Font(bold=True)
THIN = Side(style="thin", color="FFBFBFBF")
BOX = Border(left=THIN, right=THIN, top=THIN, bottom=THIN)
F_NORMAL = InlineFont(rFont="Calibri", sz=11)
F_CHANGED = InlineFont(rFont="Calibri", sz=11, b=True, color="FFC00000")
FIX_SUFFIX = " (แก้ไข)"
# columns that are not reviewed: no findings, no "(แก้ไข)" column
NOT_REVIEWED = {"comments/notes", "test status"}
# columns cleared to empty in the review copy (execution-time fields must be blank before delivery)
CLEAR_COLS = {"test status"}

CHECKS = {
    1: "Coverage - ครอบคลุม AC/BR",
    2: "Risk coverage - ความหนาแน่นใน high-risk area",
    3: "Technique - เลือกใช้เทคนิค (EP/BVA/DT/ST) ไม่ครบ",
    4: "Negative/Edge >= Happy",
    5: "Atomic - 1 TC ทดสอบ 1 เรื่อง",
    6: "Reproducible - ทำซ้ำได้โดยไม่ต้องถาม",
    7: "Independent - ไม่พึ่งผลของ TC อื่น",
    8: "Format - คอลัมน์/ID/numbered list",
    9: "Browser scope",
    10: "ภาษา & Ambiguity",
    11: "Correctness - ตรงกับ requirement",
    12: "Change Impact - ครอบคลุมจุดที่เปลี่ยนและ feature เดิมที่ได้รับผลกระทบ",
}


def norm(s):
    return " ".join(str(s or "").split()).lower()


def header_row(ws):
    for r in range(1, min(ws.max_row, 15) + 1):
        if any(norm(c.value) == "test case id" for c in ws[r]):
            return r
    return None


def find_sheet(wb, name):
    if name and name in wb.sheetnames:
        return wb[name], header_row(wb[name])
    for ws in wb.worksheets:
        hr = header_row(ws)
        if hr:
            return ws, hr
    sys.exit("ไม่พบ header 'Test Case ID'")


def check_label(c):
    m = re.match(r"#?\s*(\d+)", str(c))
    if m and int(m.group(1)) in CHECKS:
        return f"#{m.group(1)} {CHECKS[int(m.group(1))]}"
    return str(c)


def diff_rich(old, new):
    """Rich text of `new` with parts that differ from `old` in bold red."""
    old, new = str(old or ""), str(new or "")
    if not new.strip():
        return CellRichText([TextBlock(F_CHANGED, "[เว้นว่าง - ลบค่าเดิมออก]")]) if old.strip() else None
    if not old.strip():
        return CellRichText([TextBlock(F_CHANGED, new)])
    # tokens: ASCII words/numbers stay whole (so "001"->"005" highlights the number), Thai/other chars one by one
    tok = lambda s: re.findall(r"[A-Za-z0-9_@.]+|\s+|.", s, re.S)
    a, b = tok(old), tok(new)
    sm = difflib.SequenceMatcher(None, a, b, autojunk=False)
    segs = []  # (changed?, text)
    for op, i1, i2, j1, j2 in sm.get_opcodes():
        if j2 > j1:
            segs.append((op != "equal", "".join(b[j1:j2])))
    # absorb tiny unchanged islands (<3 chars, not whitespace-only) into changes to avoid noisy speckles
    merged = []
    for k, (chg, txt) in enumerate(segs):
        if not chg and len(txt) < 3 and txt.strip() and 0 < k < len(segs) - 1:
            chg = True
        if merged and merged[-1][0] == chg:
            merged[-1] = (chg, merged[-1][1] + txt)
        else:
            merged.append((chg, txt))
    if not any(c for c, _ in merged):
        return new
    return CellRichText([TextBlock(F_CHANGED if c else F_NORMAL, t) for c, t in merged if t])


def numbered(items):
    return "\n".join(f"{i}. {t}" for i, t in enumerate(items, 1))


def normalize_review(rv):
    sev = rv.get("severity") or rv.get("result") or "Pass"
    if sev.upper() == "NEW":
        sev = "New TC"
    findings = rv.get("findings")
    if findings is None:  # legacy
        checks, issues = rv.get("checks") or [], rv.get("issues") or []
        findings = [{"check": checks[i] if i < len(checks) else "", "column": "", "issue": iss}
                    for i, iss in enumerate(issues)]
    return sev, findings, rv.get("fix") or {}


def copy_style(src, dst):
    if src.has_style:
        dst.font, dst.fill, dst.border = copy(src.font), copy(src.fill), copy(src.border)
        dst.alignment, dst.number_format, dst.protection = copy(src.alignment), src.number_format, copy(src.protection)


# --- rich text must live in sharedStrings, otherwise Google Sheets drops the red runs ---
NS_MAIN = "http://schemas.openxmlformats.org/spreadsheetml/2006/main"
SST_CT = "application/vnd.openxmlformats-officedocument.spreadsheetml.sharedStrings+xml"
SST_REL = "http://schemas.openxmlformats.org/officeDocument/2006/relationships/sharedStrings"

CELL_RE = re.compile(r'<c ([^>]*?)t="inlineStr"([^>]*)><is>(.*?)</is></c>', re.S)


def convert(src, dst):
    zin = zipfile.ZipFile(src)
    files = {n: zin.read(n) for n in zin.namelist()}
    zin.close()

    existing = files.get("xl/sharedStrings.xml")
    items, index = [], {}
    if existing:
        body = existing.decode("utf-8")
        items = re.findall(r"<si>(.*?)</si>", body, re.S)
        index = {s: i for i, s in enumerate(items)}

    total = 0
    for name in [n for n in files if re.match(r"xl/worksheets/sheet\d+\.xml$", n)]:
        xml = files[name].decode("utf-8")

        def repl(m):
            nonlocal total
            inner = m.group(3)
            if inner not in index:
                index[inner] = len(items)
                items.append(inner)
            total += 1
            return f'<c {m.group(1)}t="s"{m.group(2)}><v>{index[inner]}</v></c>'

        xml = CELL_RE.sub(repl, xml)
        # empty cells written as inlineStr without <is> are invalid in strict readers: make them plain styled cells
        xml = re.sub(r'(<c [^>]*?) t="inlineStr"([^>]*)></c>', r"\1\2/>", xml)
        xml = re.sub(r'(<c [^>]*?) t="inlineStr"([^>]*)/>', r"\1\2/>", xml)
        files[name] = xml.encode("utf-8")

    sst = (f'<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n'
           f'<sst xmlns="{NS_MAIN}" count="{total}" uniqueCount="{len(items)}">'
           + "".join(f"<si>{s}</si>" for s in items) + "</sst>")
    files["xl/sharedStrings.xml"] = sst.encode("utf-8")

    ct = files["[Content_Types].xml"].decode("utf-8")
    if "sharedStrings.xml" not in ct:
        ct = ct.replace("</Types>", f'<Override PartName="/xl/sharedStrings.xml" ContentType="{SST_CT}"/></Types>')
        files["[Content_Types].xml"] = ct.encode("utf-8")
    rels = files["xl/_rels/workbook.xml.rels"].decode("utf-8")
    if "sharedStrings" not in rels:
        ids = [int(x) for x in re.findall(r'Id="rId(\d+)"', rels)] or [0]
        rels = rels.replace("</Relationships>",
                            f'<Relationship Id="rId{max(ids) + 1}" Type="{SST_REL}" Target="sharedStrings.xml"/></Relationships>')
        files["xl/_rels/workbook.xml.rels"] = rels.encode("utf-8")

    with zipfile.ZipFile(dst, "w", zipfile.ZIP_DEFLATED) as z:
        order = ["[Content_Types].xml"] + [n for n in files if n != "[Content_Types].xml"]
        for n in order:
            z.writestr(n, files[n])
    return total, len(items)


def write_sections(ws, sections, row=0):
    """Write titled tables (title / columns / rows) one after another; returns last row used."""
    for sec in sections:
        row += 2 if row else 1
        ws.cell(row=row, column=1, value=sec["title"]).font = Font(bold=True, size=12)
        if sec.get("note"):
            row += 1
            ws.cell(row=row, column=1, value=sec["note"]).alignment = Alignment(wrap_text=False)
        row += 1
        for j, h in enumerate(sec.get("columns", []), 1):
            c = ws.cell(row=row, column=j, value=h)
            c.font, c.fill, c.border, c.alignment = BOLD, SUM_HDR, BOX, WRAP
        for data in sec.get("rows", []):
            row += 1
            for j, v in enumerate(data, 1):
                c = ws.cell(row=row, column=j, value=v)
                c.border, c.alignment = BOX, WRAP
                if str(v).strip().upper() in ("GAP", "NEW", "NEW TC", "NOT COVERED"):
                    c.fill = VANILLA
    return row


def main(src_path, review_path, out):
    review = json.load(open(review_path, encoding="utf-8"))
    wb = load_workbook(src_path)
    ws, hr = find_sheet(wb, review.get("sheet"))
    headers = {c.column: str(c.value).strip() for c in ws[hr] if c.value is not None}
    by_name = {norm(v): k for k, v in headers.items()}
    id_col = by_name["test case id"]
    last_col = max(headers)

    last_row = hr
    for r in range(hr + 1, ws.max_row + 1):
        if any(ws.cell(row=r, column=c).value not in (None, "") for c in headers):
            last_row = r
    rows_by_id = {}
    for r in range(hr + 1, last_row + 1):
        rows_by_id.setdefault(str(ws.cell(row=r, column=id_col).value or "").strip(), []).append(r)

    # resolve reviews to rows
    resolved, unmatched, unknown_cols = {}, [], set()
    for rv in review.get("reviews", []):
        r = rv.get("row") or (rows_by_id.get(str(rv["tc_id"]).strip()) or [None])[0]
        if not r:
            unmatched.append(rv["tc_id"])
            continue
        sev, findings, fix = normalize_review(rv)
        findings = [f for f in findings if norm(f.get("column")) not in NOT_REVIEWED]
        if not findings and sev not in ("Pass", "New TC"):
            sev = "Pass"
        fix_cols = {}
        for k, v in fix.items():
            if norm(k) in NOT_REVIEWED:
                continue
            c = by_name.get(norm(k))
            if c:
                fix_cols[c] = v
            else:
                unknown_cols.add(k)
        resolved[r] = (sev, findings, fix_cols)
    fixed_cols = sorted({c for _, _, f in resolved.values() for c in f})

    # build new column order
    layout = []  # (kind, orig_col)
    for c in range(1, last_col + 1):
        layout.append(("orig", c))
        if c in fixed_cols:
            layout.append(("fix", c))
    review_cols = [("Severity", 12), ("Review Checks", 34), ("Review Issue", 52)]

    title, idx = ws.title, wb.sheetnames.index(ws.title)
    nws = wb.create_sheet(title + "__tmp", idx)
    nws.sheet_properties = copy(ws.sheet_properties)

    # rows above + header
    for r in range(1, last_row + 1):
        if ws.row_dimensions[r].height:
            nws.row_dimensions[r].height = ws.row_dimensions[r].height
        for j, (kind, c) in enumerate(layout, 1):
            src = ws.cell(row=r, column=c)
            dst = nws.cell(row=r, column=j)
            if kind == "orig":
                dst.value = None if (r > hr and norm(headers[c]) in CLEAR_COLS) else src.value
                copy_style(src, dst)
            elif r == hr:
                dst.value = headers[c] + FIX_SUFFIX
                dst.fill, dst.font, dst.alignment, dst.border = FIX_HDR, BOLD, WRAP, BOX
            elif r in resolved and c in resolved[r][2]:
                dst.value = diff_rich(src.value, resolved[r][2][c])
                dst.fill, dst.alignment, dst.border = VANILLA, WRAP, BOX
            elif r > hr:
                dst.border = BOX
    for j, (kind, c) in enumerate(layout, 1):
        w = ws.column_dimensions[get_column_letter(c)].width or 20
        nws.column_dimensions[get_column_letter(j)].width = max(w, 30) if kind == "fix" else w

    start = len(layout) + 1
    for i, (name, width) in enumerate(review_cols):
        cell = nws.cell(row=hr, column=start + i, value=name)
        cell.fill, cell.font, cell.alignment, cell.border = REVIEW_HDR, BOLD, WRAP, BOX
        nws.column_dimensions[get_column_letter(start + i)].width = width

    counts = Counter()
    for r in range(hr + 1, last_row + 1):
        if r not in resolved:
            continue
        sev, findings, fix_cols = resolved[r]
        counts[sev] += 1
        def check_line(f):
            line = f"[{check_label(f.get('check', ''))}]"
            if f.get("column"):
                line += f" {f['column']}"
            if f.get("summary"):
                line += f": {f['summary']}"
            return line
        checks = numbered([check_line(f) for f in findings])
        issues = numbered([f.get("issue", "") for f in findings])
        for i, v in enumerate([sev, checks or None, issues or None]):
            cell = nws.cell(row=r, column=start + i, value=v)
            cell.alignment, cell.border = WRAP, BOX
        nws.cell(row=r, column=start).fill = SEV_FILL.get(sev, VANILLA)

    # new TCs
    r = last_row
    for tc in review.get("new_tcs", []):
        r += 1
        counts["New TC"] += 1
        lookup = {norm(k): v for k, v in tc.items()}
        for j, (kind, c) in enumerate(layout, 1):
            cell = nws.cell(row=r, column=j, value=lookup.get(norm(headers[c])) if kind == "orig" else None)
            cell.fill, cell.alignment, cell.border = VANILLA, WRAP, BOX
        vals = ["New TC", f"1. [{check_label(tc.get('check', 1))}] {tc.get('gap', 'เพิ่ม TC ที่ขาด')}",
                f"1. {tc.get('reason', '')}"]
        for i, v in enumerate(vals):
            cell = nws.cell(row=r, column=start + i, value=v)
            cell.fill, cell.alignment, cell.border = VANILLA, WRAP, BOX

    nws.freeze_panes = nws.cell(row=hr + 1, column=2)
    nws.auto_filter.ref = f"A{hr}:{get_column_letter(start + len(review_cols) - 1)}{r}"
    wb.remove(ws)
    nws.title = title

    # summary tab
    if "Review Summary" in wb.sheetnames:
        del wb["Review Summary"]
    sm = wb.create_sheet("Review Summary")
    sm.column_dimensions["A"].width = 26
    for col in "BCDEFG":
        sm.column_dimensions[col].width = 34
    row = 1
    sm.cell(row=row, column=1, value="TC Review Summary").font = Font(bold=True, size=14)
    for label, key in [("ไฟล์ต้นฉบับ", "source_title"), ("Jira", "jira"), ("Reviewer", "reviewer"), ("วันที่", "date")]:
        if review.get(key):
            row += 1
            sm.cell(row=row, column=1, value=label).font = BOLD
            sm.cell(row=row, column=2, value=review[key])
    row += 2
    for j, h in enumerate(["Severity", "จำนวน"], 1):
        c = sm.cell(row=row, column=j, value=h)
        c.font, c.fill = BOLD, SUM_HDR
    for k in SEV_ORDER:
        row += 1
        sm.cell(row=row, column=1, value=k).fill = SEV_FILL[k]
        sm.cell(row=row, column=2, value=counts.get(k, 0))
    row += 2
    sm.cell(row=row, column=1, value="วิธีอ่าน").font = BOLD
    legend = [
        (VANILLA, "คอลัมน์ \"(แก้ไข)\" อยู่ติดกับคอลัมน์เดิม = ข้อความฉบับแก้ทั้งช่อง พร้อม copy ไปแทน"),
        (None, "ไม่ review คอลัมน์ Comments/Notes และ Test Status (Test Status ถูกล้างเป็นค่าว่างในฉบับนี้)"),
        (None, "ตัวอักษรหนาสีแดงในคอลัมน์ (แก้ไข) = ส่วนที่ต่างจากของเดิม"),
        (VANILLA, "แถวสีวนิลาทั้งแถว = TC ใหม่ที่เสนอเพิ่ม (Severity = New TC)"),
        (None, "Review Checks ข้อที่ n คู่กับ Review Issue ข้อที่ n"),
    ]
    for fill, text in legend:
        row += 1
        c = sm.cell(row=row, column=2, value=text)
        if fill:
            c.fill = fill
    row += 1
    sm.cell(row=row, column=1, value="Checklist อ้างอิง").font = BOLD
    for n, name in CHECKS.items():
        row += 1
        sm.cell(row=row, column=2, value=f"#{n} {name}")

    write_sections(sm, review.get("summary_sections", []), row)

    # extra tabs, e.g. "Change Impact" (feature diff, code impact, regression TCs to update/re-run)
    for tab in review.get("extra_tabs", []):
        name = tab["name"][:31]
        if name in wb.sheetnames:
            del wb[name]
        xt = wb.create_sheet(name)
        xt.column_dimensions["A"].width = 22
        for col in "BCDEFGH":
            xt.column_dimensions[col].width = 34
        write_sections(xt, tab.get("sections", []))

    wb.save(out)
    # rich-text runs must live in sharedStrings, otherwise Google Sheets / previews drop the red highlight
    convert(out, out)
    print(json.dumps({"output": out, "sheet": title, "counts": dict(counts),
                      "fix_columns": [headers[c] + FIX_SUFFIX for c in fixed_cols],
                      "unmatched_ids": unmatched, "unknown_fix_columns": sorted(unknown_cols)},
                     ensure_ascii=False))


if __name__ == "__main__":
    if len(sys.argv) != 4:
        sys.exit(__doc__)
    main(*sys.argv[1:])
