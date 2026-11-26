#!/usr/bin/env python3
"""Leak gate for the Pyrite export (Spec: docs/sdd/pyrite-sync R11, R19).

Usage: check_leak.py [--rules <tsv>] <tree-dir>

Fails when any file of the exported tree still contains source attribution: a match of an `attr` pattern from
scripts/export/pyrite-rewrite.tsv (case-insensitive), or any `Thitic9203/helix` reference on any host or form
(catch-all for Helix links no rule knows yet). Files are decoded with replacement, so a bad byte hides nothing. The product name and identifiers (Helix router, skills/helix/, HELIX_*, src=helix, @helix) are not
attribution and do not trip it. Checks every text file, not only .md.
Prints `file:line: match` per hit. Exit 0 = clean, 1 = leak found or bad rule file, 2 = usage error.
"""
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from rewrite_pyrite import DEFAULT_RULES, RuleError, load_rules  # noqa: E402

CATCH_ALL = re.compile(r"Thitic9203/helix\b", re.IGNORECASE)  # any host or form: github.com, raw, git@github.com:


def leaks(tree, patterns):
    tree = os.path.abspath(tree)
    out = []
    for base, _dirs, files in os.walk(tree):
        for name in sorted(files):
            path = os.path.join(base, name)
            try:
                with open(path, "rb") as fh:
                    raw = fh.read()
            except OSError as exc:
                out.append(f"{os.path.relpath(path, tree)}:0: unreadable ({exc})")
                continue
            # decode with replacement: one bad byte must not hide the rest of the file
            lines = raw.decode("utf-8", errors="replace").splitlines()
            rel = os.path.relpath(path, tree)
            for n, line in enumerate(lines, 1):
                for rx in patterns:
                    m = rx.search(line)
                    if m:
                        out.append(f"{rel}:{n}: {m.group(0)}")
                        break
    return out


def main(argv):
    rules_path = DEFAULT_RULES
    if len(argv) >= 2 and argv[0] == "--rules":
        rules_path, argv = argv[1], argv[2:]
    if len(argv) != 1 or not os.path.isdir(argv[0]):
        print(__doc__.strip(), file=sys.stderr)
        return 2
    try:
        # case-insensitive here (not in the rewrite): a lowercase "helix repository" fails loudly instead of slipping by
        attr = [re.compile(rx.pattern, rx.flags | re.IGNORECASE)
                for _n, _k, rx, _r in load_rules(rules_path, kinds=("attr",))]
    except (OSError, RuleError) as exc:
        print(f"check_leak: {exc}", file=sys.stderr)
        return 1
    found = leaks(argv[0], [CATCH_ALL] + attr)
    for line in found:
        print(line)
    if found:
        print(f"check_leak: {len(found)} attribution leak(s)", file=sys.stderr)
    return 1 if found else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
