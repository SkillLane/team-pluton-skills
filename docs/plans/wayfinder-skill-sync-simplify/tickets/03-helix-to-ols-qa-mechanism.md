# How Helix reaches ols-qa, and what guards the shared files

Type: `wayfinder:grilling` (HITL) · Status: open · Assignee: — · Blocked by: [What runs the ols-qa ↔ Helix sync today](01-current-ols-qa-helix-machinery.md), [Which files in ols-qa are shared with Helix, and which are OLS-only](02-shared-vs-ols-only-files.md)

## Question

What carries a Helix release into ols-qa (an ols-qa workflow that pulls on a schedule, like `helix-sync.yml`, or
something else), which files it may write (shared only; OLS-only files never touched), which gates it runs, and what
happens when a shared file was edited in ols-qa (fail the run, or overwrite)?
