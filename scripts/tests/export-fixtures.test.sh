#!/usr/bin/env bash
# T1 (Spec: pyrite-sync, all rules): the export fixtures build, and each variant carries exactly the defect it
# promises. Later task tests (T2-T5) run the export against these trees.
set -uo pipefail
. "$(dirname "$0")/lib.sh"
. "$(dirname "$0")/export-lib.sh"

D=$(t_tmp)
for v in good leak broken-link no-frontmatter removed; do
  make_export_root "$D/$v" "$v" || t_bad "make_export_root $v exits 0"
done
G=$D/good/.claude

# good: the shape the real repo has today
t_check "good: manifest lists Helix and ols-qa skills" python3 -c "
import json,sys; m=json.load(open('$D/good/scripts/import/manifest.json'))
src={s['name']:s['source'] for s in m['skills']}
sys.exit(0 if src.get('helix')=='helix' and src.get('tc-fe-prep-workflow')=='helix' and src.get('smoke-test-workflow')=='ols-qa' else 1)"
t_check "good: every manifest skill has a SKILL.md" python3 -c "
import json,os,sys; m=json.load(open('$D/good/scripts/import/manifest.json'))
missing=[s['name'] for s in m['skills'] if not os.path.isfile('$G/skills/'+s['name']+'/SKILL.md')]
print(missing); sys.exit(1 if missing else 0)"
t_check "good: Helix procedure and commands present" bash -c "
  test -f '$G/skills/procedures/tc-fe-prep-workflow/WORKFLOW.md' && test -f '$G/commands/eng-qa.md' \
  && test -f '$G/commands/eng-qa-tc-fe-prep.md' && test -f '$G/commands/eng-qa-smoke-test.md'"
t_check "good: has attribution the export must rewrite (Helix blob URL + prose)" bash -c "
  grep -q 'https://github.com/Thitic9203/helix/blob/' '$G/docs/DOC-MAP.md' && grep -q 'from the Helix repo' '$G/references/agent-entry.md'"
t_check "good: has functional identifiers the export must keep" bash -c "
  grep -q 'helix-session-constraints.md' '$G/skills/tc-fe-prep-workflow/SKILL.md' && test -f '$G/references/helix-session-constraints.md' \
  && grep -q 'HELIX_PROACTIVE' '$G/skills/helix/SKILL.md'"
t_check "good: routing names the unshipped ols-qa rows 8 and 10" bash -c "
  grep -q 'Content Takedown' '$G/references/skill-routing.md' && grep -q 'Smoke Test' '$G/references/skill-routing.md'"
t_check "good: a Helix file links to the ols-qa guide" grep -q '(../../references/ols-project-guide.md)' "$G/skills/test-data-prep-workflow/SKILL.md"
t_check "good: ols-qa files present (must not be exported)" bash -c "
  test -f '$G/skills/smoke-test-workflow/SKILL.md' && test -f '$G/references/ols-project-guide.md'"
t_check "good: every relative link resolves" python3 "$(dirname "$0")/export-lib-links.py" "$G"

# each defect variant differs from good in one way only
t_check "leak: bare Thitic9203/helix mention added (no URL, not prose the rules know)" grep -q '^Upstream: Thitic9203/helix$' "$D/leak/.claude/references/menu-text.md"
t_check "leak: good has no such line" bash -c "! grep -q '^Upstream: Thitic9203/helix$' '$G/references/menu-text.md'"
t_check "broken-link: a link to a missing file" bash -c "! python3 '$(dirname "$0")/export-lib-links.py' '$D/broken-link/.claude'"
t_check "no-frontmatter: catch-ai SKILL.md has no frontmatter" bash -c "! head -1 '$D/no-frontmatter/.claude/skills/catch-ai-workflow/SKILL.md' | grep -q '^---$'"
t_check "removed: tc-review-workflow gone from manifest and tree" bash -c "
  ! grep -q 'tc-review-workflow' '$D/removed/scripts/import/manifest.json' && test ! -e '$D/removed/.claude/skills/tc-review-workflow' \
  && test ! -e '$D/removed/.claude/commands/eng-qa-tc-review.md'"
t_check "removed: good still has tc-review-workflow" test -f "$G/skills/tc-review-workflow/SKILL.md"

t_finish
