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

# Never let a failed mktemp turn the cleanup trap into `rm -rf` of the current directory.
PROJ=$(mktemp -d) || exit 2
[ -n "$PROJ" ] && [ -d "$PROJ" ] || { echo "error: could not create a temp project" >&2; exit 2; }
PROJ=$(cd "$PROJ" && pwd -P)
case $PROJ in "$ROOT"|"$ROOT"/*|"$HOME"|/) echo "error: refusing unsafe temp project path: $PROJ" >&2; exit 2 ;; esac
OUT="$ROOT/.e2e/$(date +%Y%m%d-%H%M%S)"; mkdir -p "$OUT"
SLUG=$(echo "$PROJ" | sed 's/[^A-Za-z0-9]/-/g')   # transcripts of skill-mode runs land in ~/.claude/projects/$SLUG
[ $KEEP -eq 1 ] || trap 'rm -rf "$PROJ" "$HOME/.claude/projects/$SLUG"' EXIT
"$ROOT/scripts/install-to-project.sh" "$PROJ" --pack all > "$OUT/install.log" || { echo "install failed" >&2; exit 1; }
echo '{"mcpServers":{}}' > "$OUT/no-mcp.json"

# command | mode | target | texts the final reply must contain ("-" = none)
#   read  <file>  : the command must Read that project file (commands route by path)
#   skill <name>  : the command name equals a skill name, so Claude Code expands the project skill itself
# <!-- gen:e2e-cases -->
CASES_QA="eng-qa-catch-ai|read|.claude/skills/catch-ai-workflow/SKILL.md|name: catch-ai-workflow
eng-qa-create-bug|read|.claude/skills/create-bug-workflow/SKILL.md|name: create-bug-workflow
eng-qa|read|.claude/references/menu-text.md|Smoke Test,Content Takedown,TC Review
eng-qa-retest-bug|read|.claude/skills/retest-bug-workflow/SKILL.md|name: retest-bug-workflow
eng-qa-review-result|read|.claude/skills/review-result-workflow/SKILL.md|name: review-result-workflow
eng-qa-taskfolio-log|read|.claude/skills/taskfolio-log-workflow/SKILL.md|name: taskfolio-log-workflow
eng-qa-tc-api-prep|read|.claude/skills/tc-api-prep-workflow/SKILL.md|name: tc-api-prep-workflow
eng-qa-tc-change-format|read|.claude/skills/tc-change-format-workflow/SKILL.md|name: tc-change-format-workflow
eng-qa-tc-fe-prep|read|.claude/skills/tc-fe-prep-workflow/SKILL.md|name: tc-fe-prep-workflow
eng-qa-tc-review|read|.claude/skills/tc-review-workflow/SKILL.md|name: tc-review-workflow
eng-qa-test-data-prep|read|.claude/skills/test-data-prep-workflow/SKILL.md|name: test-data-prep-workflow
eng-qa-testing-ticket|read|.claude/skills/testing-ticket-workflow/SKILL.md|name: testing-ticket-workflow"
# <!-- /gen:e2e-cases -->
CASES="$CASES_QA
manual-maker|skill|manual-maker|-
screen-record|skill|screen-record|-
confluence-docs|skill|confluence-docs|-
flow|read|.claude/skills/flow-guide/SKILL.md|name: flow-guide
pm-prd|skill|pm-prd|-
pm-plan|read|.claude/skills/pm-plan-phase/SKILL.md|name: pm-plan-phase
pm-issue|skill|pm-issue|-
eng-design|read|.claude/skills/eng-system-design/SKILL.md|name: eng-system-design
eng-code|read|.claude/skills/eng-coding/SKILL.md|name: eng-coding
eng-test|skill|eng-test|-
eng-review|read|.claude/skills/eng-pr-review/SKILL.md|name: eng-pr-review
eng-deploy|skill|eng-deploy|-
eng-hotfix|skill|eng-hotfix|-
eng-security|skill|eng-security|-
eng-remote-infra|skill|eng-remote-infra|-
eng-bug-family-hunter|skill|eng-bug-family-hunter|-
eng-business-rule-drift-mapper|skill|eng-business-rule-drift-mapper|-
eng-upgrade-behavior-diff|skill|eng-upgrade-behavior-diff|-
eng-permission-delta-witness|skill|eng-permission-delta-witness|-
eng-pr-slicer|skill|eng-pr-slicer|-
focus-target-update|skill|focus-target-update|-
tc-pyr|skill|tc-pyr|-
qase-run|skill|qase-run|-
pyr-bug-report|skill|pyr-bug-report|-
pyr-close-thread|skill|pyr-close-thread|-
qase-testcase|skill|qase-testcase|-
qase-create-test-run|skill|qase-create-test-run|-
jx|read|.claude/skills/qa-jira-tools/SKILL.md|name: qa-jira-tools
df|read|.claude/skills/qa-jira-tools/SKILL.md|name: qa-jira-tools
jd|read|.claude/skills/qa-jira-tools/SKILL.md|name: qa-jira-tools"

run_case() {
  local cmd=$1 mode=$2 target=$3 texts=$4 prompt persist=--no-session-persistence
  case $cmd:$mode in
    eng-qa:*) prompt="/eng-qa" ;;
    *:read) prompt="/$cmd E2E routing check only: open the skill file this command routes you to with the Read tool, quote its frontmatter name: line verbatim, then stop. Do not ask intake questions." ;;
    *:skill) prompt="/$cmd E2E routing check only: reply with the word ok and stop. Do not ask intake questions."; persist="" ;;
    *) printf '%-26s FAIL unknown mode %s\n' "/$cmd" "$mode"; return ;;
  esac
  # --setting-sources project,local: the project's own settings only (no user hooks/plugins/output style)
  (cd "$PROJ" && claude -p "$prompt" --output-format stream-json --verbose --setting-sources project,local \
      --tools Read,Glob,Grep --strict-mcp-config --mcp-config "$OUT/no-mcp.json" \
      $persist < /dev/null > "$OUT/$cmd.jsonl" 2> "$OUT/$cmd.err")
  [ "$texts" = - ] && texts=""   # "-" = no required text (BSD xargs drops empty arguments)
  local IFS=,; set -- $texts; unset IFS
  # Build the whole line first, then write it once: parallel workers must not interleave partial lines.
  local verdict; verdict=$(python3 "$ROOT/scripts/e2e/check_stream.py" "$OUT/$cmd.jsonl" "$PROJ" "$mode" "$target" "$@" 2>&1)
  printf '%-26s %s\n' "/$cmd" "$verdict"
}
export -f run_case; export PROJ OUT ROOT

echo "project: $PROJ"; echo "evidence: $OUT"
echo "$CASES" | while IFS='|' read -r c m t x; do printf '%s\0%s\0%s\0%s\0' "$c" "$m" "$t" "${x:--}"; done \
  | xargs -0 -n 4 -P 4 bash -c 'run_case "$0" "$1" "$2" "$3"' | tee "$OUT/summary.txt"
pass=$(grep -cE '^/[^ ]+ +PASS ' "$OUT/summary.txt"); total=$(echo "$CASES" | wc -l | tr -d ' ')
echo "e2e: $pass/$total PASS"
[ "$pass" -eq "$total" ]
