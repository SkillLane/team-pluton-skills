#!/usr/bin/env python3
"""Test helper (not the T4 gate): exit 1 when a relative markdown link under <dir> points at a missing file.

Usage: export-lib-links.py <dir>
Reads inline links [text](target), inline links with a title [text](target "title"), angle-bracket targets
<path/to/file.md> and [text](<target>), and reference definitions `[ref]: target`. Skips URLs, mailto and
#anchors; strips #anchors from targets. A target must exist with the exact case of every path segment
(macOS is case-insensitive, CI on Linux is not). Prints each broken link as `file: target`.
Exit 0 = all links resolve, 1 = at least one broken link, 2 = usage error.
"""
import os
import re
import sys

INLINE = re.compile(r"\[[^\]]*\]\(\s*(<[^>]+>|[^)\s]+)(?:\s+\"[^\"]*\")?\s*\)")
ANGLE = re.compile(r"(?<![(\w])<([^<>\s:]+\.md(?:#[^<>\s]*)?)>")
REFDEF = re.compile(r"^\s{0,3}\[[^\]]+\]:\s*(<[^>]+>|\S+)", re.MULTILINE)


def targets(text):
    found = [t.strip("<>") for t in INLINE.findall(text)]
    found += ANGLE.findall(text)
    found += [t.strip("<>") for t in REFDEF.findall(text)]
    return found


def exists_exact(root, path):
    """True when path exists and each segment below root matches the on-disk name exactly."""
    path = os.path.normpath(path)
    if not os.path.exists(path):
        return False
    rel = os.path.relpath(path, root)
    if rel.startswith(".."):
        return True  # outside the tree: existence is all we can check
    cur = root
    for part in rel.split(os.sep):
        if part in ("", "."):
            continue
        if part not in os.listdir(cur):
            return False
        cur = os.path.join(cur, part)
    return True


def broken_links(root):
    root = os.path.abspath(root)
    out = []
    for base, _dirs, files in os.walk(root):
        for name in sorted(files):
            if not name.endswith(".md"):
                continue
            path = os.path.join(base, name)
            with open(path, encoding="utf-8") as fh:
                text = fh.read()
            for target in targets(text):
                if re.match(r"^[a-z][a-z0-9+.-]*:", target) or target.startswith("#"):
                    continue
                rel = target.split("#", 1)[0]
                if rel and not exists_exact(root, os.path.join(base, rel)):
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
