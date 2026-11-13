#!/usr/bin/env bash
# Copy (never move) the QA and Manual skill packs from their upstream repos into this repo's .claude/.
#
# Usage: scripts/import/import-upstream.sh --helix-only <helix-sha-or-tag>
#        scripts/import/import-upstream.sh <helix-sha-or-tag> [<ols-qa-sha> <manual-maker-sha>]
#
# Helix-only run (`--helix-only <ref>`, or one bare argument): the ols-qa and manual-maker commits are read from the pinned-commits table in
# docs/skill-sources.md (the first `<sha>` in backticks on the line naming Thitic9203/ols-qa and
# Thitic9203/manual-maker), so those two upstreams stay exactly as recorded (helix-sync R8).
#
# Helix skills and commands are derived from the Helix release itself (helix-sync R5): skills = every
# skills/*-workflow dir plus skills/helix; commands = every commands/*.md except the maintainer tools
# helix-check and helix-release. Command `helix` becomes eng-qa, `<name>` becomes eng-qa-<name> (R6). Each skill's
# procedure skills/procedures/<skill>/ is copied too (R4). Where ols-qa has the same skill, Helix wins (R7).
# The qa pack list scripts/packs/qa.txt and scripts/import/manifest.json (helix tag+sha, ols-qa and manual-maker
# shas, every skill with source/pack/command/eng-qa command) are regenerated from what was imported, and the
# eng-qa menu in references/menu-text.md is generated from that manifest (gen_menu.py; R10, R11).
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

usage() { sed -n '4,5p' "$0" >&2; exit 2; }
if [ "${1:-}" = "--helix-only" ]; then shift; [ $# -eq 1 ] || usage; fi
if [ $# -ne 1 ] && [ $# -ne 3 ]; then usage; fi

ROOT=$(cd "$(dirname "$0")/../.." && pwd)
pin_from_sources() { # upstream repo name -> sha recorded in docs/skill-sources.md
  local sha
  sha=$(grep -m1 "Thitic9203/$1" "$ROOT/docs/skill-sources.md" 2>/dev/null | grep -o '`[0-9a-f]\{7,40\}`' | head -1 | tr -d '`') || true
  [ -n "$sha" ] || { echo "error: no pinned commit for $1 in docs/skill-sources.md (pass all three SHAs instead)" >&2; exit 1; }
  echo "$sha"
}
HELIX_REF=$1
if [ $# -eq 3 ]; then OLS_SHA=$2 MM_SHA=$3; else OLS_SHA=$(pin_from_sources ols-qa) MM_SHA=$(pin_from_sources manual-maker); fi
HELIX_REPO=${HELIX_REPO:-$ROOT/../helix}
OLS_QA_REPO=${OLS_QA_REPO:-$ROOT/../ols-qa}
MANUAL_MAKER_REPO=${MANUAL_MAKER_REPO:-$ROOT/../manual-maker}
# the Helix argument may be a tag or a sha; record the tag when there is one
HELIX_SHA=$(git -C "$HELIX_REPO" rev-parse --verify -q "$HELIX_REF^{commit}") || { echo "error: $HELIX_REF not found in $HELIX_REPO" >&2; exit 1; }
if git -C "$HELIX_REPO" rev-parse --verify -q "refs/tags/$HELIX_REF" >/dev/null; then HELIX_TAG=$HELIX_REF
else HELIX_TAG=$(git -C "$HELIX_REPO" describe --tags --exact-match "$HELIX_SHA" 2>/dev/null || true); fi
LIVE=$ROOT/.claude

# --- what to import ---------------------------------------------------------------------------
# Helix skills/commands are derived after extraction (see below). Only ols-qa-only items are listed by hand:
# test-data-prep and review-result are in Helix now, so Helix wins (R7) and they are not listed here.
OLS_SKILLS="smoke-test-workflow content-takedown-workflow"
# upstream command file -> eng-qa command name
OLS_COMMANDS="smoke-test:eng-qa-smoke-test content-takedown:eng-qa-content-takedown"
MAINTAINER_COMMANDS="helix-check helix-release"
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

# --- derive the Helix skill and command lists from the release (R5, R6, R7) -------------------
[ -d "$TMP/helix/skills/helix" ] || { echo "error: helix release has no skills/helix (layout changed?)" >&2; exit 1; }
HELIX_SKILLS="helix"
for d in "$TMP"/helix/skills/*-workflow; do [ -d "$d" ] && HELIX_SKILLS="$HELIX_SKILLS $(basename "$d")"; done
[ "$HELIX_SKILLS" != "helix" ] || { echo "error: helix release has no skills/*-workflow dirs (layout changed?)" >&2; exit 1; }
HELIX_COMMANDS=""
for f in "$TMP"/helix/commands/*.md; do
  [ -e "$f" ] || continue
  n=$(basename "$f" .md)
  case " $MAINTAINER_COMMANDS " in *" $n "*) continue ;; esac
  if [ "$n" = helix ]; then HELIX_COMMANDS="$HELIX_COMMANDS helix:eng-qa"; else HELIX_COMMANDS="$HELIX_COMMANDS $n:eng-qa-$n"; fi
done
[ -n "$HELIX_COMMANDS" ] || { echo "error: helix release has no commands/*.md (layout changed?)" >&2; exit 1; }
# Helix wins any skill/command ols-qa also has (R7), even if Helix adds one later
keep_ols_skills="" keep_ols_commands=""
for s in $OLS_SKILLS; do case " $HELIX_SKILLS " in *" $s "*) ;; *) keep_ols_skills="$keep_ols_skills $s" ;; esac; done
for pair in $OLS_COMMANDS; do case " $HELIX_COMMANDS " in *" ${pair%%:*}:"*) ;; *) keep_ols_commands="$keep_ols_commands $pair" ;; esac; done
OLS_SKILLS=$keep_ols_skills OLS_COMMANDS=$keep_ols_commands

if [ -d "$LIVE" ]; then cp -Rp "$LIVE" "$DEST"; else mkdir -p "$DEST"; fi

# --- clean previous import (only paths this script owns) --------------------------------------
for s in $HELIX_SKILLS $OLS_SKILLS $MM_SKILLS; do rm -rf "$DEST/skills/$s"; done
# whatever the previous import put in the qa pack (so a skill Helix dropped disappears here too)
if [ -f "$ROOT/scripts/packs/qa.txt" ]; then
  while IFS= read -r e; do
    case $e in *..*) continue ;; .claude/skills/*|.claude/commands/*) rm -rf "$DEST/${e#.claude/}" ;; esac
  done < <(sed -e '/^#/d' -e '/^[[:space:]]*$/d' "$ROOT/scripts/packs/qa.txt")
fi
rm -rf "$DEST/references" "$DEST/skills/deprecated" "$DEST/skills/procedures" "$DEST/docs" "$DEST/scripts"   # import-owned: never hand-edit
for pair in $HELIX_COMMANDS $OLS_COMMANDS; do rm -f "$DEST/commands/${pair#*:}.md"; done
for c in manual-maker screen-record confluence-docs; do rm -f "$DEST/commands/$c.md"; done   # removed in 2026-09-27
for a in $MM_AGENTS; do rm -f "$DEST/agents/$a.md"; done
mkdir -p "$DEST/skills" "$DEST/commands" "$DEST/agents" "$DEST/references"

# --- copy QA pack -----------------------------------------------------------------------------
for s in $HELIX_SKILLS; do cp -R "$TMP/helix/skills/$s" "$DEST/skills/$s"; done
for s in $OLS_SKILLS; do cp -R "$TMP/ols-qa/skills/$s" "$DEST/skills/$s"; done
# Each Helix SKILL.md is a thin entry; the full procedure lives in upstream skills/procedures/<skill>/ (R4). Skills
# that keep their procedure in SKILL.md have no such dir. ols-qa still keeps its procedures in skills/deprecated/.
# Neither dir holds a SKILL.md, so Claude Code does not discover a second skill.
for s in $HELIX_SKILLS; do if [ -d "$TMP/helix/skills/procedures/$s" ]; then mkdir -p "$DEST/skills/procedures"; cp -R "$TMP/helix/skills/procedures/$s" "$DEST/skills/procedures/$s"; fi; done
for s in $OLS_SKILLS; do if [ -d "$TMP/ols-qa/skills/deprecated/$s" ]; then mkdir -p "$DEST/skills/deprecated"; cp -R "$TMP/ols-qa/skills/deprecated/$s" "$DEST/skills/deprecated/$s"; fi; done
for d in procedures deprecated; do
  if find "$DEST/skills/$d" -name SKILL.md 2>/dev/null | grep -q .; then echo "error: SKILL.md under skills/$d would register a duplicate skill" >&2; exit 1; fi
done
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
for d in skills/deprecated skills/procedures docs scripts; do [ -d "$DEST/$d" ] && while IFS= read -r f; do qa_files+=("$f"); done < <(find "$DEST/$d" -type f -name '*.md'); done
for s in $HELIX_SKILLS $OLS_SKILLS; do while IFS= read -r f; do qa_files+=("$f"); done < <(find "$DEST/skills/$s" -type f -name '*.md'); done
while IFS= read -r f; do qa_files+=("$f"); done < <(find "$DEST/references" -type f -name '*.md')
for pair in $HELIX_COMMANDS $OLS_COMMANDS; do qa_files+=("$DEST/commands/${pair#*:}.md"); done
for s in $MM_SKILLS; do while IFS= read -r f; do manual_files+=("$f"); done < <(find "$DEST/skills/$s" -type f -name '*.md'); done
for a in $MM_AGENTS; do manual_files+=("$DEST/agents/$a.md"); done
for c in $MM_COMMANDS; do manual_files+=("$DEST/commands/$c.md"); done
python3 "$ROOT/scripts/import/rewrite.py" qa "${qa_files[@]}"
python3 "$ROOT/scripts/import/rewrite.py" manual "${manual_files[@]}"

# --- manifest (R11): what this import produced, then the eng-qa menu generated from it (R10) ----
{
  for s in $HELIX_SKILLS; do
    if [ "$s" = helix ]; then cmd=helix; else cmd=${s%-workflow}; fi
    eng=-; for pair in $HELIX_COMMANDS; do [ "${pair%%:*}" = "$cmd" ] && eng=${pair#*:}; done
    [ "$eng" = - ] && cmd=-
    printf '%s\thelix\tqa\t%s\t%s\n' "$s" "$cmd" "$eng"
  done
  for s in $OLS_SKILLS; do
    cmd=${s%-workflow}; eng=-; for pair in $OLS_COMMANDS; do [ "${pair%%:*}" = "$cmd" ] && eng=${pair#*:}; done
    [ "$eng" = - ] && cmd=-
    printf '%s\tols-qa\tqa\t%s\t%s\n' "$s" "$cmd" "$eng"
  done
  for s in $MM_SKILLS; do printf '%s\tmanual-maker\tmanual\t-\t-\n' "$s"; done
} > "$STAGE/skills.tsv"
full_sha() { git -C "$1" rev-parse --verify "$2^{commit}"; }
python3 "$ROOT/scripts/import/write_manifest.py" "$STAGE/manifest.json" "$STAGE/skills.tsv" \
  "$HELIX_TAG" "$HELIX_SHA" "$(full_sha "$OLS_QA_REPO" "$OLS_SHA")" "$(full_sha "$MANUAL_MAKER_REPO" "$MM_SHA")"
python3 "$ROOT/scripts/import/gen_menu.py" "$DEST" "$STAGE/manifest.json"

# --- qa pack list, generated from what was imported (written only after the swap succeeds) ------
{
  echo "# QA pack — generated by scripts/import/import-upstream.sh (helix + ols-qa workflows under the eng-qa-* commands)."
  echo "# One path per line, relative to the repo root. A trailing slash means the whole directory. Do not hand-edit."
  for s in $HELIX_SKILLS $OLS_SKILLS; do echo ".claude/skills/$s/"; done
  for d in procedures deprecated; do [ -d "$DEST/skills/$d" ] && echo ".claude/skills/$d/"; done
  echo ".claude/references/"
  for d in docs scripts; do [ -d "$DEST/$d" ] && echo ".claude/$d/"; done
  for pair in $HELIX_COMMANDS $OLS_COMMANDS; do echo ".claude/commands/${pair#*:}.md"; done
} > "$STAGE/qa.txt"

# --- overlays: this repo's own edits (the eng-qa menu overlay is retired: the menu is generated above) ----
# to imported files (applied in order; a reject aborts) ----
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

mkdir -p "$ROOT/scripts/packs" && mv "$STAGE/qa.txt" "$ROOT/scripts/packs/qa.txt"
mv "$STAGE/manifest.json" "$ROOT/scripts/import/manifest.json"

echo "imported: helix@$HELIX_SHA ols-qa@$OLS_SHA manual-maker@$MM_SHA -> $LIVE"
