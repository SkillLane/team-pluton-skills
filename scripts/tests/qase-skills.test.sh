#!/usr/bin/env bash
# qase-testcase and qase-create-test-run: both skills ship the same qase_api.py, every script starts offline
# (--help, no token, no network), and the API client never sends a POST twice after a 5xx. Needs bash + python3.
set -uo pipefail
. "$(dirname "$0")/lib.sh"

TC=$REPO_ROOT/.claude/skills/qase-testcase/scripts
RUN=$REPO_ROOT/.claude/skills/qase-create-test-run/scripts
export PYTHONDONTWRITEBYTECODE=1

t_check "both skills ship an identical qase_api.py" cmp "$TC/qase_api.py" "$RUN/qase_api.py"

for s in "$TC/convert_to_qase.py" "$TC/import_to_qase.py" "$TC/map_sheet_ids_to_qase.py" "$RUN/create_test_run.py"; do
  t_check "$(basename "$s") --help runs offline" env -u QASE_API_TOKEN -u QASE_TOKEN python3 "$s" --help
done

t_check "429 is retried for every method, 5xx only for reads, never for a POST" python3 -c "
import sys; sys.path.insert(0, '$TC')
from qase_api import may_retry
assert may_retry('POST', 429) and may_retry('GET', 429)
assert may_retry('GET', 502) and may_retry('PATCH', 503)
assert not may_retry('POST', 500) and not may_retry('POST', 502)
assert not may_retry('GET', 404)
"

t_check "API base must be https (plain http only for a local test server)" python3 -c "
import sys; sys.path.insert(0, '$TC')
from qase_api import QaseError, validate_base_url
assert validate_base_url('https://api.qase.io/v1/') == 'https://api.qase.io/v1'
assert validate_base_url('http://127.0.0.1:8080/v1') == 'http://127.0.0.1:8080/v1'
try:
    validate_base_url('http://api.qase.io/v1')
except QaseError:
    pass
else:
    raise SystemExit('http:// was accepted')
"

t_check ".env lines: export prefix, quotes and inline comments" python3 -c "
import sys; sys.path.insert(0, '$TC')
from qase_api import parse_dotenv_line as p
assert p('export QASE_API_TOKEN=abc') == ('QASE_API_TOKEN', 'abc')
assert p('QASE_PROJECT_CODE=MAP # project') == ('QASE_PROJECT_CODE', 'MAP')
assert p('QASE_A=\"x # kept\"  # note') == ('QASE_A', 'x # kept')
assert p('# QASE_B=no') is None
"

t_finish
