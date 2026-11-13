#!/usr/bin/env bash
# Tests for scripts/sync-release-notes.py (spec helix-sync R13). Throwaway repo copy; bash + python3 only.
set -uo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
FIX="$ROOT/scripts/tests/fixtures/helix-sync-docs"
RUN="python3 $ROOT/scripts/sync-release-notes.py"
W=$(mktemp -d) || exit 2
trap 'rm -rf "$W"' EXIT
pass=0; fail=0
ok()  { pass=$((pass+1)); echo "  ok   $1"; }
bad() { fail=$((fail+1)); echo "  FAIL $1"; [ -z "${2:-}" ] || echo "$2" | sed 's/^/       /' | head -10; }
mk() { # throwaway repo: plugin files, README badge, changelog dir, manifest
  rm -rf "$W/r"; mkdir -p "$W/r/.claude-plugin" "$W/r/docs/changelog" "$W/r/scripts/import"
  printf '{\n  "name": "x",\n  "version": "1.2.3"\n}\n' > "$W/r/.claude-plugin/plugin.json"
  printf '{\n  "metadata": {\n    "version": "1.2.3"\n  },\n  "plugins": [{\n      "version": "1.2.3"\n  }]\n}\n' > "$W/r/.claude-plugin/marketplace.json"
  printf '# T\n![Version](https://img.shields.io/badge/version-1.2.3-blue)\n' > "$W/r/README.md"
  cp "$ROOT/docs/changelog/CHANGELOG_TEMPLATE.md" "$W/r/docs/changelog/"
  printf 'doc-version: 4.5.6\n' > "$W/r/docs/AI Agent Flow.md"
  cp "$FIX/manifest.json" "$W/r/scripts/import/manifest.json"
}

mk; cp "$ROOT/docs/changelog/20260927_helix.md" "$W/r/docs/changelog/"
out=$($RUN --root "$W/r" --old v9.9.8 --new v9.9.9 --date 2026-11-14 2>&1) && ok "runs against an existing helix changelog" || bad "runs" "$out"
n=$(ls "$W/r/docs/changelog" | grep -c '_helix.md$')
[ "$n" -eq 1 ] && [ -f "$W/r/docs/changelog/20261114_helix.md" ] && ok "exactly one helix changelog file, renamed to the entry date" || bad "one file renamed" "$(ls $W/r/docs/changelog)"
f="$W/r/docs/changelog/20261114_helix.md"
grep -q 'sync Helix v9.9.8 → v9.9.9' "$f" && grep -q '^## 2026-11-14 — sync Helix' "$f" && grep -q 'import QA (helix' "$f" && ok "new entry added, old entry kept" || bad "entry added"
first_sec=$(grep -n '^## 20' "$f" | head -1)
echo "$first_sec" | grep -q '2026-11-14' && ok "newest entry on top" || bad "newest on top" "$first_sec"
v=$(grep -c '"version": "1.2.4"' "$W/r/.claude-plugin/plugin.json"); m=$(grep -c '"version": "1.2.4"' "$W/r/.claude-plugin/marketplace.json")
[ "$v" -eq 1 ] && [ "$m" -eq 2 ] && grep -q 'version-1.2.4-blue' "$W/r/README.md" && ok "plugin.json, marketplace.json, README badge bumped patch" || bad "versions bumped" "plugin=$v market=$m"
grep -q 'doc-version: 4.5.6' "$W/r/docs/AI Agent Flow.md" && ok "doc version untouched (its workflow only fires on that file)" || bad "doc version untouched"

mk
out=$($RUN --root "$W/r" --old v1.0.0 --new v1.0.1 --date 2026-11-14 2>&1) && [ -f "$W/r/docs/changelog/20261114_helix.md" ] && grep -q '^# helix (Helix)' "$W/r/docs/changelog/20261114_helix.md" && ok "creates the changelog from the template when none exists" || bad "created from template" "$out"

mk; $RUN --root "$W/r" --old v1 --new v2 --date 2026-11-14 >/dev/null; $RUN --root "$W/r" --old v2 --new v3 --date 2026-11-14 >/dev/null
[ "$(grep -c '^## 2026-11-14' "$W/r/docs/changelog/20261114_helix.md")" -eq 2 ] && grep -q 'version-1.2.5-blue' "$W/r/README.md" && ok "second sync the same day adds a second entry and bumps again" || bad "second run"

mk; rm "$W/r/scripts/import/manifest.json"
$RUN --root "$W/r" --old a --new b >/dev/null 2>&1; [ $? -eq 2 ] && ok "missing manifest fails, nothing bumped" && grep -q '"version": "1.2.3"' "$W/r/.claude-plugin/plugin.json" || bad "missing manifest fails"

echo "test_sync_release_notes: $pass passed, $fail failed"
[ $fail -eq 0 ]
