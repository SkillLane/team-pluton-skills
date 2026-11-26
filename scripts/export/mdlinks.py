"""Markdown link extraction shared by the export gates (Spec: docs/sdd/pyrite-sync R12).

Reads inline links [text](target) with an optional "title", 'title' or (title), angle-bracket targets
<path/to/file.md> and [text](<target>), and reference definitions `[ref]: target`. Skips fenced code blocks, inline
code spans, footnote definitions `[^n]: ...`, template placeholders containing {, } or * (same rule as
scripts/import/resolve_links.py), URLs with a scheme, mailto, ~ paths and #anchors. Targets are %-decoded and
returned without #anchors. Root-relative targets (/path) are returned too: the caller resolves them against the
repo root. Every pattern is bounded and line-local, so a pathological line cannot stall the gate.
"""
import os
import re
from urllib.parse import unquote

TITLE = r"(?:[ \t]+(?:\"[^\"\n]{0,300}\"|'[^'\n]{0,300}'|\([^)\n]{0,300}\)))?"
INLINE = re.compile(r"\[[^\]\n]{0,500}\]\([ \t]*(<[^>\n]{1,500}>|[^)\s]{1,500})" + TITLE + r"[ \t]*\)")
ANGLE = re.compile(r"(?<![(\w])<([^<>\s:]{1,500}\.md(?:#[^<>\s]{0,200})?)>")
REFDEF = re.compile(r"^[ ]{0,3}\[(?!\^)[^\]\n]{1,300}\]:[ \t]*(<[^>\n]{1,500}>|\S{1,500})", re.MULTILINE)
FENCE = re.compile(r"^[ ]{0,3}(```|~~~).*?^[ ]{0,3}\1[^\n]*$", re.MULTILINE | re.DOTALL)
CODE_SPAN = re.compile(r"(`+)[^`\n]{0,2000}?\1")


def relative_targets(text):
    """[(target-as-written, path)] for every relative or root-relative link, in document order."""
    text = CODE_SPAN.sub("", FENCE.sub("", text))
    found = [t.strip("<>") for t in INLINE.findall(text)]
    found += ANGLE.findall(text)
    found += [t.strip("<>") for t in REFDEF.findall(text)]
    out = []
    for target in found:
        if re.match(r"^[a-z][a-z0-9+.-]*:", target, re.I) or target.startswith(("#", "~")):
            continue
        if re.search(r"[{}*]", target):
            continue
        rel = unquote(target.split("#", 1)[0])
        if rel:
            out.append((target, rel))
    return out


def exists_exact(path):
    """True when path is a file, or a non-empty folder, and every segment matches the on-disk name exactly.

    Folder links are real in the Helix set (docs/DOC-MAP.md links ../commands/); an empty or missing folder fails.
    """
    path = os.path.abspath(path)
    if os.path.isdir(path):
        if not os.listdir(path):
            return False
    elif not os.path.isfile(path):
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
