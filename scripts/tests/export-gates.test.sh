#!/usr/bin/env bash
# T4 (Spec: pyrite-sync R11-R13): the leak, broken-link and skill-shape gates fail on each planted defect, pass on a
# clean exported tree, and name what they found.
set -uo pipefail
. "$(dirname "$0")/lib.sh"
. "$(dirname "$0")/export-lib.sh"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
LEAK="$ROOT/scripts/export/check_leak.py"
LINKS="$ROOT/scripts/export/check_links.py"
SHAPE="$ROOT/scripts/export/check_shape.py"
RW="$ROOT/scripts/export/rewrite_pyrite.py"

D=$(t_tmp)
PY=$D/pyrite                      # a Pyrite checkout: its own references/ file the export may link to
_w "$PY/references/pyrite-data-prep.md" <<< "# Pyrite recipe"

# exported tree = the variant's .claude/ after the rewrite (what the gates see in the real run)
_tree() { make_export_root "$D/src-$1" "$1" && mkdir -p "$D/x-$1" && cp -R "$D/src-$1/.claude/." "$D/x-$1/" && python3 "$RW" "$D/x-$1" >/dev/null && echo "$D/x-$1"; }
for v in good leak broken-link no-frontmatter no-description name-mismatch missing-skill-md; do _tree "$v" >/dev/null || t_bad "build tree $v"; done

_fails_with() { local out; out=$("$@" 2>&1); local rc=$?; [ "$rc" -eq 1 ] || { echo "exit $rc: $out"; return 1; }; echo "$out"; }
_gate_says() { local want=$1; shift; local out; out=$(_fails_with "$@") || { echo "$out"; return 1; }; echo "$out" | grep -qF "$want" || { echo "$out"; return 1; }; }

# --- clean tree passes all three
t_check "good: leak gate passes" python3 "$LEAK" "$D/x-good"
t_check "good: link gate passes (Pyrite root given)" python3 "$LINKS" "$D/x-good" "$PY"
t_check "good: shape gate passes" python3 "$SHAPE" "$D/x-good"

# --- R11 leak gate
t_check "R11: release URL no rule knows -> fails naming file:line" _gate_says "references/menu-text.md:5:" python3 "$LEAK" "$D/x-leak"
make_export_root "$D/raw" good; mkdir -p "$D/x-raw" && cp -R "$D/raw/.claude/." "$D/x-raw/"
t_check "R11: un-rewritten tree (blob URL + source prose) -> fails on both" bash -c "
  out=\$(python3 '$LEAK' '$D/x-raw' 2>&1); test \$? -eq 1 && echo \"\$out\" | grep -q 'docs/DOC-MAP.md:2:' && echo \"\$out\" | grep -q 'references/agent-entry.md:2:'"
t_check "R11: product name and identifiers alone do not trip it" bash -c "
  mkdir -p '$D/ids' && printf 'The Helix router in skills/helix/ uses HELIX_PROACTIVE, src=helix and @helix.\nRows 8 and 10 are not shipped in helix.\n' > '$D/ids/a.md' && python3 '$LEAK' '$D/ids'"

# --- R12 broken-link gate
t_check "R12: link to a missing file -> fails naming it" _gate_says "references/agent-entry.md: ../references/does-not-exist.md" python3 "$LINKS" "$D/x-broken-link" "$PY"
_w "$D/x-good/references/recipe-pointer.md" <<< "Pyrite recipe: [here](../../references/pyrite-data-prep.md)"
t_check "R12: link leaving the tree resolves against the Pyrite checkout" python3 "$LINKS" "$D/x-good" "$PY"
t_check "R12: same link fails when Pyrite lacks the file" _gate_says "recipe-pointer.md" python3 "$LINKS" "$D/x-good" "$D/x-good"
rm -f "$D/x-good/references/recipe-pointer.md"
_w "$D/x-good/references/case.md" <<< "[t](Menu-Text.md)"
t_check "R12: case mismatch fails (Linux CI behaviour, also on macOS)" _gate_says "case.md: Menu-Text.md" python3 "$LINKS" "$D/x-good" "$PY"
rm -f "$D/x-good/references/case.md"
_w "$D/x-good/references/skipme.md" <<'EOF'
Template: [link]({url}) · example only:
```
[x](not/a/file.md)
```
Note[^1]

[^1]: footnote text
EOF
t_check "R12: placeholders, fenced code and footnotes are not links" python3 "$LINKS" "$D/x-good" "$PY"
rm -f "$D/x-good/references/skipme.md"

# --- R13 skill-shape gate
t_check "R13: no frontmatter -> fails naming the skill" _gate_says "skills/catch-ai-workflow/SKILL.md: no frontmatter" python3 "$SHAPE" "$D/x-no-frontmatter"
t_check "R13: no description -> fails" _gate_says "skills/catch-ai-workflow/SKILL.md: no description" python3 "$SHAPE" "$D/x-no-description"
t_check "R13: name differs from folder -> fails" _gate_says "skills/catch-ai-workflow/SKILL.md: name 'catch-ai' does not match folder" python3 "$SHAPE" "$D/x-name-mismatch"
t_check "R13: skill folder without SKILL.md -> fails" _gate_says "skills/catch-ai-workflow: no SKILL.md" python3 "$SHAPE" "$D/x-missing-skill-md"
rm -f "$D/x-good/skills/procedures/tc-fe-prep-workflow/WORKFLOW.md"
_w "$D/x-good/skills/procedures/tc-fe-prep-workflow/notes.md" <<< "x"
t_check "R13: procedure dir without WORKFLOW.md -> fails" _gate_says "skills/procedures/tc-fe-prep-workflow: no WORKFLOW.md" python3 "$SHAPE" "$D/x-good"
_w "$D/x-good/skills/procedures/tc-fe-prep-workflow/WORKFLOW.md" <<< "# back"
_w "$D/x-good/skills/procedures/tc-fe-prep-workflow/SKILL.md" <<< "---"
t_check "R13: SKILL.md inside procedures (would register a duplicate skill) -> fails" _gate_says "skills/procedures/tc-fe-prep-workflow/SKILL.md: SKILL.md under procedures" python3 "$SHAPE" "$D/x-good"

# --- usage
for g in "$LEAK" "$SHAPE"; do t_check "$(basename "$g"): missing tree -> exit 2" bash -c "python3 '$g' '$D/nope' >/dev/null 2>&1; test \$? -eq 2"; done
t_check "check_links.py: missing Pyrite root -> exit 2" bash -c "python3 '$LINKS' '$D/x-good' '$D/nope' >/dev/null 2>&1; test \$? -eq 2"

t_finish
