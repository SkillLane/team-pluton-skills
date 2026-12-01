# Spec: test fixtures must not lose lines under load

> Status: owner asked for the fix on 27/Nov/2026 ("แก้ flaky ต่อหลัง merge #62"). Root cause reproduced on
> origin/main `e6318ea` by a stress run (900 builds: 4 short listings before the fix, 0 after).

## Problem

`scripts/tests/export-lib.sh` feeds `_export_cmd` through process substitution (`read ... < <(_export_cmd ...)`)
inside a brace group piped into `sort`. On macOS `/bin/bash` 3.2.57 the substituted child is never waited for. When it
exits, the signal it sends can interrupt the brace group's `echo`/`printf` mid-write. Bash 3.2 does not retry the
write, so lines go missing from `helix-paths.txt` (`printf: write error: Interrupted system call`). Nobody checks the
fixture's return value, so the test that compares the full export (export-select "R4: good -> exactly the Helix set",
export-fixtures broken-link) fails at random.

## Scope

- In: test helpers and test files under `scripts/tests/`.
- Out: the export and import scripts themselves (they were never at fault); CI's bash version.

## Rules

- R1. Test helpers and test files under `scripts/tests/` must not use process substitution in any form (`<(...)` or `>(...)`, including `< <(...)`). They must
  get a helper's values through variables or a temp file instead. *Source:* reproduced root cause above.
- R2. `make_export_root` must check the `helix-paths.txt` it writes: the exact number of lines it expects, sorted,
  with no duplicates. If the check fails, it must return non-zero. *Source:* the silent short listing above.
- R3. Every caller of `make_export_root` must stop with a failure when the call returns non-zero. A broken fixture
  must never reach an assertion. *Source:* `export-select.test.sh:10-11` ignored the return value.
- R4. A test must fail while R1 or R2 does not hold. *Source:* global rule 18 (test first).

## Edge cases

- `build_upstreams` prints two SHAs; callers read them from a temp file, not from `< <(...)` (R1).
- The guard test must not flag its own source text (build the pattern from parts).

## Done when

- `scripts/tests/harness.test.sh` fails on origin/main and passes after the change.
- `bash scripts/tests/run.sh` and `bash scripts/validate-skills.sh` pass.
- The stress run (6 parallel copies building the `good` fixture, 900 builds) shows 0 short listings and 0 write errors.
