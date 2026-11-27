#!/usr/bin/env python3
"""Generate the eng-qa menu from the import manifest (helix-sync R10).

Usage: gen_menu.py <.claude dir> <manifest.json> [--check]

Rewrites the numbered option list inside the opening block of references/menu-text.md so it lists exactly the
QA skills of the manifest (pack "qa", having an eng-qa command, minus the router `helix`):
  - Helix's own options keep their order and wording; an option whose skill (looked up through the "Primary
    menu" table in references/skill-routing.md) is not in the manifest is dropped, except an option Helix marks
    "(workspace only)" (before v1.5.226: "(ols-qa workspace only)"): this repo does not ship those skills
    (skill-sync-simplify R11), so the option stays exactly as Helix wrote it and skill-routing.md gives its fallback;
  - a manifest skill that has no option yet is appended (title from the skill name, text from the first
    sentence of its SKILL.md description);
  - options are renumbered, "Other" stays last, and "Reply with **1**–**N**" is updated.
--check prints the problems instead of writing (exit 1 when the menu is not what the manifest says).
Stdlib only. `menu_problems()` is also used by scripts/lib/validate_skills.py.
"""
import json
import os
import re
import sys

ITEM_RX = re.compile(r"^(\d+)\. \*\*(.+?)\*\*(.*?) — (.*)$")
REPLY_RX = re.compile(r"Reply with \*\*1\*\*–\*\*\d+\*\*")
# Helix wrote "(ols-qa workspace only)" before v1.5.226 and "(workspace only)" since; both mark an unshipped option
NOTE_RX = re.compile(r"\((?:ols-qa )?workspace only\)")


def qa_skills(manifest):
    return [s["name"] for s in manifest["skills"]
            if s.get("pack") == "qa" and s.get("eng_qa_command") and s["name"] != "helix"]


def title_of(skill):
    base = skill[:-9] if skill.endswith("-workflow") else skill
    return " ".join(w.capitalize() for w in base.split("-"))


def read(path):
    with open(path, encoding="utf-8") as fh:
        return fh.read()


def parse_routing(text):
    """Option name -> skill name, from the '| # | Option | Route to |' table."""
    out = {}
    for line in text.splitlines():
        cols = [c.strip() for c in line.strip().strip("|").split("|")]
        if len(cols) >= 3 and cols[0].isdigit():
            m = re.search(r"`([a-z0-9-]+)`", cols[2])
            if m:
                out[cols[1]] = m.group(1)
    return out


def description_of(claude, skill):
    p = os.path.join(claude, "skills", skill, "SKILL.md")
    if not os.path.isfile(p):
        return title_of(skill)
    m = re.match(r"^---\n(.*?)\n---", read(p), re.S)
    if not m:
        return title_of(skill)
    d = re.search(r"^description:\s*(.*?)(?=^\S|\Z)", m.group(1) + "\n", re.S | re.M)
    if not d:
        return title_of(skill)
    text = re.sub(r"^[|>][+-]?\s*", "", d.group(1).strip())
    text = " ".join(text.split())
    first = re.split(r"(?<=[.!?])\s", text, maxsplit=1)[0]
    return first or title_of(skill)


def split_menu(text):
    lines = text.split("\n")
    idx = [i for i, l in enumerate(lines) if ITEM_RX.match(l)]
    if not idx:
        raise ValueError("references/menu-text.md: no numbered menu options found")
    return lines, idx[0], idx[-1]


def resolver(routing, manifest_skills):
    titles = {title_of(s): s for s in manifest_skills}
    return lambda name: routing.get(name) or titles.get(name)


def generate(claude, manifest):
    menu_p = os.path.join(claude, "references", "menu-text.md")
    routing = parse_routing(read(os.path.join(claude, "references", "skill-routing.md"))) \
        if os.path.isfile(os.path.join(claude, "references", "skill-routing.md")) else {}
    skills = qa_skills(manifest)
    resolve = resolver(routing, skills)
    lines, first, last = split_menu(read(menu_p))
    items = [ITEM_RX.match(l) for l in lines[first:last + 1] if ITEM_RX.match(l)]
    other = items[-1]
    kept, seen = [], set()
    for m in items[:-1]:
        skill = resolve(m.group(2))
        if NOTE_RX.search(m.group(3)) and skill not in skills:
            kept.append((m.group(2), m.group(3), m.group(4)))   # Helix's workspace-only option, kept verbatim
        elif skill in skills and skill not in seen:
            seen.add(skill)
            kept.append((m.group(2), m.group(3), m.group(4)))
    for skill in skills:
        if skill not in seen:
            kept.append((title_of(skill), "", description_of(claude, skill)))
    new = [f"{n}. **{name}**{extra} — {desc}" for n, (name, extra, desc) in enumerate(kept, 1)]
    new.append(f"{len(kept) + 1}. **{other.group(2)}**{other.group(3)} — {other.group(4)}")
    out = lines[:first] + new + lines[last + 1:]
    text = REPLY_RX.sub(f"Reply with **1**–**{len(kept) + 1}**", "\n".join(out))
    return menu_p, text


def menu_problems(claude, manifest):
    """Empty list when the menu in menu-text.md lists exactly the manifest's QA skills."""
    menu_p = os.path.join(claude, "references", "menu-text.md")
    if not os.path.isfile(menu_p):
        return ["references/menu-text.md: missing"]
    _, expected = generate(claude, manifest)
    current = read(menu_p)
    if current == expected:
        return []
    skills = qa_skills(manifest)
    routing_p = os.path.join(claude, "references", "skill-routing.md")
    resolve = resolver(parse_routing(read(routing_p)) if os.path.isfile(routing_p) else {}, skills)
    problems = []
    listed = []
    for l in current.split("\n"):
        m = ITEM_RX.match(l)
        if m and m.group(2) != "Other":
            s = resolve(m.group(2))
            if NOTE_RX.search(m.group(3)) and s not in skills:
                continue   # Helix's workspace-only option: not shipped here, kept as Helix wrote it
            if s is None or s not in skills:
                problems.append(f"menu lists '{m.group(2)}' which is not a manifest skill")
            else:
                listed.append(s)
    for s in skills:
        if s not in listed:
            problems.append(f"menu is missing manifest skill {s}")
    if not problems:
        problems.append("menu text differs from the generated menu (hand edit? run scripts/import/gen_menu.py)")
    return problems


def main():
    args = [a for a in sys.argv[1:] if a != "--check"]
    if len(args) != 2:
        sys.exit(__doc__)
    claude, manifest_path = os.path.abspath(args[0]), args[1]
    with open(manifest_path, encoding="utf-8") as fh:
        manifest = json.load(fh)
    if "--check" in sys.argv:
        problems = menu_problems(claude, manifest)
        print("\n".join(problems) if problems else "gen_menu: menu matches the manifest")
        sys.exit(1 if problems else 0)
    path, text = generate(claude, manifest)
    with open(path, "w", encoding="utf-8") as fh:
        fh.write(text)
    print(f"gen_menu: wrote {os.path.relpath(path, claude)} ({len(qa_skills(manifest))} skills)")


if __name__ == "__main__":
    main()
