#!/usr/bin/env bash
# install-to-project.sh never ships *.local.md (private per-user values) and leaves a project's own copy alone.
set -uo pipefail
. "$(dirname "$0")/lib.sh"

SRC=$(t_tmp) DST=$(t_tmp)
cp -R "$REPO_ROOT/.claude" "$REPO_ROOT/.claude-plugin" "$REPO_ROOT/scripts" "$SRC/"
REL=.claude/skills/focus-target-update/references
echo "private-id" > "$SRC/$REL/team-config.local.md"

t_check "install --pack pm-eng" bash "$SRC/scripts/install-to-project.sh" "$DST" --pack pm-eng
t_check "team-config.md is shipped" test -f "$DST/$REL/team-config.md"
t_check "team-config.local.md is not shipped" test ! -e "$DST/$REL/team-config.local.md"
echo "project-id" > "$DST/$REL/team-config.local.md"
t_check "re-install with a local config in the project" bash "$SRC/scripts/install-to-project.sh" "$DST" --pack pm-eng
t_check "the project's own local config is untouched" grep -qx "project-id" "$DST/$REL/team-config.local.md"

t_finish
