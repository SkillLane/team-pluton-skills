#!/usr/bin/env bash
# tc-pyr: the TC draft linter passes a clean draft, fails every bad one, and exits 2 on malformed input.
set -uo pipefail
. "$(dirname "$0")/lib.sh"

CHECK=$REPO_ROOT/.claude/skills/tc-pyr/scripts/check_tc.py
W=$(t_tmp)
t_check "check_tc.py --selftest" python3 -I "$CHECK" --selftest
echo '[{"id": "TC-01", "steps": ["1. a"]}]' > "$W/list.json"
python3 -I "$CHECK" PYR-1 "$W/list.json" >/dev/null 2>&1; code=$?
t_check "steps given as a list exit 2 (bad input, no traceback)" test "$code" -eq 2

t_finish
