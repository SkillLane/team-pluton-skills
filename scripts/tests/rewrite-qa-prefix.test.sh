#!/usr/bin/env bash
# Helix (v1.5.216+) names `manual-maker:screen-record` inside QA files. The import must strip that plugin prefix in
# QA files too, as it already does in manual files, or validate-skills fails the sync ("plugin prefix ... left after
# import") and the Helix sync PR never merges. Spec: helix-sync R6, R15.
set -uo pipefail
. "$(dirname "$0")/lib.sh"
RW="$REPO_ROOT/scripts/import/rewrite.py"
D=$(t_tmp)
printf 'driven only through the `manual-maker:screen-record` skill; also manual-maker:confluence-docs.\nKeep ~/.claude/plugins/cache/x/manual-maker/1/skills paths.\n' > "$D/qa.md"
cp "$D/qa.md" "$D/manual.md"
t_check "qa scope: rewrite exits 0" python3 "$RW" qa "$D/qa.md"
t_check "qa scope: manual-maker:screen-record -> screen-record" grep -qF 'through the `screen-record` skill' "$D/qa.md"
t_check "qa scope: no plugin prefix left" bash -c "! grep -q 'manual-maker:' '$D/qa.md'"
t_check "qa scope: plugin cache paths untouched" grep -qF 'plugins/cache/x/manual-maker/1/skills' "$D/qa.md"
t_check "manual scope still strips the prefix" bash -c "python3 '$RW' manual '$D/manual.md' >/dev/null && ! grep -q 'manual-maker:' '$D/manual.md'"
t_finish
