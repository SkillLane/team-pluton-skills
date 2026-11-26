#!/usr/bin/env python3
"""Skill-shape gate for the Pyrite export (Spec: docs/sdd/pyrite-sync R13).

Usage: check_shape.py <tree-dir>

For every folder under <tree>/skills/ except procedures/ and deprecated/:
  - SKILL.md must exist and start with a `---` frontmatter block,
  - `name:` must equal the folder name, and `description:` must be non-empty (a `|-` / `>` block counts when an
    indented line follows).
For every folder under <tree>/skills/procedures/ and skills/deprecated/ (procedure containers): WORKFLOW.md must
exist, and no SKILL.md may sit anywhere under them (it would register a duplicate skill; same check as scripts/import/import-upstream.sh).
Prints `path: problem` per failure. Exit 0 = all good, 1 = failures, 2 = usage error.
"""
import os
import re
import sys


# procedure containers, not skills (same pair scripts/import/import-upstream.sh guards)
CONTAINERS = ("procedures", "deprecated")


def frontmatter(text):
    if not text.startswith("---\n"):
        return None
    end = text.find("\n---", 4)
    return None if end < 0 else text[4:end]


def check(tree):
    problems = []
    skills = os.path.join(tree, "skills")
    if not os.path.isdir(skills):
        return ["skills: no skills/ folder"]
    for name in sorted(os.listdir(skills)):
        d = os.path.join(skills, name)
        if not os.path.isdir(d) or name.startswith("."):
            continue
        if name in CONTAINERS:
            for proc in sorted(os.listdir(d)):
                pd = os.path.join(d, proc)
                if os.path.isdir(pd) and not proc.startswith(".") and not os.path.isfile(os.path.join(pd, "WORKFLOW.md")):
                    problems.append(f"skills/{name}/{proc}: no WORKFLOW.md")
            for base, _dirs, files in os.walk(d):
                if "SKILL.md" in files:
                    rel = os.path.relpath(os.path.join(base, "SKILL.md"), tree)
                    problems.append(f"{rel}: SKILL.md under {name} would register a duplicate skill")
            continue
        md = os.path.join(d, "SKILL.md")
        rel = f"skills/{name}/SKILL.md"
        if not os.path.isfile(md):
            problems.append(f"skills/{name}: no SKILL.md")
            continue
        with open(md, encoding="utf-8") as fh:
            fm = frontmatter(fh.read())
        if fm is None:
            problems.append(f"{rel}: no frontmatter")
            continue
        m = re.search(r"^name:\s*(.*?)\s*$", fm, re.MULTILINE)
        if not m or not m.group(1):
            problems.append(f"{rel}: no name")
        elif m.group(1).strip("'\"") != name:
            problems.append(f"{rel}: name '{m.group(1)}' does not match folder")
        dm = re.search(r"^description:[ \t]*(.*)$((?:\n[ \t]+\S.*)*)", fm, re.MULTILINE)
        value = (dm.group(1).strip() if dm else "")
        if value[:1] in ("'", '"') and value[-1:] == value[:1]:
            value = value[1:-1].strip()
        block = value in ("|", "|-", "|+", ">", ">-", ">+")
        if not dm or (block and not dm.group(2).strip()) or (not block and not value):
            problems.append(f"{rel}: no description")
    return problems


def main(argv):
    if len(argv) != 1 or not os.path.isdir(argv[0]):
        print(__doc__.strip(), file=sys.stderr)
        return 2
    problems = check(argv[0])
    for p in problems:
        print(p)
    if problems:
        print(f"check_shape: {len(problems)} problem(s)", file=sys.stderr)
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
