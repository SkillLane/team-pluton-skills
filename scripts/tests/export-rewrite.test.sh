#!/usr/bin/env bash
# T3 (Spec: pyrite-sync R6-R9): the export rewrites source attribution only, keeps identifiers and the product name,
# restores Helix's own wording for the unshipped rows 8/10, and turns links to unshipped files into plain text.
set -uo pipefail
. "$(dirname "$0")/lib.sh"
. "$(dirname "$0")/export-lib.sh"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
RW="$ROOT/scripts/export/rewrite_pyrite.py"

D=$(t_tmp)
make_export_root "$D/src" good
X=$D/tree
mkdir -p "$X" && cp -R "$D/src/.claude/." "$X/"
_rw() { python3 "$RW" "$1"; }
t_check "rewrite exits 0 on the good tree" _rw "$X"

# R6: attribution rewritten
t_check "R6: Helix blob URL becomes the team-pluton-skills link" bash -c "
  grep -qF '(https://github.com/SkillLane/team-pluton-skills)' '$X/docs/DOC-MAP.md' && ! grep -q 'Thitic9203' '$X/docs/DOC-MAP.md'"
t_check "R6: 'copied from the Helix repo' names team-pluton-skills" grep -qF 'copied from the team-pluton-skills repo' "$X/references/agent-entry.md"

# R7: identifiers and product name kept, byte for byte
t_check "R7: identifiers untouched" bash -c "
  grep -qF '[helix-session-constraints.md](../references/helix-session-constraints.md)' '$X/docs/DOC-MAP.md' \
  && grep -qF 'The Helix router lives in \`skills/helix/\`. Set HELIX_PROACTIVE=0 to stop suggestions; ask @helix for the menu.' '$X/skills/helix/SKILL.md' \
  && grep -qF 'src=helix via=helix-menu' '$X/skills/procedures/tc-fe-prep-workflow/WORKFLOW.md' \
  && grep -qF 'Start with the Helix menu' '$X/references/agent-entry.md' && grep -qF '# Helix menu text' '$X/references/menu-text.md'"
t_check "R7: files with no attribution are byte-identical" bash -c "
  cmp -s '$D/src/.claude/skills/helix/SKILL.md' '$X/skills/helix/SKILL.md' \
  && cmp -s '$D/src/.claude/references/helix-session-constraints.md' '$X/references/helix-session-constraints.md'"

# R8: Helix's own wording for rows 8 and 10; links to unshipped files become plain text
t_check "R8: routing sentence back to Helix's text" bash -c "
  grep -qF 'Rows 8 and 10 are not shipped in helix: outside the ols-qa workspace, say so and offer only the fallback named on that row.' '$X/references/skill-routing.md' \
  && ! grep -qF 'shipped in this pack' '$X/references/skill-routing.md'"
t_check "R8: row 8 marked ols-qa only with Helix's fallback" grep -qF '| 8 | Content Takedown | `content-takedown-workflow` (ols-qa workspace only) | `/eng-qa-content-takedown` | Hide a set of published content from public view. Fallback outside ols-qa: none — no shipped workflow hides content; ask what the user needs. |' "$X/references/skill-routing.md"
t_check "R8: row 10 marked ols-qa only with Helix's fallback" grep -qF '| 10 | Smoke Test | `smoke-test-workflow` (ols-qa workspace only) | `/eng-qa-smoke-test` | Smoke test a deployed build on a named environment. Fallback outside ols-qa: offer 4 (`testing-ticket-workflow`), which tests one ticket, not a whole build. |' "$X/references/skill-routing.md"
t_check "R8: menu rows 8 and 10 marked ols-qa only" bash -c "
  grep -qxF '8. **Content Takedown** (ols-qa workspace only)' '$X/references/menu-text.md' && grep -qxF '10. **Smoke Test** (ols-qa workspace only)' '$X/references/menu-text.md'"
t_check "R8: link to ols-project-guide.md becomes plain text" bash -c "
  grep -qxF 'Project recipe: ols-project-guide.md' '$X/skills/test-data-prep-workflow/SKILL.md' && ! grep -q 'ols-project-guide.md)' '$X/skills/test-data-prep-workflow/SKILL.md'"

# idempotent: a second run changes nothing (no double "(ols-qa workspace only)", no double fallback)
cp -R "$X" "$D/once"
_rw "$X" >/dev/null
t_check "second run changes nothing" diff -r "$D/once" "$X"

# R9: the rules live in this repo; Pyrite gets no rule file
t_check "R9: rules file is in scripts/export/ and is not part of the tree" bash -c "test -f '$ROOT/scripts/export/pyrite-rewrite.tsv' && test ! -e '$X/pyrite-rewrite.tsv'"
t_check "rules file: every line is kind<TAB>pattern<TAB>replacement with kind attr|trim" python3 -c "
import sys
for n, line in enumerate(open('$ROOT/scripts/export/pyrite-rewrite.tsv', encoding='utf-8'), 1):
    line = line.rstrip('\n')
    if not line or line.startswith('#'): continue
    p = line.split('\t')
    if len(p) != 3 or p[0] not in ('attr', 'trim'): sys.exit(f'line {n}: {line!r}')"
t_check "bad rule file -> exit 1" bash -c "printf 'attr\tonly-two-columns\n' > '$D/bad.tsv'; python3 '$RW' --rules '$D/bad.tsv' '$X' >/dev/null 2>&1; test \$? -eq 1"
t_check "missing tree -> exit 2" bash -c "python3 '$RW' '$D/nope' >/dev/null 2>&1; test \$? -eq 2"

t_finish
