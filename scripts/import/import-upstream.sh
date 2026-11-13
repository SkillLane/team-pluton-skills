#!/usr/bin/env bash
# Copy (never move) the QA and Manual skill packs from their upstream repos into this repo's .claude/.
#
# Usage: scripts/import/import-upstream.sh <helix-sha> <ols-qa-sha> <manual-maker-sha>
#
# Reads each upstream with `git archive <sha>`, so the upstream working trees, branches and
# untracked files are never touched. Re-running with the same SHAs gives the same result; re-running
# with new SHAs is the re-sync path (review the diff afterwards). Rewrites come from rewrite-map.tsv.
#
# Atomic (helix-sync R14): the whole import is built on a copy of .claude/ inside a staging dir next to it and
# swapped in only after every step (copy, links, rewrites, overlays) succeeded. On any failure .claude/ is not
# touched (byte-identical) and the exit code is non-zero.
#
# Upstream locations default to sibling checkouts; override with HELIX_REPO, OLS_QA_REPO, MANUAL_MAKER_REPO.
set -euo pipefail

if [ $# -ne 3 ]; then
  sed -n '2,9p' "$0" >&2
  exit 2
fi
HELIX_SHA=$1 OLS_SHA=$2 MM_SHA=$3

ROOT=$(cd "$(dirname "$0")/../.." && pwd)
HELIX_REPO=${HELIX_REPO:-$ROOT/../helix}
OLS_QA_REPO=${OLS_QA_REPO:-$ROOT/../ols-qa}
MANUAL_MAKER_REPO=${MANUAL_MAKER_REPO:-$ROOT/../manual-maker}
LIVE=$ROOT/.claude

# --- what to import ---------------------------------------------------------------------------
HELIX_SKILLS="helix tc-fe-prep-workflow tc-api-prep-workflow retest-bug-workflow testing-ticket-workflow create-bug-workflow catch-ai-workflow tc-review-workflow"
OLS_SKILLS="smoke-test-workflow test-data-prep-workflow review-result-workflow content-takedown-workflow"
# upstream command file -> eng-qa command name
HELIX_COMMANDS="helix:eng-qa tc-fe-prep:eng-qa-tc-fe-prep tc-api-prep:eng-qa-tc-api-prep tc-review:eng-qa-tc-review testing-ticket:eng-qa-testing-ticket retest-bug:eng-qa-retest-bug create-bug:eng-qa-create-bug catch-ai:eng-qa-catch-ai"
OLS_COMMANDS="smoke-test:eng-qa-smoke-test test-data-prep:eng-qa-test-data-prep review-result:eng-qa-review-result content-takedown:eng-qa-content-takedown"
# ols-qa references beyond the helix set: only the guides the OLS skills link to. Never *_TC_draft* (real ticket data).
OLS_EXTRA_REFS=$(sed -e '/^#/d' -e '/^[[:space:]]*$/d' "$ROOT/scripts/import/ols-extra-refs.txt")
MM_SKILLS="manual-maker screen-record confluence-docs"
MM_AGENTS="manual-section-writer manual-section-reviewer"
# No Manual command files: a project skill and a same-named command collide and Claude Code expands the
# skill, so /manual-maker, /screen-record, /confluence-docs run the skills directly (decision 2026-09-27).
MM_COMMANDS=""

# --- extract upstreams at the pinned SHAs -----------------------------------------------------
TMP=$(mktemp -d)
STAGE=$(mktemp -d "$ROOT/.import-stage.XXXXXX")   # same filesystem as .claude/, so the final swap is two renames
trap 'rm -rf "$TMP" "$STAGE"' EXIT
DEST=$STAGE/.claude                                # every step below works on this copy, never on $LIVE
extract() { # repo sha name
  mkdir -p "$TMP/$3"
  git -C "$1" cat-file -e "$2^{commit}" || { echo "error: $2 not found in $1" >&2; exit 1; }
  git -C "$1" archive "$2" | tar -x -C "$TMP/$3"
}
extract "$HELIX_REPO" "$HELIX_SHA" helix
extract "$OLS_QA_REPO" "$OLS_SHA" ols-qa
extract "$MANUAL_MAKER_REPO" "$MM_SHA" manual-maker

if [ -d "$LIVE" ]; then cp -Rp "$LIVE" "$DEST"; else mkdir -p "$DEST"; fi

# --- clean previous import (only paths this script owns) --------------------------------------
for s in $HELIX_SKILLS $OLS_SKILLS $MM_SKILLS; do rm -rf "$DEST/skills/$s"; done
rm -rf "$DEST/references" "$DEST/skills/deprecated" "$DEST/docs" "$DEST/scripts"   # import-owned: never hand-edit
for pair in $HELIX_COMMANDS $OLS_COMMANDS; do rm -f "$DEST/commands/${pair#*:}.md"; done
for c in manual-maker screen-record confluence-docs; do rm -f "$DEST/commands/$c.md"; done   # removed in 2026-09-27
for a in $MM_AGENTS; do rm -f "$DEST/agents/$a.md"; done
mkdir -p "$DEST/skills" "$DEST/commands" "$DEST/agents" "$DEST/references"

# --- copy QA pack -----------------------------------------------------------------------------
for s in $HELIX_SKILLS; do cp -R "$TMP/helix/skills/$s" "$DEST/skills/$s"; done
for s in $OLS_SKILLS; do cp -R "$TMP/ols-qa/skills/$s" "$DEST/skills/$s"; done
# Each SKILL.md is a thin entry; the full procedure lives in upstream skills/deprecated/<skill>/ (no SKILL.md there,
# so Claude Code does not discover it as a second skill).
for s in $HELIX_SKILLS; do [ -d "$TMP/helix/skills/deprecated/$s" ] && mkdir -p "$DEST/skills/deprecated" && cp -R "$TMP/helix/skills/deprecated/$s" "$DEST/skills/deprecated/$s"; done
for s in $OLS_SKILLS; do [ -d "$TMP/ols-qa/skills/deprecated/$s" ] && mkdir -p "$DEST/skills/deprecated" && cp -R "$TMP/ols-qa/skills/deprecated/$s" "$DEST/skills/deprecated/$s"; done
if find "$DEST/skills/deprecated" -name SKILL.md 2>/dev/null | grep -q .; then echo "error: SKILL.md under skills/deprecated would register a duplicate skill" >&2; exit 1; fi
cp -R "$TMP/helix/references/." "$DEST/references/"
for r in $OLS_EXTRA_REFS; do
  case $r in *_TC_draft*) echo "error: refusing to import ticket draft $r" >&2; exit 1 ;; esac
  cp "$TMP/ols-qa/references/$r" "$DEST/references/$r"
done
for pair in $HELIX_COMMANDS; do cp "$TMP/helix/commands/${pair%%:*}.md" "$DEST/commands/${pair#*:}.md"; done
for pair in $OLS_COMMANDS; do cp "$TMP/ols-qa/commands/${pair%%:*}.md" "$DEST/commands/${pair#*:}.md"; done

# --- copy Manual pack -------------------------------------------------------------------------
for s in $MM_SKILLS; do cp -R "$TMP/manual-maker/skills/$s" "$DEST/skills/$s"; done
for a in $MM_AGENTS; do cp "$TMP/manual-maker/agents/$a.md" "$DEST/agents/$a.md"; done
for c in $MM_COMMANDS; do cp "$TMP/manual-maker/commands/$c.md" "$DEST/commands/$c.md"; done

# --- pull in linked files (closure) ---------------------------------------------------------
python3 "$ROOT/scripts/import/resolve_links.py" "$DEST" \
  "helix=$TMP/helix=https://github.com/Thitic9203/helix/blob/$HELIX_SHA" \
  "ols-qa=$TMP/ols-qa=https://github.com/Thitic9203/ols-qa/blob/$OLS_SHA" \
  "manual-maker=$TMP/manual-maker=https://github.com/Thitic9203/manual-maker/blob/$MM_SHA"

# --- rewrite ----------------------------------------------------------------------------------
qa_files=() manual_files=()
for d in skills/deprecated docs scripts; do [ -d "$DEST/$d" ] && while IFS= read -r f; do qa_files+=("$f"); done < <(find "$DEST/$d" -type f -name '*.md'); done
for s in $HELIX_SKILLS $OLS_SKILLS; do while IFS= read -r f; do qa_files+=("$f"); done < <(find "$DEST/skills/$s" -type f -name '*.md'); done
while IFS= read -r f; do qa_files+=("$f"); done < <(find "$DEST/references" -type f -name '*.md')
for pair in $HELIX_COMMANDS $OLS_COMMANDS; do qa_files+=("$DEST/commands/${pair#*:}.md"); done
for s in $MM_SKILLS; do while IFS= read -r f; do manual_files+=("$f"); done < <(find "$DEST/skills/$s" -type f -name '*.md'); done
for a in $MM_AGENTS; do manual_files+=("$DEST/agents/$a.md"); done
for c in $MM_COMMANDS; do manual_files+=("$DEST/commands/$c.md"); done
python3 "$ROOT/scripts/import/rewrite.py" qa "${qa_files[@]}"
python3 "$ROOT/scripts/import/rewrite.py" manual "${manual_files[@]}"

# --- overlays: this repo's own edits to imported files (applied in order; a reject aborts) ----
for p in "$ROOT"/scripts/import/overlays/*.patch; do
  [ -e "$p" ] || continue
  (cd "$STAGE" && patch -p1 --forward --silent --no-backup-if-mismatch < "$p") || { echo "error: overlay $(basename "$p") no longer applies — rebase it on the new upstream" >&2; exit 1; }
  echo "overlay: $(basename "$p")"
done

# --- swap in: only reached when every step above succeeded (set -e) ---------------------------
mv "$LIVE" "$STAGE/.claude.old" 2>/dev/null || true
if ! mv "$DEST" "$LIVE"; then
  [ -d "$STAGE/.claude.old" ] && mv "$STAGE/.claude.old" "$LIVE"
  echo "error: could not swap the staged import into $LIVE (previous .claude/ restored)" >&2
  exit 1
fi

echo "imported: helix@$HELIX_SHA ols-qa@$OLS_SHA manual-maker@$MM_SHA -> $LIVE"
