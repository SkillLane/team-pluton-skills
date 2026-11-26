#!/usr/bin/env python3
"""Apply scripts/export/pyrite-rewrite.tsv to every .md file of an exported tree, in place.

Usage: rewrite_pyrite.py [--rules <tsv>] <tree-dir>

Spec: docs/sdd/pyrite-sync R6-R9. Rules are `kind<TAB>pattern<TAB>replacement` (kind attr|trim), applied in file
order with python `re` MULTILINE. Prints one line per changed file with the substitutions per rule line.
Exit 0 = done, 1 = bad rule file, 2 = usage error (no such tree), 3 = a .md file is unreadable (not UTF-8):
nothing is written in that case, every file is read before the first write.
"""
import os
import re
import sys

DEFAULT_RULES = os.path.join(os.path.dirname(os.path.abspath(__file__)), "pyrite-rewrite.tsv")
KINDS = ("attr", "trim")


class RuleError(Exception):
    pass


def load_rules(path, kinds=KINDS):
    """[(line_no, kind, compiled, replacement)] for the given kinds; RuleError on a malformed line."""
    rules = []
    with open(path, encoding="utf-8") as fh:
        for n, line in enumerate(fh, 1):
            line = line.rstrip("\n")
            if not line or line.startswith("#"):
                continue
            parts = line.split("\t")
            if len(parts) != 3 or parts[0] not in KINDS:
                raise RuleError(f"{path}:{n}: expected <attr|trim>\\t<pattern>\\t<replacement>, got {line!r}")
            kind, pattern, repl = parts
            try:
                rx = re.compile(pattern, re.MULTILINE)
            except re.error as exc:
                raise RuleError(f"{path}:{n}: bad pattern: {exc}") from exc
            if kind in kinds:
                rules.append((n, kind, rx, repl))
    return rules


def md_files(tree):
    for d, _dirs, files in os.walk(tree):
        for f in sorted(files):
            if f.endswith(".md"):
                yield os.path.join(d, f)


def main(argv):
    rules_path = DEFAULT_RULES
    if len(argv) >= 2 and argv[0] == "--rules":
        rules_path, argv = argv[1], argv[2:]
    if len(argv) != 1 or not os.path.isdir(argv[0]):
        print(__doc__.strip(), file=sys.stderr)
        return 2
    tree = argv[0]
    try:
        rules = load_rules(rules_path)
    except (OSError, RuleError) as exc:
        print(f"rewrite_pyrite: {exc}", file=sys.stderr)
        return 1
    # read and rewrite everything in memory first: an unreadable file stops the run before any file changes
    changed = []
    for path in md_files(tree):
        try:
            with open(path, encoding="utf-8") as fh:
                text = fh.read()
        except (UnicodeDecodeError, OSError) as exc:
            print(f"rewrite_pyrite: cannot read {os.path.relpath(path, tree)}: {exc}; nothing written", file=sys.stderr)
            return 3
        hits = []
        for n, _kind, rx, repl in rules:
            text, count = rx.subn(repl, text)
            if count:
                hits.append(f"L{n}x{count}")
        if hits:
            changed.append((path, text, hits))
    for path, text, hits in changed:
        tmp = path + ".rewrite-tmp"
        with open(tmp, "w", encoding="utf-8") as fh:
            fh.write(text)
        os.replace(tmp, path)
        print(f"rewrote {os.path.relpath(path, tree)}: {' '.join(hits)}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
