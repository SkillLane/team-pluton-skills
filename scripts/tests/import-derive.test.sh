#!/usr/bin/env bash
# T3 (Spec: helix-sync R4-R8): procedures are copied, Helix skills/commands are derived from the release,
# maintainer commands are excluded, Helix wins the overlap with ols-qa, a Helix-only run reuses the other pins,
# and the qa pack list is generated from the derived set.
set -uo pipefail
. "$(dirname "$0")/lib.sh"

D=$(t_tmp)
read -r H O M < <(build_upstreams "$D/good")
read -r HR _ _ < <(build_upstreams "$D/removed" removed)
export OLS_QA_REPO=$D/good/ols-qa MANUAL_MAKER_REPO=$D/good/manual-maker

R=$(t_tmp)/root; make_root "$R" "$H" "$O" "$M"
HELIX_REPO=$D/good/helix run_import "$R" "$H" "$O" "$M" >"$D/g.out" 2>&1
t_check "good fixture imports (exit 0)" test $? -eq 0
C=$R/.claude

# R4: procedures copied for every Helix skill that has one
t_check "R4: every procedure dir copied with its WORKFLOW.md and phase files" bash -c "
  for s in $HELIX_WITH_PROC; do test -f '$C/skills/procedures/'\$s/WORKFLOW.md && test -f '$C/skills/procedures/'\$s/phase-a.md || { echo missing \$s; exit 1; }; done"
t_check "R4: no SKILL.md under skills/procedures (no duplicate skill)" bash -c "! find '$C/skills/procedures' -name SKILL.md | grep -q ."
t_check "R4: SKILL.md procedure link still resolves inside the repo" bash -c "cd '$C/skills/tc-fe-prep-workflow' && grep -q '(../procedures/tc-fe-prep-workflow/WORKFLOW.md)' SKILL.md && test -f ../procedures/tc-fe-prep-workflow/WORKFLOW.md"

# R5: derived list = dirs skills/*-workflow + helix; includes the skill that is not in the old hand list
t_check "R5: new skill tc-change-format-workflow imported" test -f "$C/skills/tc-change-format-workflow/SKILL.md"
t_check "R5: in-progress skills are not imported" test ! -e "$C/skills/in-progress" -a ! -e "$C/skills/draft-thing"
t_check "R5: maintainer commands excluded" bash -c "cd '$C/commands' && test ! -e eng-qa-helix-check.md && test ! -e helix-check.md && test ! -e helix-release.md && test ! -e eng-qa-helix-release.md"

# R6: command names
t_check "R6: helix -> eng-qa, <name> -> eng-qa-<name> (incl. new command)" bash -c "
  cd '$C/commands' && grep -q HELIX-CMD eng-qa.md && grep -q HELIX-CMD eng-qa-tc-change-format.md && grep -q HELIX-CMD eng-qa-tc-fe-prep.md && test ! -e tc-change-format.md"
t_check "R6: qa pack lists derived skills, procedures and commands" bash -c "
  q='$R/scripts/packs/qa.txt'
  for e in .claude/skills/helix/ .claude/skills/tc-change-format-workflow/ .claude/skills/procedures/ .claude/commands/eng-qa.md .claude/commands/eng-qa-tc-change-format.md .claude/skills/smoke-test-workflow/ .claude/references/; do grep -qxF \"\$e\" \$q || { echo missing \$e; exit 1; }; done
  ! grep -q 'helix-check\|helix-release' \$q"
t_check "R7: ols-qa procedures (skills/deprecated) still copied and packed" bash -c "test -f '$C/skills/deprecated/content-takedown-workflow/WORKFLOW.md' && grep -qxF .claude/skills/deprecated/ '$R/scripts/packs/qa.txt' && ! test -e '$C/skills/deprecated/test-data-prep-workflow'"

# R7: Helix wins overlaps; OLS-only skills still come from ols-qa
t_check "R7: test-data-prep and review-result skills come from Helix" bash -c "
  cd '$C/skills' && for s in test-data-prep-workflow review-result-workflow; do grep -q HELIX-COPY \$s/SKILL.md && ! grep -q OLS-COPY \$s/SKILL.md || exit 1; done"
t_check "R7: overlap commands come from Helix" bash -c "cd '$C/commands' && grep -q HELIX-CMD eng-qa-test-data-prep.md && grep -q HELIX-CMD eng-qa-review-result.md && ! grep -q OLS-CMD eng-qa-test-data-prep.md"
t_check "R7: OLS-only skills and commands still imported" bash -c "
  cd '$C' && grep -q OLS-COPY skills/smoke-test-workflow/SKILL.md && grep -q OLS-COPY skills/content-takedown-workflow/SKILL.md && grep -q OLS-CMD commands/eng-qa-smoke-test.md && grep -q OLS-CMD commands/eng-qa-content-takedown.md"
t_check "R7: hand-written skill untouched" grep -q hand-written "$C/skills/eng-coding/SKILL.md"

# removed skill (edge case): the derived list drops it, and so do its old files
R2=$(t_tmp)/root; make_root "$R2" "$HR" "$O" "$M"
mkdir -p "$R2/.claude/skills/tc-review-workflow"; echo OLD > "$R2/.claude/skills/tc-review-workflow/SKILL.md"; echo OLD > "$R2/.claude/commands/eng-qa-tc-review.md"
printf '.claude/skills/tc-review-workflow/\n.claude/commands/eng-qa-tc-review.md\n' >> "$R2/scripts/packs/qa.txt"
HELIX_REPO=$D/removed/helix run_import "$R2" "$HR" "$O" "$M" >"$D/r.out" 2>&1; code=$?
t_check "removed skill: import succeeds, skill+command gone from .claude, pack follows" bash -c "
  [ $code -eq 0 ] && test ! -e '$R2/.claude/skills/tc-review-workflow' && test ! -e '$R2/.claude/commands/eng-qa-tc-review.md' && test -f '$R2/.claude/skills/tc-fe-prep-workflow/SKILL.md' && ! grep -q tc-review '$R2/scripts/packs/qa.txt'"

# R8: Helix-only run reuses the recorded ols-qa and manual-maker pins even when those repos moved on
git -C "$D/good/ols-qa" -c user.name=t -c user.email=t@t -c commit.gpgsign=false commit -q --allow-empty -m later
echo OLS-MOVED-ON > "$D/good/ols-qa/skills/smoke-test-workflow/SKILL.md"
git -C "$D/good/ols-qa" add -A; git -C "$D/good/ols-qa" -c user.name=t -c user.email=t@t -c commit.gpgsign=false commit -q -m moved
R3=$(t_tmp)/root; make_root "$R3" "$H" "$O" "$M"
HELIX_REPO=$D/good/helix run_import "$R3" "$H" >"$D/h.out" 2>&1; code=$?
t_check "R8: one-arg (Helix-only) run succeeds" test "$code" -eq 0
t_check "R8: OLS content is the pinned one, not the moved-on HEAD" bash -c "grep -q OLS-COPY '$R3/.claude/skills/smoke-test-workflow/SKILL.md' && ! grep -q OLS-MOVED-ON '$R3/.claude/skills/smoke-test-workflow/SKILL.md' && test -f '$R3/.claude/skills/manual-maker/SKILL.md'"
R4=$(t_tmp)/root; make_root "$R4" "$H" "$O" "$M"; : > "$R4/docs/skill-sources.md"
b4=$(tree_hash "$R4/.claude")
HELIX_REPO=$D/good/helix run_import "$R4" "$H" >"$D/n.out" 2>&1; code=$?
t_check "R8: no recorded pin -> non-zero, .claude/ untouched" bash -c "[ $code -ne 0 ] && [ '$(tree_hash "$R4/.claude")' = '$b4' ]"
t_check "usage: two args is rejected (exit 2)" bash -c "HELIX_REPO='$D/good/helix' bash '$R3/scripts/import/import-upstream.sh' '$H' '$O' >/dev/null 2>&1; [ \$? -eq 2 ]"

t_finish
