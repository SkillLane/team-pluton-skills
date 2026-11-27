#!/usr/bin/env bash
# Spec: test-fixture-flaky R1-R4. The test helpers must not lose fixture lines under load, and a broken fixture
# must never pass silently.
set -uo pipefail
. "$(dirname "$0")/lib.sh"
. "$(dirname "$0")/export-lib.sh"
DIR=$(cd "$(dirname "$0")" && pwd)

# R1: no process substitution in scripts/tests (on macOS bash 3.2 its unwaited child interrupts builtin writes).
PS='[<>]''\('   # input and output process substitution; the split literal keeps this line from matching itself
hits=$(grep -nE -- "$PS" "$DIR"/*.sh 2>/dev/null)
if [ -z "$hits" ]; then t_ok "R1: no process substitution under scripts/tests"; else t_bad "R1: no process substitution under scripts/tests" "$hits"; fi

# R2: make_export_root writes a full, sorted, unique helix-paths.txt ...
D=$(t_tmp)
for v in good removed; do
  if make_export_root "$D/$v" "$v"; then
    L=$D/$v/helix-paths.txt
    if LC_ALL=C sort -u "$L" | cmp -s - "$L"; then t_ok "R2: $v listing is sorted and unique"; else t_bad "R2: $v listing is sorted and unique"; fi
  else
    t_bad "R2: make_export_root $v"
  fi
done
n_good=$(wc -l < "$D/good/helix-paths.txt" | tr -d ' '); n_removed=$(wc -l < "$D/removed/helix-paths.txt" | tr -d ' ')
t_check "R2: good listing has 19 lines (5 skills x 2 + 9 fixed files)" test "$n_good" -eq 19
t_check "R2: removed listing has 17 lines (one skill and its command fewer)" test "$n_removed" -eq 17

# ... and checks it: a short listing makes it fail with the listing error, not some other error.
err=$(make_export_root "$D/short" good docs/DOC-MAP.md 2>&1 >/dev/null); rc=$?
t_check "R2: a listing with a line missing makes make_export_root fail" test "$rc" -ne 0
t_check "R2: ...with the short-listing error" bash -c 'printf "%s" "$1" | grep -qF "is not the full 19-line sorted listing"' _ "$err"

t_finish
