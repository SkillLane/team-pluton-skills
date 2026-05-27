#!/usr/bin/env bash
# Sync this plugin into the local Claude Code plugin cache.
# Run after `git pull` to pick up skill updates without reinstalling.
#
# Usage:
#   ./scripts/sync-cache.sh             # sync to local cache
#   ./scripts/sync-cache.sh --hook      # install as post-merge git hook
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PLUGIN_JSON="${REPO_ROOT}/.claude-plugin/plugin.json"
CACHE_ROOT="${HOME}/.claude/plugins/cache/local"

# ── helpers ──────────────────────────────────────────────────────────────────
die() { echo "❌  $*" >&2; exit 1; }
info() { echo "→  $*"; }

# ── read version + name from plugin.json ─────────────────────────────────────
[[ -f "$PLUGIN_JSON" ]] || die "plugin.json not found at ${PLUGIN_JSON}"

read_json() {
  local key="$1"
  if command -v python3 &>/dev/null; then
    python3 -c "import json,sys; print(json.load(open('${PLUGIN_JSON}'))['${key}'])"
  elif command -v jq &>/dev/null; then
    jq -r ".${key}" "${PLUGIN_JSON}"
  else
    # POSIX-safe sed fallback (macOS + Linux)
    sed -n "s/.*\"${key}\": \"\([^\"]*\)\".*/\1/p" "${PLUGIN_JSON}" | head -1
  fi
}

VERSION=$(read_json version)
PLUGIN_NAME=$(read_json name)

[[ -n "$VERSION" ]] || die "Could not read version from plugin.json"
[[ -n "$PLUGIN_NAME" ]] || die "Could not read name from plugin.json"

DEST="${CACHE_ROOT}/${PLUGIN_NAME}/${VERSION}"

# ── install-as-hook mode ──────────────────────────────────────────────────────
if [[ "${1:-}" == "--hook" ]]; then
  HOOK_FILE="${REPO_ROOT}/.git/hooks/post-merge"
  cat > "$HOOK_FILE" <<'HOOK'
#!/usr/bin/env bash
"$(git rev-parse --show-toplevel)/scripts/sync-cache.sh"
HOOK
  chmod +x "$HOOK_FILE"
  echo "✅  post-merge hook installed — cache will sync automatically after git pull"
  exit 0
fi

# ── sync ─────────────────────────────────────────────────────────────────────
info "Plugin : ${PLUGIN_NAME} v${VERSION}"
info "Source : ${REPO_ROOT}"
info "Dest   : ${DEST}"

mkdir -p "$DEST"

rsync -a --delete \
  --exclude='.git' \
  --exclude='.worktrees' \
  --exclude='scripts' \
  --exclude='docs' \
  --exclude='node_modules' \
  "${REPO_ROOT}/" "${DEST}/"

echo "✅  Synced ${PLUGIN_NAME} v${VERSION} → ${DEST}"
echo "   Restart Claude Code to pick up the changes."
