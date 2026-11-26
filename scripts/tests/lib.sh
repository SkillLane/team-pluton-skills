#!/usr/bin/env bash
# Shared helpers for scripts/tests/*.test.sh: tiny fake upstream repos (built on the fly) and a throwaway
# repo root to run the import script against. Source this file; it needs bash, git, python3, tar.
#
# Fake upstreams are real git repos so `git archive <sha>` works exactly as in production:
#   make_helix <dir> good|broken|removed   fake Helix (release layout: skills/<n>-workflow stubs,
#                                          skills/procedures/<n>/WORKFLOW.md, commands/, references/)
#       good     every skill + procedure + command, plus the two maintainer commands
#       broken   layout moved: `references/` is gone (the import must fail, not half-import)
#       removed  `tc-review-workflow` and its command are gone (the derived list must drop them)
#   make_ols <dir> / make_mm <dir>         minimal ols-qa and manual-maker
# Each prints the commit SHA on stdout. Nothing here touches a real upstream or the real .claude/.

LIB_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
REPO_ROOT=$(cd "$LIB_DIR/../.." && pwd)

T_PASS=0 T_FAIL=0
t_ok()  { T_PASS=$((T_PASS+1)); echo "  ok   $1"; }
t_bad() { T_FAIL=$((T_FAIL+1)); echo "  FAIL $1"; [ -z "${2:-}" ] || echo "$2" | sed 's/^/       /' | head -20; }
t_check() { # name, command... (pass when the command exits 0)
  local name=$1; shift; local out
  if out=$("$@" 2>&1); then t_ok "$name"; else t_bad "$name" "$out"; fi
}
t_finish() { echo "  $T_PASS passed, $T_FAIL failed"; [ "$T_FAIL" -eq 0 ]; }

# Every t_tmp dir lives under T_ROOT, created here in the sourcing (parent) shell, so `D=$(t_tmp)` -- which runs
# t_tmp in a subshell -- is still removed by the parent's EXIT trap. T_TMPS stays for callers that register dirs.
T_TMPS=()
T_ROOT=$(mktemp -d) || exit 2
t_tmp() { local d; d=$(mktemp -d "$T_ROOT/t.XXXXXX") || exit 2; T_TMPS+=("$d"); echo "$d"; }
t_cleanup() { local d; for d in "${T_TMPS[@]:-}"; do [ -n "$d" ] && rm -rf "$d"; done; [ -n "${T_ROOT:-}" ] && rm -rf "$T_ROOT"; }
trap t_cleanup EXIT

_commit() { # dir -> prints sha
  git -C "$1" init -q
  git -C "$1" add -A
  git -C "$1" -c user.name=t -c user.email=t@t -c commit.gpgsign=false commit -q -m fixture
  git -C "$1" rev-parse HEAD
}
_w() { mkdir -p "$(dirname "$1")"; cat > "$1"; } # _w path  (content on stdin)

HELIX_ALL="helix tc-fe-prep-workflow tc-api-prep-workflow retest-bug-workflow testing-ticket-workflow create-bug-workflow catch-ai-workflow tc-review-workflow test-data-prep-workflow review-result-workflow tc-change-format-workflow"
HELIX_WITH_PROC="tc-fe-prep-workflow tc-api-prep-workflow retest-bug-workflow testing-ticket-workflow create-bug-workflow test-data-prep-workflow review-result-workflow tc-change-format-workflow"

make_helix() { # dir variant
  local d=$1 variant=${2:-good} s
  mkdir -p "$d"
  for s in $HELIX_ALL; do
    [ "$variant" = removed ] && [ "$s" = tc-review-workflow ] && continue
    _w "$d/skills/$s/SKILL.md" <<EOF
---
name: $s
description: fixture helix skill $s. HELIX-COPY
---
# $s
Session: [session-start-context.md](../../references/session-start-context.md)
EOF
  done
  for s in $HELIX_WITH_PROC; do
    printf -- '\nFull procedure: [WORKFLOW.md](../procedures/%s/WORKFLOW.md).\n' "$s" >> "$d/skills/$s/SKILL.md"
    # a link to a procedures file that is NOT inside the skill's own procedure dir (must be vendored, not rewired)
    [ "$s" = tc-fe-prep-workflow ] && printf -- 'Index: [procedures index](../procedures/README.md).\n' >> "$d/skills/$s/SKILL.md"
    _w "$d/skills/procedures/$s/WORKFLOW.md" <<EOF
# $s workflow
Phase file: [phase-a.md](phase-a.md)
EOF
    echo "phase a of $s" > "$d/skills/procedures/$s/phase-a.md"
  done
  _w "$d/skills/procedures/README.md" <<< "# procedures index"
  _w "$d/skills/in-progress/draft-thing/SKILL.md" <<< "wip, never imported"
  local c
  for c in helix tc-fe-prep tc-api-prep retest-bug testing-ticket create-bug catch-ai tc-review test-data-prep review-result tc-change-format helix-check helix-release; do
    [ "$variant" = removed ] && [ "$c" = tc-review ] && continue
    local target=$c
    case $c in helix) target=helix ;; *) target=${c}-workflow ;; esac
    case $c in helix-check|helix-release) target=helix ;; esac
    _w "$d/commands/$c.md" <<EOF
---
description: fixture command $c
---
Read and follow [the workflow](../skills/$target/SKILL.md). Run /$c. HELIX-CMD
EOF
  done
  if [ "$variant" = unlisted ]; then
    _w "$d/skills/brand-new-workflow/SKILL.md" <<'EOF2'
---
name: brand-new-workflow
description: |-
  Do brand new fixture things. Use when asked for something new.
---
# brand-new
EOF2
    _w "$d/commands/brand-new.md" <<< "fixture command brand-new HELIX-CMD"
  fi
  if [ "$variant" = broken ]; then
    mkdir -p "$d/docs"
    _w "$d/docs/references/menu-text.md" <<< "# menu (moved)"
  else
    _w "$d/references/menu-text.md" <<< "# menu text"
    _w "$d/references/user-communication.md" <<< "# user communication"
    _w "$d/references/session-start-context.md" <<< "# session start"
    _fixture_menu "$d" "$variant"
  fi
  local sha; sha=$(_commit "$d"); git -C "$d" tag v1.0.0 "$sha"; echo "$sha"
}

# Helix-style menu: numbered options in references/menu-text.md, option -> skill in skill-routing.md
_fixture_menu() { # dir variant
  local d=$1 variant=$2 n=0 name skill extra desc
  local opts="TC FE Preparation|tc-fe-prep-workflow||FE test cases
TC API Preparation|tc-api-prep-workflow||API test cases
Retest Bug|retest-bug-workflow||retest a fix
Testing Ticket|testing-ticket-workflow||test a ticket
Create Bug|create-bug-workflow||file bugs
Catch AI|catch-ai-workflow||audit work
TC Review|tc-review-workflow||review test cases
Content Takedown|content-takedown-workflow| (ols-qa workspace only)|hide content
Review Result|review-result-workflow||review results
Smoke Test|smoke-test-workflow| (ols-qa workspace only)|smoke test a build
Test Data Prep|test-data-prep-workflow||test data
TC Change Format|tc-change-format-workflow||copy TC tab"
  { echo "# Helix menu text"; echo; echo "## Opening block"; echo; echo '```text'; echo "What would you like to do?"; echo; } > "$d/references/menu-text.md"
  { echo "# Skill routing"; echo; echo "## Primary menu"; echo; echo "| # | Option | Route to | Command | Intent |"; echo "|---|---|---|---|---|"; } > "$d/references/skill-routing.md"
  while IFS='|' read -r name skill extra desc; do
    [ "$variant" = removed ] && [ "$skill" = tc-review-workflow ] && continue
    n=$((n+1))
    echo "$n. **$name**$extra — $desc" >> "$d/references/menu-text.md"
    echo "| $n | $name | \`$skill\`$extra | /x | y |" >> "$d/references/skill-routing.md"
  done <<< "$opts"
  n=$((n+1))
  { echo "$n. **Other** — describe what you need"; echo; echo "Reply with **1**–**$n**, or the option name."; echo '```'; } >> "$d/references/menu-text.md"
}

make_ols() { # dir
  local d=$1 s
  for s in smoke-test-workflow test-data-prep-workflow review-result-workflow content-takedown-workflow; do
    _w "$d/skills/$s/SKILL.md" <<EOF
---
name: $s
description: fixture ols-qa skill $s. OLS-COPY
---
# $s
EOF
  done
  for s in smoke-test test-data-prep review-result content-takedown; do
    _w "$d/commands/$s.md" <<< "fixture ols command $s OLS-CMD"
  done
  _w "$d/skills/deprecated/content-takedown-workflow/WORKFLOW.md" <<< "# ols procedure (still under deprecated/)"
  _w "$d/references/ols-project-guide.md" <<< "# ols guide"
  _commit "$d"
}

make_mm() { # dir
  local d=$1 s a
  for s in manual-maker screen-record confluence-docs; do
    _w "$d/skills/$s/SKILL.md" <<EOF
---
name: $s
description: fixture manual-maker skill $s.
---
# $s
EOF
  done
  for a in manual-section-writer manual-section-reviewer; do
    _w "$d/agents/$a.md" <<< "fixture agent $a"
  done
  _commit "$d"
}

# make_root <dir> <helix-sha> <ols-sha> <mm-sha>
# A throwaway copy of this repo's import tooling plus a seeded .claude/ (one hand-written skill the import must
# never touch, one previously imported skill with OLD content), the old qa pack list and a skill-sources.md that
# records the given pins. Overlays are left out (they patch real Helix text; the fixtures have none).
make_root() {
  local r=$1 hs=$2 os=$3 ms=$4
  mkdir -p "$r/scripts" "$r/scripts/packs" "$r/docs"
  cp -R "$REPO_ROOT/scripts/import" "$r/scripts/import"
  cp "$REPO_ROOT/scripts/gen-docs.py" "$r/scripts/gen-docs.py"   # import-upstream.sh calls it to write qa.txt (single writer)
  rm -f "$r/scripts/import/overlays/"*.patch
  mkdir -p "$r/scripts/import/overlays"
  _w "$r/.claude/skills/eng-coding/SKILL.md" <<< "hand-written, never imported"
  _w "$r/.claude/skills/tc-fe-prep-workflow/SKILL.md" <<< "OLD-IMPORT"
  _w "$r/.claude/commands/eng-qa.md" <<< "OLD-MENU"
  _w "$r/scripts/packs/qa.txt" <<'EOF'
# old pack
.claude/skills/tc-fe-prep-workflow/
.claude/commands/eng-qa.md
EOF
  _w "$r/docs/skill-sources.md" <<EOF
# Skill Sources

| Upstream | Commit | Version | Imported into |
| :--- | :--- | :--- | :--- |
| <a href="https://github.com/Thitic9203/helix">Thitic9203/helix</a> | \`${hs:0:7}\` (main) | 1.0.0 | skills |
| <a href="https://github.com/Thitic9203/ols-qa">Thitic9203/ols-qa</a> | \`${os:0:7}\` (main) | 1.0.0 | skills |
| <a href="https://github.com/Thitic9203/manual-maker">Thitic9203/manual-maker</a> | \`${ms:0:7}\` (main) | 1.0.0 | skills |
EOF
}

# Content fingerprint of a tree: every path, mode, and file hash. Equal output = byte-identical.
tree_hash() { (cd "$1" && { find . | LC_ALL=C sort; find . -type f -exec shasum {} + | LC_ALL=C sort; } | shasum | cut -d' ' -f1); }

# Build the standard fixture set under <dir>: prints "HELIX_SHA OLS_SHA MM_SHA" and leaves repos in <dir>/{helix,ols-qa,manual-maker}
build_upstreams() { # dir [helix-variant]
  local d=$1 hv=${2:-good} h o m
  h=$(make_helix "$d/helix" "$hv") && o=$(make_ols "$d/ols-qa") && m=$(make_mm "$d/manual-maker") || return 1
  echo "$h $o $m"
}

run_import() { # root, then import args; env HELIX_REPO etc. must point at the fixtures
  bash "$1/scripts/import/import-upstream.sh" "${@:2}"
}
