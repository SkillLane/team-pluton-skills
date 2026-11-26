"""Markdown link extraction shared by the export gates (Spec: docs/sdd/pyrite-sync R12).

Reads inline links [text](target) with an optional "title", 'title' or (title), angle-bracket targets
<path/to/file.md> and [text](<target>), and reference definitions `[ref]: target`. Skips fenced code blocks,
footnote definitions `[^n]: ...`, template placeholders containing {, } or * (same rule as
scripts/import/resolve_links.py), URLs with a scheme, mailto and #anchors. Targets are returned without #anchors.
"""
import os
import re

TITLE = r"(?:\s+(?:\"[^\"]*\"|'[^']*'|\([^)]*\)))?"
INLINE = re.compile(r"\[[^\]]*\]\(\s*(<[^>]+>|[^)\s]+)" + TITLE + r"\s*\)")
ANGLE = re.compile(r"(?<![(\w])<([^<>\s:]+\.md(?:#[^<>\s]*)?)>")
REFDEF = re.compile(r"^\s{0,3}\[(?!\^)[^\]]+\]:\s*(<[^>]+>|\S+)", re.MULTILINE)
FENCE = re.compile(r"^\s{0,3}(```|~~~).*?^\s{0,3}\1[^\n]*$", re.MULTILINE | re.DOTALL)


def relative_targets(text):
    """Relative link targets in markdown text, anchors stripped, in document order."""
    text = FENCE.sub("", text)
    found = [t.strip("<>") for t in INLINE.findall(text)]
    found += ANGLE.findall(text)
    found += [t.strip("<>") for t in REFDEF.findall(text)]
    out = []
    for target in found:
        if re.match(r"^[a-z][a-z0-9+.-]*:", target, re.I) or target.startswith(("#", "/", "~")):
            continue
        if re.search(r"[{}*]", target):
            continue
        rel = target.split("#", 1)[0]
        if rel:
            out.append((target, rel))
    return out


def exists_exact(path):
    """True when path exists and every segment matches the on-disk name exactly (case included)."""
    path = os.path.abspath(path)
    if not os.path.exists(path):
        return False
    cur = os.sep
    for part in path.split(os.sep):
        if not part:
            continue
        try:
            names = os.listdir(cur)
        except OSError:
            return False
        if part not in names:
            return False
        cur = os.path.join(cur, part)
    return True
