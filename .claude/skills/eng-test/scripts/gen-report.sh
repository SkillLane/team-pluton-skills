#!/usr/bin/env bash
# Generate Test Execution Report skeleton (Output Template from REFERENCE.md)
#
# Usage: bash scripts/gen-report.sh <type> "<scope>"
# Example: bash scripts/gen-report.sh unit "billing module — calculateDiscount function"
#
# Output: markdown report skeleton ready to fill in results

set -euo pipefail

TYPE="${1:-}"
SCOPE="${2:-}"

if [[ -z "$TYPE" || -z "$SCOPE" ]]; then
    echo "Usage: bash gen-report.sh <type> \"<scope>\""
    echo ""
    echo "Types: unit | integration | perf | e2e | sanity"
    echo ""
    echo "Example:"
    echo "  bash gen-report.sh unit \"billing module — calculateDiscount function\""
    echo "  bash gen-report.sh integration \"order API — CRUD + pagination\""
    exit 1
fi

case "$TYPE" in
    unit|integration|perf|e2e|sanity) ;;
    *)
        echo "Error: invalid type '$TYPE'"
        echo "Must be: unit | integration | perf | e2e | sanity"
        exit 1
        ;;
esac

DATE=$(date +%Y-%m-%d)

cat <<REPORT
## Test Execution Report

**Type:** ${TYPE}
**Date:** ${DATE}
**Scope:** ${SCOPE}

### Results

| Status | Count |
|--------|-------|
| ✅ Passed | <!-- TODO: fill --> |
| ❌ Failed | <!-- TODO: fill --> |
| ⏭ Skipped (มีเหตุผล) | <!-- TODO: fill --> |

### Failed Tests (ถ้ามี)

| # | Test Case | Error | Root Cause | Action |
|---|-----------|-------|-----------|--------|
| <!-- TODO: fill if any failed --> | | | | |

### Test Cases Changed (ถ้ามี)

| Action | Test Case | เหตุผล |
|--------|-----------|--------|
| <!-- TODO: fill if any changed --> | | |

### Verdict

**<!-- TODO: PASS or FAIL -->** — <!-- TODO: สรุป 1 บรรทัด -->
REPORT
