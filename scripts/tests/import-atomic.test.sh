#!/usr/bin/env bash
# T2 (Spec: helix-sync R14): the import builds in a temp dir and swaps into .claude/ only on full success.
# A failure at any step must leave .claude/ byte-identical and exit non-zero.
set -uo pipefail
. "$(dirname "$0")/lib.sh"

D=$(t_tmp)
build_upstreams "$D/good" > "$D/.upstreams" || { echo "fixture build failed: build_upstreams" >&2; exit 2; }
read -r H M < "$D/.upstreams"
build_upstreams "$D/broken" broken > "$D/.upstreams" || { echo "fixture build failed: build_upstreams" >&2; exit 2; }
read -r HB _ < "$D/.upstreams"
export MANUAL_MAKER_REPO=$D/good/manual-maker

# 1. broken layout (references/ moved): the import fails early-ish, after the old code would have deleted files
R=$(t_tmp)/root; make_root "$R" "$HB" "$M"
before=$(tree_hash "$R/.claude"); packs_before=$(tree_hash "$R/scripts/packs")
HELIX_REPO=$D/broken/helix run_import "$R" "$HB" "$M" >"$D/b.out" 2>&1; code=$?
t_check "broken fixture: exit is non-zero" test "$code" -ne 0
t_check "broken fixture: .claude/ is byte-identical" test "$(tree_hash "$R/.claude")" = "$before"
t_check "broken fixture: scripts/packs untouched" test "$(tree_hash "$R/scripts/packs")" = "$packs_before"
t_check "broken fixture: no staging dir left behind" bash -c "! ls -A '$R' | grep -q 'import-stage'"

# 2. a late failure (an overlay that does not apply) after everything else succeeded
R2=$(t_tmp)/root; make_root "$R2" "$H" "$M"
cat > "$R2/scripts/import/overlays/99-bad.patch" <<'P'
--- a/.claude/commands/eng-qa.md
+++ b/.claude/commands/eng-qa.md
@@ -1,2 +1,2 @@
-no such line
+replacement
P
before2=$(tree_hash "$R2/.claude")
HELIX_REPO=$D/good/helix run_import "$R2" "$H" "$M" >"$D/o.out" 2>&1; code2=$?
t_check "late overlay failure: exit is non-zero" test "$code2" -ne 0
t_check "late overlay failure: .claude/ is byte-identical" test "$(tree_hash "$R2/.claude")" = "$before2"

# 3. unknown sha
R3=$(t_tmp)/root; make_root "$R3" "$H" "$M"
before3=$(tree_hash "$R3/.claude")
HELIX_REPO=$D/good/helix run_import "$R3" 0000000000000000000000000000000000000000 "$M" >/dev/null 2>&1; code3=$?
t_check "unknown helix sha: non-zero and .claude/ untouched" bash -c "[ $code3 -ne 0 ] && [ '$(tree_hash "$R3/.claude")' = '$before3' ]"

# 4. success still swaps in
R4=$(t_tmp)/root; make_root "$R4" "$H" "$M"
HELIX_REPO=$D/good/helix run_import "$R4" "$H" "$M" >/dev/null 2>&1; code4=$?
t_check "good fixture: exit 0, imported content swapped in, hand-written skill kept" bash -c "
  [ $code4 -eq 0 ] && grep -q HELIX-COPY '$R4/.claude/skills/tc-fe-prep-workflow/SKILL.md' && grep -q hand-written '$R4/.claude/skills/eng-coding/SKILL.md' && ! ls -A '$R4' | grep -q import-stage"

t_finish
