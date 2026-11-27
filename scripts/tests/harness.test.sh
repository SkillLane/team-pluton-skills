#!/usr/bin/env bash
# Spec: test-fixture-flaky R1-R4. The test helpers must not lose fixture lines under load, and a broken fixture
# must never pass silently.
set -uo pipefail
. "$(dirname "$0")/lib.sh"
. "$(dirname "$0")/export-lib.sh"
DIR=$(cd "$(dirname "$0")" && pwd)

# R1: no process substitution in scripts/tests (on macOS bash 3.2 its unwaited child interrupts builtin writes).
PS='< <''('
hits=$(grep -n -F -- "$PS" "$DIR"/*.sh 2>/dev/null)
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
n_good=$(wc -l < "$D/good/helix-paths.txt"); n_removed=$(wc -l < "$D/removed/helix-paths.txt")
t_check "R2: removed listing has exactly 2 lines fewer than good (one skill + its command)" test $((n_good - n_removed)) -eq 2

# ... and checks it: a short listing makes it return non-zero.
EXPORT_LISTING_DROP=docs/DOC-MAP.md make_export_root "$D/short" good >/dev/null 2>&1
t_check "R2: a listing with a line missing makes make_export_root fail" test $? -ne 0

t_finish
