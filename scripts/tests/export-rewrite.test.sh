#!/usr/bin/env bash
# T3 (Spec: pyrite-sync R6-R9): the export rewrites source attribution only, keeps identifiers and the product name,
# and leaves Helix's own wording for the unshipped rows 8/10 alone (skill-sync-simplify R11: no trim rule is left).
set -uo pipefail
. "$(dirname "$0")/lib.sh"
. "$(dirname "$0")/export-lib.sh"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
RW="$ROOT/scripts/export/rewrite_pyrite.py"

D=$(t_tmp)
make_export_root "$D/src" good || { echo "fixture build failed: make_export_root" >&2; exit 2; }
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

# R8 (after skill-sync-simplify R11): this repo carries Helix's own rows 8/10, so the export leaves them byte for byte
t_check "R8: skill-routing.md and menu-text.md (Helix's workspace-only rows) are byte-identical" bash -c "
  cmp -s '$D/src/.claude/references/skill-routing.md' '$X/references/skill-routing.md' \
  && cmp -s '$D/src/.claude/references/menu-text.md' '$X/references/menu-text.md'"
t_check "R8: no trim rule is left in the rules file" bash -c "! grep -q '^trim	' '$ROOT/scripts/export/pyrite-rewrite.tsv'"
# idempotent: a second run changes nothing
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

# a non-UTF-8 file stops the run before anything is written (no half-rewritten tree)
make_export_root "$D/bin" good || { echo "fixture build failed: make_export_root" >&2; exit 2; }; mkdir -p "$D/xb" && cp -R "$D/bin/.claude/." "$D/xb/"
printf '\xff\xfe broken' > "$D/xb/references/zz-broken.md"
cp -R "$D/xb" "$D/xb-before"
t_check "unreadable .md -> exit 3 and no file changed" bash -c "python3 '$RW' '$D/xb' >/dev/null 2>&1; test \$? -eq 3 && diff -r '$D/xb-before' '$D/xb' >/dev/null"

# the real repo: rules change attribution only (identifier counts identical), leave no Helix repo link, idempotent
R=$D/real; mkdir -p "$R" && cp -R "$ROOT/.claude/." "$R/"
_counts() { local p; for p in helix-session-constraints helix-handoff HELIX_ src=helix skills/helix @helix 'Helix router' 'Helix menu'; do printf '%s=%s ' "$p" "$(grep -ro -- "$p" "$1" | wc -l | tr -d ' ')"; done; }
before=$(_counts "$R")
t_check "real .claude/: rewrite exits 0" python3 "$RW" "$R"
t_check "real .claude/: identifier and product-name counts unchanged" bash -c "[ \"\$(. '$(dirname "$0")/lib.sh'; $(declare -f _counts); _counts '$R')\" = '$before' ]"
t_check "real .claude/: no Helix blob link left" bash -c "! grep -rq 'github.com/Thitic9203/helix/blob/' '$R'"
cp -R "$R" "$D/real-once"; python3 "$RW" "$R" >/dev/null
t_check "real .claude/: second run changes nothing" diff -r "$D/real-once" "$R"

t_finish
