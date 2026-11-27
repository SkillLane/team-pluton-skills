# Which files in ols-qa are shared with Helix, and which are OLS-only

Type: `wayfinder:research` (AFK) · Status: open · Assignee: — · Blocked by: none

## Question

Under `skills/`, `references/`, `commands/` (and anything else the sync touches), classify every ols-qa file as
shared (same path in Helix main), OLS-only (not in Helix), or Helix-only (in Helix, missing in ols-qa). For shared
files, how many differ today and in which direction (`helix-parity.sh` result). List ols-qa tests, hooks and gates
that read shared files, and anything in ols-qa that edits shared files as part of normal work.
