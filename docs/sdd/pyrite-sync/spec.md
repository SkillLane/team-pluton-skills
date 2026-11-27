# Spec: automatic sync of the Helix QA skills into Pyrite-monorepo

Status: approved by the owner as written (ADLC gate 3, map ticket 07) · 2026-11-27
Source of every rule: [wayfinder map](../../plans/wayfinder-pyrite-skill-sync/MAP.md), tickets 01-05 and 08
(owner decisions and measurements, 2026-11-26).
Amended 2026-11-27 by [skill-sync-simplify R11](../skill-sync-simplify/spec.md): this repo no longer imports from
ols-qa, so R4's ols-qa exclusion and R8's trim rules have nothing left to act on (R4, R8 reworded).

## Scope

- In: copying the QA skills whose source is Helix from this repo into `SkillLane/Pyrite-monorepo/.claude/`, every
  day, without a person running anything; rewriting their source attribution; the gates that guard the copy.
- Out: any change to Helix or to `helix-sync.yml` (first leg); skills from ols-qa, manual-maker, pm-*, eng-*;
  other Pyrite teams' custom skills; Pyrite's project data (`references/pyrite-data-prep.md` stays Pyrite's own);
  running `scripts/e2e/run-e2e.sh` (metered).
- Roles: the export step (script in this repo); the Pyrite sync workflow (bot, Pyrite `GITHUB_TOKEN` + the read-only
  deploy key secret); the repo admin (runs it by hand, reads failed PRs).

## Rules

**Trigger and access** (tickets 01, 04, 05)
- R1. When the daily schedule fires (03:17 UTC) or an admin runs the Pyrite workflow by hand, the sync must read
  this repo's `main` and export the Helix QA set; only one sync run may be active at a time. A manual run may name
  another branch of this repo as the source (used to test planted failures without touching Pyrite branches).
- R2. The Pyrite workflow must read this repo only through the read-only deploy key secret
  `TEAM_PLUTON_SKILLS_DEPLOY_KEY`, and must write to Pyrite only with Pyrite's own `GITHUB_TOKEN`.
- R3. The workflow must run only on `schedule` and `workflow_dispatch` from Pyrite `main`; it must not run on
  `pull_request` or `push`, so no branch can reach the secret.

**What is exported** (tickets 02, 08)
- R4. The exported set must be derived from `scripts/import/manifest.json` on every run (skills with
  `"source": "helix"`, their procedures and commands, plus the shared folders the importer copies from Helix);
  it must not be a hand-kept list and must exclude every file that does not come from Helix (since
  skill-sync-simplify R11 this repo holds no ols-qa file; the export fixtures keep OLS files as must-not-export cases).
- R5. When Helix adds a skill, the next sync must add it to Pyrite; when Helix removes or renames one, the next sync
  must delete the old files from Pyrite.

**Rewrite and trim** (tickets 03, 08)
- R6. The export must rewrite source attribution only: links to the Helix repository and prose naming the Helix repo
  or install as a skill's source become team-pluton-skills (a relative link when the target ships to Pyrite).
- R7. The export must not rename functional identifiers (file and folder names such as `skills/helix/`,
  `helix-session-constraints.md`, `HELIX_*` variables, tracker values, `@helix`) or the product name in prose.
- R8. For skills not shipped (Content Takedown, Smoke Test) the menu and routing rows must keep Helix's own text for
  workspaces without them; this repo carries that text unchanged, so the export leaves it byte for byte and needs no
  trim rule. A link to a file that does not ship must become plain text (a trim rule, added when one is needed).
- R9. The rewrite and trim rules must live in this repo, so no Pyrite file stores a Helix pattern.

**Gates and merge** (tickets 03, 04)
- R10. The export must build in a temp dir; Pyrite's `.claude/` must change only after every gate passes.
- R11. A leak gate must fail when any exported file still contains a source attribution matched by the R6 rules,
  or any `github.com/Thitic9203/helix` URL (catch-all for Helix links no rule knows yet; plan "What could break").
- R12. A broken-link gate must fail when a relative link in an exported file resolves to neither an exported file
  nor an existing Pyrite file (a link to a folder passes only when the folder exists and is not empty).
- R13. A skill-shape gate must fail when an exported skill lacks valid `name` / `description` frontmatter or its
  procedure file.
- R14. A local-edit gate must fail when a synced file in Pyrite no longer matches the hash in the lock; the sync must
  never overwrite it (`--force` is not used).
- R15. Pyrite must record, in `.claude/team-pluton-skills.lock`, the source commit, the plugin version and a sha256 per
  synced file; the lock decides which files the sync owns (R5, R14).
- R16. When the export equals what Pyrite has, the run must stop with no PR.
- R17. The sync must open or update one PR on branch `bot/team-skills-sync` and squash-merge it only when R10-R14
  all pass inside the job; at most one sync PR may be open.
- R18. When the export, a gate or the apply step fails, the run must fail red, open or update no PR, write nothing to
  Pyrite, and put the failing step and its output in the job summary (owner decision 2026-11-27: a PR carrying
  content that failed the leak gate would break R19). A PR already open from an earlier green export stays open,
  unmerged, when its own merge fails, with the reason in its body.

**Wording in Pyrite** (map Notes, owner rule 18 Nov 2026)
- R19. Every file the sync writes into Pyrite, PR text included, must name team-pluton-skills as the source of the
  skills and must not name Helix as a source.

## Edge cases

- A Helix release lands after 03:17: the next day's run picks it up (R1); a manual run picks it up at once.
- Helix moves its layout: R13 or R12 fails, the run fails red with the gate output in the job summary (R18).
- A new Helix file links to a file that does not ship: R12 fails until a trim rule (R8) covers it.
- Someone edits a synced skill in Pyrite: R14 fails and names the file; the fix is to make the change in this repo.
- The deploy key is removed or deploy keys are disabled by an org owner: checkout fails, no PR, run is red.
- Actions minutes run out: the job does not run (org spending limit $0); no cost.

## Done when

- The Pyrite workflow runs on schedule and by hand, using only the deploy key secret and Pyrite's `GITHUB_TOKEN`.
- `actions/checkout` with `ssh-key` reads this repo inside the Pyrite job (first manual run).
- A run produces `.claude/` in Pyrite with exactly the derived Helix set, no ols-qa file, no Helix attribution.
- Planted failures (leaked attribution, broken link, missing frontmatter, local edit) each fail the run red with the
  reason in the job summary, open no PR and leave Pyrite `main` untouched.
- One real change in this repo (a `helix-sync.yml` merge) flows to a merged sync PR in Pyrite with no human step.
