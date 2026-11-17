# Onboarding — team-pluton-skills

> สำหรับสมาชิกใหม่ของทีม Pluton (PM · Software Engineer · QA) ที่จะใช้หรือดูแล skill ของทีม · Updated: 2026-09-28

## What is this?

repo นี้คือ**ต้นแบบ (master) ของ AI agent skill ทั้งหมดของทีม** ไม่มี source code ของระบบใดๆ มีแค่ skill, slash command และ agent ที่อยู่ใต้ `.claude/` ใช้ได้ 2 แบบ:

1. **เปิด Claude Code ในเครื่องนี้** แล้วคำสั่งทั้งหมดใช้ได้ทันที
2. **ติดตั้งลง project จริง** ทีละ pack ด้วย `scripts/install-to-project.sh`

แก้ skill ที่ repo นี้เท่านั้น ห้ามแก้ใน project ปลายทาง (แก้ที่นี่แล้ว install ซ้ำ)

---

## Quick Start (5 นาที)

### Prerequisites

| Tool | ใช้ทำอะไร | เช็ค |
|------|-----------|------|
| git | clone / PR | `git --version` |
| Claude Code | ใช้งาน skill | `claude --version` |
| bash, python3, shasum, patch | installer + validator (มีใน macOS) | `command -v python3 shasum patch` |
| gh (optional) | เปิด PR / ดู CI | `gh auth status` |

### Setup

```bash
git clone https://github.com/SkillLane/team-pluton-skills.git
cd team-pluton-skills
scripts/validate-skills.sh          # ต้องจบด้วย "0 failed"
```

### ติดตั้งลง project จริง

```bash
scripts/install-to-project.sh /path/to/your-project --pack qa           # เฉพาะ QA
scripts/install-to-project.sh /path/to/your-project --pack pm-eng,qa    # หลาย pack
scripts/install-to-project.sh /path/to/your-project --pack all --dry-run  # ดูก่อนว่าจะเขียนอะไร
```

### Verify it works

- [ ] `scripts/validate-skills.sh` → `0 failed`
- [ ] เปิด `claude` ใน project ปลายทาง → พิมพ์ `/eng-qa` เห็นเมนู 12 ข้อ
- [ ] มีไฟล์ `<project>/.claude/team-pluton-skills.lock`

---

## Architecture

```
 upstream (อ่านอย่างเดียว)           team-pluton-skills (ต้นแบบ)                   project ปลายทาง
 helix · ols-qa · manual-maker  ──import──▶  .claude/skills|commands|agents|references  ──install──▶  <project>/.claude/
      (pin ด้วย commit SHA)        scripts/import/                                  scripts/install-to-project.sh
                                               │                                    + team-pluton-skills.lock (sha256)
                                               └── scripts/validate-skills.sh (CI เมื่อ PR แตะ .claude/ หรือ scripts/)
```

### Packs

<!-- gen:packs -->
| Pack | คำสั่ง | Owner | ที่มา |
|---|---|---|---|
| `pm-eng` | `/flow` (จุดเริ่ม) · `/pm-prd` `/pm-plan` `/pm-issue` · `/eng-design` `/eng-code` `/eng-test` `/eng-review` `/eng-deploy` `/eng-hotfix` `/eng-security` `/eng-remote-infra` · `/eng-bug-family-hunter` `/eng-business-rule-drift-mapper` `/eng-upgrade-behavior-diff` `/eng-permission-delta-witness` `/eng-pr-slicer` | PM / SE / QA | repo นี้ |
| `qa` | `/eng-qa` (เมนู 14 ข้อ) · `/eng-qa-catch-ai` `-content-takedown` `-create-bug` `-retest-bug` `-review-result` `-smoke-test` `-taskfolio-log` `-tc-api-prep` `-tc-change-format` `-tc-fe-prep` `-tc-review` `-test-data-prep` `-testing-ticket` | QA | helix + ols-qa |
| `manual` | `/confluence-docs` · `/manual-maker` · `/screen-record` (เรียก skill ตรง ไม่มีไฟล์ command) | QA | manual-maker |
<!-- /gen:packs -->

ไม่รู้จะเริ่มตรงไหน: `/flow` (งาน PM/Eng) หรือ `/eng-qa` (งาน QA)

### Key files

| Path | คืออะไร |
|------|---------|
| `.claude/skills/<name>/SKILL.md` | ตัว skill · QA skill ส่วนใหญ่เป็น entry สั้นๆ ที่ลิงก์ไป `skills/procedures/<name>/WORKFLOW.md` (ขั้นตอนเต็ม จาก helix) หรือ `skills/deprecated/<name>/` (content-takedown จาก ols-qa) |
| `.claude/commands/*.md` | slash command — route ไป skill ด้วย path |
| `.claude/references/`, `.claude/docs/`, `.claude/scripts/` | ของที่ QA skill ใช้ร่วม |
| `scripts/packs/<pack>.txt` | รายการไฟล์ของแต่ละ pack |
| `scripts/import/` | import จาก upstream แบบทำซ้ำได้ + `rewrite-map.tsv` + `manifest.json` (เมนู eng-qa และตาราง skill ในเอกสาร generate จาก manifest) · helix ซิงก์เองทุกวันด้วย `.github/workflows/helix-sync.yml` |
| `docs/skill-sources.md` | ที่มา, commit SHA, สิ่งที่แก้/ไม่นำมา, runtime dependency |
| `CONTRIBUTING.md` | Ownership table, branch/commit/PR convention, version policy |

---

## Documentation map

เอกสารทั้งหมดใน repo แยกตามคำถามที่คนใหม่มักถาม

### เริ่มต้น / ภาพรวม

| เอกสาร | อ่านเมื่อ |
|--------|-----------|
| [README.md](../README.md) | ดูภาพรวม, ผังโฟลเดอร์, ตารางคำสั่งทั้งหมด |
| `docs/ONBOARDING.md` (ไฟล์นี้) | วันแรก — setup, pack, งานที่ทำบ่อย, troubleshooting |
| [docs/README.md](README.md) | ลำดับการอ่านแยกตาม role |
| [docs/AI Agent Flow.md](AI%20Agent%20Flow.md) | เข้าใจ flow PM → Eng ทั้งระบบ (มี `doc-version` ที่ CI bump ให้) |
| [CLAUDE.md](../CLAUDE.md) | template context สำหรับ copy ไป project จริง (ของ repo นี้ยังเป็น placeholder) |

### เขียน / แก้ skill

| เอกสาร | ใช้ทำอะไร |
|--------|-----------|
| [CONTRIBUTING.md](../CONTRIBUTING.md) | ownership table, ขั้นตอน Step 0–11 ตั้งแต่ setup จนถึง sync, กฎห้ามทำ |
| [docs/skill-writing-guide.md](skill-writing-guide.md) | format + checklist ของ SKILL.md |
| [docs/SKILL_TEMPLATE.md](SKILL_TEMPLATE.md) | template frontmatter + โครง SKILL.md สำหรับสร้าง skill ใหม่ |
| [docs/claudeskill5rules.md](claudeskill5rules.md) | หลักการเขียน skill ระดับโปร (อ้างอิงจาก ship checklist ของ QA) |
| [docs/test-cases-guide.md](test-cases-guide.md) | วิธีเขียนไฟล์ `.claude/test-cases/` ทั้ง 6 ประเภท |
| [.github/PULL_REQUEST_TEMPLATE.md](../.github/PULL_REQUEST_TEMPLATE.md) | PR template 6 หัวข้อที่ทุก PR ต้องใช้ |

### เอกสารของ QA pack (import มาจาก helix — แก้ผ่าน rewrite-map หรือที่ต้นทาง helix เท่านั้น)

| เอกสาร | ใช้ทำอะไร |
|--------|-----------|
| [.claude/docs/DOC-MAP.md](../.claude/docs/DOC-MAP.md) | แผนที่ single source of truth ของเอกสาร QA ภายใน `.claude/` |
| [.claude/docs/new-skill-template.md](../.claude/docs/new-skill-template.md) · [pluton-ship-checklist.md](../.claude/docs/pluton-ship-checklist.md) | template + checklist ก่อน merge QA skill ใหม่ |
| [.claude/docs/skill-rules-authoring.md](../.claude/docs/skill-rules-authoring.md) · [tc-quality-full.md](../.claude/docs/tc-quality-full.md) | กฎเขียน QA skill · มาตรฐานคุณภาพ TC ฉบับเต็ม |
| `.claude/references/` | rule/template ที่ QA skill โหลดตอนรัน (menu text, bug priority, CSV rules ฯลฯ) |
| `.claude/skills/procedures/<name>/WORKFLOW.md` | ขั้นตอนเต็มของ QA workflow จาก helix ที่ SKILL.md เป็น entry สั้น · `content-takedown` (ols-qa) อยู่ที่ `.claude/skills/deprecated/` · ตัวอื่น (`smoke-test`, `catch-ai`, `tc-review`) ขั้นตอนเต็มอยู่ใน SKILL.md เลย |

### ที่มา · ประวัติ · แผน

| เอกสาร | ใช้ทำอะไร |
|--------|-----------|
| [docs/skill-sources.md](skill-sources.md) | upstream + commit SHA ของไฟล์ที่ import, runtime dependency |
| [docs/changelog/](changelog/) | changelog ราย skill (template: `CHANGELOG_TEMPLATE.md`) |
| [docs/plans/](plans/) | implementation plan ของงานใหญ่ (เช่น QA + Manual import) |
| [docs/superpowers/](superpowers/) | spec + plan ของงานจัดระเบียบเอกสาร (2026-05-27) |

---

## Common tasks

| งาน | ทำยังไง |
|-----|---------|
| อัปเดต pack ใน project ที่ติดตั้งไว้แล้ว | รัน `install-to-project.sh` ซ้ำ → ไฟล์ที่ project ไม่ได้แก้ = `UPDATED`, ไฟล์ที่ project แก้เอง = `CONFLICT` (ไม่เขียนทับ, exit 3) · ตรวจแล้วค่อย `--force` · ไฟล์ที่ pack เลิกส่งแล้ว = `ORPHAN` (ไม่ลบให้) → ลบเอง |
| แก้ skill ของ pm-eng | แก้ใน `.claude/skills/<name>/SKILL.md` ตาม [skill-writing-guide](skill-writing-guide.md) → PR |
| แก้ skill ที่ import มา (qa / manual) | ไฟล์เหล่านี้ถูกเขียนทับทุกครั้งที่ import · แก้ด้วย `scripts/import/rewrite-map.tsv` (แทนข้อความ) แล้วรัน import ซ้ำ · แก้เนื้อหาให้แก้ที่ต้นทาง (helix) แล้วรอซิงก์ · ตาราง skill ในเอกสารแก้ด้วย `python3 scripts/gen-docs.py` ไม่แก้มือ (CI `check-drift.py` จะ fail) |
| ดึงของใหม่จาก upstream | helix: ซิงก์อัตโนมัติทุกวันด้วย `.github/workflows/helix-sync.yml` (สั่งเองได้ผ่าน workflow_dispatch) · ols-qa / manual-maker: `scripts/import/import-upstream.sh <helix-ref> <ols-qa-sha> <manual-maker-sha>` → `scripts/validate-skills.sh` → review `git diff .claude/` · ตาราง SHA ใน `docs/skill-sources.md` สร้างจาก manifest ไม่แก้มือ |
| สร้าง skill ใหม่ | copy [SKILL_TEMPLATE](SKILL_TEMPLATE.md) → `.claude/skills/<name>/SKILL.md` (`name:` = ชื่อโฟลเดอร์) → เพิ่ม path ใน `scripts/packs/<pack>.txt` (validator จะ fail ถ้าลืม) |
| ทดสอบ e2e (ก่อน merge งานที่แตะ routing) | `scripts/e2e/run-e2e.sh` — ต้อง `claude auth login` แล้ว · รันทุกคำสั่งจริงใน temp project ด้วย tool อ่านอย่างเดียว ไม่มี MCP |
| Version | merge แล้ว CI bump ให้เอง (patch) · skill ใหม่ใส่ `[minor]` ใน title ของ PR · ห้ามแก้ manifest เอง ([CONTRIBUTING → Step 8](../CONTRIBUTING.md)) |

---

## Runtime dependencies (ต่อเครื่อง ไม่อยู่ใน git)

| ใช้กับ | ต้องมี |
|--------|--------|
| QA workflow ที่แตะ Jira / Confluence / Figma | เชื่อม Atlassian + Figma MCP connector |
| `/eng-qa-smoke-test`, `-test-data-prep`, `-content-takedown` (OLS) | `~/.ols-qa-secrets/ols-secrets.md` (สร้างเองในเครื่อง ห้าม commit) |
| `/manual-maker`, `/screen-record` | Playwright/Chromium/TTS ใน `~/.manual-maker/runtime/` — skill ติดตั้งเองหลังคุณยืนยัน |

---

## Helix sync (อัตโนมัติ)

`.github/workflows/helix-sync.yml` เช็ค release ล่าสุดของ helix ทุกวัน (กดรันเองได้: `gh workflow run helix-sync.yml -f tag=<tag>`) → import เฉพาะ helix → รัน 4 gate (import สะอาด · `validate-skills.sh` · `check-procedures.py` · `check-drift.py`) → เปิด PR จาก branch `bot/helix-sync` แล้ว merge เองเมื่อผ่านครบ · gate ไม่ผ่าน = PR ค้างไว้ ไม่ merge พร้อมเหตุผลในเนื้อ PR · ไม่รัน e2e (มีค่าใช้จ่าย) · สเปก: [docs/sdd/helix-sync/](sdd/helix-sync/spec.md)

**Rollback เมื่อ release ที่ซิงก์เข้ามามีปัญหา**

1. หยุดซิงก์รายวันก่อน ไม่งั้นรอบถัดไปดึง release เดิมกลับมา: `gh workflow disable helix-sync.yml`
2. revert PR ซิงก์นั้น (squash merge 1 commit): `git revert <merge-sha>` บน branch ใหม่ → เปิด PR → `Validate Skills` ต้องผ่าน → merge · `manifest.json` จะกลับเป็น tag เดิม
3. แจ้งปัญหาที่ helix ต้นทาง · เมื่อมี release ที่แก้แล้ว: `gh workflow enable helix-sync.yml` แล้ว `gh workflow run helix-sync.yml -f tag=<tag ที่แก้แล้ว>`

---

## Troubleshooting

| อาการ | สาเหตุ → ทางแก้ |
|-------|-----------------|
| `CONFLICT ... exit 3` ตอน install | ไฟล์ใน project ถูกแก้เอง → ดู diff กับ template แล้วเลือก: ย้ายการแก้มาไว้ที่ repo นี้ หรือ `--force` |
| `UNABLE_TO_GET_ISSUER_CERT_LOCALLY` (claude login / e2e) | endpoint security (เช่น Bitdefender) ดัก TLS → ส่ง CA เฉพาะคำสั่งนั้น: `NODE_EXTRA_CA_CERTS=/path/to/ca.pem claude auth login` · ห้ามปิด TLS verification |
| `OAuth session expired and could not be refreshed` | CLI login หมดอายุ → `claude auth login` |
| พิมพ์ `/manual-maker` หรือ `/eng-test` แล้วได้ skill ไม่ใช่ command | ปกติ — skill กับ command ชื่อเดียวกัน skill ชนะเสมอ จึงไม่มีไฟล์ command สำหรับคำสั่งเหล่านี้ (`/pm-prd` `/pm-issue` `/eng-test` `/eng-deploy` `/eng-hotfix` `/eng-security` และ manual pack) |
| `ORPHAN .claude/commands/eng-test.md` (และ `pm-prd` `pm-issue` `eng-deploy` `eng-hotfix` `eng-security`) หลังอัปเดต pm-eng | 6 command นี้ย้ายเข้า SKILL.md แล้ว installer ไม่ลบไฟล์ให้ → ลบไฟล์ command ทั้ง 6 ใน project (ถ้าไม่ลบ validator จะขึ้น `command shadowed`) |
| validator `[routing] command shadowed by same-name skill` | มีไฟล์ command ชื่อซ้ำ skill ซึ่งจะไม่ถูกโหลด → ย้ายเนื้อหาเข้า SKILL.md แล้วลบไฟล์ command |
| validator `[links] broken link` | ลิงก์ relative ชี้ไฟล์ที่ไม่มี → ถ้าเป็นไฟล์ import ให้แก้ผ่าน rewrite-map หรือที่ต้นทาง ไม่แก้ไฟล์ตรง |
| PR `bot/helix-sync` ค้างไม่ merge | gate ข้อใดข้อหนึ่งไม่ผ่าน → อ่านชื่อ gate และ log ในเนื้อ PR · แก้ที่ helix ต้นทางหรือ `rewrite-map.tsv` แล้วกดรัน workflow ซ้ำ (PR เดิมจะถูกอัปเดต) |
| validator `[secrets]` | ห้าม commit credential, path `/Users/...`, หรือไฟล์ `*_TC_draft*` (ข้อมูล ticket จริง) |

---

## Guardrails

- **ห้าม** commit secret, บัญชี, ไฟล์ร่าง TC ของ ticket จริง
- **ห้าม** แก้ skill ใน project ปลายทาง — แก้ที่นี่แล้ว install ซ้ำ
- **ห้าม** แก้ไฟล์ import ตรงๆ — ใช้ rewrite-map หรือแก้ที่ต้นทาง ไม่งั้นหายตอน re-sync
- ทุก PR ใช้ template 6 หัวข้อ (`.github/PULL_REQUEST_TEMPLATE.md`) · PR ที่แตะ `.claude/` หรือ `scripts/` ต้องผ่าน `Validate Skills`

## Contacts

owner ตาม role อยู่ใน [Ownership Table ของ CONTRIBUTING](../CONTRIBUTING.md#ownership-table) · แก้ skill ของ role อื่น → tag owner เป็น reviewer
