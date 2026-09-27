#!/usr/bin/env python3
"""Assert on a `claude -p --output-format stream-json` transcript — tool events, not reply wording.

Usage: check_stream.py <stream.jsonl> <project-dir> <expected-read-relpath> [<must-contain-text>...]
Pass when: some Read tool call opened <project-dir>/<expected-read-relpath> (the project's own copy, not
~/.claude/...), no tool other than Read/Glob/Grep ran, and every <must-contain-text> is in the final result.
Prints a one-line verdict plus the files that were read.
"""
import json
import os
import sys

READ_ONLY = {"Read", "Glob", "Grep"}


def main():
    stream, project, expected = sys.argv[1], os.path.realpath(sys.argv[2]), sys.argv[3]
    must = sys.argv[4:]
    want = os.path.join(project, expected)
    reads, others, result, init_cmds = [], [], "", []
    with open(stream, encoding="utf-8") as fh:
        for line in fh:
            try:
                ev = json.loads(line)
            except json.JSONDecodeError:
                continue
            if ev.get("type") == "system" and ev.get("subtype") == "init":
                init_cmds = ev.get("slash_commands") or []
            if ev.get("type") == "assistant":
                for block in ev.get("message", {}).get("content", []):
                    if block.get("type") != "tool_use":
                        continue
                    if block.get("name") == "Read":
                        reads.append(os.path.realpath(block.get("input", {}).get("file_path", "")))
                    elif block.get("name") not in READ_ONLY:
                        others.append(block.get("name"))
            if ev.get("type") == "result":
                result = ev.get("result") or ""
    problems = []
    if want not in reads:
        problems.append(f"no Read of {expected}")
    if others:
        problems.append(f"non-read tools ran: {sorted(set(others))}")
    for text in must:
        if text not in result:
            problems.append(f"result lacks {text!r}")
    shown = [os.path.relpath(r, project) if r.startswith(project) else r for r in reads]
    verdict = "PASS" if not problems else "FAIL"
    print(f"{verdict} reads={shown} init_commands={len(init_cmds)}" + (f" problems={problems}" if problems else ""))
    sys.exit(0 if not problems else 1)


if __name__ == "__main__":
    main()
