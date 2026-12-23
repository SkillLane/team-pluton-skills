# team-pluton-skills

![Version](https://img.shields.io/badge/version-1.4.0-blue)

Template repo สำหรับ Pluton team — ประกอบด้วย AI agent flow, skill files, และ test case sample patterns

> **หมายเหตุ:** repo นี้ไม่มี source code ของระบบใดๆ มีแต่ skill structure สำหรับ copy เข้า project จริง

## เริ่มต้นใช้งาน

คนใหม่เริ่มที่ [docs/ONBOARDING.md](docs/ONBOARDING.md) — setup 5 นาที, pack/คำสั่ง, งานที่ทำบ่อย, troubleshooting

## Roadmap

ดูแผนการพัฒนา template repo นี้ได้ที่ [2026-05-12 Template Repo Completion Plan](https://github.com/SkillLane/team-pluton-skills/blob/main/docs/plans/2026-05-12-template-repo-completion.md)

## Principles

- **AI-Agnostic** — skill files เขียนให้ AI ทุกตัวอ่านและทำตามได้ (Claude Code, Cursor, Copilot, Gemini ฯลฯ)
- **Sample ไม่ใช่ Project** — `test-cases/` เป็น pattern ตัวอย่าง แต่ละ project แทนที่ด้วยของจริงเอง

## Structure

```
team-pluton-skills/
├── README.md · CONTRIBUTING.md · CLAUDE.md   ← ภาพรวม · วิธี contribute + ownership · context placeholder
├── .claude-plugin/                    ← plugin.json + marketplace.json (version bump โดย CI)
├── .github/                           ← PR template 6 หัวข้อ + workflows (validate / bump / changelog)
├── docs/                              ← เอกสารของ repo (onboarding, flow, คู่มือเขียน skill, plans, changelog)
├── scripts/
│   ├── install-to-project.sh          ← ติดตั้ง pack ลง project จริง (--pack, --dry-run, --force)
│   ├── validate-skills.sh             ← validator ที่ CI รันเมื่อ PR แตะ .claude/ หรือ scripts/ (logic ใน lib/validate_skills.py)
│   ├── sync-cache.sh                  ← sync เข้า local plugin cache สำหรับ dry-run
│   ├── packs/<pack>.txt               ← รายการไฟล์ของ pack: pm-eng · qa · manual
│   ├── import/                        ← import จาก upstream (helix ซิงก์อัตโนมัติด้วย `.github/workflows/helix-sync.yml`) + rewrite-map + manifest
│   └── e2e/run-e2e.sh                 ← e2e routing test ทุกคำสั่ง (รายการ QA generate จาก manifest)
└── .claude/
    ├── commands/                      ← slash command ที่ชื่อต่างจาก skill (pm-eng 5 + qa 12 = `eng-qa` + 11 `eng-qa-*`) · ชื่อซ้ำ skill = โหลด skill ตรง
    ├── skills/<name>/SKILL.md         ← ตัว skill · skills/procedures/<name>/WORKFLOW.md = ขั้นตอนเต็มของ QA skill จาก helix
    ├── agents/                        ← subagent ของ manual pack
    ├── references/ · docs/ · scripts/ ← ของที่ QA skill ใช้ร่วม
    └── test-cases/                    ← ⚠️ sample patterns — แทนที่ด้วยของ project จริง
```

แผนที่เอกสารแบบเต็ม (อะไรอยู่ไหน อ่านเมื่อไหร่): [docs/ONBOARDING.md → Documentation map](docs/ONBOARDING.md#documentation-map)

## Slash Commands

<!-- gen:slash-commands -->
| Command | หน้าที่ | Owner |
|---|---|---|
| `/flow` | Master entry — route ตามประเภทงาน | Team |
| `/pm-prd` | สร้าง PRD สำหรับ feature ใหม่ตาม PRD-format ของทีม (Confluence) — sections 1–4 + ตาราง Use Case | Product |
| `/pm-plan` | วางแผน phase/milestone | Product |
| `/pm-issue` | สร้าง ticket/issue เป็น Jira card ครบ 8 section (Story / Task) | Product |
| `/eng-design` | ออกแบบ system architecture | Software Engineer |
| `/eng-code` | เขียน/แก้โค้ด | Software Engineer |
| `/eng-test` | จัดการ test cases + รัน test | QA |
| `/eng-review` | Review PR ก่อน merge | Software Engineer |
| `/eng-deploy` | Deploy pipeline (staging → prod) | Software Engineer |
| `/eng-hotfix` | Hotfix pipeline | Software Engineer |
| `/eng-security` | Security review checklist | Software Engineer |
| `/eng-remote-infra` | ทำงานบน Linux server ผ่าน SSH — login ด้วยรหัสผ่าน, อนุมัติทุกคำสั่ง, แก้ทีละขั้น | Software Engineer |
| `/eng-bug-family-hunter` | หาบั๊กตระกูลเดียวกันจาก bugfix ที่รู้แล้ว — invariant, witness, negative control | Software Engineer |
| `/eng-business-rule-drift-mapper` | เทียบกฎธุรกิจข้าม UI / API / job — rule matrix, boundary witness, คำถามให้เจ้าของกฎตัดสิน | Software Engineer |
| `/eng-upgrade-behavior-diff` | เทียบพฤติกรรมจริงก่อน/หลัง upgrade dependency หรือ runtime ด้วย input เดียวกัน | Software Engineer |
| `/eng-permission-delta-witness` | หาสิทธิ์ที่เพิ่ม/ลด/ไม่เปลี่ยนหลังแก้ policy หรือ authorization code พร้อม minimal witness | Software Engineer |
| `/eng-pr-slicer` | แบ่ง diff ใหญ่เป็นชุด PR ตาม dependency ตรวจทุก prefix และ final tree ในสำเนาชั่วคราว | Software Engineer |
| `/focus-target-update` | รายงานผลเป้า Focus work รายวันของตัวเองลง Discord จากหลักฐาน Jira + เธรดรีวิว (อ่านชีตอย่างเดียว โพสต์หลัง Approve) | QA |
| `/tc-pyr` | เตรียม TC ของ ticket Pyrite (PYR-xxx): เขียนจาก AC/EC, HTML draft รอ Approve, Qase + Test plan + Drive sheet + tracking sheet; รองรับ update / review / run | QA |
| `/qase-run` | รัน Qase Test plan ของ ticket Pyrite: Test run, mp4 ต่อ case ลง Drive, ผลใน Qase, ปิดงานด้วย Jira comment / บั๊ก | QA |
| `/pyr-bug-report` | เปิดบั๊กของ ticket Pyrite: Priority, title [Project][Area][Feature], link ตาม Priority, ผลใน Qase และคอลัมน์ K | QA |
| `/pyr-close-thread` | ปิดเธรด Discord รีวิว TC ของ ticket Pyrite หลังผู้รีวิวตอบ Passed / Approved / Reviewed | QA |
| `/qase-testcase` | นำ test case จาก Excel / CSV / Google Sheet เข้า Qase (สร้าง suite, ข้ามหรือแทนที่เคสซ้ำ) และใส่ Qase id ลงชีตผลทดสอบ | QA |
| `/qase-create-test-run` | สร้าง test run ใน Qase จากชีตผลทดสอบ ส่งผลทีละเคสพร้อมลิงก์ผล และส่งต่อ run ที่หยุดกลางทาง | QA |
| `/jx` | อธิบายการ์ด Jira ให้ QA เข้าใจเร็ว: Overview, Actual, Expected, วิธี Test + ⚠️ ต้องรู้ก่อน test (อ่าน Jira อย่างเดียว) | QA |
| `/df` | format การ์ด Jira เป็น 3 บรรทัดไว้ copy ลง Discord (OPEN Defect P? / Summary / URL) | QA |
| `/jd` | draft การ์ด Bug จากหัวข้อสั้นๆ ไว้ copy ไปสร้างเอง | QA |
| `/eng-qa-catch-ai` | ตรวจงานที่ส่งแล้วย้อนกลับถึงแหล่งอ้างอิง | QA |
| `/eng-qa-create-bug` | เปิด bug บน Jira/GitHub หลังยืนยัน | QA |
| `/eng-qa` | เมนู QA — เลือก workflow ด้านล่าง (QA pack) | QA |
| `/eng-qa-retest-bug` | Retest bug หลัง dev แก้ | QA |
| `/eng-qa-review-result` | รีวิวผลทดสอบ + คลิปหลักฐานที่อัดไว้ | QA |
| `/eng-qa-taskfolio-log` | / | QA |
| `/eng-qa-tc-api-prep` | เตรียม API test case จาก spec/Swagger | QA |
| `/eng-qa-tc-change-format` | /- | QA |
| `/eng-qa-tc-fe-prep` | เตรียม FE test case จาก story (AC/EC) | QA |
| `/eng-qa-tc-review` | รีวิวเอกสาร TC ที่มีอยู่เทียบ AC/EC | QA |
| `/eng-qa-test-data-prep` | เตรียม/แก้ test data (OLS) | QA |
| `/eng-qa-testing-ticket` | ทดสอบ ticket ด้วย Playwright + เทียบ design | QA |
| `/confluence-docs` | แทน mock ใน Confluence ด้วยข้อมูลจริง (Manual pack) | QA |
| `/manual-maker` | ทำคู่มือผู้ใช้ end to end (Manual pack) | QA |
| `/screen-record` | อัดวิดีโอหน้าจอ MP4 ของ web flow (Manual pack) | QA |
<!-- /gen:slash-commands -->

## Skill Packs

<!-- gen:packs -->
| Pack | มีอะไร | มาจาก |
|---|---|---|
| `pm-eng` | `/flow`, `pm-*`, `eng-*`, `/focus-target-update`, `/tc-pyr`, `/qase-run`, `/pyr-bug-report`, `/pyr-close-thread`, `/qase-testcase`, `/qase-create-test-run`, `/jx`, `/df`, `/jd` + `test-cases/` | repo นี้ |
| `qa` | `/eng-qa` + 11 `eng-qa-*` · 12 skills · `references/`, `docs/`, `scripts/`, `skills/procedures/` (ขั้นตอนเต็มของแต่ละ skill) | helix |
| `manual` | `/confluence-docs`, `/manual-maker`, `/screen-record` · 3 skills · 2 agents | manual-maker |
<!-- /gen:packs -->

ที่มาและ commit ต้นทางของแต่ละไฟล์: [docs/skill-sources.md](docs/skill-sources.md) · repo นี้คือต้นแบบ — แก้ skill ที่นี่เท่านั้น

## Quick Start

ทำครั้งเดียวเมื่อเริ่มใช้ใน project จริง:

```bash
PROJECT=/path/to/your-project-repo

scripts/install-to-project.sh "$PROJECT" --pack all        # หรือเลือก: --pack qa · --pack manual · --pack pm-eng,qa
cp    CLAUDE.md         "$PROJECT/CLAUDE.md"
mkdir -p "$PROJECT/.github"
cp    .github/PULL_REQUEST_TEMPLATE.md "$PROJECT/.github/PULL_REQUEST_TEMPLATE.md"
```

จากนั้นกรอก `CLAUDE.md`, แทนที่ sample test cases, กรอก deploy config ใน `.claude/skills/eng-deploy/SKILL.md` แล้ว restart AI assistant

→ ขั้นตอนแบบละเอียดทุก step: [Setup Guide](https://github.com/SkillLane/team-pluton-skills/wiki/Setup-Guide)

## Updating the Standard

→ [Setup Guide → Updating the Standard](https://github.com/SkillLane/team-pluton-skills/wiki/Setup-Guide#updating-the-standard)

## Usage

ผ่าน `/flow` (แนะนำ):
```
/flow แก้บัค ABC-123
/flow สร้าง feature ใหม่: user profile
/flow hotfix: prod พัง order ไม่บันทึก
/flow ปรับปรุง: optimize dashboard query
```

เรียก skill ตรง:
```
/eng-code แก้ bug ตาม ticket ABC-123
/eng-review PR #42
/eng-deploy
/pm-prd feature: user download ใบเสร็จย้อนหลัง
```

## Contributing

อ่าน [CONTRIBUTING.md](CONTRIBUTING.md) สำหรับ:
- Ownership table (ใครเขียน skill ไหน)
- วิธี branch + PR
- Checklist ก่อน merge

อ่าน [docs/skill-writing-guide.md](docs/skill-writing-guide.md) สำหรับ:
- Skill ที่ดีต้องมีอะไร
- AI-agnostic checklist
- ตัวอย่าง good/bad

ใช้ [docs/SKILL_TEMPLATE.md](docs/SKILL_TEMPLATE.md) เป็นจุดเริ่มต้นเมื่อสร้าง skill ใหม่

## AI Compatibility

→ [Setup Guide → AI Compatibility](https://github.com/SkillLane/team-pluton-skills/wiki/Setup-Guide#ai-compatibility)

## References

- [Confluence: Team AI Agent Flow & Project Repository Structure](https://skilllane.atlassian.net/wiki/x/CIC20w)
- [Wiki](https://github.com/SkillLane/team-pluton-skills/wiki)
