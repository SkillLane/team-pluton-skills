#!/usr/bin/env python3
"""Write scripts/import/manifest.json (helix-sync R11).

Usage: write_manifest.py <out.json> <skills.tsv> <helix-tag> <helix-sha> <ols-qa-sha> <manual-maker-sha>

skills.tsv columns: name, source, pack, command, eng_qa_command ("-" = none). Schema (fixed, other tooling reads it):
{"helix": {"tag", "sha"}, "ols_qa": {"sha"}, "manual_maker": {"sha"},
 "skills": [{"name", "source": "helix|ols-qa|manual-maker", "pack": "qa|manual|pm-eng",
             "command": str|null, "eng_qa_command": str|null}]}
Keys sorted, 2-space indent, skills sorted by name.
"""
import json
import sys


def main():
    if len(sys.argv) != 7:
        sys.exit(__doc__)
    out, tsv, tag, hsha, osha, msha = sys.argv[1:]
    skills = []
    with open(tsv, encoding="utf-8") as fh:
        for line in fh:
            line = line.rstrip("\n")
            if not line:
                continue
            name, source, pack, cmd, eng = line.split("\t")
            skills.append({"name": name, "source": source, "pack": pack,
                           "command": None if cmd == "-" else cmd,
                           "eng_qa_command": None if eng == "-" else eng})
    skills.sort(key=lambda s: s["name"])
    data = {"helix": {"tag": tag, "sha": hsha}, "ols_qa": {"sha": osha}, "manual_maker": {"sha": msha}, "skills": skills}
    with open(out, "w", encoding="utf-8") as fh:
        json.dump(data, fh, indent=2, sort_keys=True)
        fh.write("\n")


if __name__ == "__main__":
    main()
