#!/usr/bin/env bash
# Run every scripts/tests/*.test.sh (each is a standalone bash script that exits non-zero on any failure).
# Usage: scripts/tests/run.sh [name-filter]      Needs only bash, git, python3 (stdlib), tar. No network, no secrets.
# Exit 0 only when at least one test file ran and every file passed (zero tests = failure, so a broken
# glob or a wiped directory cannot pass silently).
set -uo pipefail
DIR=$(cd "$(dirname "$0")" && pwd)
filter=${1:-}
files=0 failed=0
for f in "$DIR"/*.test.sh; do
  [ -e "$f" ] || continue
  case $(basename "$f") in *"$filter"*) ;; *) continue ;; esac
  files=$((files+1))
  echo "== $(basename "$f")"
  bash "$f" || { failed=$((failed+1)); echo "== FAILED: $(basename "$f")"; }
done
if [ "$files" -eq 0 ]; then echo "error: no test files found in $DIR" >&2; exit 1; fi
echo "test files: $files, failed: $failed"
[ "$failed" -eq 0 ]
