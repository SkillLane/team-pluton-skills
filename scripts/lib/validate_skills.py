#!/usr/bin/env python3
"""Static checks for a .claude/ skill tree (this repo, or a project it was installed into).

Usage: validate_skills.py <root-containing-.claude> [--only-installed]
Exit 0 when every check passes; otherwise prints one line per finding and exits 1.

Checks
  1 frontmatter   every skills/<dir>/SKILL.md has `name: <dir>` and a non-empty description
  2 links         every relative markdown link in .claude/**/*.md resolves to an existing path
  3 routing       every command names at least one skills/<x>/SKILL.md, and each one exists
  4 renames       no upstream slash-command names or `manual-maker:` prefixes survive the import
  5 secrets       no credential-looking strings, no /Users/ paths, no *_TC_draft* files
  6 menu          with an import manifest, the eng-qa menu lists exactly its QA skills (helix-sync R10)
  7 dropped       no file names eng-qa-smoke-test / eng-qa-content-takedown, and no hand-written file names
                  /smoke-test or /content-takedown as a command: this repo does not ship them (skill-sync-simplify R11)
"""
import json
import os
import re
import sys

# smoke-test and content-takedown are not listed: this repo does not ship them (skill-sync-simplify R11), so Helix's
# skill-routing.md keeps naming them as upstream commands of the workspaces that do.
OLD_COMMANDS = ("helix|tc-fe-prep|tc-api-prep|tc-review|testing-ticket|retest-bug|create-bug|catch-ai|"
                "test-data-prep|review-result")
OLD_CMD_RX = re.compile(r"(?<![\w./~-])/(" + OLD_COMMANDS + r")(?![\w/-])(?!\.\w)")
# skill-sync-simplify R11: commands of the OLS-only skills this repo no longer ships. Helix's own files (the import-owned
# paths in scripts/packs/qa.txt, and references/skill-routing.md + menu-text.md) may still name the upstream commands.
DROPPED_ENG_RX = re.compile(r"\beng-qa-(?:smoke-test|content-takedown)\b")
DROPPED_CMD_RX = re.compile(r"(?<![\w./~-])/(?:smoke-test|content-takedown)(?![\w/-])(?!\.\w)")
HELIX_ROUTING_FILES = ("references/skill-routing.md", "references/menu-text.md")
PREFIX_RX = re.compile(r"manual-maker:(manual-section-writer|manual-section-reviewer|manual-maker|screen-record|confluence-docs)\b")
LINK_RX = re.compile(r"(?<!!)\[[^\]\n]*\]\(([^)\s]+)(?:\s+\"[^\"]*\")?\)")
SKILL_REF_RX = re.compile(r"skills/([a-z0-9-]+)/SKILL\.md")
SECRET_RXS = [  # group "v" (when present) is the value checked against PLACEHOLDER
    ("aws-key", re.compile(r"AKIA[0-9A-Z]{16}")),
    ("private-key", re.compile(r"-----BEGIN [A-Z ]*PRIVATE KEY-----")),
    ("github-token", re.compile(r"\bgh[pousr]_[A-Za-z0-9]{30,}|\bgithub_pat_[A-Za-z0-9_]{40,}")),
    ("slack-token", re.compile(r"\bxox[abpr]-[A-Za-z0-9-]{10,}")),
    ("api-key", re.compile(r"\bsk-(?:ant-|proj-)?[A-Za-z0-9_-]{32,}")),
    ("google-api-key", re.compile(r"\bAIza[0-9A-Za-z_-]{35}")),
    ("jwt", re.compile(r"\beyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}")),
    # no leading \b: DB_PASSWORD=... must match too ("_" is a word character)
    ("password-literal", re.compile(r"(?i)(?:password|passwd|pwd)[\"']?\s*[:=]\s*[\"']?(?P<v>[^\s\"'`|]{6,})")),
    ("user-home-path", re.compile(r"/(?:Users|home)/(?P<v>[A-Za-z][\w.-]*)/")),
]
# A matched value is allowed only when it is wholly a placeholder, e.g. <password>, ${DB_PASSWORD}, ****, xxxx.
PLACEHOLDER = re.compile(r"(?i)^(<[^>]*>?|\$\{?[A-Za-z_][A-Za-z0-9_]*\}?|\*+|x{3,}|\.{3,}|example|placeholder|redacted|changeme|username|user|name|you|me)[,.;:)]*$")


def md_files(base):
    for dirpath, dirnames, filenames in os.walk(base):
        dirnames[:] = [d for d in dirnames if not d.startswith(".") and d != "node_modules"]
        for f in filenames:
            yield os.path.join(dirpath, f)


def strip_code(text):
    """Blank out fenced code blocks and inline code so example links inside them are ignored."""
    text = re.sub(r"```.*?```", lambda m: "\n" * m.group(0).count("\n"), text, flags=re.S)
    return re.sub(r"`[^`\n]*`", "``", text)


def frontmatter(text):
    m = re.match(r"---\n(.*?)\n---\n", text, re.S)
    return m.group(1) if m else None


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    root = os.path.abspath(sys.argv[1])
    claude = os.path.join(root, ".claude")
    if not os.path.isdir(claude):
        sys.exit(f"no .claude/ under {root}")
    findings = []

    def add(check, path, msg):
        findings.append(f"[{check}] {os.path.relpath(path, root)}: {msg}")

    files = list(md_files(claude))
    texts = {}
    for f in files:
        if f.endswith(".md"):
            with open(f, encoding="utf-8") as fh:
                texts[f] = fh.read()

    # 1 frontmatter
    skills_dir = os.path.join(claude, "skills")
    for d in sorted(os.listdir(skills_dir)) if os.path.isdir(skills_dir) else []:
        p = os.path.join(skills_dir, d, "SKILL.md")
        if not os.path.isfile(p):
            continue
        fm = frontmatter(texts.get(p, ""))
        if fm is None:
            add("frontmatter", p, "missing --- frontmatter ---")
            continue
        name = re.search(r"^name:\s*(\S+)\s*$", fm, re.M)
        if not name or name.group(1).strip("\"'") != d:
            add("frontmatter", p, f"name must equal directory '{d}' (got {name.group(1) if name else 'none'})")
        desc = re.search(r"^description:[ \t]*(.*)$", fm, re.M)
        value = desc.group(1).strip() if desc else ""
        if value in (">", "|", ">-", "|-", ">+", "|+"):
            value = re.search(r"\A[ \t]+\S", fm[desc.end() + 1:]) and "block" or ""
        if not value.strip("\"'"):
            add("frontmatter", p, "empty description")

    # 2 links
    for f, text in texts.items():
        for m in LINK_RX.finditer(strip_code(text)):
            target = m.group(1).split("#", 1)[0]
            if not target or re.match(r"^[a-z][a-z0-9+.-]*:", target, re.I) or target.startswith(("/", "~", "$")):
                continue
            if re.search(r"[<>{}*]", target):
                continue
            if not os.path.exists(os.path.normpath(os.path.join(os.path.dirname(f), target))):
                add("links", f, f"broken link -> {m.group(1)}")

    # 3 routing
    cmd_dir = os.path.join(claude, "commands")
    for c in sorted(os.listdir(cmd_dir)) if os.path.isdir(cmd_dir) else []:
        p = os.path.join(cmd_dir, c)
        if not c.endswith(".md"):
            continue
        # Claude Code loads a same-name skill instead of the command, so the command body never runs.
        if os.path.isdir(os.path.join(skills_dir, c[:-3])):
            add("routing", p, f"command shadowed by same-name skill '{c[:-3]}' (merge it into SKILL.md)")
        refs = set(SKILL_REF_RX.findall(texts[p]))
        if not refs:
            add("routing", p, "command does not name any skills/<x>/SKILL.md")
        for s in sorted(refs):
            if not os.path.isfile(os.path.join(skills_dir, s, "SKILL.md")):
                add("routing", p, f"points to missing skill '{s}'")

    # 4 renames
    for f, text in texts.items():
        for n, line in enumerate(text.splitlines(), 1):
            for rx, what in ((OLD_CMD_RX, "upstream command name"), (PREFIX_RX, "plugin prefix")):
                m = rx.search(line)
                if m:
                    add("renames", f, f"L{n}: {what} '{m.group(0)}' left after import")

    # 5 secrets
    for f in files:
        if "_TC_draft" in os.path.basename(f):
            add("secrets", f, "ticket draft file must not be in the template")
        text = texts.get(f)
        if text is None:
            try:
                with open(f, encoding="utf-8") as fh:
                    text = fh.read()
            except (UnicodeDecodeError, OSError):
                continue
        for n, line in enumerate(text.splitlines(), 1):
            for label, rx in SECRET_RXS:
                m = rx.search(line)
                value = m and (m.groupdict().get("v") or m.group(0))
                if m and not PLACEHOLDER.match(value):
                    add("secrets", f, f"L{n}: {label} '{m.group(0)[:40]}'")

    # 6 menu: when the repo has an import manifest, the eng-qa menu must list exactly its QA skills (helix-sync R10)
    manifest_path = os.path.join(root, "scripts", "import", "manifest.json")
    if os.path.isfile(manifest_path):
        sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "import"))
        import gen_menu
        try:
            with open(manifest_path, encoding="utf-8") as fh:
                manifest = json.load(fh)
            for problem in gen_menu.menu_problems(claude, manifest):
                add("menu", os.path.join(claude, "references", "menu-text.md"), problem)
        except (ValueError, KeyError, OSError) as e:
            add("menu", manifest_path, f"unreadable manifest: {e}")

    # 7 dropped (skill-sync-simplify R11)
    imported = []
    qa_txt = os.path.join(root, "scripts", "packs", "qa.txt")
    if os.path.isfile(qa_txt):
        with open(qa_txt, encoding="utf-8") as fh:
            imported = [ln.strip()[len(".claude/"):] for ln in fh if ln.strip().startswith(".claude/")]
    for f, text in texts.items():
        rel = os.path.relpath(f, claude).replace(os.sep, "/")
        hand_written = rel not in HELIX_ROUTING_FILES and not any(
            rel == e or (e.endswith("/") and rel.startswith(e)) for e in imported)
        for n, line in enumerate(text.splitlines(), 1):
            m = DROPPED_ENG_RX.search(line) or (hand_written and DROPPED_CMD_RX.search(line))
            if m:
                add("dropped", f, f"L{n}: '{m.group(0)}' is not shipped here (skill-sync-simplify R11); "
                                  "route to /eng-qa menu option 8 or 10 (workspace only) instead")

    for line in findings:
        print(line)
    print(f"validate_skills: {len(findings)} finding(s) in {os.path.relpath(claude, os.getcwd()) or '.claude'}")
    sys.exit(1 if findings else 0)


if __name__ == "__main__":
    main()
