# Plan: test fixtures must not lose lines under load

Spec: [spec.md](spec.md).

| File | Change | Rules |
|------|--------|-------|
| `scripts/tests/harness.test.sh` (new) | Static check: no `< <(` under `scripts/tests/`. Fixture check: `good` and `removed` listings have the expected line count, sorted and unique | R1, R2, R4 |
| `scripts/tests/export-lib.sh` | `_export_cmd` sets `EXPORT_CMD` / `EXPORT_ENG` (no subshell); `make_export_root` checks its listing and returns 1 on a short one | R1, R2 |
| `scripts/tests/{fixtures,manifest-menu,import-derive,import-atomic,procedures}.test.sh` | `build_upstreams ... > file; read ... < file` instead of `< <(...)` | R1 |
| `scripts/tests/export-{select,rewrite,gates}.test.sh` | Stop on a failed `make_export_root` | R3 |

Libraries: none (bash, python3 stdlib). No cost.

## Alternatives weighed

- Retry the fixture build or the test: rejected; it hides the defect (global rules 7, 21).
- Require a newer bash: rejected; the macOS default must work, and the test must not depend on what is installed.

## What could break

- A caller that relied on `_export_cmd` printing to stdout: only `export-lib.sh` uses it (grep).
- The expected-count check must change whenever the fixture's fixed file list changes; the check counts that list
  instead of hard-coding a number.
