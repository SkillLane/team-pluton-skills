#!/usr/bin/env bash
# Install one or more skill packs from this template repo into a project's .claude/ folder.
#
# Usage: scripts/install-to-project.sh <project-dir> --pack <qa|manual|pm-eng|all>[,<pack>...] [--dry-run] [--force]
#
#   qa      /eng-qa menu + 11 eng-qa-* workflows (helix skills, shared references)
#   manual  /manual-maker, /screen-record, /confluence-docs (+ section writer/reviewer agents)
#   pm-eng  /flow, pm-*, eng-* (the original AI Agent Flow)
#   all     every pack above
#
# Only writes under <project-dir>/.claude/. Never deletes a file. Records what it installed in
# <project-dir>/.claude/team-pluton-skills.lock (sha256 per file), which makes re-runs safe:
#   NEW       file absent in the project                          -> copied
#   SAME      project file already identical                      -> untouched
#   UPDATED   project file unchanged since the last install       -> replaced with the new version
#   CONFLICT  project file edited locally (or not from this repo) -> left alone; replaced only with --force
#   ORPHAN    file in the old lock that the pack (or the whole template) no longer ships -> reported, never deleted
# Exit codes: 0 ok · 2 usage error · 3 conflicts left unresolved.
set -euo pipefail

usage() { sed -n '2,18p' "$0" | sed 's/^# \{0,1\}//' >&2; exit 2; }

ROOT=$(cd "$(dirname "$0")/.." && pwd)
TARGET="" PACKS="" DRY=0 FORCE=0
while [ $# -gt 0 ]; do
  case $1 in
    --pack) [ $# -ge 2 ] || usage; PACKS=$2; shift 2 ;;
    --pack=*) PACKS=${1#--pack=}; shift ;;
    --dry-run) DRY=1; shift ;;
    --force) FORCE=1; shift ;;
    -h|--help) usage ;;
    -*) echo "unknown option: $1" >&2; usage ;;
    *) [ -z "$TARGET" ] || usage; TARGET=$1; shift ;;
  esac
done
[ -n "$TARGET" ] && [ -n "$PACKS" ] || usage
[ -d "$TARGET" ] || { echo "error: project dir not found: $TARGET" >&2; exit 2; }
TARGET=$(cd "$TARGET" && pwd)
[ "$TARGET" != "$ROOT" ] || { echo "error: target is this template repo itself" >&2; exit 2; }

set -f   # no globbing from here on: pack paths are data, never patterns
[ "$PACKS" = all ] && PACKS=qa,manual,pm-eng
PACK_LIST=$(echo "$PACKS" | tr ',' ' ')
for p in $PACK_LIST; do
  case $p in *[!a-z0-9-]*) echo "error: invalid pack name '$p' (qa, manual, pm-eng, all)" >&2; exit 2 ;; esac
  [ -f "$ROOT/scripts/packs/$p.txt" ] || { echo "error: unknown pack '$p' (qa, manual, pm-eng, all)" >&2; exit 2; }
done

VERSION=$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' "$ROOT/.claude-plugin/plugin.json" | head -1)
LOCK="$TARGET/.claude/team-pluton-skills.lock"

# Manifest entries; a directory entry always ends in "/" so it never claims a sibling with the same prefix.
entries() {
  sed -e '/^#/d' -e '/^[[:space:]]*$/d' "$ROOT/scripts/packs/$1.txt" | while IFS= read -r e; do
    if [ -d "$ROOT/$e" ]; then echo "${e%/}/"; else echo "$e"; fi
  done
}
for p in $PACK_LIST; do
  for entry in $(entries "$p"); do
    case $entry in
      */../*|*/..|*/./*) echo "error: $p.txt entry must not contain . or .. segments: $entry" >&2; exit 2 ;;
      .claude/*) ;;
      *) echo "error: $p.txt entry outside .claude/: $entry" >&2; exit 2 ;;
    esac
    [ -e "$ROOT/$entry" ] || { echo "error: $p.txt lists a missing path: $entry" >&2; exit 2; }
  done
done
# Expand pack manifests to a sorted, de-duplicated file list (repo-relative, all under .claude/).
# *.local.md holds one user's private values (ids, handles): it never leaves this checkout.
FILES=$(for p in $PACK_LIST; do
  for entry in $(entries "$p"); do
    if [ -d "$ROOT/$entry" ]; then (cd "$ROOT" && find "${entry%/}" -type f ! -name '.DS_Store' ! -name '*.local.md'); else echo "$entry"; fi
  done
done | sort -u)
if echo "$FILES" | grep -q '[[:space:]]'; then echo "error: pack contains a path with whitespace" >&2; exit 2; fi

# Refuse to write through symlinks: a linked .claude/ or subdirectory would put files outside the project.
for f in $FILES; do
  path=$TARGET
  for part in $(echo "$f" | tr '/' ' '); do
    path=$path/$part
    if [ -L "$path" ]; then echo "error: $path is a symlink; refusing to write through it" >&2; exit 2; fi
    [ -e "$path" ] || break
  done
done

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
: > "$WORK/lock"; [ -f "$LOCK" ] && grep -v '^#' "$LOCK" > "$WORK/lock" || true
: > "$WORK/dst"
(cd "$ROOT" && shasum -a 256 $FILES) > "$WORK/src"
EXISTING=$(cd "$TARGET" && for f in $FILES; do [ -f "$f" ] && echo "$f"; done || true)
[ -z "$EXISTING" ] || (cd "$TARGET" && shasum -a 256 $EXISTING) > "$WORK/dst"
for p in $PACK_LIST; do entries "$p"; done > "$WORK/prefixes"

# One pass decides every file: <action> <src-sha> <lock-sha|-> <path>
awk -v force=$FORCE '
  FILENAME == ARGV[1] { lock[$2] = $1; next }
  FILENAME == ARGV[2] { dst[$2] = $1; next }
  {
    p = $2; s = $1
    if (!(p in dst)) a = "NEW"
    else if (dst[p] == s) a = "SAME"
    else if ((p in lock) && dst[p] == lock[p]) a = "UPDATED"
    else if (force) a = "FORCED"
    else a = "CONFLICT"
    print a, s, ((p in lock) ? lock[p] : "-"), p
  }' "$WORK/lock" "$WORK/dst" "$WORK/src" > "$WORK/plan"

n_new=0 n_same=0 n_upd=0 n_conf=0 n_forced=0
: > "$WORK/newlock"
while read -r action s_src s_lock f; do
  case $action in
    NEW|UPDATED|FORCED)
      if [ $DRY -eq 0 ]; then mkdir -p "$(dirname "$TARGET/$f")"; cp "$ROOT/$f" "$TARGET/$f"; fi
      echo "$s_src  $f" >> "$WORK/newlock" ;;
    SAME) echo "$s_src  $f" >> "$WORK/newlock" ;;
    CONFLICT) [ "$s_lock" = - ] || echo "$s_lock  $f" >> "$WORK/newlock" ;;
  esac
  case $action in
    NEW) n_new=$((n_new+1)) ;; SAME) n_same=$((n_same+1)) ;; UPDATED) n_upd=$((n_upd+1)) ;;
    FORCED) n_forced=$((n_forced+1)) ;; CONFLICT) n_conf=$((n_conf+1)) ;;
  esac
  [ "$action" = SAME ] || echo "$action  $f"
done < "$WORK/plan"

# Entries from earlier installs that this run does not ship: keep them (other packs), report orphans: files under
# these packs' entries, and files no pack of this template ships any more (a file entry dropped from a manifest).
find "$ROOT/scripts/packs" -name '*.txt' | while IFS= read -r p; do entries "$(basename "$p" .txt)"; done > "$WORK/allprefixes"
# A lock entry whose file the project already deleted is dropped, so a removed orphan stops being reported.
while read -r _ f; do [ -e "$TARGET/$f" ] && echo "$f"; done < "$WORK/lock" > "$WORK/present"
awk -v out="$WORK/newlock" '
  FILENAME == ARGV[1] { shipped[$2] = 1; next }
  FILENAME == ARGV[2] { pre[++n] = $0; next }
  FILENAME == ARGV[3] { all[++m] = $0; next }
  FILENAME == ARGV[4] { present[$0] = 1; next }
  !($2 in shipped) && ($2 in present) {
    print $1 "  " $2 >> out
    orphan = 0
    for (i = 1; i <= n; i++) if (index($2, pre[i]) == 1) { orphan = 1; break }
    if (!orphan) { orphan = 1; for (i = 1; i <= m; i++) if (index($2, all[i]) == 1) { orphan = 0; break } }
    if (orphan) print "ORPHAN  " $2 " (no longer shipped — not deleted)"
  }' "$WORK/src" "$WORK/prefixes" "$WORK/allprefixes" "$WORK/present" "$WORK/lock"

if [ $DRY -eq 0 ]; then
  mkdir -p "$TARGET/.claude"
  OLD_PACKS=$([ -f "$LOCK" ] && sed -n '1s/.* packs=\([a-z0-9,-]*\).*/\1/p' "$LOCK" | tr ',' ' ' || true)
  ALL_PACKS=$(for q in $OLD_PACKS $PACK_LIST; do echo "$q"; done | sort -u | paste -sd, -)
  { echo "# team-pluton-skills install lock — do not edit. version=$VERSION packs=$ALL_PACKS"
    sort -k2 -u "$WORK/newlock"; } > "$LOCK"
fi

echo "summary: new=$n_new updated=$n_upd same=$n_same forced=$n_forced conflict=$n_conf$([ $DRY -eq 1 ] && echo ' (dry-run, nothing written)')"
if [ $n_conf -gt 0 ]; then
  echo "conflicts: the files above were edited in the project; review them, then re-run with --force to take the template version." >&2
  exit 3
fi
