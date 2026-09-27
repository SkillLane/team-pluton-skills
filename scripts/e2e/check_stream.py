#!/usr/bin/env python3
"""Assert on a `claude -p --output-format stream-json` run — tool events and transcripts, not reply wording.

Usage:
  check_stream.py <stream.jsonl> <project-dir> read <expected-relpath> [<must-contain-text>...]
      PASS when a Read opened <project-dir>/<expected-relpath> (relative Read paths resolve against the
      project, as Claude Code does) and every <must-contain-text> is in the final result.
  check_stream.py <stream.jsonl> <project-dir> skill <skill-name>
      PASS when the session transcript shows the slash command expanded the project's own skill
      ("Base directory for this skill: <project-dir>/.claude/skills/<skill-name>"). Used when a command
      name equals a skill name: Claude Code then loads the skill directly, so no Read is expected.
Both modes also fail if any tool other than Read/Glob/Grep ran.
"""
import glob
import json
import os
import re
import sys

READ_ONLY = {"Read", "Glob", "Grep"}


def load(stream, project):
    reads, others, result, session = [], [], "", None
    with open(stream, encoding="utf-8") as fh:
        for line in fh:
            try:
                ev = json.loads(line)
            except json.JSONDecodeError:
                continue
            session = ev.get("session_id") or session
            if ev.get("type") == "assistant":
                for block in ev.get("message", {}).get("content", []):
                    if block.get("type") != "tool_use":
                        continue
                    if block.get("name") == "Read":
                        p = block.get("input", {}).get("file_path", "")
                        reads.append(os.path.realpath(p if os.path.isabs(p) else os.path.join(project, p)))
                    elif block.get("name") not in READ_ONLY:
                        others.append(block.get("name"))
            if ev.get("type") == "result":
                result = ev.get("result") or ""
    return reads, others, result, session


def transcript_for(project, session):
    base = os.path.expanduser("~/.claude/projects")
    slug = re.sub(r"[^A-Za-z0-9]", "-", project)
    hits = glob.glob(os.path.join(base, slug, f"{session}.jsonl")) if session else []
    return hits[0] if hits else None


def main():
    stream, project, mode = sys.argv[1], os.path.realpath(sys.argv[2]), sys.argv[3]
    reads, others, result, session = load(stream, project)
    problems = []
    if others:
        problems.append(f"non-read tools ran: {sorted(set(others))}")
    if mode == "read":
        expected, must = sys.argv[4], sys.argv[5:]
        if os.path.join(project, expected) not in reads:
            problems.append(f"no Read of {expected}")
        for text in must:
            if text not in result:
                problems.append(f"result lacks {text!r}")
        detail = f"reads={[os.path.relpath(r, project) if r.startswith(project) else r for r in reads]}"
    elif mode == "skill":
        skill = sys.argv[4]
        marker = f"Base directory for this skill: {project}/.claude/skills/{skill}"
        path = transcript_for(project, session)
        text = open(path, encoding="utf-8").read() if path else ""
        if not path:
            problems.append(f"no transcript for session {session}")
        elif marker not in text:
            other = re.search(r"Base directory for this skill: ([^\s\"\\]+)", text)
            problems.append(f"skill not expanded from project (got {other.group(1) if other else 'none'})")
        detail = f"expanded={'project .claude/skills/' + skill if not problems else '-'}"
    else:
        sys.exit(__doc__)
    verdict = "PASS" if not problems else "FAIL"
    print(f"{verdict} {detail}" + (f" problems={problems}" if problems else ""))
    sys.exit(0 if not problems else 1)


if __name__ == "__main__":
    main()
