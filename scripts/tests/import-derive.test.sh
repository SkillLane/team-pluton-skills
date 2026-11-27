#!/usr/bin/env bash
# T3 (Spec: helix-sync R4-R8; skill-sync-simplify R11): procedures are copied, Helix skills/commands are derived
# from the release, maintainer commands are excluded, ols-qa is not an upstream any more (no extract, no OLS skill,
# command or reference; files a previous import took from it are removed), a Helix-only run reuses the manual-maker
# pin, and the qa pack list is generated from the derived set.
set -uo pipefail
. "$(dirname "$0")/lib.sh"

D=$(t_tmp)
build_upstreams "$D/good" > "$D/.upstreams" || { echo "fixture build failed: build_upstreams" >&2; exit 2; }
read -r H M < "$D/.upstreams"
build_upstreams "$D/removed" removed > "$D/.upstreams" || { echo "fixture build failed: build_upstreams" >&2; exit 2; }
read -r HR _ < "$D/.upstreams"
# R11: an ols-qa location that does not exist must not matter, since the import never reads ols-qa
export OLS_QA_REPO=$D/no-such-ols-qa MANUAL_MAKER_REPO=$D/good/manual-maker

R=$(t_tmp)/root; make_root "$R" "$H" "$M"
# files a previous import took from ols-qa (R11: the next import removes them)
for f in skills/smoke-test-workflow/SKILL.md skills/content-takedown-workflow/SKILL.md \
         skills/deprecated/content-takedown-workflow/WORKFLOW.md commands/eng-qa-smoke-test.md \
         commands/eng-qa-content-takedown.md references/ols-project-guide.md; do
  _w "$R/.claude/$f" <<< "OLS-OLD-IMPORT"
done
printf '.claude/skills/smoke-test-workflow/\n.claude/skills/content-takedown-workflow/\n.claude/skills/deprecated/\n.claude/commands/eng-qa-smoke-test.md\n.claude/commands/eng-qa-content-takedown.md\n' >> "$R/scripts/packs/qa.txt"
HELIX_REPO=$D/good/helix run_import "$R" "$H" "$M" >"$D/g.out" 2>&1
t_check "good fixture imports (exit 0) without any ols-qa repo" test $? -eq 0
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
  for e in .claude/skills/helix/ .claude/skills/tc-change-format-workflow/ .claude/skills/procedures/ .claude/commands/eng-qa.md .claude/commands/eng-qa-tc-change-format.md .claude/references/; do grep -qxF \"\$e\" \$q || { echo missing \$e; exit 1; }; done
  ! grep -q 'helix-check\|helix-release' \$q"

# R11: nothing from ols-qa; a previous import's OLS files are gone; the pack and the importer follow
t_check "R11: no OLS skill, procedure, command or reference after the import" bash -c "
  cd '$C' && test ! -e skills/smoke-test-workflow && test ! -e skills/content-takedown-workflow && test ! -e skills/deprecated \\
  && test ! -e commands/eng-qa-smoke-test.md && test ! -e commands/eng-qa-content-takedown.md && test ! -e references/ols-project-guide.md \\
  && ! grep -rq 'OLS-OLD-IMPORT' ."
t_check "R11: qa pack lists no smoke-test, content-takedown or skills/deprecated path" bash -c "! grep -qE 'smoke-test|content-takedown|skills/deprecated' '$R/scripts/packs/qa.txt'"
t_check "R11: test-data-prep and review-result skills and commands come from Helix" bash -c "
  cd '$C' && for s in test-data-prep review-result; do grep -q HELIX-COPY skills/\$s-workflow/SKILL.md && grep -q HELIX-CMD commands/eng-qa-\$s.md || exit 1; done"
t_check "R11: the importer and its tooling no longer name ols-qa" bash -c "
  ! grep -niE 'ols[-_]?qa|OLS_' '$REPO_ROOT/scripts/import/import-upstream.sh' && test ! -e '$REPO_ROOT/scripts/import/ols-extra-refs.txt'"
t_check "hand-written skill untouched" grep -q hand-written "$C/skills/eng-coding/SKILL.md"

# removed skill (edge case): the derived list drops it, and so do its old files
R2=$(t_tmp)/root; make_root "$R2" "$HR" "$M"
mkdir -p "$R2/.claude/skills/tc-review-workflow"; echo OLD > "$R2/.claude/skills/tc-review-workflow/SKILL.md"; echo OLD > "$R2/.claude/commands/eng-qa-tc-review.md"
printf '.claude/skills/tc-review-workflow/\n.claude/commands/eng-qa-tc-review.md\n' >> "$R2/scripts/packs/qa.txt"
HELIX_REPO=$D/removed/helix run_import "$R2" "$HR" "$M" >"$D/r.out" 2>&1; code=$?
t_check "removed skill: import succeeds, skill+command gone from .claude, pack follows" bash -c "
  [ $code -eq 0 ] && test ! -e '$R2/.claude/skills/tc-review-workflow' && test ! -e '$R2/.claude/commands/eng-qa-tc-review.md' && test -f '$R2/.claude/skills/tc-fe-prep-workflow/SKILL.md' && ! grep -q tc-review '$R2/scripts/packs/qa.txt'"

# R8: Helix-only run reuses the recorded manual-maker pin even when that repo moved on
git -C "$D/good/manual-maker" -c user.name=t -c user.email=t@t -c commit.gpgsign=false commit -q --allow-empty -m later
echo MM-MOVED-ON > "$D/good/manual-maker/skills/screen-record/SKILL.md"
git -C "$D/good/manual-maker" add -A; git -C "$D/good/manual-maker" -c user.name=t -c user.email=t@t -c commit.gpgsign=false commit -q -m moved
R3=$(t_tmp)/root; make_root "$R3" "$H" "$M"
HELIX_REPO=$D/good/helix run_import "$R3" "$H" >"$D/h.out" 2>&1; code=$?
t_check "R8: one-arg (Helix-only) run succeeds" test "$code" -eq 0
t_check "R8: manual-maker content is the pinned one, not the moved-on HEAD" bash -c "grep -q 'fixture manual-maker skill screen-record' '$R3/.claude/skills/screen-record/SKILL.md' && ! grep -q MM-MOVED-ON '$R3/.claude/skills/screen-record/SKILL.md'"
R4=$(t_tmp)/root; make_root "$R4" "$H" "$M"; : > "$R4/docs/skill-sources.md"
b4=$(tree_hash "$R4/.claude")
HELIX_REPO=$D/good/helix run_import "$R4" "$H" >"$D/n.out" 2>&1; code=$?
t_check "R8: no recorded pin -> non-zero, .claude/ untouched" bash -c "[ $code -ne 0 ] && [ '$(tree_hash "$R4/.claude")' = '$b4' ]"
t_check "usage: two-SHA form (helix + manual-maker) works" bash -c "HELIX_REPO='$D/good/helix' bash '$R3/scripts/import/import-upstream.sh' '$H' '$M' >/dev/null 2>&1"
t_check "usage: three args (the old ols-qa form) is rejected (exit 2)" bash -c "HELIX_REPO='$D/good/helix' bash '$R3/scripts/import/import-upstream.sh' '$H' '$M' '$M' >/dev/null 2>&1; [ \$? -eq 2 ]"

t_finish
