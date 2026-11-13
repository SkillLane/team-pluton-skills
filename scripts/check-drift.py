#!/usr/bin/env python3
"""Doc drift check (spec helix-sync R16). Exit 0 = clean, 1 = drift, 2 = cannot check.

Fails when
  1. a generated section/file (scripts/gen-docs.py) differs from what gen-docs would write now, which covers a
     hand edit and a manifest entry missing from a section; or
  2. README.md or a doc under docs/ names an `eng-qa-*` command that the manifest does not list.
Usage: scripts/check-drift.py [--root DIR] [--manifest FILE]
"""
import argparse
import importlib.util
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
HISTORY = ("changelog", "plans", "sdd", "superpowers")   # dated records: they name commands that existed then
NAME = re.compile(r"(?<![\w-])eng-qa(?:-[a-z0-9]+)*(?![\w-])")


def load_gen():
    spec = importlib.util.spec_from_file_location("gen_docs", HERE / "gen-docs.py")
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", default=str(HERE.parent))
    ap.add_argument("--manifest")
    a = ap.parse_args(argv)
    root = Path(a.root)
    g = load_gen()
    try:
        mpath = a.manifest or root / "scripts" / "import" / "manifest.json"
        manifest = g.load_manifest(mpath)
        expected = g.render_all(root, mpath)
    except g.GenError as e:
        print("check-drift: cannot check: %s" % e, file=sys.stderr)
        return 2
    problems = []
    for rel, text in expected.items():
        p = root / rel
        if not p.exists() or p.read_text(encoding="utf-8") != text:
            problems.append("%s is out of date with the manifest — run scripts/gen-docs.py and commit the result" % rel)
    known = {s["eng_qa_command"] for s in manifest["skills"] if s.get("eng_qa_command")}
    files = [root / "README.md"] + sorted(
        f for f in (root / "docs").rglob("*.md") if f.relative_to(root / "docs").parts[0] not in HISTORY)
    for f in files:
        if not f.exists():
            continue
        for n, line in enumerate(f.read_text(encoding="utf-8").splitlines(), 1):
            for name in sorted(set(NAME.findall(line))):
                if name not in known:
                    problems.append("%s:%d names `%s`, which is not in the manifest" % (f.relative_to(root), n, name))
    for p in problems:
        print("check-drift: " + p, file=sys.stderr)
    if problems:
        return 1
    print("check-drift: ok (%d generated files, %d commands)" % (len(expected), len(known)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
