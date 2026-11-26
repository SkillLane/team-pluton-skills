#!/usr/bin/env python3
"""Print the .claude/ files that make up the Helix QA set, the set the Pyrite sync exports.

Usage: select_files.py <repo-root> <helix-paths-file>

<helix-paths-file> lists the Helix release tree at the pin recorded in scripts/import/manifest.json, one path per
line, as `git ls-tree -r --name-only <helix sha>` prints it (export-pyrite.sh fetches it; tests pass a fixture).

Rules (Spec: docs/sdd/pyrite-sync R4, R5), all derived on every run, no hand-kept list:
  - every file under .claude/skills/<name>/ for each manifest skill with "source": "helix"
  - every file under .claude/skills/procedures/<name>/ for those skills (the importer copies the whole dir)
  - .claude/commands/<eng_qa_command>.md for those skills (the importer renames upstream commands/<command>.md)
  - any other file under .claude/references/, docs/, scripts/ or skills/procedures/ only when the same relative
    path is in the Helix tree: the importer also vendors files from ols-qa (e.g. references/ols-project-guide.md)
    and does not record where each came from, so the Helix tree is the only source of truth
Skills from other sources, agents, eng-*/pm-* skills and everything else under .claude/ are never selected.

Files under the owned skill and procedure dirs must also be in the Helix tree (stray local files never ship);
hidden files are skipped. Prints sorted paths relative to .claude/. Exit 0 = printed, 1 = refused (missing or
invalid manifest or skill entry, no Helix skill, a Helix skill without SKILL.md or without its eng-qa command, empty
Helix tree listing, no .claude/, an ols-extra-refs.txt entry sharing a path with the selection), 2 = usage error.
"""
import json
import os
import sys

SHARED = ("references/", "docs/", "scripts/", "skills/procedures/")


def fail(msg):
    print(f"select_files: {msg}", file=sys.stderr)
    return 1


def files_under(root, rel_dir):
    base = os.path.join(root, rel_dir)
    out = []
    for d, _dirs, files in os.walk(base):
        for f in files:
            if f.startswith("."):
                continue  # .DS_Store and other hidden files never ship
            out.append(os.path.relpath(os.path.join(d, f), root).replace(os.sep, "/"))
    return out


def select(repo, helix_paths):
    claude = os.path.join(repo, ".claude")
    manifest = os.path.join(repo, "scripts", "import", "manifest.json")
    if not os.path.isfile(manifest):
        raise ValueError(f"no manifest at {manifest}")
    if not os.path.isdir(claude):
        raise ValueError(f"no .claude/ under {repo}")
    try:
        skills = [s for s in json.load(open(manifest, encoding="utf-8"))["skills"] if s.get("source") == "helix"]
    except (ValueError, KeyError, TypeError) as exc:
        raise ValueError(f"manifest unreadable: {exc}") from exc
    if not skills:
        raise ValueError("manifest lists no Helix skill")
    if not helix_paths:
        raise ValueError("Helix tree listing is empty")

    picked = set()
    owned_dirs = []
    try:
        for s in skills:
            name = s["name"]
            if not name or "/" in name:
                raise ValueError(f"bad skill name in manifest: {name!r}")
            if not os.path.isfile(os.path.join(claude, "skills", name, "SKILL.md")):
                raise ValueError(f"Helix skill {name} has no .claude/skills/{name}/SKILL.md")
            for d in (f"skills/{name}/", f"skills/procedures/{name}/"):
                owned_dirs.append(d)
                # owned dirs are checked against the Helix tree too: stray local files never ship
                picked.update(rel for rel in files_under(claude, d) if rel in helix_paths)
            if s.get("eng_qa_command"):
                cmd = f"commands/{s['eng_qa_command']}.md"
                if not os.path.isfile(os.path.join(claude, cmd)):
                    raise ValueError(f"Helix skill {name} has no {cmd}")
                picked.add(cmd)
    except (KeyError, TypeError, AttributeError) as exc:
        raise ValueError(f"manifest skill entry unreadable: {exc!r}") from exc
    for top in ("references", "docs", "scripts", "skills/procedures"):
        for rel in files_under(claude, top):
            if any(rel.startswith(d) for d in owned_dirs):
                continue
            if rel.startswith(SHARED) and rel in helix_paths:
                picked.add(rel)
    # the importer copies ols-qa extra refs over same-named Helix refs: path identity would then lie
    extra = os.path.join(repo, "scripts", "import", "ols-extra-refs.txt")
    if os.path.isfile(extra):
        with open(extra, encoding="utf-8") as fh:
            ols_refs = {f"references/{ln.strip()}" for ln in fh if ln.strip() and not ln.startswith("#")}
        clash = sorted(ols_refs & picked)
        if clash:
            raise ValueError(f"ols-qa extra refs share a path with Helix files, provenance unknown: {clash}")
    return sorted(picked)


def main():
    if len(sys.argv) != 3:
        print(__doc__.strip(), file=sys.stderr)
        return 2
    repo, listing = sys.argv[1], sys.argv[2]
    try:
        with open(listing, encoding="utf-8") as fh:
            helix_paths = {line.strip() for line in fh if line.strip()}
    except OSError as exc:
        return fail(f"cannot read Helix tree listing: {exc}")
    try:
        paths = select(repo, helix_paths)
    except ValueError as exc:
        return fail(str(exc))
    print("\n".join(paths))
    return 0


if __name__ == "__main__":
    sys.exit(main())
