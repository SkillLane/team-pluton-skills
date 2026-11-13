#!/usr/bin/env python3
"""Write the changelog entry and the plugin version bump for one Helix sync (spec helix-sync R13).

Usage: scripts/sync-release-notes.py --old <tag> --new <tag> [--root DIR] [--date YYYY-MM-DD] [--bump patch|minor|major]
Merges by GITHUB_TOKEN start no workflow, so auto-changelog.yml and bump-plugin-version.yml never see a sync PR.
This script does their job inside the PR:
  * docs/changelog/*_helix.md: the Helix changelog (auto-changelog convention: 1 skill = 1 file YYYYMMDD_<skill>.md,
    renamed to the entry's date, newest entry on top). Created from CHANGELOG_TEMPLATE.md when absent.
  * .claude-plugin/plugin.json, .claude-plugin/marketplace.json, README.md badge: same edits as
    bump-plugin-version.yml (default patch). The wiki badge is a separate repo and stays with that workflow.
  * Doc version (`docs/AI Agent Flow.md`): bump-doc-version.yml only fires when that file changes, which a sync
    never touches, so nothing to bump.
Stdlib only. Exit 0 = written, 2 = bad input.
"""
import argparse
import datetime
import json
import re
import sys
from pathlib import Path


def bump(root, kind):
    pj = root / ".claude-plugin" / "plugin.json"
    cur = re.search(r'"version":\s*"(\d+\.\d+\.\d+)"', pj.read_text(encoding="utf-8"))
    if not cur:
        raise SystemExit("sync-release-notes: no semver in %s" % pj)
    cur = cur.group(1)
    ma, mi, pa = map(int, cur.split("."))
    ma, mi, pa = (ma + 1, 0, 0) if kind == "major" else (ma, mi + 1, 0) if kind == "minor" else (ma, mi, pa + 1)
    new = "%d.%d.%d" % (ma, mi, pa)
    for rel, old, rep in ((".claude-plugin/plugin.json", '"version": "%s"' % cur, '"version": "%s"' % new),
                          (".claude-plugin/marketplace.json", '"version": "%s"' % cur, '"version": "%s"' % new),
                          ("README.md", "version-%s-blue" % cur, "version-%s-blue" % new)):
        p = root / rel
        t = p.read_text(encoding="utf-8")
        p.write_text(t.replace(old, rep), encoding="utf-8")
    return cur, new


def entry_text(old, new, date, manifest, prev, nxt):
    skills = [s for s in manifest["skills"] if s["source"] == "helix"]
    names = ", ".join("`%s`" % s["name"] for s in skills) or "—"
    title = "sync Helix %s → %s" % (old, new)
    anchor = "%s--%s" % (date, re.sub(r"[^a-z0-9 -]", "", title.lower()).replace(" ", "-"))
    row = "| %s | [%s](#%s) |" % (datetime.date.fromisoformat(date).strftime("%d/%m/%Y"), title, anchor)
    sec = """## %s — %s

**ประเภท:** changed
**ผู้ทำ:** helix-sync bot (`.github/workflows/helix-sync.yml`)

รายละเอียดสิ่งที่เปลี่ยน:

**`.claude/skills/`, `.claude/commands/`, `.claude/references/`**
- นำเข้า Helix `%s` (commit `%s`) แทน `%s` ด้วย `scripts/import/import-upstream.sh --helix-only`
- Helix skills ตอนนี้: %s
- ตารางใน README, ONBOARDING, skill-sources และ `scripts/packs/qa.txt` สร้างใหม่จาก `scripts/import/manifest.json`
- plugin version %s → %s

**เหตุผล:** Helix ออก release ใหม่ — sync อัตโนมัติ (ที่มา: [skill-sources](../skill-sources.md))

PR: sync PR ของ branch `bot/helix-sync`

---
""" % (date, title, new, manifest["helix"]["sha"][:7], old, names, prev, nxt)
    return row, sec


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--old", required=True)
    ap.add_argument("--new", required=True)
    ap.add_argument("--root", default=str(Path(__file__).resolve().parent.parent))
    ap.add_argument("--date", default=datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%d"))
    ap.add_argument("--bump", default="patch", choices=("patch", "minor", "major"))
    a = ap.parse_args(argv)
    root = Path(a.root)
    try:
        datetime.date.fromisoformat(a.date)
        manifest = json.loads((root / "scripts" / "import" / "manifest.json").read_text(encoding="utf-8"))
        manifest["helix"]["sha"]
    except (OSError, ValueError, KeyError) as e:
        print("sync-release-notes: bad input: %r" % e, file=sys.stderr)
        return 2
    prev, nxt = bump(root, a.bump)
    row, sec = entry_text(a.old, a.new, a.date, manifest, prev, nxt)
    cl = root / "docs" / "changelog"
    target = cl / ("%s_helix.md" % a.date.replace("-", ""))
    existing = sorted(cl.glob("*_helix.md"))
    if existing:
        src = existing[-1]
        text = src.read_text(encoding="utf-8")
        if src != target:
            src.rename(target)
        sep = re.search(r"^\|[-| ]+\|\s*\n", text, re.M)
        text = text[:sep.end()] + row + "\n" + text[sep.end():]
        first = text.index("\n---\n", sep.end()) + len("\n---\n")
        text = text[:first] + "\n" + sec + text[first:]
    else:
        tpl = (cl / "CHANGELOG_TEMPLATE.md").read_text(encoding="utf-8")
        head = tpl.split("\n---\n", 1)[0]
        head = head.replace("# <skill-name> (Skill Display Name)", "# helix (Helix)")
        head = re.sub(r"\| DD/MM/YYYY \|.*\|", lambda m: row, head)
        text = head + "\n---\n\n" + sec
    target.write_text(text, encoding="utf-8")
    print("sync-release-notes: %s, plugin %s -> %s" % (target.relative_to(root), prev, nxt))
    return 0


if __name__ == "__main__":
    sys.exit(main())
