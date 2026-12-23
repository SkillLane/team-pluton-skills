#!/usr/bin/env python3
"""Lint drafted Pyrite TCs before the review gate.

Usage: check_tc.py <PYR-xxx> <draft.json>      draft = list of TC objects
       check_tc.py --selftest                   prove the checker fails on bad input

Each TC: {"id","title","type","precondition","test_data","steps","expected"}
(steps / test_data / expected are strings with numbered lines "1. ...").
Exit 0 = clean, 1 = findings (printed one per line), 2 = bad input.
"""
import json, re, sys

TYPES = ["Happy Path", "Failure Scenario", "Edge Case", "Exceptional Case"]
FIELDS = ["title", "precondition", "test_data", "steps", "expected"]
DB = re.compile(r"(?<![A-Za-z0-9_])(?:DB|SQL)(?![A-Za-z0-9_])|database|\bSELECT\s.+?\sFROM\s|\bINSERT\s+INTO\b|\bDELETE\s+FROM\b|\bUPDATE\s+\w+\s+SET\b|ฐานข้อมูล|mongo|postgres", re.I)
# ASCII-only edges for DB / SQL: Thai letters are word characters, so \b misses "ตรวจDBว่า". A lone Select / Insert is a UI label.
SYMBOL = re.compile("[←-⇿☀-➿\U0001F300-\U0001FAFF•●■✓✔]")
NUM = re.compile(r"^(\d+)\.\s+\S")


def items(text):
    return [l for l in (text or "").split("\n") if l.strip()]


def numbered(text):
    """Return (numbers, bad_lines). Only a continuation line starting with '-' or '•' may follow an item;
    any other unnumbered or indented line (`   2. x`) is bad."""
    nums, bad = [], []
    for l in items(text):
        m = NUM.match(l)
        s = l.strip()
        if m:
            nums.append(int(m.group(1)))
        elif s == "-" or not nums or not s.startswith(("-", "•")):
            bad.append(l)
    return nums, bad


def valid(data):
    """Draft must be a list of TC objects whose text fields are strings (or missing)."""
    return isinstance(data, list) and all(
        isinstance(tc, dict) and all(isinstance(tc.get(f), (str, type(None))) for f in FIELDS) for tc in data)


def check(key, tcs):
    out = []
    other = re.compile(r"PYR-(?!%s(?!\d))\d+" % re.escape(key.split("-")[1]))
    last_rank = -1
    for i, tc in enumerate(tcs, 1):
        tid = tc.get("id", "?")
        if tid != "TC-%02d" % i:
            out.append(f"{tid}: id should be TC-{i:02d} (consecutive from TC-01)")
        t = tc.get("type")
        if t not in TYPES:
            out.append(f"{tid}: type '{t}' not one of {TYPES}")
        else:
            r = TYPES.index(t)
            if r < last_rank:
                out.append(f"{tid}: type order must be Happy Path, Failure Scenario, Edge Case, Exceptional Case")
            last_rank = max(last_rank, r)
        if not (tc.get("title") or "").startswith("ตรวจสอบ"):
            out.append(f"{tid}: title must start with 'ตรวจสอบ'")
        if not (tc.get("precondition") or "").strip():
            out.append(f"{tid}: precondition is empty")
        counts = {}
        for f in ("test_data", "steps", "expected"):
            nums, bad = numbered(tc.get(f))
            if not nums:
                out.append(f"{tid}: {f} is empty (no numbered line)")
            elif nums != list(range(1, len(nums) + 1)):
                out.append(f"{tid}: {f} numbering is not 1..n without gaps")
            if bad:
                out.append(f"{tid}: {f} has a placeholder or unnumbered line: {bad[0]!r}")
            counts[f] = len(nums)
        if len(set(counts.values())) != 1:
            out.append(f"{tid}: test_data/steps/expected counts differ {counts}")
        for f in FIELDS:
            v = tc.get(f) or ""
            if DB.search(v):
                out.append(f"{tid}: {f} needs the database (QA has no DB access): {DB.search(v).group(0)!r}")
            if other.search(v):
                out.append(f"{tid}: {f} names another card {other.search(v).group(0)} (cut it)")
            if SYMBOL.search(v):
                out.append(f"{tid}: {f} has a special symbol or emoji")
    return out


GOOD = {"id": "TC-01", "title": "ตรวจสอบการเปิดหน้า", "type": "Happy Path", "precondition": "1. เข้าสู่ระบบแล้ว",
        "test_data": "1. บัญชีผู้เรียน", "steps": "1. กดลิงก์", "expected": "1. เปิดหน้าสำเร็จ"}


def selftest():
    key = "PYR-803"
    assert check(key, [GOOD]) == [], "clean TC must pass"
    bad = {
        "db": dict(GOOD, expected="1. ข้อมูลถูกบันทึกใน DB"),
        "db next to thai": dict(GOOD, steps="1. ตรวจDBว่ามีข้อมูล"),
        "sql": dict(GOOD, steps="1. รัน select * from users"),
        "other card": dict(GOOD, steps="1. ทำตาม PYR-790"),
        "other card, same prefix": dict(GOOD, steps="1. ทำตาม PYR-8031"),
        "placeholder": dict(GOOD, test_data="-"),
        "count": dict(GOOD, steps="1. กด\n2. ดู"),
        "title": dict(GOOD, title="เปิดหน้า"),
        "type": dict(GOOD, type="Core"),
        "symbol": dict(GOOD, expected="1. → เปิดหน้า"),
        "gap": dict(GOOD, steps="1. กด\n3. ดู", test_data="1. a\n3. b", expected="1. x\n3. y"),
        "empty": dict(GOOD, steps=None, test_data="", expected=""),
        "empty precondition": dict(GOOD, precondition=""),
        "unnumbered": dict(GOOD, steps="1. กด\nดูผล"),
        "indented": dict(GOOD, steps="1. กด\n   2. ดู", test_data="1. a\n   2. b", expected="1. x\n   2. y"),
    }
    for name, tc in bad.items():
        assert check(key, [tc]), f"checker missed: {name}"
    assert check(key, [dict(GOOD, id="TC-02")]), "id gap missed"
    assert check(key, [dict(GOOD, steps="1. กด\n- ปุ่มบันทึก")]) == [], "'-' continuation must pass"
    for label in ("1. กดปุ่ม Select role", "1. กดปุ่ม Insert รูป", "1. เปิด PYR-803แล้วดู"):
        assert check(key, [dict(GOOD, steps=label)]) == [], f"must pass: {label}"
    assert not valid([dict(GOOD, steps=["1. กด"])]), "a list instead of text must be bad input"
    assert not valid(["x"]) and not valid({}) and valid([GOOD]), "non-list / non-dict draft must be bad input"
    print("selftest ok: clean passes, %d bad cases fail" % (len(bad) + 2))


if __name__ == "__main__":
    if sys.argv[1:] == ["--selftest"]:
        selftest()
        sys.exit(0)
    if len(sys.argv) != 3 or not re.fullmatch(r"PYR-\d+", sys.argv[1]):
        print(__doc__)
        sys.exit(2)
    try:
        data = json.load(open(sys.argv[2], encoding="utf-8"))
        assert valid(data), "draft must be a list of TC objects"
    except Exception as e:
        print("bad draft file:", e)
        sys.exit(2)
    res = check(sys.argv[1], data)
    print("\n".join(res) if res else "clean: %d TCs" % len(data))
    sys.exit(1 if res else 0)
