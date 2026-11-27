#!/usr/bin/env bash
# T5 (Spec: helix-sync R10, R11; skill-sync-simplify R11): the import writes one manifest (fixed schema, no ols_qa,
# --helix-only interface) and the eng-qa menu is generated from it; Helix's workspace-only options stay as Helix
# wrote them; the menu overlay is retired.
set -uo pipefail
. "$(dirname "$0")/lib.sh"

D=$(t_tmp)
build_upstreams "$D/good" > "$D/.upstreams" || { echo "fixture build failed: build_upstreams" >&2; exit 2; }
read -r H M < "$D/.upstreams"
build_upstreams "$D/removed" removed > "$D/.upstreams" || { echo "fixture build failed: build_upstreams" >&2; exit 2; }
read -r HR _ < "$D/.upstreams"
build_upstreams "$D/unlisted" unlisted > "$D/.upstreams" || { echo "fixture build failed: build_upstreams" >&2; exit 2; }
read -r HU _ < "$D/.upstreams"
export MANUAL_MAKER_REPO=$D/good/manual-maker
GEN=$REPO_ROOT/scripts/import/gen_menu.py
pyj() { python3 -c "import json,sys; d=json.load(open('$1')); print($2)"; }

t_check "R10: menu overlay patch is deleted" test ! -e "$REPO_ROOT/scripts/import/overlays/01-eng-qa-menu-ols.patch"

# --helix-only with a tag
R=$(t_tmp)/root; make_root "$R" "$H" "$M"
HELIX_REPO=$D/good/helix run_import "$R" --helix-only v1.0.0 >"$D/a.out" 2>&1
t_check "--helix-only <tag> succeeds" test $? -eq 0
MF=$R/scripts/import/manifest.json
t_check "R11: manifest has the fixed top-level keys, sorted, 2-space indent" bash -c "
  python3 - <<PY
import json
raw=open('$MF').read(); d=json.loads(raw)
assert list(d)==['helix','manual_maker','skills'], list(d)
assert raw==json.dumps(d,indent=2,sort_keys=True)+'\n'
assert list(d['helix'])==['sha','tag']
PY"
t_check "R11: helix tag and full shas recorded" bash -c "
  [ \"\$(python3 -c \"import json;d=json.load(open('$MF'));print(d['helix']['tag'],d['helix']['sha'],d['manual_maker']['sha'])\")\" = 'v1.0.0 $H $M' ]"
t_check "R11: skill entries (source, pack, command, eng_qa_command)" bash -c "
  python3 - <<PY
import json
d=json.load(open('$MF')); s={x['name']:x for x in d['skills']}
assert s['tc-fe-prep-workflow']=={'name':'tc-fe-prep-workflow','source':'helix','pack':'qa','command':'tc-fe-prep','eng_qa_command':'eng-qa-tc-fe-prep'}
assert s['helix']['command']=='helix' and s['helix']['eng_qa_command']=='eng-qa'
assert s['test-data-prep-workflow']['source']=='helix'
assert 'smoke-test-workflow' not in s and 'content-takedown-workflow' not in s
assert {x['source'] for x in d['skills']}=={'helix','manual-maker'}
assert s['manual-maker']=={'name':'manual-maker','source':'manual-maker','pack':'manual','command':None,'eng_qa_command':None}
assert 'helix-check' not in s and len(s)==len(d['skills'])
assert [x['name'] for x in d['skills']]==sorted(s)
PY"

# menu generated from the manifest
MENU=$R/.claude/references/menu-text.md
t_check "R10: menu lists the manifest QA skills plus Helix's workspace-only options, Helix numbering, Other last" bash -c "
  [ \$(grep -cE '^[0-9]+\. \*\*' '$MENU') -eq 13 ] && grep -q '^13\. \*\*Other\*\*' '$MENU' && grep -q 'Reply with \*\*1\*\*–\*\*13\*\*' '$MENU' \
  && grep -q '^12\. \*\*TC Change Format\*\*' '$MENU' && grep -q '^9\. \*\*Review Result\*\* — ' '$MENU'"
t_check "R11: workspace-only options keep Helix's text and note (not shipped here)" bash -c "
  grep -q '^8\. \*\*Content Takedown\*\* (workspace only) — ' '$MENU' && grep -q '^10\. \*\*Smoke Test\*\* (workspace only) — ' '$MENU'"
t_check "R10: gen_menu --check passes on the import" python3 "$GEN" "$R/.claude" "$MF" --check
t_check "R10: gen_menu --check fails after a hand edit that drops an option" bash -c "
  cp -R '$R/.claude' '$D/edit'; grep -v 'Retest Bug' '$D/edit/references/menu-text.md' > '$D/edit/m' && mv '$D/edit/m' '$D/edit/references/menu-text.md'
  ! python3 '$GEN' '$D/edit' '$MF' --check >'$D/c.out' 2>&1 && grep -q retest-bug-workflow '$D/c.out'"
# Helix's pre-v1.5.226 wording "(ols-qa workspace only)" must keep options 8 and 10 too (else replies 9-14 misroute)
cp -R "$R/.claude" "$D/oldnote"
sed -i.bak 's/ (workspace only)/ (ols-qa workspace only)/' "$D/oldnote/references/menu-text.md" "$D/oldnote/references/skill-routing.md"
rm -f "$D/oldnote/references/"*.bak
cp -R "$R" "$D/vold"; rm -rf "$D/vold/.claude"; cp -R "$D/oldnote" "$D/vold/.claude"   # Helix text as imported, before gen_menu
python3 "$GEN" "$D/oldnote" "$MF" >/dev/null 2>&1
t_check "R11: '(ols-qa workspace only)' options kept verbatim, Helix numbering, --check passes" bash -c "
  M='$D/oldnote/references/menu-text.md'
  grep -q '^8\. \*\*Content Takedown\*\* (ols-qa workspace only) — ' \$M && grep -q '^10\. \*\*Smoke Test\*\* (ols-qa workspace only) — ' \$M \
  && grep -q '^9\. \*\*Review Result\*\* — ' \$M && grep -q '^13\. \*\*Other\*\*' \$M && python3 '$GEN' '$D/oldnote' '$MF' --check"
t_check "R11: validate_skills [menu] accepts the '(ols-qa workspace only)' wording" bash -c "
  python3 '$REPO_ROOT/scripts/lib/validate_skills.py' '$D/vold' >'$D/vold.out' 2>&1; ! grep -q '\[menu\]' '$D/vold.out' || { cat '$D/vold.out'; exit 1; }"

# removed skill leaves the menu; manifest follows
R2=$(t_tmp)/root; make_root "$R2" "$HR" "$M"
HELIX_REPO=$D/removed/helix run_import "$R2" --helix-only "$HR" >"$D/r.out" 2>&1
t_check "removed skill: not in menu, not in manifest; sha with a tag-less commit works" bash -c "
  ! grep -q 'TC Review' '$R2/.claude/references/menu-text.md' && grep -q 'Reply with \*\*1\*\*–\*\*12\*\*' '$R2/.claude/references/menu-text.md' \
  && ! grep -q tc-review-workflow '$R2/scripts/import/manifest.json'"
t_check "--helix-only <sha>: tag resolved from the commit (v1.0.0 for the good fixture's sha)" bash -c "
  R5=\$(mktemp -d)/root; . '$LIB_DIR/lib.sh'; make_root \"\$R5\" '$H' '$M'
  HELIX_REPO='$D/good/helix' bash \"\$R5/scripts/import/import-upstream.sh\" --helix-only '$H' >/dev/null 2>&1 \
  && grep -q '\"tag\": \"v1.0.0\"' \"\$R5/scripts/import/manifest.json\""

# skill the Helix menu does not list yet is appended
R3=$(t_tmp)/root; make_root "$R3" "$HU" "$M"
HELIX_REPO=$D/unlisted/helix run_import "$R3" --helix-only "$HU" >"$D/u.out" 2>&1
t_check "unlisted skill is appended with its SKILL.md description, before Other" bash -c "
  grep -q '^13\. \*\*Brand New\*\* — Do brand new fixture things\.\$' '$R3/.claude/references/menu-text.md' && grep -q '^14\. \*\*Other\*\*' '$R3/.claude/references/menu-text.md'
  python3 '$GEN' '$R3/.claude' '$R3/scripts/import/manifest.json' --check"

# the unlisted fixture has no tag on this sha? (it has v1.0.0 too) -> still fine; broken run leaves manifest alone
build_upstreams "$D/broken" broken > "$D/.upstreams" || { echo "fixture build failed: build_upstreams" >&2; exit 2; }
read -r HB _ < "$D/.upstreams"
R4=$(t_tmp)/root; make_root "$R4" "$HB" "$M"; echo OLDMANIFEST > "$R4/scripts/import/manifest.json"
HELIX_REPO=$D/broken/helix run_import "$R4" --helix-only "$HB" >/dev/null 2>&1; code=$?
t_check "failed import leaves manifest.json untouched" bash -c "[ $code -ne 0 ] && grep -q OLDMANIFEST '$R4/scripts/import/manifest.json'"
t_check "2-SHA form (helix + manual-maker) works" bash -c "R6=\$(mktemp -d)/root; . '$LIB_DIR/lib.sh'; make_root \"\$R6\" '$H' '$M'; HELIX_REPO='$D/good/helix' bash \"\$R6/scripts/import/import-upstream.sh\" '$H' '$M' >/dev/null 2>&1 && test -f \"\$R6/scripts/import/manifest.json\""

# validate_skills.py [menu] check (manifest-based)
VAL=$REPO_ROOT/scripts/lib/validate_skills.py
python3 "$VAL" "$R" >"$D/v0.out" 2>&1; vcode=$?
t_check "validate_skills: fixture import with a generated menu has no [menu] finding" bash -c "! grep -q '\[menu\]' '$D/v0.out'" || cat "$D/v0.out"
cp -R "$R" "$D/vroot"; grep -v 'Retest Bug' "$D/vroot/.claude/references/menu-text.md" > "$D/vm" && mv "$D/vm" "$D/vroot/.claude/references/menu-text.md"
t_check "validate_skills: [menu] finding when the menu drops a manifest skill" bash -c "! python3 '$VAL' '$D/vroot' >'$D/v1.out' 2>&1 && grep -q '\[menu\].*retest-bug-workflow' '$D/v1.out'"

# validate_skills.py [dropped] (skill-sync-simplify R11): nothing hand-written may route to the removed OLS commands
cp -R "$R" "$D/drop1"; printf '\n| **sanity** | Post-deploy | → `/eng-qa-smoke-test` |\n' >> "$D/drop1/.claude/skills/eng-coding/SKILL.md"
t_check "R11: [dropped] finding for a hand-written file naming eng-qa-smoke-test" bash -c "
  ! python3 '$VAL' '$D/drop1' >'$D/d1.out' 2>&1 && grep -q '\[dropped\] .claude/skills/eng-coding/SKILL.md: L.*eng-qa-smoke-test' '$D/d1.out'"
cp -R "$R" "$D/drop2"; printf '\nRun /content-takedown first.\n' >> "$D/drop2/.claude/skills/eng-coding/SKILL.md"
t_check "R11: [dropped] finding for a hand-written file naming /content-takedown as a command" bash -c "
  ! python3 '$VAL' '$D/drop2' >'$D/d2.out' 2>&1 && grep -q '\[dropped\] .claude/skills/eng-coding/SKILL.md: L.*/content-takedown' '$D/d2.out'"
cp -R "$R" "$D/drop3"; printf '\n| 10 | Smoke Test | `smoke-test-workflow` (workspace only) | `/smoke-test` | x |\n' >> "$D/drop3/.claude/references/skill-routing.md"
t_check "R11: no [dropped] finding for Helix's own routing row naming /smoke-test" bash -c "
  python3 '$VAL' '$D/drop3' >'$D/d3.out' 2>&1; ! grep -q '\[dropped\]' '$D/d3.out'"

t_finish
