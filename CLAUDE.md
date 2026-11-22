# [Project Name] — Claude Context

> **Setup:** Copy this file to your project root. Replace every `<...>` placeholder with your actual values before running any `/flow` command.
> Fields marked **required** must be filled — skills will not route correctly without them.

---

## Tech Stack *(required)*

- Frontend: `<e.g. Next.js 14, React, Tailwind CSS>`
- Backend: `<e.g. Node.js + Express, Python + FastAPI>`
- Database: `<e.g. PostgreSQL, Firebase Firestore>`
- Infrastructure: `<e.g. Vercel, GCP Cloud Run, AWS ECS>`
- CI/CD: `<e.g. GitHub Actions>`

## Domain *(required)*

`<One paragraph describing what this system does and who uses it.>`

**Key concepts / glossary:**

| Term | Meaning |
|------|---------|
| `<Term>` | `<Definition>` |

## Repository Structure *(required)*

```
<project-root>/
├── <src or app dir>    ← <what's here>
├── <api or server dir> ← <what's here>
├── <infra or deploy>   ← <what's here>
└── CLAUDE.md           ← this file
```

## Conventions

- Branch naming: `<e.g. feat/<ticket-id>-short-desc, fix/<ticket-id>-short-desc>`
- Commit message: `<e.g. conventional commits: feat(scope): message>`
- PR convention: Use `.github/PULL_REQUEST_TEMPLATE.md` — every PR must have What / Why / Changes / Type of Change / Testing / Checklist
- Test runner: `<e.g. npm test, pytest, go test ./...>` — command ที่ใช้รัน test suite ทั้งหมด (required โดย /eng-test)

## PR Convention (Claude must follow)

Every `gh pr create` MUST follow the format from `.github/PULL_REQUEST_TEMPLATE.md`:

```
## What
<what was done>

## Why
<why — problem solved / reason>

## Changes
| File | What changed |
|------|-------------|
| path/to/file | description |

## Type of Change
- [ ] Bug fix
- [ ] Enhancement (non-breaking)
- [ ] Breaking change
- [ ] Documentation only

## Testing
- [ ] <checklist items before merge>

## Checklist
- [ ] Does not affect skills / components outside scope
- [ ] No undisclosed breaking changes
- [ ] If SKILL.md edited — content aligns with AI Agent Flow
```

NEVER open a PR missing any of the 6 sections above.

## Environment *(required)*

- Staging: `<URL or identifier>`
- Production: `<URL or identifier>`
- Local dev: `<e.g. http://localhost:3000 — run: npm run dev>`

## PM Skill Configuration

Used by `/pm-prd` and `/pm-issue`. Leave a value blank if the project has none — the skill asks before guessing.

| Placeholder | Value |
|-------------|-------|
| `<JIRA_BASE_URL>` | `<e.g. https://<org>.atlassian.net>` |
| `<EPIC_PREFIX>` | `<e.g. ABC — Epic keys look like ABC-12>` |
| `<CONFLUENCE_SPACE>` | `<space that holds PRDs>` |
| `<PRD_TEMPLATE_PAGE>` | `<page id or URL of the PRD template page>` |
| `<PRD_OUTPUT_DIR>` | `<e.g. prd/>` |
| `<TARGET_SYSTEMS>` | `<systems this project builds>` |
| `<CARD_OUTPUT_DIR>` | `<e.g. jira-cards/>` |
| `<STATUS_REFERENCE>` | `<doc that defines entity statuses, button labels, transitions — or none>` |

## Key Contacts

| Role | Name | Contact |
|------|------|---------|
| `<Tech Lead>` | `<Name>` | `<@handle or email>` |
| `<Product>` | `<Name>` | `<@handle or email>` |
| `<DevOps>` | `<Name>` | `<@handle or email>` |

## Save context
- Before reading a whole file, grep first and only read the parts you need.
- To understand the whole project, send a subagent to look and bring back only the summary.
- Show me the diff, not the whole file.
- Don't restate anything we've already decided in this session.
- When we switch tasks, suggest /compact or a new session.
- Keep answers short by default.
