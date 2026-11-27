#!/usr/bin/env bash
# T5 (Spec: pyrite-sync R10, R11-R13, R15): export-pyrite.sh builds the Pyrite tree in a temp dir, runs the rules and
# the three gates, and only then creates the output dir; any failure leaves no output.
set -uo pipefail
. "$(dirname "$0")/lib.sh"
. "$(dirname "$0")/export-lib.sh"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
EXP="$ROOT/scripts/export/export-pyrite.sh"

D=$(t_tmp)
PY=$D/pyrite; mkdir -p "$PY/references"          # stand-in Pyrite checkout

_root() { # variant -> a git repo in the shape of this repo after an import, with a plugin version
  make_export_root "$D/$1" "$1" || return 1
  _w "$D/$1/.claude-plugin/plugin.json" <<< '{"name": "team-pluton-skills", "version": "9.8.7"}'
  _commit "$D/$1" >/dev/null
}
mkdir -p "$D/tmpdir"
_run() { # variant -> runs the export into $D/out-<variant>; stdout to $D/<variant>.list, stderr to $D/<variant>.err
  TMPDIR=$D/tmpdir bash "$EXP" --repo "$D/$1" --helix-paths "$D/$1/helix-paths.txt" --pyrite-root "$PY" --meta "$D/$1.meta" \
    "$D/out-$1" > "$D/$1.list" 2> "$D/$1.err"
}

for v in good leak broken-link no-frontmatter missing-skill-md; do _root "$v" || { echo "fixture build failed: $v" >&2; exit 2; }; done

# --- good: tree created, rewritten, list and meta written
t_check "good: exit 0" _run good
t_check "good: output tree holds exactly the listed files" bash -c "
  (cd '$D/out-good' && find . -type f | sed 's#^\./##' | LC_ALL=C sort) > '$D/out-good.tree' && diff '$D/out-good.tree' '$D/good.list'"
t_check "good: list = select_files.py on the same input (16 files, no ols-qa)" bash -c "
  [ \"\$(wc -l < '$D/good.list' | tr -d ' ')\" = 16 ] && ! grep -E 'smoke-test|content-takedown|ols-project-guide' '$D/good.list'"
t_check "good: attribution rewritten in the output, source untouched" bash -c "
  ! grep -rq 'Thitic9203' '$D/out-good' && grep -q 'Thitic9203' '$D/good/.claude/docs/DOC-MAP.md'"
t_check "R15: meta records source commit and plugin version" python3 -c "
import json, subprocess, sys
m = json.load(open('$D/good.meta'))
head = subprocess.check_output(['git', '-C', '$D/good', 'rev-parse', 'HEAD'], text=True).strip()
want = {'source_commit': head, 'plugin_version': '9.8.7', 'helix_pin': '0' * 40, 'files': 16}
sys.exit(0 if m == want else f'{m} vs {want}')"

# --- R10: every failure leaves no output dir and names the failing step
_no_out() { local v=$1 want=$2; _run "$v"; local rc=$?; [ "$rc" -eq 1 ] && [ ! -e "$D/out-$v" ] && grep -qF "$want" "$D/$v.err" || { echo "rc=$rc"; cat "$D/$v.err"; return 1; }; }
t_check "R10/R11: leak -> exit 1, no output, check_leak named" _no_out leak "check_leak"
t_check "R10/R12: broken link -> exit 1, no output, check_links named" _no_out broken-link "check_links"
t_check "R10/R13: no frontmatter -> exit 1, no output, check_shape named" _no_out no-frontmatter "check_shape"
t_check "R10: select refuses (Helix skill without SKILL.md) -> exit 1, no output" _no_out missing-skill-md "select_files"
t_check "R10: no work dir left behind by any run (pass or fail)" bash -c "[ -z \"\$(ls -A '$D/tmpdir')\" ] && ! ls -d '$D'/.export-pyrite.* >/dev/null 2>&1"

# --- usage errors never touch the output
mkdir -p "$D/taken" && touch "$D/taken/x"
t_check "output dir that exists and is not empty -> exit 2, untouched" bash -c "
  bash '$EXP' --repo '$D/good' --helix-paths '$D/good/helix-paths.txt' --pyrite-root '$PY' '$D/taken' >/dev/null 2>&1; test \$? -eq 2 && test -f '$D/taken/x'"
t_check "missing --pyrite-root -> exit 2" bash -c "bash '$EXP' --repo '$D/good' --helix-paths '$D/good/helix-paths.txt' '$D/out-x' >/dev/null 2>&1; test \$? -eq 2 && test ! -e '$D/out-x'"
t_check "unknown option -> exit 2" bash -c "bash '$EXP' --nope '$D/out-y' >/dev/null 2>&1; test \$? -eq 2"
for flag in --pyrite-root --repo --helix-paths --meta; do
  t_check "$flag with no value -> exit 2 within 10 s (no hang)" python3 -c "
import subprocess, sys
r = subprocess.run(['bash', '$EXP', '$D/out-z', '$flag'], capture_output=True, timeout=10)
sys.exit(0 if r.returncode == 2 else r.returncode or 9)"
done

# meta must describe committed content: uncommitted changes under .claude/ refuse; plugin.json is required
echo "uncommitted" >> "$D/good/.claude/references/agent-entry.md"
t_check "R15: dirty source checkout with --meta -> exit 1, no output" bash -c "
  TMPDIR='$D/tmpdir' bash '$EXP' --repo '$D/good' --helix-paths '$D/good/helix-paths.txt' --pyrite-root '$PY' --meta '$D/dirty.meta' '$D/out-dirty' >/dev/null 2>'$D/dirty.err'
  test \$? -eq 1 && test ! -e '$D/out-dirty' && test ! -e '$D/dirty.meta' && grep -q 'uncommitted' '$D/dirty.err'"
git -C "$D/good" checkout -q -- .claude
git -C "$D/good" rm -q .claude-plugin/plugin.json && git -C "$D/good" -c user.name=t -c user.email=t@t -c commit.gpgsign=false commit -qm noplugin
t_check "R15: --meta without plugin.json -> exit 1, no output, no meta" bash -c "
  TMPDIR='$D/tmpdir' bash '$EXP' --repo '$D/good' --helix-paths '$D/good/helix-paths.txt' --pyrite-root '$PY' --meta '$D/np.meta' '$D/out-np' >/dev/null 2>&1
  test \$? -eq 1 && test ! -e '$D/out-np' && test ! -e '$D/np.meta' && test ! -e '$D/np.meta.tmp'"

t_finish
