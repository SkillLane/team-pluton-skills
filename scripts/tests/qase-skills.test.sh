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

t_check "a leading status code, decimal or time is not a list number" python3 -c "
import sys; sys.path.insert(0, '$TC')
from qase_common import parse_numbered_list as p
for s in ('200: success', '404 - Not found', '1.5 seconds', '10:30 open', '10 - 20 users'):
    assert p(s) == [s], (s, p(s))
assert p('1.เปิดหน้า\n2) b\nStep 3: c\n4 -') == ['เปิดหน้า', 'b', 'c', '']
assert p('1. 5 items\n2. x') == ['5 items', 'x']
"

t_check "ids with a space are matched as duplicates, other ids are not" python3 -c "
import sys; sys.path.insert(0, '$TC')
import import_to_qase as i, map_sheet_ids_to_qase as m
class C:
    def list_cases(self, code, suite): return [{'id': 7, 'title': 'Login', 'suite_id': 1, 'description': 'Original ID: TC 01\nbody'}]
find = lambda sid: i.find_duplicate(i.index_existing(C(), 'MAP', 1), {'title': 'Login', 'source_id': sid})
assert find('TC 01')['id'] == 7 and find('TC  01')['id'] == 7
assert find('TC 02') is None and find('TC') is None
assert m.load_cases(C(), 'MAP', 1)[0]['orig'] == 'TC 01'
"

t_check "same-title cases without ids are flagged for a look, not called an id match" python3 -c "
import sys; sys.path.insert(0, '$TC')
from map_sheet_ids_to_qase import pick_case
case = lambda n, orig: {'id': n, 'title': 'login', 'full': '', 'orig': orig, 'used': False}
assert pick_case([case(1, ''), case(2, '')], 'login', '')[1] == 'title (several cases with this title)'
hit, how = pick_case([case(1, '001'), case(2, '002')], 'login', 'TC_002')
assert (hit['id'], how) == (2, 'title+id')
"

W=$(t_tmp)
t_check "a quoted word after the first 4096 characters keeps its columns" python3 -c "
import sys; sys.path.insert(0, '$TC')
from pathlib import Path
from convert_to_qase import read_table
q = chr(34)
f = Path('$W/late.csv')
f.write_text('title,steps\n' + f'{q}c, d{q},{q}y{q}\n' * 600 + f'{q}say {q}{q}hi{q}{q}, ok{q},{q}z{q}\n', encoding='utf-8')
assert read_table(f, None)[0][-1] == [f'say {q}hi{q}, ok', 'z']
f.write_text('title;steps\na;b\n', encoding='utf-8')
assert read_table(f, None)[0] == [['title', 'steps'], ['a', 'b']]
"

t_check "comma- or semicolon-separated result links stay separate and clean" python3 -c "
import sys; sys.path.insert(0, '$RUN')
from create_test_run import URL
want = ['https://a.co/1', 'https://a.co/2']
for cell in ('https://a.co/1, https://a.co/2', 'https://a.co/1,https://a.co/2', 'https://a.co/1;\nhttps://a.co/2;'):
    assert URL.findall(cell) == want, (cell, URL.findall(cell))
assert URL.findall('https://a.co/x?ids=1,2') == ['https://a.co/x?ids=1,2']
"

t_check "project code keeps its case; upper case is tried only after a 404" python3 -c "
import sys; sys.path.insert(0, '$TC')
from qase_api import QaseClient, QaseError, project_code
assert project_code('https://app.qase.io/project/Pyrite') == 'Pyrite'
class C(QaseClient):
    def get_project(self, code):
        if code not in ('Pyrite', 'MAP'): raise QaseError(404, 'not found')
        return {'title': code}
c = C(token='x')
assert c.open_project('Pyrite')[0] == 'Pyrite' and c.open_project('map')[0] == 'MAP'
"

t_check "a timeout while reading: POST is not sent again, GET is retried" python3 -c "
import socket, sys; sys.path.insert(0, '$TC')
import qase_api as q
calls = []
def slow(req, timeout):
    calls.append(req.get_method()); raise socket.timeout('timed out')
q.urllib.request.urlopen = slow
c = q.QaseClient(token='x', max_retries=2, sleep=lambda s: None)
for method, n in (('POST', 1), ('GET', 3)):
    calls.clear()
    try: c.request(method, '/x')
    except q.QaseError as e: assert ('not sent again' in str(e)) == (method == 'POST')
    else: raise SystemExit('no error')
    assert len(calls) == n, calls
"

t_finish
