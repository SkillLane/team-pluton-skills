#!/usr/bin/env bash
# Build the Pyrite-ready tree of the Helix QA skills (Spec: docs/sdd/pyrite-sync R4-R13, R15).
#
# Usage: scripts/export/export-pyrite.sh --pyrite-root <dir> [--repo <dir>] [--helix-paths <file>] [--meta <file>] <out-dir>
#
#   --pyrite-root  the Pyrite checkout the tree will land in as <pyrite-root>/.claude/ (links leaving the tree are
#                  checked against it)
#   --repo         this repo's root (default: the repo this script lives in)
#   --helix-paths  the Helix release tree listing (`git ls-tree -r --name-only <pin>`); default: fetched from the
#                  public Helix repo at the pin in scripts/import/manifest.json (no credential, metadata only)
#   --meta         write {"source_commit", "plugin_version", "files"} as JSON for the Pyrite lock (R15)
#   <out-dir>      created only when every step passes; must not exist, or be empty
#
# Steps: select (select_files.py) -> copy into a temp dir -> rewrite (rewrite_pyrite.py) -> gates check_leak.py,
# check_links.py, check_shape.py -> move the temp dir to <out-dir>. Prints the exported paths (relative to .claude/)
# on stdout; logs go to stderr. Exit 0 = exported, 1 = a step failed (no <out-dir>, temp removed), 2 = usage error.
set -uo pipefail

HERE=$(cd "$(dirname "$0")" && pwd)
REPO=$(cd "$HERE/../.." && pwd)
HELIX_URL=https://github.com/Thitic9203/helix
PYRITE="" LISTING="" META="" OUT=""

usage() { sed -n '3,4p' "$0" | sed 's/^# //' >&2; exit 2; }
while [ $# -gt 0 ]; do
  case $1 in
    --repo) REPO=${2:-}; shift 2 ;;
    --pyrite-root) PYRITE=${2:-}; shift 2 ;;
    --helix-paths) LISTING=${2:-}; shift 2 ;;
    --meta) META=${2:-}; shift 2 ;;
    -*) echo "export-pyrite: unknown option $1" >&2; usage ;;
    *) [ -z "$OUT" ] || usage; OUT=$1; shift ;;
  esac
done
[ -n "$OUT" ] && [ -n "$PYRITE" ] || usage
[ -d "$PYRITE" ] || { echo "export-pyrite: no Pyrite checkout at $PYRITE" >&2; exit 2; }
[ -d "$REPO/.claude" ] || { echo "export-pyrite: no .claude/ in $REPO" >&2; exit 2; }
if [ -e "$OUT" ] && [ -n "$(ls -A "$OUT" 2>/dev/null)" ]; then echo "export-pyrite: $OUT exists and is not empty" >&2; exit 2; fi

WORK=$(mktemp -d "${TMPDIR:-/tmp}/export-pyrite.XXXXXX") || exit 1
cleanup() { rm -rf "$WORK"; }
trap cleanup EXIT
fail() { echo "export-pyrite: FAILED at $1" >&2; exit 1; }

# 1. Helix tree listing at the manifest pin
if [ -z "$LISTING" ]; then
  SHA=$(python3 -c "import json,sys;print(json.load(open(sys.argv[1]))['helix']['sha'])" "$REPO/scripts/import/manifest.json") \
    || fail "reading the Helix pin from scripts/import/manifest.json"
  git init -q "$WORK/helix" \
    && git -C "$WORK/helix" fetch -q --depth 1 --filter=blob:none "$HELIX_URL" "$SHA" \
    && git -C "$WORK/helix" ls-tree -r --name-only FETCH_HEAD > "$WORK/helix-paths.txt" \
    || fail "fetching the Helix tree listing for $SHA"
  LISTING=$WORK/helix-paths.txt
fi

# 2. select
python3 "$HERE/select_files.py" "$REPO" "$LISTING" > "$WORK/files.txt" || fail "select_files"

# 3. copy into the temp tree
TREE=$WORK/tree
mkdir -p "$TREE"
while IFS= read -r f; do
  [ -n "$f" ] || continue
  mkdir -p "$TREE/$(dirname "$f")" && cp -p "$REPO/.claude/$f" "$TREE/$f" || fail "copying $f"
done < "$WORK/files.txt"

# 4. rewrite, 5. gates (each names itself on failure)
python3 "$HERE/rewrite_pyrite.py" "$TREE" >&2 || fail "rewrite_pyrite"
python3 "$HERE/check_leak.py" "$TREE" >&2 || fail "check_leak (attribution left in the tree)"
python3 "$HERE/check_links.py" "$TREE" "$PYRITE" >&2 || fail "check_links (broken relative links)"
python3 "$HERE/check_shape.py" "$TREE" >&2 || fail "check_shape (skill shape)"

# 6. meta for the Pyrite lock
if [ -n "$META" ]; then
  COMMIT=$(git -C "$REPO" rev-parse HEAD 2>/dev/null) || fail "reading the source commit (is $REPO a git checkout?)"
  python3 - "$REPO/.claude-plugin/plugin.json" "$COMMIT" "$(grep -c . "$WORK/files.txt")" "$META" <<'PY' || fail "writing meta"
import json, sys
plugin, commit, count, out = sys.argv[1:]
version = json.load(open(plugin))["version"]
with open(out, "w") as fh:
    json.dump({"source_commit": commit, "plugin_version": version, "files": int(count)}, fh, indent=2, sort_keys=True)
    fh.write("\n")
PY
fi

# 7. publish: the output appears only now, in one move
[ -d "$OUT" ] && rmdir "$OUT"
mkdir -p "$(dirname "$OUT")" && mv "$TREE" "$OUT" || fail "moving the tree to $OUT"
cat "$WORK/files.txt"
