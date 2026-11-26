#!/usr/bin/env python3
"""Test helper (not the T4 gate): exit 1 when a relative markdown link under <dir> points at a missing file.

Usage: export-lib-links.py <dir>
Checks [text](target) links whose target is not a URL, an anchor or a mailto; strips #anchors.
Prints each broken link as `file: target`.
"""
import os
import re
import sys

LINK = re.compile(r"\[[^\]]*\]\(([^)\s]+)\)")


def broken_links(root):
    out = []
    for base, _dirs, files in os.walk(root):
        for name in files:
            if not name.endswith(".md"):
                continue
            path = os.path.join(base, name)
            with open(path, encoding="utf-8") as fh:
                text = fh.read()
            for target in LINK.findall(text):
                if re.match(r"^[a-z]+:", target) or target.startswith("#"):
                    continue
                rel = target.split("#", 1)[0]
                if rel and not os.path.exists(os.path.normpath(os.path.join(base, rel))):
                    out.append(f"{os.path.relpath(path, root)}: {target}")
    return out


def main():
    if len(sys.argv) != 2 or not os.path.isdir(sys.argv[1]):
        print(__doc__.strip(), file=sys.stderr)
        return 2
    bad = broken_links(sys.argv[1])
    for line in bad:
        print(line)
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
