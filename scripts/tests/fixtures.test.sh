#!/usr/bin/env bash
# T1 (Spec: helix-sync, all rules): the fixture upstreams build, differ the way the variants promise, and the
# current import runs end to end on the good one. Later task tests build on these fixtures.
set -uo pipefail
. "$(dirname "$0")/lib.sh"

D=$(t_tmp)
build_upstreams "$D/good" > "$D/.upstreams" || { echo "fixture build failed: build_upstreams" >&2; exit 2; }
read -r H M < "$D/.upstreams"
build_upstreams "$D/broken" broken > "$D/.upstreams" || { echo "fixture build failed: build_upstreams" >&2; exit 2; }
read -r HB _ < "$D/.upstreams"
build_upstreams "$D/removed" removed > "$D/.upstreams" || { echo "fixture build failed: build_upstreams" >&2; exit 2; }
read -r HR _ < "$D/.upstreams"

t_check "good helix: release layout present" bash -c "
  cd '$D/good/helix' && test -f skills/helix/SKILL.md && test -f skills/procedures/tc-fe-prep-workflow/WORKFLOW.md \
  && test -f commands/helix-check.md && test -f commands/helix-release.md && test -f references/menu-text.md"
t_check "good helix: pinned sha resolves with git archive" bash -c "git -C '$D/good/helix' archive $H | tar -t | grep -q 'skills/procedures/README.md'"
t_check "broken helix: references/ moved away" bash -c "cd '$D/broken/helix' && test ! -d references && test -f docs/references/menu-text.md"
t_check "removed helix: tc-review skill and command gone" bash -c "cd '$D/removed/helix' && test ! -d skills/tc-review-workflow && test ! -f commands/tc-review.md && test -d skills/tc-fe-prep-workflow"
t_check "no ols-qa fixture is built (skill-sync-simplify R11)" test ! -e "$D/good/ols-qa"
t_check "manual-maker has 3 skills and 2 agents" bash -c "cd '$D/good/manual-maker' && test -f skills/screen-record/SKILL.md && test -f agents/manual-section-writer.md"

# baseline: the current import runs on the good fixture in a throwaway root
R=$(t_tmp)/root
make_root "$R" "$H" "$M"
export HELIX_REPO=$D/good/helix MANUAL_MAKER_REPO=$D/good/manual-maker
t_check "import runs on the good fixture (exit 0)" run_import "$R" "$H" "$M"
t_check "import wrote imported skills and kept the hand-written one" bash -c "
  cd '$R/.claude' && grep -q HELIX-COPY skills/tc-fe-prep-workflow/SKILL.md && test ! -e skills/smoke-test-workflow \
  && test -f skills/manual-maker/SKILL.md && test -f commands/eng-qa-tc-fe-prep.md && grep -q 'hand-written' skills/eng-coding/SKILL.md"

t_finish
