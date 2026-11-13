#!/usr/bin/env python3
"""Procedures-vendored check (helix-sync R4, R9).

Usage: check-procedures.py [<.claude dir>]      (default: .claude next to this repo's scripts/)

Fails (exit 1, one line per problem) when:
  - any markdown file links a procedure on GitHub (an imported link was rewired to an upstream URL
    instead of vendored): github.com/Thitic9203/{helix,ols-qa,manual-maker}/blob/... naming
    procedures, deprecated or WORKFLOW.md
  - a directory under skills/procedures/ or skills/deprecated/ has no WORKFLOW.md
  - a relative link to a WORKFLOW.md (or into procedures/deprecated) does not resolve to a file
Stdlib only.
"""
import os
import re
import sys

LINK_RX = re.compile(r"(?<!!)\[[^\]\n]*\]\(([^)\s]+)\)")
REWIRED_RX = re.compile(r"github\.com/Thitic9203/(helix|ols-qa|manual-maker)/blob/[^)\s]*(procedures|deprecated|WORKFLOW\.md)")
PROC_REL_RX = re.compile(r"(^|/)(procedures|deprecated)/|WORKFLOW\.md")


def main():
    here = os.path.dirname(os.path.abspath(__file__))
    claude = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else os.path.join(here, "..", ".claude"))
    problems = []
    for base in ("procedures", "deprecated"):
        root = os.path.join(claude, "skills", base)
        if os.path.isdir(root):
            for d in sorted(os.listdir(root)):
                if os.path.isdir(os.path.join(root, d)) and not os.path.isfile(os.path.join(root, d, "WORKFLOW.md")):
                    problems.append(f"skills/{base}/{d}: no WORKFLOW.md")
    for dirpath, _, files in os.walk(claude):
        for fn in files:
            if not fn.endswith(".md"):
                continue
            path = os.path.join(dirpath, fn)
            rel = os.path.relpath(path, claude)
            with open(path, encoding="utf-8") as fh:
                text = fh.read()
            for m in LINK_RX.finditer(text):
                target = m.group(1)
                if REWIRED_RX.search(target):
                    problems.append(f"{rel}: procedure link rewired to GitHub: {target}")
                elif not re.match(r"^[a-z][a-z0-9+.-]*:", target, re.I) and PROC_REL_RX.search(target):
                    t = target.partition("#")[0]
                    if t and not os.path.exists(os.path.normpath(os.path.join(dirpath, t))):
                        problems.append(f"{rel}: procedure link does not resolve: {target}")
    if problems:
        print("\n".join(problems))
        print(f"check-procedures: {len(problems)} problem(s)", file=sys.stderr)
        sys.exit(1)
    print("check-procedures: ok")


if __name__ == "__main__":
    main()
