#!/usr/bin/env python3
"""Pull in every file an imported markdown file links to, repeating until nothing new is needed.

Usage: resolve_links.py <dest .claude dir> <name>=<extract-root>=<github-url-base> ...

Layout contract: upstream `skills/`, `references/`, `commands/` map 1:1 onto `.claude/`, so a link's
target relative to `.claude/` equals its path relative to the upstream repo root.

For each broken relative link:
  - target under an ALLOWED prefix (incl. skills/procedures/, never rewired: helix-sync R9) and present upstream
    -> copy it into .claude/ (first upstream wins)
    (docs/ only when linked from a skill or reference, so upstream maintainer docs are not dragged in)
  - any other target present upstream (root files such as CLAUDE.md would become project memory
    inside .claude/, repo tooling, maintainer docs) -> rewrite the link to the pinned upstream GitHub URL
  - anything else -> left for validate_skills.py to report
"""
import os
import re
import shutil
import sys

ALLOWED = re.compile(r"^(skills/deprecated/|skills/procedures/|docs/|references/|scripts/export-)")
LINK_RX = re.compile(r"(?<!!)(\[[^\]\n]*\]\()([^)\s]+)(\))")


def is_relative(target):
    return target and not re.match(r"^[a-z][a-z0-9+.-]*:", target, re.I) \
        and not target.startswith(("/", "~", "$", "#")) and not re.search(r"[<>{}*]", target)


def main():
    dest = os.path.abspath(sys.argv[1])
    upstreams = [arg.split("=", 2) for arg in sys.argv[2:]]
    copied, rewired = 0, 0
    while True:
        changed = False
        for dirpath, _, files in os.walk(dest):
            for fn in files:
                if not fn.endswith(".md"):
                    continue
                path = os.path.join(dirpath, fn)
                with open(path, encoding="utf-8") as fh:
                    text = fh.read()

                def fix(m):
                    nonlocal copied, rewired, changed
                    raw = m.group(2)
                    target, _, anchor = raw.partition("#")
                    if not is_relative(target):
                        return m.group(0)
                    abs_target = os.path.normpath(os.path.join(dirpath, target))
                    if os.path.exists(abs_target):
                        return m.group(0)
                    rel = os.path.relpath(abs_target, dest)
                    if rel.startswith(".."):
                        return m.group(0)
                    if "_TC_draft" in rel or rel.startswith("commands/"):
                        return m.group(0)  # drafts never imported; command links are renamed by rewrite-map.tsv
                    for _name, root, url in upstreams:
                        src = os.path.join(root, rel)
                        if not os.path.exists(src):
                            continue
                        from_docs = os.path.relpath(path, dest).startswith("docs/")
                        if ALLOWED.match(rel) and not (rel.startswith("docs/") and from_docs):
                            os.makedirs(os.path.dirname(abs_target), exist_ok=True)
                            (shutil.copytree if os.path.isdir(src) else shutil.copy2)(src, abs_target)
                            copied += 1
                            changed = True
                            return m.group(0)
                        rewired += 1
                        return m.group(1) + f"{url}/{rel}" + (f"#{anchor}" if anchor else "") + m.group(3)
                    return m.group(0)

                new = LINK_RX.sub(fix, text)
                if new != text:
                    with open(path, "w", encoding="utf-8") as fh:
                        fh.write(new)
        if not changed:
            break
    print(f"resolve_links: copied {copied} linked file(s), rewired {rewired} link(s) to upstream URLs")


if __name__ == "__main__":
    main()
