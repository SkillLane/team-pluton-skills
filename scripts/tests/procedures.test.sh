#!/usr/bin/env bash
# T4 (Spec: helix-sync R9, R4): procedure links stay relative and resolve inside the repo (vendored, never
# rewired to GitHub), and check-procedures.py fails on a planted rewire or a missing WORKFLOW.md.
set -uo pipefail
. "$(dirname "$0")/lib.sh"

D=$(t_tmp)
build_upstreams "$D/good" > "$D/.upstreams" || { echo "fixture build failed: build_upstreams" >&2; exit 2; }
read -r H M < "$D/.upstreams"
export HELIX_REPO=$D/good/helix MANUAL_MAKER_REPO=$D/good/manual-maker
R=$(t_tmp)/root; make_root "$R" "$H" "$M"
run_import "$R" "$H" "$M" >"$D/i.out" 2>&1
t_check "import succeeds" test $? -eq 0
C=$R/.claude
CHECK=$REPO_ROOT/scripts/check-procedures.py

t_check "R9: link to a procedures file outside the skill's dir is vendored" bash -c "
  test -f '$C/skills/procedures/README.md' && grep -q '(../procedures/README.md)' '$C/skills/tc-fe-prep-workflow/SKILL.md'"
t_check "R9: no imported file links a procedure on GitHub" bash -c "! grep -rE 'github.com/Thitic9203/[a-z-]+/blob/[^) ]*(procedures|WORKFLOW)' '$C'"
t_check "check-procedures passes on the clean import" python3 "$CHECK" "$C"

# plant a rewire
cp -R "$C" "$D/rewired"
echo '[x](https://github.com/Thitic9203/helix/blob/abc123/skills/procedures/tc-fe-prep-workflow/WORKFLOW.md)' >> "$D/rewired/skills/tc-fe-prep-workflow/SKILL.md"
t_check "check-procedures fails on a planted GitHub-rewired procedure link" bash -c "! python3 '$CHECK' '$D/rewired' >'$D/p1.out' 2>&1 && grep -q 'rewired' '$D/p1.out'"
# plant a missing WORKFLOW.md
cp -R "$C" "$D/missing"; rm "$D/missing/skills/procedures/create-bug-workflow/WORKFLOW.md"
t_check "check-procedures fails when a procedure dir has no WORKFLOW.md" bash -c "! python3 '$CHECK' '$D/missing' >'$D/p2.out' 2>&1 && grep -q 'create-bug-workflow' '$D/p2.out'"
# plant a stub whose procedure link points at a missing file
cp -R "$C" "$D/dangling"; rm -rf "$D/dangling/skills/procedures/retest-bug-workflow"
t_check "check-procedures fails when a SKILL.md procedure link resolves to nothing" bash -c "! python3 '$CHECK' '$D/dangling' >'$D/p3.out' 2>&1 && grep -q 'retest-bug-workflow' '$D/p3.out'"

t_finish
