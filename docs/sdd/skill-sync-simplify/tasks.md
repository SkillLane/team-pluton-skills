# Tasks: simplified skill sync, Helix as the only source

Spec: [spec.md](spec.md) · Plan: [plan.md](plan.md). Each task lands as its own PR in the repo named; commits cite
`Spec: skill-sync-simplify R<n>`.

| # | Task | Repo | Rules | Test that fails first | Done when |
|---|------|------|-------|-----------------------|-----------|
| T1 | team-pluton-skills drops the ols-qa upstream (ticket 05 list) and the no-op Pyrite trim rules | team-pluton-skills | R11 | import test expects no ols-qa extract / no smoke-test files | validate-skills green; real import of v1.5.226 has no ols-qa file; Pyrite export still green |
| T2 | `apply.py` + keep-list + lock, with fixtures | ols-qa | R4-R6 | edited owned file is overwritten / OLS-only file touched | each rule shown by a test |
| T3 | Guard: CI fails a human PR touching a lock-owned path | ols-qa | R8 | PR changing an owned path passes | guard test red on planted change, green otherwise |
| T4 | Owner turns on Actions write + PR creation in ols-qa (HITL, checklist) | ols-qa | R7, R9 | `actions/permissions/workflow` shows read / false | shows write / true |
| T5 | ols-qa `helix-sync.yml` (dispatch only first) running apply + test suite, one PR, merge if green | ols-qa | R3, R7, R9 | manual run with a planted owned-file edit merges | planted edit fails red; clean run merges; no-change run opens no PR |
| T6 | Cutover in one session: parity check, disable VM timer, remove ols-qa sync scripts + hook call + old helix-sync tools, Helix AGENTS.md rewrite, remove pluton-ai-agent units, add the schedule to ols-qa helix-sync.yml | ols-qa, pluton-ai-agent, Helix | R1, R2, R10 | `systemctl --user is-active helix-sync.timer` on skl-vm reports active | timer inactive and removed; scripts gone; AGENTS.md updated; schedule on |
| T7 | Remove Helix `helix-owned-files.txt` once nothing reads it | Helix | R10 | grep finds a reader | no reader; file gone |
| T8 | End-to-end: one Helix release reaches ols-qa, team-pluton-skills and Pyrite with no human step; board Sync tab updated | all | Done-when | — | three merged sync PRs linked |

Order: T1 any time; T2 → T3; T4 before T5; T2 → T5 → T6 → T7 → T8.
