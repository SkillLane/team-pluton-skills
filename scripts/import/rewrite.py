#!/usr/bin/env python3
"""Apply scripts/import/rewrite-map.tsv to imported files.

Usage: rewrite.py <scope> <file>...
Prints one line per file changed with the number of substitutions per rule.
"""
import os
import re
import sys

MAP = os.path.join(os.path.dirname(os.path.abspath(__file__)), "rewrite-map.tsv")


def load_rules(scope):
    rules = []
    with open(MAP, encoding="utf-8") as fh:
        for n, line in enumerate(fh, 1):
            line = line.rstrip("\n")
            if not line or line.startswith("#"):
                continue
            parts = line.split("\t")
            if len(parts) != 3:
                sys.exit(f"rewrite-map.tsv:{n}: expected 3 tab-separated columns, got {len(parts)}")
            rule_scope, pattern, repl = parts
            if rule_scope in (scope, "all"):
                rules.append((n, re.compile(pattern, re.MULTILINE), repl))
    return rules


def main():
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    scope, files = sys.argv[1], sys.argv[2:]
    rules = load_rules(scope)
    for path in files:
        with open(path, encoding="utf-8") as fh:
            text = fh.read()
        hits = []
        for n, rx, repl in rules:
            text, count = rx.subn(repl, text)
            if count:
                hits.append(f"L{n}x{count}")
        if hits:
            with open(path, "w", encoding="utf-8") as fh:
                fh.write(text)
            print(f"rewrote {path}: {' '.join(hits)}")


if __name__ == "__main__":
    main()
