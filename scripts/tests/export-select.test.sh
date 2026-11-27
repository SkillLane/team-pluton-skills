#!/usr/bin/env bash
# T2 (Spec: pyrite-sync R4, R5): the exported file set is derived from scripts/import/manifest.json plus the Helix
# release tree at the manifest pin; no ols-qa file, no file outside the Helix set, removals follow the manifest.
set -uo pipefail
. "$(dirname "$0")/lib.sh"
. "$(dirname "$0")/export-lib.sh"
SEL="$(cd "$(dirname "$0")/../.." && pwd)/scripts/export/select_files.py"

D=$(t_tmp)
make_export_root "$D/good" good || { echo "fixture build failed: make_export_root" >&2; exit 2; }
make_export_root "$D/removed" removed || { echo "fixture build failed: make_export_root" >&2; exit 2; }

EXPECTED_GOOD="commands/eng-qa-catch-ai.md
commands/eng-qa-tc-fe-prep.md
commands/eng-qa-tc-review.md
commands/eng-qa-test-data-prep.md
commands/eng-qa.md
docs/DOC-MAP.md
references/agent-entry.md
references/helix-session-constraints.md
references/menu-text.md
references/skill-routing.md
skills/catch-ai-workflow/SKILL.md
skills/helix/SKILL.md
skills/procedures/tc-fe-prep-workflow/WORKFLOW.md
skills/tc-fe-prep-workflow/SKILL.md
skills/tc-review-workflow/SKILL.md
skills/test-data-prep-workflow/SKILL.md"

_sel() { python3 "$SEL" "$1" "$1/helix-paths.txt"; }
_expect_sel() { local got; got=$(_sel "$1") || { echo "exit $?: $got"; return 1; }; [ "$got" = "$2" ] || { printf '%s\n' "$2" > "$D/.want"; printf '%s\n' "$got" > "$D/.got"; diff "$D/.want" "$D/.got"; return 1; }; }

t_check "R4: good -> exactly the Helix set (skills, procedure, eng-qa commands, Helix refs/docs)" _expect_sel "$D/good" "$EXPECTED_GOOD"
t_check "R4: no ols-qa skill, command or guide" bash -c "out=\$(python3 '$SEL' '$D/good' '$D/good/helix-paths.txt') && ! echo \"\$out\" | grep -E 'smoke-test|content-takedown|ols-project-guide'"
t_check "R4: maintainer files listed upstream but absent from .claude/ are not invented" bash -c "out=\$(python3 '$SEL' '$D/good' '$D/good/helix-paths.txt') && ! echo \"\$out\" | grep -E 'CLAUDE.md|helix-check|maintainer-only'"
t_check "R5: removed skill drops out with its command" _expect_sel "$D/removed" "$(echo "$EXPECTED_GOOD" | grep -v tc-review)"

# a file this repo added under a Helix-owned folder (not in the Helix tree) stays out
_w "$D/good/.claude/references/local-only.md" <<< "added here, not from Helix"
t_check "R4: a non-Helix file under references/ is not exported" bash -c "out=\$(python3 '$SEL' '$D/good' '$D/good/helix-paths.txt') && ! echo \"\$out\" | grep -q local-only"
rm -f "$D/good/.claude/references/local-only.md"

# a new Helix skill appears in the manifest and the tree: exported without any hand-kept list
python3 - "$D/good/scripts/import/manifest.json" <<'PY'
import json, sys
p = sys.argv[1]; m = json.load(open(p))
m["skills"].append({"command": "new-thing", "eng_qa_command": "eng-qa-new-thing", "name": "new-thing-workflow", "pack": "qa", "source": "helix"})
json.dump(m, open(p, "w"))
PY
_w "$D/good/.claude/skills/new-thing-workflow/SKILL.md" <<< "x"
_w "$D/good/.claude/skills/new-thing-workflow/extra/notes.md" <<< "x"
_w "$D/good/.claude/commands/eng-qa-new-thing.md" <<< "x"
printf 'skills/new-thing-workflow/SKILL.md\nskills/new-thing-workflow/extra/notes.md\ncommands/new-thing.md\n' >> "$D/good/helix-paths.txt"
t_check "R5: new Helix skill (all its files) and command are exported" bash -c "
  out=\$(python3 '$SEL' '$D/good' '$D/good/helix-paths.txt') && echo \"\$out\" | grep -qx skills/new-thing-workflow/SKILL.md \
  && echo \"\$out\" | grep -qx skills/new-thing-workflow/extra/notes.md && echo \"\$out\" | grep -qx commands/eng-qa-new-thing.md"

# stray files inside owned skill/procedure dirs never ship (they are not in the Helix tree), nor hidden files
_w "$D/good/.claude/skills/catch-ai-workflow/local-note.md" <<< "local"
_w "$D/good/.claude/skills/procedures/tc-fe-prep-workflow/.DS_Store" <<< "x"
t_check "R4: stray local file and .DS_Store in owned dirs are not exported" bash -c "
  out=\$(python3 '$SEL' '$D/good' '$D/good/helix-paths.txt') && ! echo \"\$out\" | grep -E 'local-note|DS_Store'"

# a stale dir left behind by a removed skill is not exported (no glob over skills/*-workflow)
_w "$D/removed/.claude/skills/tc-review-workflow/SKILL.md" <<< "stale"
_w "$D/removed/.claude/commands/eng-qa-tc-review.md" <<< "stale"
t_check "R5: stale dir and command of a removed skill are not exported" bash -c "
  out=\$(python3 '$SEL' '$D/removed' '$D/removed/helix-paths.txt') && ! echo \"\$out\" | grep -q tc-review"

# refusals: never export from a broken input
_refuses() { local out; out=$(python3 "$SEL" "$1" "$1/helix-paths.txt" 2>&1 >/dev/null); [ $? -eq 1 ] && echo "$out" | grep -qF "$2"; }
make_export_root "$D/nomd" missing-skill-md || { echo "fixture build failed: make_export_root" >&2; exit 2; }
t_check "a Helix skill without SKILL.md -> exit 1 naming it" _refuses "$D/nomd" "catch-ai-workflow has no .claude/skills/catch-ai-workflow/SKILL.md"
make_export_root "$D/nocmd" good || { echo "fixture build failed: make_export_root" >&2; exit 2; }; rm -f "$D/nocmd/.claude/commands/eng-qa-catch-ai.md"
t_check "a Helix skill without its eng-qa command -> exit 1 naming it" _refuses "$D/nocmd" "has no commands/eng-qa-catch-ai.md"
t_check "skill-sync-simplify R11: select_files.py no longer reads ols-extra-refs.txt (the file is gone)" bash -c "! grep -q ols-extra-refs '$SEL' && test ! -e '$(cd "$(dirname "$0")/../.." && pwd)/scripts/import/ols-extra-refs.txt'"
make_export_root "$D/badentry" good || { echo "fixture build failed: make_export_root" >&2; exit 2; }
python3 -c "import json;p='$D/badentry/scripts/import/manifest.json';m=json.load(open(p));m['skills'].append({'source':'helix'});json.dump(m,open(p,'w'))"
t_check "manifest Helix entry without a name -> exit 1, no traceback" bash -c "
  out=\$(python3 '$SEL' '$D/badentry' '$D/badentry/helix-paths.txt' 2>&1 >/dev/null); test \$? -eq 1 && echo \"\$out\" | grep -q 'skill entry unreadable' && ! echo \"\$out\" | grep -q Traceback"
: > "$D/removed/empty.txt"
t_check "empty Helix tree listing -> exit 1" bash -c "python3 '$SEL' '$D/removed' '$D/removed/empty.txt' >/dev/null 2>&1; test \$? -eq 1"
t_check "missing manifest -> exit 1" bash -c "python3 '$SEL' '$D/nope' '$D/removed/helix-paths.txt' >/dev/null 2>&1; test \$? -eq 1"
t_check "wrong argument count -> exit 2" bash -c "python3 '$SEL' >/dev/null 2>&1; test \$? -eq 2"

t_finish
