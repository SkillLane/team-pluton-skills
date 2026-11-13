#!/usr/bin/env bash
# Validate this template repo: static checks on .claude/ plus behaviour tests of install-to-project.sh.
# Usage: scripts/validate-skills.sh        (exit 0 = every check passed)
# Needs only bash, python3 and shasum. Every test runs in its own temp dir, removed on exit.
set -uo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
INSTALL="$ROOT/scripts/install-to-project.sh"
validate() { python3 "$ROOT/scripts/lib/validate_skills.py" "$@"; }
TMPS=()
cleanup() { for d in "${TMPS[@]:-}"; do [ -n "$d" ] && rm -rf "$d"; done; }
trap cleanup EXIT
fresh() { d=$(mktemp -d) || { echo "mktemp failed" >&2; exit 2; }; TMPS+=("$d"); }   # sets $d in the caller (no subshell, so cleanup sees it)

pass=0 fail=0
ok()  { pass=$((pass+1)); echo "  ok   $1"; }
bad() { fail=$((fail+1)); echo "  FAIL $1"; [ -z "${2:-}" ] || echo "$2" | sed 's/^/       /' | head -20; }
check() { # name, command... (pass when command exits 0)
  local name=$1; shift; local out
  if out=$("$@" 2>&1); then ok "$name"; else bad "$name" "$out"; fi
}
expect_exit() { # name, expected-code, command...
  local name=$1 want=$2; shift 2; local out code
  out=$("$@" 2>&1); code=$?
  if [ "$code" -eq "$want" ]; then ok "$name"; else bad "$name (exit $code, want $want)" "$out"; fi
}

echo "1. static checks on this repo"
check "frontmatter, links, routing, renames, secrets" validate "$ROOT"

echo "2. pack manifests cover every file under .claude/"
uncovered=$(cd "$ROOT" && find .claude -type f ! -name '.DS_Store' ! -name 'settings.local.json' | sort | while read -r f; do
  hit=0
  for m in scripts/packs/*.txt; do
    while read -r e; do case $e in (\#*|"") continue;; esac; [ -d "$ROOT/$e" ] && e="${e%/}/"; [ "${f#"$e"}" = "$f" ] || { hit=1; break; }; done < "$m"
    [ $hit -eq 1 ] && break
  done
  [ $hit -eq 1 ] || echo "$f"
done)
if [ -z "$uncovered" ]; then ok "every .claude/ file belongs to a pack"; else bad "files in no pack" "$uncovered"; fi

echo "2b. every skill has its own owner row in CONTRIBUTING.md (so each role knows what it may extend)"
unowned() { # root -> skill dirs with no \`<name>/SKILL.md\` cell in the Ownership Table
  local table; table=$(sed -n '/^## Ownership Table/,/^## /p' "$1/CONTRIBUTING.md")
  for s in "$1"/.claude/skills/*/SKILL.md; do
    [ -f "$s" ] || continue   # no match leaves the literal glob
    n=$(basename "$(dirname "$s")"); printf '%s\n' "$table" | grep -qF "\`$n/SKILL.md\`" || echo "$n"
  done
}
missing=$(unowned "$ROOT")
if [ -z "$missing" ]; then ok "every skill has an owner row"; else bad "skills with no owner row in CONTRIBUTING.md" "$missing"; fi
fresh; mkdir -p "$d/.claude/skills/zz-new"; cp "$ROOT/CONTRIBUTING.md" "$d/"; cp -R "$ROOT/.claude/skills/." "$d/.claude/skills/"
printf -- '---\nname: zz-new\ndescription: scratch\n---\n' > "$d/.claude/skills/zz-new/SKILL.md"
case $(unowned "$d") in *zz-new*) ok "skill with no owner row caught";; *) bad "skill with no owner row not caught";; esac

echo "3. install each pack into an empty project, then validate the project"
for pack in qa manual pm-eng all; do
  fresh
  check "install --pack $pack" "$INSTALL" "$d" --pack "$pack"
  check "validate project after --pack $pack" validate "$d"
  out=$("$INSTALL" "$d" --pack "$pack" 2>&1 | tail -1)
  case $out in *"new=0 updated=0"*"forced=0 conflict=0"*) ok "re-run of --pack $pack is a no-op";; *) bad "re-run of --pack $pack changed files" "$out";; esac
done

echo "4. QA and Manual stay separate"
fresh; "$INSTALL" "$d" --pack manual >/dev/null
if ls "$d/.claude/commands" | grep -q '^eng-qa'; then bad "manual pack ships eng-qa commands"; else ok "manual pack has no eng-qa commands"; fi
if grep -qE 'manual-maker|screen-record|confluence-docs' "$ROOT/.claude/commands/eng-qa.md"; then bad "/eng-qa menu lists Manual commands"; else ok "/eng-qa menu does not list Manual commands"; fi

# With a manifest (written by the import) the menu is checked by validate_skills.py [menu] (helix-sync R10).
# The hand-routed menu check below stays only until the first sync writes scripts/import/manifest.json.
if [ -f "$ROOT/scripts/import/manifest.json" ]; then ok "/eng-qa menu is checked against scripts/import/manifest.json (section 1)"; else
missing=""
for c in "$ROOT"/.claude/commands/eng-qa-*.md; do
  for s in $(grep -oE 'skills/[a-z0-9-]+/SKILL\.md' "$c" | sort -u); do
    grep -q "$s" "$ROOT/.claude/commands/eng-qa.md" || missing="$missing $(basename "$c" .md)->$s"
  done
done
if [ -z "$missing" ]; then ok "/eng-qa menu routes to every eng-qa-* workflow (helix + ols-qa)"; else bad "/eng-qa menu misses workflows" "$missing"; fi
fi

echo "5. safety: never overwrite local edits"
fresh; "$INSTALL" "$d" --pack qa >/dev/null
f="$d/.claude/commands/eng-qa.md"; echo "local edit" >> "$f"; edited=$(shasum -a 256 "$f")
expect_exit "locally edited file -> CONFLICT, exit 3" 3 "$INSTALL" "$d" --pack qa
[ "$(shasum -a 256 "$f")" = "$edited" ] && ok "conflicting file left untouched" || bad "conflicting file was modified"
check "--force takes the template version" "$INSTALL" "$d" --pack qa --force
cmp -s "$f" "$ROOT/.claude/commands/eng-qa.md" && ok "--force restored the file" || bad "--force did not restore the file"

echo "6. upgrade: file unchanged since the last install gets the new version"
fresh; "$INSTALL" "$d" --pack manual >/dev/null
f=.claude/agents/manual-section-writer.md; echo "older template version" > "$d/$f"
old=$(shasum -a 256 "$d/$f" | cut -d' ' -f1)
python3 - "$d/.claude/team-pluton-skills.lock" "$f" "$old" <<'EOF'
import sys
lock, path, h = sys.argv[1:]
lines = [l if not l.endswith("  " + path) else f"{h}  {path}" for l in open(lock).read().splitlines()]
open(lock, "w").write("\n".join(lines) + "\n")
EOF
out=$("$INSTALL" "$d" --pack manual 2>&1)
case $out in *"UPDATED  $f"*) ok "unchanged-since-install file reported UPDATED";; *) bad "expected UPDATED" "$out";; esac
cmp -s "$d/$f" "$ROOT/$f" && ok "UPDATED file now matches the template" || bad "UPDATED file does not match"

echo "7. packs accumulate; orphans are reported, never deleted"
fresh; "$INSTALL" "$d" --pack qa >/dev/null; "$INSTALL" "$d" --pack manual >/dev/null
grep -q 'eng-qa.md$' "$d/.claude/team-pluton-skills.lock" && grep -q 'manual-section-writer.md$' "$d/.claude/team-pluton-skills.lock" \
  && ok "lock keeps both packs" || bad "lock lost a pack's entries"
mkdir -p "$d/.claude/references"; echo gone > "$d/.claude/references/retired.md"
echo "$(shasum -a 256 "$d/.claude/references/retired.md" | cut -d' ' -f1)  .claude/references/retired.md" >> "$d/.claude/team-pluton-skills.lock"
out=$("$INSTALL" "$d" --pack qa 2>&1)
case $out in *"ORPHAN  .claude/references/retired.md"*) ok "retired file reported ORPHAN";; *) bad "ORPHAN not reported" "$out";; esac
[ -f "$d/.claude/references/retired.md" ] && ok "orphan not deleted" || bad "orphan was deleted"
# a file entry dropped from a manifest has no directory prefix left to match it
fresh; "$INSTALL" "$d" --pack pm-eng >/dev/null; echo gone > "$d/.claude/commands/retired-cmd.md"
echo "$(shasum -a 256 "$d/.claude/commands/retired-cmd.md" | cut -d' ' -f1)  .claude/commands/retired-cmd.md" >> "$d/.claude/team-pluton-skills.lock"
out=$("$INSTALL" "$d" --pack pm-eng 2>&1)
case $out in *"ORPHAN  .claude/commands/retired-cmd.md"*) ok "file dropped from every pack reported ORPHAN";; *) bad "dropped file not reported ORPHAN" "$out";; esac
rm "$d/.claude/commands/retired-cmd.md"; out=$("$INSTALL" "$d" --pack pm-eng 2>&1)
case $out in *ORPHAN*) bad "orphan the user already deleted is still reported" "$out";; *) ok "deleted orphan is no longer reported";; esac
grep -q 'retired-cmd.md$' "$d/.claude/team-pluton-skills.lock" && bad "deleted orphan kept in the lock" || ok "deleted orphan dropped from the lock"

echo "8. dry-run and bad input"
fresh
check "dry-run exits 0" "$INSTALL" "$d" --pack all --dry-run
[ -z "$(ls -A "$d")" ] && ok "dry-run wrote nothing" || bad "dry-run wrote files"
expect_exit "unknown pack -> exit 2" 2 "$INSTALL" "$d" --pack nope
expect_exit "missing project dir -> exit 2" 2 "$INSTALL" "$d/missing" --pack qa
expect_exit "target = template repo -> exit 2" 2 "$INSTALL" "$ROOT" --pack qa

echo "9. the static checks catch each defect class (injected into a scratch install)"
inject() { # name, grep-for-finding, shell snippet run inside the project dir
  local out; fresh; "$INSTALL" "$d" --pack all >/dev/null
  (cd "$d" && eval "$3")
  out=$(validate "$d" 2>&1) && { bad "$1 not caught" "$out"; return; }
  echo "$out" | grep -q "$2" && ok "$1 caught" || bad "$1 caught under the wrong check" "$out"
}
inject "broken link"          '\[links\]'       'echo "[x](../nowhere.md)" >> .claude/references/menu-text.md'
inject "command to no skill"  '\[routing\]'     'echo "Read [s](../skills/ghost/SKILL.md)" >> .claude/commands/eng-qa-tc-review.md; mkdir -p .claude/skills/ghost'
inject "command shadowed"     '\[routing\]'     'cp .claude/commands/eng-code.md .claude/commands/eng-coding.md'
inject "old command name"     '\[renames\]'    'echo "run /tc-fe-prep now" >> .claude/references/menu-text.md'
inject "plugin prefix"        '\[renames\]'     'echo "use manual-maker:manual-section-writer" >> .claude/agents/manual-section-writer.md'
inject "skill name mismatch"  '\[frontmatter\]' 'sed -i.bak "s/^name: helix$/name: helixx/" .claude/skills/helix/SKILL.md && rm .claude/skills/helix/SKILL.md.bak'
inject "github token"         '\[secrets\]'     'echo "ghp_0123456789abcdefghijABCDEFGHIJ012345" >> .claude/references/menu-text.md'
inject "home path"            '\[secrets\]'     'echo "see /Users/someone/secret.md" >> .claude/references/menu-text.md'
inject "ticket draft file"    '\[secrets\]'     'touch .claude/references/OLS-1_FE_TC_draft.html'

inject "anthropic api key"     '\[secrets\]'     'echo "k=sk-ant-api03-AbCdEfGhIjKlMnOpQrStUvWxYz0123456789abcdEF" >> .claude/references/menu-text.md'
inject "openai project key"    '\[secrets\]'     'echo "k=sk-proj-AbCdEfGhIjKlMnOpQrStUvWxYz0123456789abcdEF" >> .claude/references/menu-text.md'
inject "github fine-grained"   '\[secrets\]'     'echo "github_pat_11ABCDEFG0123456789_abcdefghijklmnopqrstuvwxyz0123456789" >> .claude/references/menu-text.md'
inject "google api key"        '\[secrets\]'     'echo "AIzaSyA1b2C3d4E5f6G7h8I9j0KlMnOpQrStUvW" >> .claude/references/menu-text.md'
inject "env-style password"    '\[secrets\]'     'echo "DB_PASSWORD=Hunter2secret" >> .claude/references/menu-text.md'
inject "example-prefixed pwd"  '\[secrets\]'     'echo "password: example123real" >> .claude/references/menu-text.md'
inject "capitalised home path" '\[secrets\]'     'echo "see /Users/Someone/notes.md" >> .claude/references/menu-text.md'
inject "linux home path"       '\[secrets\]'     'echo "see /home/someone/notes.md" >> .claude/references/menu-text.md'
setfm() { # replace helix SKILL.md frontmatter with: name: helix + the given description line
  python3 - "$1" <<'PY'
import sys
p = ".claude/skills/helix/SKILL.md"
body = open(p).read().split("\n---\n", 1)[1]
open(p, "w").write("---\nname: helix\n" + sys.argv[1] + "\n---\n" + body)
PY
}
inject 'empty "" description'    '\[frontmatter\]' 'setfm "description: \"\""' 
inject "empty '' description"    '\[frontmatter\]' "setfm \"description: ''\"" 
inject "bare >- description"     '\[frontmatter\]' 'setfm "description: >-"' 

echo "10. installer hardening (a scratch template repo with crafted packs)"
faketpl() { # builds a scratch template repo in $t with this repo's scripts and no packs
  fresh; t=$d; cp -R "$ROOT/scripts" "$ROOT/.claude-plugin" "$t/"; rm -f "$t"/scripts/packs/*.txt; mkdir -p "$t/.claude/g"
}
faketpl; echo top > "$t/README.md"; printf '.claude/../README.md\n' > "$t/scripts/packs/evil.txt"; fresh
expect_exit "manifest entry with .. -> exit 2" 2 bash "$t/scripts/install-to-project.sh" "$d" --pack evil
[ ! -e "$d/README.md" ] && ok "nothing written outside .claude/" || bad "file escaped .claude/"
expect_exit "pack name with path -> exit 2" 2 "$INSTALL" "$d" --pack ../../scripts/packs/qa
faketpl; echo a > "$t/.claude/g/a.md"; echo ab > "$t/.claude/g/[ab].md"; printf '.claude/g/\n' > "$t/scripts/packs/g.txt"; fresh
bash "$t/scripts/install-to-project.sh" "$d" --pack g >/dev/null
[ -f "$d/.claude/g/[ab].md" ] && [ "$(grep -c '\.claude/g/' "$d/.claude/team-pluton-skills.lock")" = 2 ] && ok "glob characters in filenames are not expanded" || bad "glob-character file mishandled" "$(cat "$d/.claude/team-pluton-skills.lock")"
faketpl; mkdir -p "$t/.claude/s/helix" "$t/.claude/s/helix-foo"; echo 1 > "$t/.claude/s/helix/x.md"; echo 2 > "$t/.claude/s/helix-foo/y.md"; printf '.claude/s/helix\n' > "$t/scripts/packs/h.txt"; fresh
bash "$t/scripts/install-to-project.sh" "$d" --pack h >/dev/null
[ -f "$d/.claude/s/helix/x.md" ] && [ ! -e "$d/.claude/s/helix-foo" ] && ok "directory entry without trailing slash does not claim a sibling prefix" || bad "prefix entry claimed a sibling"
fresh; outside=$(mktemp -d); TMPS+=("$outside"); mkdir -p "$d/.claude"; ln -s "$outside" "$d/.claude/commands"
expect_exit "symlink inside target .claude -> exit 2" 2 "$INSTALL" "$d" --pack qa
[ -z "$(ls -A "$outside")" ] && ok "nothing written through the symlink" || bad "installer wrote through a symlink"
fresh; "$INSTALL" "$d" --pack qa >/dev/null; "$INSTALL" "$d" --pack manual >/dev/null
head -1 "$d/.claude/team-pluton-skills.lock" | grep -q 'packs=manual,qa' && ok "lock header lists every installed pack" || bad "lock header lost a pack" "$(head -1 "$d/.claude/team-pluton-skills.lock")"

echo "11. auto-changelog adds one entry per PR, however many times the PR is pushed"
fresh; case $d in ""|"$ROOT"|"$ROOT"/*) echo "refusing to run git in $d" >&2; exit 2;; esac   # never commit into this repo
git -C "$d" init -q; mkdir -p "$d/docs/changelog"; git -C "$d" -c user.email=t@t -c user.name=t commit -q --allow-empty -m init
sed -n "/python3 - << 'PYEOF'/,/^ *PYEOF$/p" "$ROOT/.github/workflows/auto-changelog.yml" | sed '1d;$d' | sed 's/^          //' > "$d/changelog.py"
printf '.claude/skills/pm-prd/SKILL.md\n' > "$d/changed.txt"
runcl() { (cd "$d" && CHANGED_FILE="$d/changed.txt" PR_TITLE="fix(x): demo" PR_NUMBER=7 PR_AUTHOR=a PR_URL=u python3 changelog.py >/dev/null 2>&1); }
runcl; runcl
n=$(cat "$d"/docs/changelog/*_pm_prd.md 2>/dev/null | grep -c 'PR: \[#7\]')
[ "$n" = 1 ] && ok "second run for the same PR adds no entry" || bad "same PR got $n changelog entries"

echo
echo "validate-skills: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
