#!/usr/bin/env bash
# End-to-end check: install every pack into a scratch project, then run each slash command headlessly with
# `claude -p` and assert (from stream-json tool events) that it opened the project's own skill file.
#
# Usage: scripts/e2e/run-e2e.sh [--keep]     (needs a logged-in `claude` CLI; not run in CI)
#
# Safety: each run gets only the Read/Glob/Grep tools and no MCP servers, so no command can write files,
# run shell commands, or reach Jira/Slack/Confluence. Output: scripts/e2e/../../.e2e/<timestamp>/ (gitignored).
set -uo pipefail

ROOT=$(cd "$(dirname "$0")/../.." && pwd)
KEEP=0; [ "${1:-}" = --keep ] && KEEP=1
claude auth status 2>/dev/null | grep -q '"loggedIn": true' || { echo "error: claude CLI is not logged in (run: claude auth login)" >&2; exit 2; }

PROJ=$(mktemp -d); PROJ=$(cd "$PROJ" && pwd -P)
OUT="$ROOT/.e2e/$(date +%Y%m%d-%H%M%S)"; mkdir -p "$OUT"
[ $KEEP -eq 1 ] || trap 'rm -rf "$PROJ"' EXIT
"$ROOT/scripts/install-to-project.sh" "$PROJ" --pack all > "$OUT/install.log" || { echo "install failed" >&2; exit 1; }
echo '{"mcpServers":{}}' > "$OUT/no-mcp.json"

# command | expected file read (relative to project) | texts the final reply must contain
CASES="eng-qa|.claude/references/menu-text.md|Smoke Test,Content Takedown,TC Review
eng-qa-tc-fe-prep|.claude/skills/tc-fe-prep-workflow/SKILL.md|
eng-qa-tc-api-prep|.claude/skills/tc-api-prep-workflow/SKILL.md|
eng-qa-tc-review|.claude/skills/tc-review-workflow/SKILL.md|
eng-qa-testing-ticket|.claude/skills/testing-ticket-workflow/SKILL.md|
eng-qa-retest-bug|.claude/skills/retest-bug-workflow/SKILL.md|
eng-qa-create-bug|.claude/skills/create-bug-workflow/SKILL.md|
eng-qa-catch-ai|.claude/skills/catch-ai-workflow/SKILL.md|
eng-qa-smoke-test|.claude/skills/smoke-test-workflow/SKILL.md|
eng-qa-test-data-prep|.claude/skills/test-data-prep-workflow/SKILL.md|
eng-qa-review-result|.claude/skills/review-result-workflow/SKILL.md|
eng-qa-content-takedown|.claude/skills/content-takedown-workflow/SKILL.md|
manual-maker|.claude/skills/manual-maker/SKILL.md|
screen-record|.claude/skills/screen-record/SKILL.md|
confluence-docs|.claude/skills/confluence-docs/SKILL.md|"

run_case() {
  local cmd=$1 expect=$2 texts=$3 prompt
  if [ "$cmd" = eng-qa ]; then prompt="/eng-qa"
  else prompt="/$cmd E2E routing check only: open the workflow file this command routes you to, state its path, then stop. Do not ask intake questions."; fi
  (cd "$PROJ" && claude -p "$prompt" --output-format stream-json --verbose \
      --tools Read,Glob,Grep --strict-mcp-config --mcp-config "$OUT/no-mcp.json" \
      --no-session-persistence < /dev/null > "$OUT/$cmd.jsonl" 2> "$OUT/$cmd.err")
  [ "$texts" = - ] && texts=""   # "-" = no required text (BSD xargs drops empty arguments)
  local IFS=,; set -- $texts; unset IFS
  printf '%-26s ' "/$cmd"
  python3 "$ROOT/scripts/e2e/check_stream.py" "$OUT/$cmd.jsonl" "$PROJ" "$expect" "$@"
}
export -f run_case; export PROJ OUT ROOT

echo "project: $PROJ"; echo "evidence: $OUT"
echo "$CASES" | while IFS='|' read -r c e t; do printf '%s\0%s\0%s\0' "$c" "$e" "${t:--}"; done \
  | xargs -0 -n 3 -P 4 bash -c 'run_case "$0" "$1" "$2"' | tee "$OUT/summary.txt"
pass=$(grep -c '^/.* PASS' "$OUT/summary.txt"); total=$(echo "$CASES" | wc -l | tr -d ' ')
echo "e2e: $pass/$total PASS"
[ "$pass" -eq "$total" ]
