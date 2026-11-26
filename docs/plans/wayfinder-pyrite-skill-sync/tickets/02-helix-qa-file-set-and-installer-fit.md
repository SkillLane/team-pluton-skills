# Exact file set of the Helix QA skills, and does the installer fit

Type: `wayfinder:research` (AFK) · Status: closed 2026-11-26 · Assignee: Claude (owner session) · Blocked by: none

## Question

Which paths in this repo make up "the QA skills that came from Helix" (skills, procedures, commands,
references, agents), derived from `scripts/import/manifest.json`, `scripts/packs/qa.txt` and
`docs/skill-sources.md`, not typed by hand? Can `scripts/install-to-project.sh` install only that set
(it currently ships the whole qa pack, ols-qa included), and how do its lock, CONFLICT and ORPHAN states
behave for a scheduled, unattended run? List every place in that set where the word "helix" appears, grouped
as: source attribution, functional identifier (plugin namespace, paths like `~/.helix`, script names), other.

## Resolution (2026-11-26, research subagent; counts re-checked by main thread)

**File set: 162 files** (list derived from `scripts/import/manifest.json`, 12 skills with `"source": "helix"`,
plus the shared folders `import-upstream.sh` copies from Helix; each path checked against Helix `ce021c1`):
12 skill folders (16 files), `skills/procedures/**` (61), `references/**` except `ols-project-guide.md` (66),
`docs/**` (5), `scripts/**` (2), `commands/eng-qa.md` + 11 `eng-qa-*.md` (12). No agents.
The qa pack ships 168 files: the other 6 come from ols-qa (smoke-test, content-takedown + deprecated copy,
`ols-project-guide.md`, 2 commands).

**Installer fit: not as is.** `install-to-project.sh` installs whole packs only; `qa.txt` lists whole folders, and
there is no exclude. A Helix-only install needs a new generated pack file. Even then the subset is not
self-contained: `references/skill-routing.md:18,20` and `menu-text.md` route to Content Takedown and Smoke Test,
and `procedures/test-data-prep-workflow/WORKFLOW.md:126` links to `ols-project-guide.md`.

Installer behaviour measured in scratch dirs: dry run `new=168`, exit 0; re-run `same=168`; local edit makes
`CONFLICT`, exit 3 **after** NEW/UPDATED files are already written (not all-or-nothing); `--force` overwrites
local edits silently; ORPHAN is a message only, exit 0, nothing deleted; about 25-30 s per run; needs a checkout
of this repo.

**"helix" occurrences in the set: 263 on 199 lines** (grouping approximate, ±10):
- Source attribution about 37: 26 links to `github.com/Thitic9203/helix/blob/...` (e.g. `docs/DOC-MAP.md`,
  `references/agent-entry.md:63`), about 11 prose "Helix repo/install" lines (e.g. procedure `scripts/README.md:3`).
- Functional identifiers about 116: skill name and folder `helix`, `@helix`, file names
  `helix-session-constraints.md` / `helix-session-bootstrap.md` / `helix-handoff-*`, env vars `HELIX_PROACTIVE`,
  `HELIX_INSTALL_ROOT`, tracker values `src=helix`, `via=helix-menu`, plugin `helix@helix-dev`.
- Product name in prose about 110, some inside skill `description:` lines that drive triggering
  (`skills/helix/SKILL.md:5`).

Side findings (this repo, not this map): `docs/skill-sources.md` lists 11 Helix skills (manifest has 12,
`taskfolio-log-workflow` missing); installer usage text says "11 eng-qa-* workflows".
Raw lists: `/private/tmp/claude-502/helixset.txt`, `/private/tmp/claude-502/dry.out` (scratch, not durable).
