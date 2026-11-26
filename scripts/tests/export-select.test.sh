#!/usr/bin/env bash
# T2 (Spec: pyrite-sync R4, R5): the exported file set is derived from scripts/import/manifest.json plus the Helix
# release tree at the manifest pin; no ols-qa file, no file outside the Helix set, removals follow the manifest.
set -uo pipefail
. "$(dirname "$0")/lib.sh"
. "$(dirname "$0")/export-lib.sh"
SEL="$(cd "$(dirname "$0")/../.." && pwd)/scripts/export/select_files.py"

D=$(t_tmp)
make_export_root "$D/good" good
make_export_root "$D/removed" removed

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
_expect_sel() { local got; got=$(_sel "$1") || { echo "exit $?: $got"; return 1; }; [ "$got" = "$2" ] || { diff <(echo "$2") <(echo "$got"); return 1; }; }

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

# refusals: never export from a broken input
: > "$D/removed/empty.txt"
t_check "empty Helix tree listing -> exit 1" bash -c "python3 '$SEL' '$D/removed' '$D/removed/empty.txt' >/dev/null 2>&1; test \$? -eq 1"
t_check "missing manifest -> exit 1" bash -c "python3 '$SEL' '$D/nope' '$D/removed/helix-paths.txt' >/dev/null 2>&1; test \$? -eq 1"
t_check "wrong argument count -> exit 2" bash -c "python3 '$SEL' >/dev/null 2>&1; test \$? -eq 2"

t_finish
