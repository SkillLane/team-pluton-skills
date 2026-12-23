#!/usr/bin/env python3
"""Generate the skill/command tables and lists from the import manifest (spec helix-sync R12).

Usage: scripts/gen-docs.py [--root DIR] [--manifest FILE]
  Rewrites every <!-- gen:NAME --> ... <!-- /gen:NAME --> section in README.md, docs/ONBOARDING.md,
  docs/skill-sources.md and scripts/e2e/run-e2e.sh, writes scripts/packs/qa.txt in full, and adds missing
  Ownership Table rows to CONTRIBUTING.md (R12b; existing rows never change).
  --root defaults to the repo root; --manifest defaults to <root>/scripts/import/manifest.json.
Manifest schema (written by scripts/import/import-upstream.sh):
  {"helix":{"tag","sha"},"manual_maker":{"sha"},
   "skills":[{"name","source":"helix|manual-maker","pack":"qa|manual|pm-eng","command","eng_qa_command"}]}
Stdlib only. Exit 0 = written (or already up to date), 2 = bad manifest, marker missing or file missing.
"""
import argparse
import json
import re
import sys
from pathlib import Path

ROUTER = "eng-qa"
# Rows that do not come from an upstream (pm-eng pack, owned by this repo).
STATIC_SLASH = [
    ("/flow", "Master entry — route ตามประเภทงาน", "Team"),
    ("/pm-prd", "สร้าง PRD สำหรับ feature ใหม่ตาม PRD-format ของทีม (Confluence) — sections 1–4 + ตาราง Use Case", "Product"),
    ("/pm-plan", "วางแผน phase/milestone", "Product"),
    ("/pm-issue", "สร้าง ticket/issue เป็น Jira card ครบ 8 section (Story / Task)", "Product"),
    ("/eng-design", "ออกแบบ system architecture", "Software Engineer"),
    ("/eng-code", "เขียน/แก้โค้ด", "Software Engineer"),
    ("/eng-test", "จัดการ test cases + รัน test", "QA"),
    ("/eng-review", "Review PR ก่อน merge", "Software Engineer"),
    ("/eng-deploy", "Deploy pipeline (staging → prod)", "Software Engineer"),
    ("/eng-hotfix", "Hotfix pipeline", "Software Engineer"),
    ("/eng-security", "Security review checklist", "Software Engineer"),
    ("/eng-remote-infra", "ทำงานบน Linux server ผ่าน SSH — login ด้วยรหัสผ่าน, อนุมัติทุกคำสั่ง, แก้ทีละขั้น", "Software Engineer"),
    ("/eng-bug-family-hunter", "หาบั๊กตระกูลเดียวกันจาก bugfix ที่รู้แล้ว — invariant, witness, negative control", "Software Engineer"),
    ("/eng-business-rule-drift-mapper", "เทียบกฎธุรกิจข้าม UI / API / job — rule matrix, boundary witness, คำถามให้เจ้าของกฎตัดสิน", "Software Engineer"),
    ("/eng-upgrade-behavior-diff", "เทียบพฤติกรรมจริงก่อน/หลัง upgrade dependency หรือ runtime ด้วย input เดียวกัน", "Software Engineer"),
    ("/eng-permission-delta-witness", "หาสิทธิ์ที่เพิ่ม/ลด/ไม่เปลี่ยนหลังแก้ policy หรือ authorization code พร้อม minimal witness", "Software Engineer"),
    ("/eng-pr-slicer", "แบ่ง diff ใหญ่เป็นชุด PR ตาม dependency ตรวจทุก prefix และ final tree ในสำเนาชั่วคราว", "Software Engineer"),
    ("/focus-target-update", "รายงานผลเป้า Focus work รายวันของตัวเองลง Discord จากหลักฐาน Jira + เธรดรีวิว (อ่านชีตอย่างเดียว โพสต์หลัง Approve)", "QA"),
    ("/tc-pyr", "เตรียม TC ของ ticket Pyrite (PYR-xxx): เขียนจาก AC/EC, HTML draft รอ Approve, Qase + Test plan + Drive sheet + tracking sheet; รองรับ update / review / run", "QA"),
    ("/qase-run", "รัน Qase Test plan ของ ticket Pyrite: Test run, mp4 ต่อ case ลง Drive, ผลใน Qase, ปิดงานด้วย Jira comment / บั๊ก", "QA"),
    ("/pyr-bug-report", "เปิดบั๊กของ ticket Pyrite: Priority, title [Project][Area][Feature], link ตาม Priority, ผลใน Qase และคอลัมน์ K", "QA"),
    ("/pyr-close-thread", "ปิดเธรด Discord รีวิว TC ของ ticket Pyrite หลังผู้รีวิวตอบ Passed / Approved / Reviewed", "QA"),
    ("/qase-testcase", "นำ test case จาก Excel / CSV / Google Sheet เข้า Qase (สร้าง suite, ข้ามหรือแทนที่เคสซ้ำ) และใส่ Qase id ลงชีตผลทดสอบ", "QA"),
    ("/qase-create-test-run", "สร้าง test run ใน Qase จากชีตผลทดสอบ ส่งผลทีละเคสพร้อมลิงก์ผล และส่งต่อ run ที่หยุดกลางทาง", "QA"),
    ("/jx", "อธิบายการ์ด Jira ให้ QA เข้าใจเร็ว: Overview, Actual, Expected, วิธี Test + ⚠️ ต้องรู้ก่อน test (อ่าน Jira อย่างเดียว)", "QA"),
    ("/df", "format การ์ด Jira เป็น 3 บรรทัดไว้ copy ลง Discord (OPEN Defect P? / Summary / URL)", "QA"),
    ("/jd", "draft การ์ด Bug จากหัวข้อสั้นๆ ไว้ copy ไปสร้างเอง", "QA"),
]
PM_ENG_README = "`/flow`, `pm-*`, `eng-*`, `/focus-target-update`, `/tc-pyr`, `/qase-run`, `/pyr-bug-report`, `/pyr-close-thread`, `/qase-testcase`, `/qase-create-test-run`, `/jx`, `/df`, `/jd` + `test-cases/`"
PM_ENG_ONBOARD = ("`/flow` (จุดเริ่ม) · `/pm-prd` `/pm-plan` `/pm-issue` · `/eng-design` `/eng-code` `/eng-test` "
                  "`/eng-review` `/eng-deploy` `/eng-hotfix` `/eng-security` `/eng-remote-infra` · `/eng-bug-family-hunter` "
                  "`/eng-business-rule-drift-mapper` `/eng-upgrade-behavior-diff` `/eng-permission-delta-witness` `/eng-pr-slicer` · "
                  "`/focus-target-update` "
                  "`/tc-pyr` `/qase-run` `/pyr-bug-report` `/pyr-close-thread` "
                  "`/qase-testcase` `/qase-create-test-run` "
                  "`/jx` `/df` `/jd`")
LINK = '<a href="https://github.com/Thitic9203/{r}" target="_blank" rel="noopener noreferrer">Thitic9203/{r} ↗</a>'


class GenError(Exception):
    pass


def load_manifest(path):
    try:
        m = json.loads(Path(path).read_text(encoding="utf-8"))
        for k in ("helix", "manual_maker"):
            if not isinstance(m[k], dict) or not m[k].get("sha"):
                raise KeyError(k)
        if not isinstance(m["helix"].get("tag"), str):
            raise KeyError("helix.tag")
        for s in m["skills"]:
            for k in ("name", "source", "pack"):
                if not isinstance(s[k], str):
                    raise KeyError(k)
            if s["source"] not in ("helix", "manual-maker") or s["pack"] not in ("qa", "manual", "pm-eng"):
                raise KeyError("source/pack of " + s["name"])
            s.setdefault("command", None)
            s.setdefault("eng_qa_command", None)
        return m
    except (OSError, ValueError, KeyError, TypeError) as e:
        raise GenError("bad manifest %s: %r" % (path, e))


def frontmatter_desc(root, name):
    p = root / ".claude" / "skills" / name / "SKILL.md"
    try:
        m = re.search(r"^description:\s*(.+)$", p.read_text(encoding="utf-8"), re.M)
    except OSError:
        return name
    d = (m.group(1) if m else name).strip().strip("\"'").replace("|", "/")
    return d if len(d) <= 100 else d[:97].rstrip() + "..."


class Ctx:
    def __init__(self, root, manifest, claude_dir=None):
        self.root = Path(root)
        self.claude = Path(claude_dir) if claude_dir else self.root / ".claude"
        self.m = manifest
        try:
            self.desc = json.loads((self.root / "scripts" / "gen-docs-descriptions.json").read_text(encoding="utf-8"))
        except (OSError, ValueError):
            self.desc = {}
        sk = manifest["skills"]
        self.qa = [s for s in sk if s["pack"] == "qa"]
        self.manual = [s for s in sk if s["pack"] == "manual"]
        self.eng = [s for s in sk if s.get("eng_qa_command")]
        self.sub = [s["eng_qa_command"] for s in self.eng if s["eng_qa_command"] != ROUTER]

    def describe(self, key, skill):
        return self.desc.get(key) or frontmatter_desc(self.root, skill)

    def has_dir(self, rel):
        return (self.claude / rel[len(".claude/"):]).is_dir()

    def agents(self):
        d = self.claude / "agents"
        return len(list(d.glob("*.md"))) if d.is_dir() else 0

    def proc_dirs(self):
        return [d for d in ("procedures", "deprecated") if self.has_dir(".claude/skills/" + d)]


def table(header, rows):
    out = ["| " + " | ".join(header) + " |", "|" + "|".join("---" for _ in header) + "|"]
    out += ["| " + " | ".join(r) + " |" for r in rows]
    return "\n".join(out) + "\n"


def sec_slash(c):
    rows = [("`%s`" % a, b, o) for a, b, o in STATIC_SLASH]
    for s in c.eng:
        n = s["eng_qa_command"]
        d = c.describe(n, s["name"])
        rows.append(("`/%s`" % n, d, "QA"))
    for s in c.manual:
        rows.append(("`/%s`" % s["name"], c.describe(s["name"], s["name"]), "QA"))
    return table(["Command", "หน้าที่", "Owner"], rows)


def sec_packs_readme(c):
    dirs = ", ".join("`skills/%s/`" % d for d in c.proc_dirs())
    extra = ", `references/`, `docs/`, `scripts/`" + (", " + dirs if dirs else "")
    qa = "`/%s` + %d `eng-qa-*` · %d skills · %s (ขั้นตอนเต็มของแต่ละ skill)" % (
        ROUTER, len(c.sub), len(c.qa), extra[2:])
    mm = ", ".join("`/%s`" % s["name"] for s in c.manual)
    ag = c.agents()
    man = "%s · %d skills%s" % (mm, len(c.manual), " · %d agents" % ag if ag else "")
    return table(["Pack", "มีอะไร", "มาจาก"],
                 [("`pm-eng`", PM_ENG_README, "repo นี้"), ("`qa`", qa, "helix"), ("`manual`", man, "manual-maker")])


def sec_packs_onboard(c):
    subs = ("`/%s`" % c.sub[0] + "".join(" `-%s`" % n[len("eng-qa-"):] for n in c.sub[1:])) if c.sub else ""
    qa = "`/%s` (เมนู %d ข้อ) · %s" % (ROUTER, len(c.qa), subs)
    mm = " · ".join("`/%s`" % s["name"] for s in c.manual) + " (เรียก skill ตรง ไม่มีไฟล์ command)"
    return table(["Pack", "คำสั่ง", "Owner", "ที่มา"],
                 [("`pm-eng`", PM_ENG_ONBOARD, "PM / SE / QA", "repo นี้"), ("`qa`", qa, "QA", "helix"),
                  ("`manual`", mm, "QA", "manual-maker")])


def sec_pins(c):
    m = c.m
    def n(src):
        return [s for s in c.qa if s["source"] == src]
    hx = n("helix")
    hcmd = sum(1 for s in hx if s.get("eng_qa_command"))
    ver = m["helix"]["tag"].lstrip("v")
    rows = [
        (LINK.format(r="helix"), "`%s` (tag %s)" % (m["helix"]["sha"][:7], m["helix"]["tag"]), ver,
         "%d shared QA skills, `references/`, %d commands → `eng-qa*`" % (len(hx), hcmd)),
        (LINK.format(r="manual-maker"), "`%s` (main)" % m["manual_maker"]["sha"][:7], "—",
         "%d skills%s (no command files; see below)" % (len(c.manual), ", %d agents" % c.agents() if c.agents() else "")),
    ]
    return table(["Upstream", "Commit", "Version", "Imported into"], rows).replace("|---|---|---|---|", "| :--- | :--- | :--- | :--- |")


def sec_e2e(c):
    lines = []
    for s in c.eng:
        n = s["eng_qa_command"]
        if n == ROUTER:
            lines.append("%s|read|.claude/references/menu-text.md|Smoke Test,Content Takedown,TC Review" % n)
        else:
            lines.append("%s|read|.claude/skills/%s/SKILL.md|name: %s" % (n, s["name"], s["name"]))
    return 'CASES_QA="' + "\n".join(lines) + '"\n'


def qa_txt(c):
    out = ["# QA pack — helix workflows under the eng-qa-* commands. One path per line, relative to the repo root.",
           "# A trailing slash means the whole directory.", "# Generated by scripts/gen-docs.py from scripts/import/manifest.json — do not edit by hand."]
    out += [".claude/skills/%s/" % s["name"] for s in c.qa]
    out += [".claude/skills/%s/" % d for d in c.proc_dirs()]
    out += [".claude/references/"] + [".claude/%s/" % d for d in ("docs", "scripts") if c.has_dir(".claude/" + d)]
    out += [".claude/commands/%s.md" % s["eng_qa_command"] for s in c.eng]
    return "\n".join(out) + "\n"


# file -> {section name: renderer}
SECTIONS = {
    "README.md": {"slash-commands": sec_slash, "packs": sec_packs_readme},
    "docs/ONBOARDING.md": {"packs": sec_packs_onboard},
    "docs/skill-sources.md": {"pins": sec_pins},
    "scripts/e2e/run-e2e.sh": {"e2e-cases": sec_e2e},
}
WHOLE = {"scripts/packs/qa.txt": qa_txt}


def replace_section(text, name, body, label):
    pat = re.compile(r"(^[^\n]*<!-- gen:%s -->[^\n]*\n)(.*?)(^[^\n]*<!-- /gen:%s -->)" % (re.escape(name), re.escape(name)),
                     re.S | re.M)
    m = pat.search(text)
    if not m:
        raise GenError("%s: marker <!-- gen:%s --> ... <!-- /gen:%s --> not found" % (label, name, name))
    return text[:m.start(2)] + body + text[m.end(2):]


OWNER_RE = re.compile(r"`([^`/\s]+)/SKILL\.md`")


def owner_rows(text, c):
    """helix-sync R12b: add an Ownership Table row for every manifest skill that has none; never touch existing rows."""
    m = re.search(r"^## Ownership Table\n(.*?)(?=^## |\Z)", text, re.S | re.M)
    if not m:
        raise GenError("CONTRIBUTING.md: '## Ownership Table' section not found")
    sec = m.group(1)
    lines = sec.split("\n")
    rows = [i for i, l in enumerate(lines) if l.startswith("| `")]
    if not rows:
        raise GenError("CONTRIBUTING.md: Ownership Table has no rows")
    have = {OWNER_RE.search(lines[i]).group(1) for i in rows if OWNER_RE.search(lines[i])}
    for s in c.m["skills"]:
        if s["name"] in have:
            continue
        cmd = s.get("eng_qa_command") or s.get("command")
        where = "แก้ที่ต้นทาง (%s)" % s["source"]
        proc = "skills/procedures/%s/WORKFLOW.md" % s["name"]
        note = ("ขั้นตอนเต็มใน `procedures/%s/WORKFLOW.md`" % s["name"]) if c.has_dir(".claude/" + proc.rsplit("/", 1)[0]) else "ขั้นตอนเต็มอยู่ใน SKILL.md"
        row = "| `%s/SKILL.md` | %s | QA | %s | %s · แถวเพิ่มอัตโนมัติตอน import (helix-sync R12b) |" % (
            s["name"], "`/%s`" % cmd if cmd else "—", where, note)
        same = [i for i in rows if ("แก้ที่ต้นทาง (%s)" % s["source"]) in lines[i]]
        at = (same or rows)[-1] + 1
        lines.insert(at, row)
        rows = [i if i < at else i + 1 for i in rows] + [at]
        rows.sort()
        have.add(s["name"])
    return text[:m.start(1)] + "\n".join(lines) + text[m.end(1):]


def render_all(root, manifest_path=None):
    """Return {relative path: new full text} for every generated file. Raises GenError."""
    root = Path(root)
    c = Ctx(root, load_manifest(manifest_path or root / "scripts" / "import" / "manifest.json"))
    out = {}
    for rel, secs in SECTIONS.items():
        try:
            text = (root / rel).read_text(encoding="utf-8")
        except OSError as e:
            raise GenError("cannot read %s: %s" % (rel, e))
        for name, fn in secs.items():
            text = replace_section(text, name, fn(c), rel)
        out[rel] = text
    for rel, fn in WHOLE.items():
        out[rel] = fn(c)
    try:
        out["CONTRIBUTING.md"] = owner_rows((root / "CONTRIBUTING.md").read_text(encoding="utf-8"), c)
    except OSError as e:
        raise GenError("cannot read CONTRIBUTING.md: %s" % e)
    return out


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--root", default=str(Path(__file__).resolve().parent.parent))
    ap.add_argument("--manifest")
    ap.add_argument("--qa-txt", help="write only the qa pack list to this file (used by import-upstream.sh)")
    ap.add_argument("--claude-dir", help="the .claude/ tree to inspect for pack directories (default <root>/.claude)")
    a = ap.parse_args(argv)
    if a.qa_txt:
        try:
            c = Ctx(a.root, load_manifest(a.manifest or Path(a.root) / "scripts" / "import" / "manifest.json"), a.claude_dir)
            Path(a.qa_txt).write_text(qa_txt(c), encoding="utf-8")
        except GenError as e:
            print("gen-docs: %s" % e, file=sys.stderr)
            return 2
        return 0
    try:
        new = render_all(a.root, a.manifest)
    except GenError as e:
        print("gen-docs: %s" % e, file=sys.stderr)
        return 2
    for rel, text in new.items():
        p = Path(a.root) / rel
        old = p.read_text(encoding="utf-8") if p.exists() else None
        if old != text:
            p.parent.mkdir(parents=True, exist_ok=True)
            p.write_text(text, encoding="utf-8")
            print("gen-docs: wrote %s" % rel)
    return 0


if __name__ == "__main__":
    sys.exit(main())
