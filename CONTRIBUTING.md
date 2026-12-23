# Contributing Guide

วิธีร่วมเขียนและปรับปรุง skill files ใน template repo นี้

---

## Ownership Table

ทุก skill เรียกใช้ได้แล้ว (baseline) · owner แต่ละฝ่ายต่อยอดความเชี่ยวชาญเองได้ในไฟล์ของตัวเอง · ทุก skill ต้องมีแถวของตัวเองในตารางนี้ (`scripts/validate-skills.sh` ข้อ 2b จะ fail ถ้าขาด)

**ต่อยอดที่ไหน** มี 2 แบบ:
- **แก้ตรง** — skill ที่เขียนใน repo นี้: เพิ่มเนื้อหาใน `SKILL.md` (หรือไฟล์ข้างๆ เช่น `REFERENCE.md`) ตาม [skill-writing-guide](docs/skill-writing-guide.md) แล้วเปิด PR
- **แก้ที่ต้นทาง** — skill ที่ import มา: ไฟล์ถูกเขียนทับทุกครั้งที่ import · เพิ่มที่ repo ต้นทางแล้ว import ใหม่ หรือแก้เฉพาะ repo นี้ด้วย `scripts/import/rewrite-map.tsv` · helix ซิงก์อัตโนมัติทุกวัน (`helix-sync.yml`) ([skill-sources](docs/skill-sources.md))

| Skill File | Command | Owner (Role) | ต่อยอดที่ไหน | หมายเหตุ |
|------------|---------|-------------|-------------|---------|
| `flow-guide/SKILL.md` | `/flow` | **Team consensus** | แก้ตรง | Meta flow — ห้ามแก้คนเดียว |
| `pm-prd/SKILL.md` | `/pm-prd` | Product | แก้ตรง | PRD-format ของทีม (Confluence) · config อยู่ใน `CLAUDE.md` หัวข้อ PM Skill Configuration |
| `pm-plan-phase/SKILL.md` | `/pm-plan` | Product | แก้ตรง | Phase planning |
| `pm-issue/SKILL.md` | `/pm-issue` | Product | แก้ตรง | Jira card 8 section · config อยู่ใน `CLAUDE.md` หัวข้อ PM Skill Configuration |
| `eng-system-design/SKILL.md` | `/eng-design` | Software Engineer | แก้ตรง | Architecture design |
| `eng-coding/SKILL.md` | `/eng-code` | Software Engineer | แก้ตรง | Coding + self-review |
| `eng-pr-review/SKILL.md` | `/eng-review` | Software Engineer | แก้ตรง | PR review |
| `eng-deploy/SKILL.md` | `/eng-deploy` | Software Engineer | แก้ตรง (+ `ROLLBACK_TEMPLATE.md`, `monitoring_checklist.md`) | Deploy pipeline |
| `eng-hotfix/SKILL.md` | `/eng-hotfix` | Software Engineer | แก้ตรง | Hotfix pipeline |
| `eng-security/SKILL.md` | `/eng-security` | Software Engineer | แก้ตรง | Security checklist |
| `eng-remote-infra/SKILL.md` | `/eng-remote-infra` | Software Engineer | แก้ตรง (+ `scripts/master-age.sh`) | งานบน server ผ่าน SSH · ต้องตั้งกฎให้ AI ขออนุมัติทุกคำสั่ง ssh/scp/rsync ก่อนใช้ |
| `eng-bug-family-hunter/SKILL.md` | `/eng-bug-family-hunter` | Software Engineer | แก้ตรง | หาบั๊กตระกูลเดียวกันจาก bugfix ที่รู้แล้ว — invariant, witness, negative control · รายงานก่อน ไม่แก้ source โดยไม่ได้รับอนุญาต |
| `eng-business-rule-drift-mapper/SKILL.md` | `/eng-business-rule-drift-mapper` | Software Engineer | แก้ตรง | เทียบกฎธุรกิจข้าม UI / API / job — rule matrix, boundary witness, คำถามให้เจ้าของกฎตัดสิน · รายงานก่อน ไม่แก้ source โดยไม่ได้รับอนุญาต |
| `eng-upgrade-behavior-diff/SKILL.md` | `/eng-upgrade-behavior-diff` | Software Engineer | แก้ตรง | เทียบพฤติกรรมจริงก่อน/หลัง upgrade dependency หรือ runtime ด้วย input เดียวกัน · รายงานก่อน ไม่แก้ source โดยไม่ได้รับอนุญาต |
| `eng-permission-delta-witness/SKILL.md` | `/eng-permission-delta-witness` | Software Engineer | แก้ตรง | หาสิทธิ์ที่เพิ่ม/ลด/ไม่เปลี่ยนหลังแก้ policy หรือ authorization code พร้อม minimal witness · รายงานก่อน ไม่แก้ source โดยไม่ได้รับอนุญาต |
| `eng-pr-slicer/SKILL.md` | `/eng-pr-slicer` | Software Engineer | แก้ตรง | แบ่ง diff ใหญ่เป็นชุด PR ตาม dependency ตรวจทุก prefix และ final tree ในสำเนาชั่วคราว · รายงานก่อน ไม่แก้ source โดยไม่ได้รับอนุญาต |
| `eng-test/SKILL.md` | `/eng-test` | QA | แก้ตรง (+ `REFERENCE.md`, `scripts/`) | Test case management |
| `focus-target-update/SKILL.md` | `/focus-target-update` | QA | แก้ตรง (+ `references/`) | รายงานผลเป้า Focus work รายวันลง Discord · อ่านชีตอย่างเดียว ไม่เขียนชีต/Jira · โพสต์หลังผู้ใช้ Approve · ค่าของทีมอยู่ใน `references/team-config.md` (ค่าจริงใน `team-config.local.md` ที่ไม่ commit) |
| `tc-pyr/SKILL.md` | `/tc-pyr` | QA | แก้ตรง (+ `references/`, `scripts/check_tc.py`) | เตรียม/อัปเดต/รีวิว TC ของ ticket Pyrite · เขียนลง Qase/Drive/Jira/Discord หลังผู้ใช้ Approve เท่านั้น · ค่าของทีมอยู่ในแท็บ `Config` ของ tracking sheet · ต้องใช้ pack `qa` |
| `qase-run/SKILL.md` | `/qase-run` | QA | แก้ตรง (+ `references/`) | รัน Qase Test plan ของ ticket Pyrite · mp4 ต่อ case ลง Drive · อ่านแท็บ `Account Test` อย่างเดียว · ถามก่อนเปิดบั๊ก · ต้องใช้ pack `qa` |
| `pyr-bug-report/SKILL.md` | `/pyr-bug-report` | QA | แก้ตรง | เปิดบั๊กของ ticket Pyrite · ถามก่อนเปิดทุกครั้ง · Description ว่าง · ย้าย story เป็น Block เฉพาะ High/Highest · เรียกจาก `/qase-run` ได้ · ต้องใช้ pack `qa` |
| `pyr-close-thread/SKILL.md` | `/pyr-close-thread` | QA | แก้ตรง | ปิดเธรด Discord รีวิว TC ของ ticket Pyrite หลังผู้รีวิวตอบ Passed / Approved / Reviewed · เฉพาะเธรดของผู้ใช้ · ไม่โพสต์ · ใช้กฎ browser ของ `tc-pyr` |
| `qase-testcase/SKILL.md` | `/qase-testcase` | QA | แก้ตรง (+ `references/`, `scripts/`) | นำ test case เข้า Qase ผ่านสคริปต์เท่านั้น (dry-run → `--check` → `--apply` หลังผู้ใช้ตอบ yes) · token อ่านจาก `.env` ของ project · สคริปต์ใช้ Python 3.8+ (`.xlsx` ต้องมี `openpyxl`) |
| `qase-create-test-run/SKILL.md` | `/qase-create-test-run` | QA | แก้ตรง (+ `references/`, `scripts/`) | สร้าง test run + ส่งผลจากชีต (`TC ID` ต้องเป็น Qase id ของ project) · ลองก่อนด้วย run `<title> - trial` · ส่งต่อ run เดิมด้วย `--run-id` ไม่ส่งซ้ำ |
| `android-superapp/SKILL.md` | `/android-superapp` | QA | แก้ตรง (+ `references/`, `tools/`) | ทดสอบ ticket บนเว็บแอปใน SuperApp บน Android emulator · อัดคลิปรายข้อ AC + อัปโหลด Drive + ร่าง Jira comment ให้คนโพสต์เอง · ต้องติดตั้ง pack `qa` (ใช้ `testing-ticket-workflow`) · ต้องมี `adb` และ Node 18+ · ตัวช่วย Swift (OCR/แถบเฟรม) ใช้ได้บน macOS เท่านั้น ไม่บังคับ |
| `helix/SKILL.md` | `/helix` · เมนู `/eng-qa` | QA | แก้ที่ต้นทาง (helix) | QA router |
| `tc-fe-prep-workflow/SKILL.md` | `/eng-qa-tc-fe-prep` | QA | แก้ที่ต้นทาง (helix) | ขั้นตอนเต็มใน `procedures/tc-fe-prep-workflow/WORKFLOW.md` |
| `tc-api-prep-workflow/SKILL.md` | `/eng-qa-tc-api-prep` | QA | แก้ที่ต้นทาง (helix) | ขั้นตอนเต็มใน `procedures/tc-api-prep-workflow/WORKFLOW.md` |
| `tc-review-workflow/SKILL.md` | `/eng-qa-tc-review` | QA | แก้ที่ต้นทาง (helix) | ขั้นตอนเต็มอยู่ใน SKILL.md |
| `tc-change-format-workflow/SKILL.md` | `/eng-qa-tc-change-format` | QA | แก้ที่ต้นทาง (helix) | ขั้นตอนเต็มอยู่ใน SKILL.md |
| `testing-ticket-workflow/SKILL.md` | `/eng-qa-testing-ticket` | QA | แก้ที่ต้นทาง (helix) | ขั้นตอนเต็มใน `procedures/testing-ticket-workflow/WORKFLOW.md` |
| `retest-bug-workflow/SKILL.md` | `/eng-qa-retest-bug` | QA | แก้ที่ต้นทาง (helix) | ขั้นตอนเต็มใน `procedures/retest-bug-workflow/WORKFLOW.md` |
| `create-bug-workflow/SKILL.md` | `/eng-qa-create-bug` | QA | แก้ที่ต้นทาง (helix) | ขั้นตอนเต็มใน `procedures/create-bug-workflow/WORKFLOW.md` |
| `catch-ai-workflow/SKILL.md` | `/eng-qa-catch-ai` | QA | แก้ที่ต้นทาง (helix) | ขั้นตอนเต็มอยู่ใน SKILL.md |
| `taskfolio-log-workflow/SKILL.md` | `/eng-qa-taskfolio-log` | QA | แก้ที่ต้นทาง (helix) | ขั้นตอนเต็มอยู่ใน SKILL.md (+ `scripts/`) · ลง Taskfolio ของตัวเองจากหลักฐาน ไม่กด Submit week |
| `test-data-prep-workflow/SKILL.md` | `/eng-qa-test-data-prep` | QA | แก้ที่ต้นทาง (helix) | ขั้นตอนเต็มใน `procedures/test-data-prep-workflow/WORKFLOW.md` |
| `review-result-workflow/SKILL.md` | `/eng-qa-review-result` | QA | แก้ที่ต้นทาง (helix) | ขั้นตอนเต็มใน `procedures/review-result-workflow/WORKFLOW.md` |
| `manual-maker/SKILL.md` | `/manual-maker` | QA | แก้ที่ต้นทาง (manual-maker) | ใช้ agent `manual-section-writer` / `-reviewer` |
| `screen-record/SKILL.md` | `/screen-record` | QA | แก้ที่ต้นทาง (manual-maker) | อัดวิดีโอ MP4 ของ web flow |
| `confluence-docs/SKILL.md` | `/confluence-docs` | QA | แก้ที่ต้นทาง (manual-maker) | ต้องเชื่อม Atlassian connector |

ของที่ QA skill ใช้ร่วม (`.claude/references/`, `.claude/docs/`, `.claude/scripts/`, `skills/procedures/`, `skills/deprecated/`) — owner QA · แก้ที่ต้นทางเหมือนกัน

**test-cases/*.md** — เป็น sample pattern ใน template repo ทุกคนแก้ได้ แต่ห้ามใส่ project-specific content

---

## How to Edit a Skill

### แผนที่ไฟล์สำคัญใน repo

ก่อนแก้อะไรต้องรู้ว่าแต่ละไฟล์คืออะไร:

| Path | คืออะไร | แก้เมื่อไหร่ |
|------|---------|-------------|
| `.claude/skills/<skill-name>/SKILL.md` | **ตัว skill จริง** — AI อ่านและทำตาม | เมื่ออยากเปลี่ยน behavior ของ skill |
| `.claude/commands/<command>.md` | คำสั่งที่ user พิมพ์ (เช่น `/eng-code`) — ส่งต่อไป SKILL.md · มีเฉพาะคำสั่งที่ชื่อต่างจาก skill | เมื่อต้องเปลี่ยน trigger หรือ routing เท่านั้น |
| `.claude/test-cases/*.md` | Sample test case pattern (ไม่ใช่ test จริงของ project) | เมื่ออยากเพิ่ม pattern ตัวอย่าง |
| `.claude-plugin/plugin.json` | Plugin manifest — ชื่อ, คำอธิบาย, **version** ของ plugin | ห้ามแก้ version เอง — CI bump ให้ (Step 8) |
| `.claude-plugin/marketplace.json` | Marketplace manifest — source URL + version ที่ใช้ distribute | ห้ามแก้ version เอง — CI bump คู่กับ plugin.json |
| `scripts/sync-cache.sh` | Sync plugin ไป local Claude Code cache — ใช้ทดสอบโดยไม่ต้อง reinstall | รันหลังแก้ไขก่อน dry-run |
| `docs/skill-writing-guide.md` | คู่มือเขียน skill — 5 ส่วนที่ต้องมี + checklist | อ่านก่อนแก้ทุกครั้ง |
| `docs/claudeskill5rules.md` | 5 กฎหลักของ skill ที่ดี (เวอร์ชันละเอียด) | อ่านก่อนแก้ทุกครั้ง |
| `docs/SKILL_TEMPLATE.md` | Template เริ่มต้นสำหรับสร้าง skill ใหม่ | Copy เมื่อสร้าง skill ใหม่ |
| `docs/AI Agent Flow.md` | ภาพรวม flow ทั้งหมดของทีม — skill แต่ละตัวอยู่ตรงไหน | อ่านเพื่อเข้าใจ context ก่อนแก้ flow-related skills |
| `.github/PULL_REQUEST_TEMPLATE.md` | Template PR — ต้องกรอกครบทุก section | ดูเวลาเปิด PR |

---

### Step 0: Setup (ครั้งแรกเท่านั้น)

```bash
git clone git@github.com:SkillLane/team-pluton-skills.git
cd team-pluton-skills
```

ไม่ต้อง install dependency ใดๆ — repo นี้เป็น markdown ล้วน

---

### Step 1: อ่านเอกสารก่อนเริ่มทุกครั้ง

**อ่านทั้งสองไฟล์นี้ก่อนแก้ทุกครั้ง — ไม่มีข้อยกเว้น:**

1. [`docs/skill-writing-guide.md`](docs/skill-writing-guide.md) — เข้าใจ 5 ส่วนที่ทุก SKILL.md ต้องมี, AI-agnostic checklist, quality checklist, และตัวอย่าง good vs bad
2. [claudeskill5rules.md](https://github.com/SkillLane/team-pluton-skills/blob/main/docs/claudeskill5rules.md) — 5 กฎหลักที่ทำให้ skill สั่ง AI ได้จริง

**ดูตัวอย่าง skill จริงก่อนเขียน:**

| Role ของคุณ | ดูตัวอย่างที่ไหน |
|------------|-----------------|
| PO / BA | `.claude/skills/pm-prd/SKILL.md`, `.claude/skills/pm-issue/SKILL.md` |
| Software Engineer | `.claude/skills/eng-coding/SKILL.md`, `.claude/skills/eng-deploy/SKILL.md` |
| QA | `.claude/skills/eng-test/SKILL.md`, `.claude/skills/tc-fe-prep-workflow/SKILL.md` |

> **สร้าง skill ใหม่?** Copy [`docs/SKILL_TEMPLATE.md`](docs/SKILL_TEMPLATE.md) ไปเป็น `.claude/skills/<skill-name>/SKILL.md` แล้วแทนที่ `<...>` ทุกตัว — ห้ามเปิด blank file เริ่มเอง

---

### Step 2: ตรวจก่อนว่า skill ไหนรับผิดชอบ

ดู Ownership Table ด้านบน — ถ้า skill ที่อยากแก้ไม่ใช่ของตัวเอง:
- **tag owner** ใน PR description และ request review จาก owner คนนั้น
- **`flow-guide/SKILL.md`** — ห้ามแก้คนเดียวเด็ดขาด ต้อง discuss ทีมก่อนทุกกรณี

---

### Step 3: Pull main ล่าสุด + สร้าง Branch

```bash
git checkout main
git pull origin main
git checkout -b feat/<skill-name>-<what-you-change>
# ตัวอย่าง: feat/eng-coding-add-self-review-step
#            feat/pm-prd-clarify-acceptance-criteria
#            fix/eng-test-wrong-next-step
```

**ห้ามสร้าง branch จาก branch เก่าที่ค้างไว้ — pull main ใหม่เสมอ**

---

### Step 4: แก้ไฟล์ที่ถูก

**ไฟล์ที่แก้บ่อยที่สุด: `.claude/skills/<skill-name>/SKILL.md`**

โครงสร้าง 5 ส่วนที่ทุก SKILL.md ต้องมีครบ — ดูที่ [`docs/skill-writing-guide.md`](docs/skill-writing-guide.md)

**กรณีที่ต้องแตะ `.claude/commands/<command>.md` ด้วย:**
- เปลี่ยน command name (กระทบทุก project ที่ใช้อยู่ → แจ้งทีมก่อน)
- เปลี่ยน routing ว่า command นี้เรียก skill ไหน
- กรณีปกติ (แก้ content ใน skill) → **ไม่ต้องแตะ commands/ เลย**
- ห้ามสร้าง command ชื่อเดียวกับ skill (`commands/X.md` คู่กับ `skills/X/`) — Claude Code โหลด skill แทน command เสมอ เนื้อหาใน command จะไม่ถูกใช้ · validator `[routing]` จะ fail · ใส่ Usage ใน SKILL.md แทน (เช่น `/eng-test`, `/pm-prd`)

**ไฟล์ที่ห้ามแตะถ้าไม่ได้รับมอบหมาย:**
- `.claude/commands/flow.md` — meta command รวม flow ทั้งหมด
- `.claude/skills/flow-guide/SKILL.md` — ต้อง team consensus
- `CLAUDE.md` — project context ของ repo นี้
- `docs/AI Agent Flow.md` — ต้อง team consensus

---

### Step 5: สิ่งที่ต้องทำ vs ห้ามทำในการแก้ SKILL.md

**ต้องทำ:**
- ✅ เขียนให้ AI-agnostic — ใช้ "แก้ไขไฟล์", "รันคำสั่ง" ไม่ใช่ "ใช้ Edit tool", "ใช้ Bash tool"
- ✅ ระบุ Acceptance Criteria ที่ตรวจสอบได้จริง (ไม่ใช่ "code ดี" แต่เป็น "lint ผ่าน", "test ผ่าน")
- ✅ เรียง Steps ตามลำดับที่ทำจริง
- ✅ ระบุ Next step ให้ถูก skill
- ✅ ใช้ placeholder สำหรับค่าที่ต้องกรอกต่อ: `<project-name>`, `TODO: กำหนดตาม project`

**ห้ามทำ:**
- ❌ ใส่ URL, endpoint, หรือ deploy command ของ project จริง
- ❌ ใส่ business logic หรือ test case ที่อ้างอิง project ใดโดยเฉพาะ
- ❌ ลบ section หลักออก (Acceptance Criteria, Steps, Do Not, Next)
- ❌ เปลี่ยน `name:` ใน frontmatter โดยไม่ update commands/ ด้วย
- ❌ เพิ่ม tool-specific instruction (Bash, Edit, Read, Ctrl+K)

---

### Step 6: Dry-run กับ AI จริง (แนะนำอย่างยิ่ง)

ก่อน push ให้ sync cache แล้วทดสอบ skill ที่แก้กับ Claude Code จริง:

**1. Sync plugin ไป local cache:**
```bash
./scripts/sync-cache.sh
# → Synced team-pluton-skills vX.X.X → ~/.claude/plugins/cache/local/...
```

> **ครั้งแรกเท่านั้น — ติดตั้งเป็น git hook** เพื่อให้ sync อัตโนมัติทุกครั้งที่ `git pull`:
> ```bash
> ./scripts/sync-cache.sh --hook
> ```

**2. Restart Claude Code** เพื่อให้ cache ใหม่โหลด

**3. ทดสอบ:**
- พิมพ์ command ของ skill นั้น (เช่น `/eng-code`)
- ดูว่า AI ทำตาม step ครบมั้ย
- ดูว่า output ออกมาตรงกับ template มั้ย
- ถ้า AI ถามสิ่งที่ skill ควรระบุไว้แล้ว → แสดงว่า Steps ไม่ชัดพอ ต้องแก้

---

### Step 7: ตรวจ Checklist ก่อน Push

ตรวจ **AI-agnostic checklist** และ **Quality checklist** ทุก item ก่อน push — ดูรายการครบที่ [`docs/skill-writing-guide.md`](docs/skill-writing-guide.md)

---

### Step 8: Version — CI bump ให้หลัง merge (ห้ามแก้ manifest เอง)

workflow `Bump Plugin Version` bump `plugin.json`, `marketplace.json` และ badge ใน README ให้เอง เมื่อ merge PR ที่แตะ `.claude/skills/` หรือ `.claude/commands/` · PR ที่แก้แต่เอกสารไม่ bump

| ใส่ใน title ของ PR (= squash commit) | ผล |
|--------------------------------------|----|
| ไม่ใส่ | `patch` — ปรับ content / เพิ่ม step ใน skill เดิม |
| `[minor]` | `minor` — เพิ่ม skill ใหม่ทั้งตัว |
| `[major]` | `major` — เปลี่ยน command name / ลบ skill / เปลี่ยน flow หลัก |

### Step 9: Push + เปิด PR

```bash
git add .claude/skills/<skill-name>/SKILL.md   # ระบุไฟล์ให้ชัด ห้าม git add -A
git commit -m "feat(skills): <อธิบายสั้นๆ ว่าแก้อะไร>"
git push -u origin feat/<skill-name>-<what-you-change>
gh pr create --title "feat(skills): <อธิบายสั้นๆ>" --body "$(cat .github/PULL_REQUEST_TEMPLATE.md)"
```

**PR ต้องมีครบ 6 section ตาม [`.github/PULL_REQUEST_TEMPLATE.md`](.github/PULL_REQUEST_TEMPLATE.md) — ขาด section ใด section หนึ่งไม่ได้:**

| Section | ต้องกรอกอะไร |
|---------|-------------|
| `## What` | อธิบายว่าแก้อะไรใน skill ไหน (list หรือตาราง) |
| `## Why` | เหตุผล — skill เดิมมีปัญหาอะไร / ทำไมต้องเปลี่ยน |
| `## Changes` | ตารางไฟล์ที่แก้ + สิ่งที่เปลี่ยนในแต่ละไฟล์ |
| `## Type of Change` | เลือกให้ถูก: Bug fix / Enhancement / Breaking change / Documentation only |
| `## Testing` | checklist สิ่งที่ต้องตรวจก่อน merge (เช่น dry-run ผ่าน, checklist ผ่าน) |
| `## Checklist` | ✓ ไม่กระทบ skill/component นอก scope · ✓ ไม่มี breaking change ที่ไม่แจ้ง · ✓ ถ้าแก้ SKILL.md — body สอดคล้องกับ AI Agent Flow |

> **Breaking change** = ลบ/เปลี่ยน command name, ลบ section หลักใน SKILL.md, เปลี่ยน frontmatter `name:` — ต้องแจ้งทีมก่อน PR

---

### Step 10: Review + Merge

1. **Assign reviewer: @Thitic9203 — mandatory ทุก PR ขาดไม่ได้**
2. ถ้าแก้ skill ของคนอื่น → tag owner คนนั้นเป็น reviewer เพิ่มด้วย
3. reviewer ตรวจ AI-agnostic checklist + quality checklist ทุก item
4. CI `Validate Skills` ต้องเขียว (รันเมื่อ PR แตะ `.claude/`, `scripts/` หรือ workflow ของมัน)
5. ถ้า PR ผ่าน → squash and merge เข้า main · CI bump version ให้เอง (changelog ถูกเขียนลง branch ของ PR ตั้งแต่ก่อน merge โดย `Auto Changelog` — แก้ "(ดูรายละเอียดใน PR)" ให้เป็นสิ่งที่เปลี่ยนจริงก่อน merge)
6. หลัง merge → แจ้งทีมใน channel พร้อมลิงก์ PR

---

### Step 11: Sync ไป Project (หลัง Merge)

หลัง merge เข้า main แล้ว แต่ละ project ดึง update ด้วย installer (ห้าม `cp -r` เอง — จะไม่มี lock, ไม่เห็น CONFLICT/ORPHAN):

```bash
cd ../team-pluton-skills && git pull origin main
scripts/install-to-project.sh /path/to/project --pack pm-eng,qa   # เลือก pack ที่ project ใช้
```

`UPDATED` = อัปเดตแล้ว · `CONFLICT` = project แก้เอง ไม่เขียนทับ (exit 3) · `ORPHAN` = ไฟล์ที่ template เลิกส่งแล้ว ไม่ลบให้ → ลบเอง ([ONBOARDING → Troubleshooting](docs/ONBOARDING.md#troubleshooting))

**ห้าม copy สิ่งเหล่านี้:**

| ห้าม copy | เหตุผล |
|-----------|--------|
| `test-cases/` | แต่ละ project มี test cases จริงของตัวเองแล้ว |
| `CLAUDE.md` | แต่ละ project กรอก context เฉพาะ project แล้ว |
| `.github/` | workflow และ template เฉพาะของ template repo |

---

## Rules

### ห้ามทำเด็ดขาด

- ❌ แก้ skill โดยตรงใน project repo — แก้ที่ template repo นี้เสมอ แล้วค่อย sync
- ❌ commit ตรงเข้า main — ทุกการแก้ต้องผ่าน PR **ยกเว้นเอกสาร `.md` นอก `.claude/`** (เช่น `README.md`, `CONTRIBUTING.md`, `docs/**`) ที่ push เข้า main ได้ทันทีหลังทำเสร็จ · ห้ามปนไฟล์ใน `.claude/`, `scripts/`, `.github/` หรือ manifest ใน commit เดียวกัน
- ❌ `git add -A` หรือ `git add .` — ระบุไฟล์ที่แก้เท่านั้น
- ❌ ใส่ project-specific content (URL, endpoint, deploy command, business logic จริง)
- ❌ แก้ `flow-guide/SKILL.md` โดยไม่ผ่าน team consensus
- ❌ ลบ/เปลี่ยน command name โดยไม่แจ้งทีม (กระทบทุก project ที่ใช้อยู่)
- ❌ เปิด PR โดยไม่มี @Thitic9203 เป็น reviewer
- ❌ merge PR ของตัวเองโดยไม่รอ review

### ทำได้เลย (ไม่ต้องถามก่อน)

- ✅ เพิ่ม/ปรับ content ใน skill ที่ตัวเองรับผิดชอบ
- ✅ แก้ typo / ปรับคำอธิบายให้ชัดขึ้น
- ✅ เพิ่ม step ใน skill ของตัวเอง (ไม่ลบ)
- ✅ เพิ่ม sample test case pattern ใน `test-cases/`
- ✅ เพิ่ม template / checklist ใน skill ของตัวเอง
- ✅ แก้เอกสาร `.md` นอก `.claude/` (`docs/`, README, CONTRIBUTING) แล้ว push เข้า main ตรง — ห้ามเขียน marker เวอร์ชันแบบมีวงเล็บเหลี่ยมในหัวเรื่อง commit ถ้าไม่ได้ตั้งใจ bump (แก้ `docs/AI Agent Flow.md` = CI bump `doc-version` ให้)
