#!/usr/bin/env python3
"""Broken-link gate for the Pyrite export (Spec: docs/sdd/pyrite-sync R12).

Usage: check_links.py <tree-dir> <pyrite-root>

<tree-dir> is the exported tree that will become <pyrite-root>/.claude/. A relative link in a .md file must resolve
to a file inside the tree, or, when it leaves the tree, to an existing file in the Pyrite checkout (the path it will
have once the tree sits at <pyrite-root>/.claude/). Root-relative links (/path) resolve against the Pyrite repo root.
The target must be a file or a non-empty folder, and every path segment must match in exact case (Linux CI).
Prints `file: target` per broken link. Exit 0 = all resolve, 1 = broken links, 2 = usage error.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from mdlinks import exists_exact, relative_targets  # noqa: E402


def broken(tree, pyrite_root):
    tree = os.path.abspath(tree)
    out = []
    for base, _dirs, files in os.walk(tree):
        for name in sorted(files):
            if not name.endswith(".md"):
                continue
            path = os.path.join(base, name)
            with open(path, encoding="utf-8") as fh:
                text = fh.read()
            for target, rel in relative_targets(text):
                if rel.startswith("/"):  # root-relative: GitHub resolves it from the Pyrite repo root
                    sub = rel.lstrip("/")
                    if sub == ".claude" or sub.startswith(".claude/"):  # into the tree, which is not placed yet
                        dest = os.path.normpath(os.path.join(tree, sub[len(".claude"):].lstrip("/")))
                    else:
                        dest = os.path.normpath(os.path.join(os.path.abspath(pyrite_root), sub))
                else:
                    dest = os.path.normpath(os.path.join(base, rel))
                    inside = os.path.relpath(dest, tree)
                    if inside == ".." or inside.startswith(".." + os.sep):
                        dest = os.path.normpath(os.path.join(os.path.abspath(pyrite_root), ".claude", inside))
                if not exists_exact(dest):
                    out.append(f"{os.path.relpath(path, tree)}: {target}")
    return out


def main(argv):
    if len(argv) != 2 or not os.path.isdir(argv[0]) or not os.path.isdir(argv[1]):
        print(__doc__.strip(), file=sys.stderr)
        return 2
    bad = broken(argv[0], argv[1])
    for line in bad:
        print(line)
    if bad:
        print(f"check_links: {len(bad)} broken link(s)", file=sys.stderr)
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
