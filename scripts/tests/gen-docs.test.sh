#!/usr/bin/env bash
# Tests for scripts/gen-docs.py and scripts/check-drift.py (spec helix-sync R12, R16; skill-sync-simplify R11).
# Runs against a throwaway copy of scripts/tests/fixtures/helix-sync-docs. Needs only bash + python3.
set -uo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
FIX="$ROOT/scripts/tests/fixtures/helix-sync-docs"
GEN="python3 $ROOT/scripts/gen-docs.py"
DRIFT="python3 $ROOT/scripts/check-drift.py"
W=$(mktemp -d) || exit 2
trap 'rm -rf "$W"' EXIT
pass=0; fail=0
ok()  { pass=$((pass+1)); echo "  ok   $1"; }
bad() { fail=$((fail+1)); echo "  FAIL $1"; [ -z "${2:-}" ] || echo "$2" | sed 's/^/       /' | head -10; }
fresh() { rm -rf "$W/r"; cp -R "$FIX" "$W/r"; mkdir -p "$W/r/scripts/import"; cp "$FIX/manifest.json" "$W/r/scripts/import/manifest.json"; $GEN --root "$W/r" >/dev/null; }
sum() { (cd "$W/r" && find . -type f | sort | xargs shasum | shasum | cut -d' ' -f1); }

fresh
out=$($DRIFT --root "$W/r" 2>&1) && ok "freshly generated docs pass the drift check" || bad "fresh docs pass" "$out"
grep -q '^.claude/commands/eng-qa-beta.md$' "$W/r/scripts/packs/qa.txt" && ok "qa.txt lists every manifest command" || bad "qa.txt lists commands"
grep -q '^eng-qa-alpha|read|.claude/skills/alpha-workflow/SKILL.md|name: alpha-workflow' "$W/r/scripts/e2e/run-e2e.sh" && ok "e2e case list generated" || bad "e2e cases"
grep -q 'Prose stays.' "$W/r/README.md" && ok "prose outside markers kept" || bad "prose kept"
{ ! grep -qi 'ols-qa' "$W/r/docs/skill-sources.md" && grep -q 'Thitic9203/helix' "$W/r/docs/skill-sources.md" && grep -q 'Thitic9203/manual-maker' "$W/r/docs/skill-sources.md"; } \
  && ok "R11: pins table lists helix and manual-maker only, no ols-qa row" || bad "R11: pins table has no ols-qa row" "$(grep -i ols "$W/r/docs/skill-sources.md")"
{ ! grep -qi 'ols-qa' "$W/r/README.md" && ! grep -qi 'ols-qa' "$W/r/docs/ONBOARDING.md" && ! grep -qi 'ols-qa' "$W/r/scripts/packs/qa.txt"; } \
  && ok "R11: generated pack tables and qa.txt do not name ols-qa" || bad "R11: generated docs name ols-qa"

a=$(sum); $GEN --root "$W/r" >/dev/null; b=$(sum)
[ "$a" = "$b" ] && ok "regenerate is idempotent" || bad "regenerate is idempotent"

fresh; sed -i.bak 's/| QA |$/| QA hand edit |/' "$W/r/README.md"; rm -f "$W/r/README.md.bak"
out=$($DRIFT --root "$W/r" 2>&1); rc=$?
{ [ $rc -eq 1 ] && echo "$out" | grep -q 'README.md is out of date'; } && ok "hand edit of a generated table is detected" || bad "hand edit detected (rc=$rc)" "$out"

fresh; sed -i.bak 's/ `-beta`//' "$W/r/docs/ONBOARDING.md"; sed -i.bak '/eng-qa-beta/d' "$W/r/scripts/packs/qa.txt"; rm -f "$W/r"/docs/*.bak "$W/r"/scripts/packs/*.bak
out=$($DRIFT --root "$W/r" 2>&1); rc=$?
{ [ $rc -eq 1 ] && echo "$out" | grep -q 'ONBOARDING.md is out of date' && echo "$out" | grep -q 'qa.txt is out of date'; } && ok "manifest entry missing from a section/file is detected" || bad "missing entry detected (rc=$rc)" "$out"

fresh; printf '\nSee `/eng-qa-ghost` too.\n' >> "$W/r/README.md"
out=$($DRIFT --root "$W/r" 2>&1); rc=$?
{ [ $rc -eq 1 ] && echo "$out" | grep -q 'eng-qa-ghost'; } && ok "eng-qa name not in the manifest is detected" || bad "unknown name detected (rc=$rc)" "$out"

fresh; sed -i.bak 's#<!-- /gen:pins -->##' "$W/r/docs/skill-sources.md"; rm -f "$W/r"/docs/*.bak
out=$($DRIFT --root "$W/r" 2>&1); rc=$?
{ [ $rc -eq 2 ] && echo "$out" | grep -q 'marker'; } && ok "missing marker fails (cannot check)" || bad "missing marker fails (rc=$rc)" "$out"

fresh; python3 -c "import json,sys;p=sys.argv[1];d=json.load(open(p));d['skills'][2]['source']='ols-qa';json.dump(d,open(p,'w'))" "$W/r/scripts/import/manifest.json"
$GEN --root "$W/r" >/dev/null 2>&1; [ $? -eq 2 ] && ok "R11: a manifest skill with source ols-qa is rejected" || bad "R11: ols-qa source rejected"

fresh; rm "$W/r/scripts/import/manifest.json"
$DRIFT --root "$W/r" >/dev/null 2>&1; [ $? -eq 2 ] && ok "missing manifest fails" || bad "missing manifest fails"

echo "test_gen_docs: $pass passed, $fail failed"
[ $fail -eq 0 ]
