# Tasks: test fixtures must not lose lines under load

Spec: [spec.md](spec.md) · Plan: [plan.md](plan.md). One PR; commits cite `Spec: test-fixture-flaky R<n>`.

| # | Task | Rules | Test that fails first | Done when |
|---|------|-------|-----------------------|-----------|
| T1 | Add `harness.test.sh` | R4 | it fails on main: process substitution found; no listing check in `make_export_root` | test committed, seen red |
| T2 | Remove every `< <(` under `scripts/tests/` | R1 | T1 static check | static check green |
| T3 | `make_export_root` checks its listing; callers stop on failure | R2, R3 | T1 listing check (a planted short listing must make `make_export_root` return 1) | listing check green; `run.sh` green |
| T4 | Stress run, 900 builds | Done when | — | 0 short listings, 0 write errors |
