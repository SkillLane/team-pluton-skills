# Fixtures for the Pyrite export tests (Spec: pyrite-sync). Source after lib.sh (uses _w).
#
#   make_export_root <dir> <variant>
#
# Builds a tiny copy of this repo's shape after a Helix import: scripts/import/manifest.json (the importer's schema:
# helix + manual_maker pins, Helix skills only) and .claude/ with Helix skills, a Helix procedure, eng-qa commands,
# shared references and docs. Plain files (no git); never touches the real .claude/.
#
# R11 exclusion check (skill-sync-simplify R11, pyrite-sync R4): the tree also holds OLS skill, command and guide
# files that no manifest entry names (EXPORT_OLS_SKILLS, references/ols-project-guide.md). The importer no longer
# writes them; they stay on purpose as the must-not-export case, so a stray non-Helix file is proven to stay out.
#
#   good              the shape the real repo has today:
#                     - attribution to rewrite (R6): a Helix blob URL (docs/DOC-MAP.md) and prose naming the Helix
#                       repo as the source (references/agent-entry.md)
#                     - identifiers and product name to keep (R7), in the same files as the attribution:
#                       helix-session-constraints.md, `skills/helix/`, HELIX_PROACTIVE, @helix, src=helix,
#                       "Helix router" / "Helix menu"
#                     - routing rows 8/10 and menu options 8/10 for the unshipped workspace-only skills, in Helix's
#                       own wording (this repo no longer rewrites them: skill-sync-simplify R11); the export keeps
#                       them byte for byte (R8)
#                     - links in every form the link checks must read: inline, inline with a title, <angle>
#                       target, reference-style definition; every relative link resolves (exact case)
#   leak              good + a Helix release URL the rewrite rules do not know (R11: the catch-all on
#                     github.com/Thitic9203/helix must catch it)
#   broken-link       good + a link to a file that does not exist (R12)
#   no-frontmatter    good, with the frontmatter block of catch-ai-workflow/SKILL.md removed (R13)
#   no-description    good, with the description line of catch-ai-workflow/SKILL.md removed (R13)
#   name-mismatch     good, with catch-ai-workflow/SKILL.md `name:` not matching its folder (R13)
#   missing-skill-md  good, with catch-ai-workflow/SKILL.md deleted (folder kept, manifest still lists it) (R13)
#   removed           good without tc-review-workflow: manifest entry, skill and command (R5)

EXPORT_HELIX_SKILLS="helix tc-fe-prep-workflow catch-ai-workflow tc-review-workflow test-data-prep-workflow"
EXPORT_OLS_SKILLS="smoke-test-workflow content-takedown-workflow"   # R11 exclusion check: on disk, not in the manifest
EXPORT_VARIANTS="good leak broken-link no-frontmatter no-description name-mismatch missing-skill-md removed"

_export_cmd() { # skill -> sets EXPORT_CMD and EXPORT_ENG. No subshell: process substitution drops writes on bash 3.2
  case $1 in
    helix) EXPORT_CMD=helix EXPORT_ENG=eng-qa ;;
    *) EXPORT_CMD=${1%-workflow}; EXPORT_ENG=eng-qa-$EXPORT_CMD ;;
  esac
}

make_export_root() {
  local r=$1 variant=${2:-good} drop=${3:-} s e helix="" ok=""   # drop: harness.test.sh R2 only
  local C=$r/.claude
  for s in $EXPORT_VARIANTS; do [ "$s" = "$variant" ] && ok=1; done
  [ -n "$ok" ] || { echo "make_export_root: unknown variant $variant" >&2; return 2; }
  mkdir -p "$r/scripts/import" "$C"

  for s in $EXPORT_HELIX_SKILLS; do
    [ "$variant" = removed ] && [ "$s" = tc-review-workflow ] && continue
    helix="$helix $s"
  done

  python3 - "$r/scripts/import/manifest.json" "$helix" <<'PY' || return 1
import json, sys
path, helix = sys.argv[1], sys.argv[2].split()
def entry(name, source):
    cmd = "helix" if name == "helix" else name[: -len("-workflow")]
    eng = "eng-qa" if name == "helix" else "eng-qa-" + cmd
    return {"command": cmd, "eng_qa_command": eng, "name": name, "pack": "qa", "source": source}
m = {
    "helix": {"sha": "0" * 40, "tag": "v0.0.1"},
    "manual_maker": {"sha": "2" * 40},
    "skills": sorted([entry(n, "helix") for n in helix], key=lambda e: e["name"]),
}
with open(path, "w") as fh:
    json.dump(m, fh, indent=2, sort_keys=True)
    fh.write("\n")
PY

  for s in $helix $EXPORT_OLS_SKILLS; do   # OLS files: the R11 exclusion check (no manifest entry)
    _export_cmd "$s"; e=$EXPORT_ENG
    _w "$C/skills/$s/SKILL.md" <<EOF
---
name: $s
description: fixture skill $s.
---
# $s
Session rules: [helix-session-constraints.md](../../references/helix-session-constraints.md)
EOF
    _w "$C/commands/$e.md" <<EOF
Run the [$s](../skills/$s/SKILL.md "skill") skill.
EOF
  done

  cat >> "$C/skills/helix/SKILL.md" <<'EOF'

The Helix router lives in `skills/helix/`. Set HELIX_PROACTIVE=0 to stop suggestions; ask @helix for the menu.
EOF
  printf -- '\nFull procedure: <../procedures/tc-fe-prep-workflow/WORKFLOW.md> or [WORKFLOW.md][proc].\n\n[proc]: ../procedures/tc-fe-prep-workflow/WORKFLOW.md\n' \
    >> "$C/skills/tc-fe-prep-workflow/SKILL.md"
  _w "$C/skills/procedures/tc-fe-prep-workflow/WORKFLOW.md" <<'EOF'
# tc-fe-prep procedure
Back to the [skill](../../tc-fe-prep-workflow/SKILL.md). Log the run with src=helix via=helix-menu.
EOF

  _w "$C/references/helix-session-constraints.md" <<< "# Session constraints"
  _w "$C/references/ols-project-guide.md" <<< "# OLS project guide (from ols-qa)"
  _w "$C/references/agent-entry.md" <<'EOF'
# Agent entry
These skills were copied from the Helix repo; edit them here.
Start with the Helix menu: [menu-text.md](menu-text.md).
EOF
  _w "$C/references/skill-routing.md" <<'EOF'
# Skill routing
`#` is the number the user replies with; **Option** is the bold name in [menu-text.md](menu-text.md) for the same number. Rows 8 and 10 are not shipped in helix: where a workspace does not ship them, say so and offer only the fallback named on that row.

| # | Option | Skill | Command | What it does |
|---|--------|-------|---------|--------------|
| 1 | TC FE prep | `tc-fe-prep-workflow` | `/eng-qa-tc-fe-prep` | Draft FE test cases. |
| 8 | Content Takedown | `content-takedown-workflow` (workspace only) | `/content-takedown` | Hide a set of published content from public view. Fallback elsewhere: none — no shipped workflow hides content; ask what the user needs. |
| 10 | Smoke Test | `smoke-test-workflow` (workspace only) | `/smoke-test` | Smoke test a deployed build on a named environment. Fallback elsewhere: offer 4 (`testing-ticket-workflow`), which tests one ticket, not a whole build. |
EOF
  _w "$C/references/menu-text.md" <<'EOF'
# Helix menu text
1. **TC FE prep**
8. **Content Takedown** (workspace only)
10. **Smoke Test** (workspace only)
EOF
  _w "$C/docs/DOC-MAP.md" <<'EOF'
# Doc map
- Router: [skills/helix/SKILL.md](https://github.com/Thitic9203/helix/blob/0000000000000000000000000000000000000000/skills/helix/SKILL.md)
- Constraints: [helix-session-constraints.md](../references/helix-session-constraints.md)
EOF

  # helix-paths.txt: what `git ls-tree -r --name-only <helix pin>` lists for the fake Helix release. Upstream
  # names (commands/<cmd>.md, the router as commands/helix.md), plus maintainer files that never reach .claude/.
  local fixed="skills/procedures/tc-fe-prep-workflow/WORKFLOW.md references/helix-session-constraints.md
    references/agent-entry.md references/skill-routing.md references/menu-text.md docs/DOC-MAP.md
    CLAUDE.md commands/helix-check.md docs/plan/maintainer-only.md" want=0 f
  {
    for s in $helix; do
      _export_cmd "$s"
      echo "skills/$s/SKILL.md"; echo "commands/$EXPORT_CMD.md"
    done
    for f in $fixed; do echo "$f"; done
  } | LC_ALL=C sort > "$r/helix-paths.txt" || return 1
  # Third argument (harness.test.sh R2 only): drop one line to prove the check below catches a short listing.
  if [ -n "$drop" ]; then
    grep -vxF -- "$drop" "$r/helix-paths.txt" > "$r/helix-paths.tmp"; mv "$r/helix-paths.tmp" "$r/helix-paths.txt"
  fi
  # R2: the listing must be complete (2 lines per Helix skill + the fixed files), sorted and unique.
  for s in $helix; do want=$((want + 2)); done
  for f in $fixed; do want=$((want + 1)); done
  [ "$(wc -l < "$r/helix-paths.txt" | tr -d ' ')" -eq "$want" ] &&
    LC_ALL=C sort -u "$r/helix-paths.txt" | cmp -s - "$r/helix-paths.txt" ||
    { echo "make_export_root: helix-paths.txt is not the full $want-line sorted listing" >&2; return 1; }

  local K=$C/skills/catch-ai-workflow/SKILL.md
  case $variant in
    leak) printf 'Upstream releases: https://github.com/Thitic9203/helix/releases\n' >> "$C/references/menu-text.md" || return 1 ;;
    broken-link) printf -- '\nSee [missing](../references/does-not-exist.md).\n' >> "$C/references/agent-entry.md" || return 1 ;;
    no-frontmatter) sed -i.bak '1,4d' "$K" && rm -f "$K.bak" && [ "$(head -1 "$K")" = "# catch-ai-workflow" ] || return 1 ;;
    no-description) sed -i.bak '/^description:/d' "$K" && rm -f "$K.bak" && ! grep -q '^description:' "$K" || return 1 ;;
    name-mismatch) sed -i.bak 's/^name: catch-ai-workflow$/name: catch-ai/' "$K" && rm -f "$K.bak" && grep -qx 'name: catch-ai' "$K" || return 1 ;;
    missing-skill-md) rm -f "$K" && [ ! -e "$K" ] || return 1 ;;
  esac
  return 0
}
