# Contributing Guide

วิธีร่วมเขียนและปรับปรุง skill files ใน template repo นี้

---

## Ownership Table

แต่ละ skill มี role ที่รับผิดชอบเขียน/ปรับปรุงเนื้อหา:

| Skill File | Command | Owner (Role) | หมายเหตุ |
|------------|---------|-------------|---------|
| `pm-prd/SKILL.md` | `/pm-prd` | Product | PRD template + pre-questions |
| `pm-plan-phase/SKILL.md` | `/pm-plan` | Product | Phase planning |
| `pm-issue/SKILL.md` | `/pm-issue` | Product | Ticket/issue template |
| `eng-system-design/SKILL.md` | `/eng-design` | Software Engineer | Architecture design |
| `eng-coding/SKILL.md` | `/eng-code` | Software Engineer | Coding + self-review |
| `eng-test/SKILL.md` | `/eng-test` | QA | Test case management |
| `eng-pr-review/SKILL.md` | `/eng-review` | Software Engineer | PR review |
| `eng-deploy/SKILL.md` | `/eng-deploy` | Software Engineer | Deploy pipeline |
| `eng-hotfix/SKILL.md` | `/eng-hotfix` | Software Engineer | Hotfix pipeline |
| `eng-security/SKILL.md` | `/eng-security` | Software Engineer | Security checklist |
| `flow-guide/SKILL.md` | `/flow` | **Team consensus** | Meta flow — ห้ามแก้คนเดียว |

**test-cases/*.md** — เป็น sample pattern ใน template repo ทุกคนแก้ได้ แต่ห้ามใส่ project-specific content

---

## How to Edit a Skill

### แผนที่ไฟล์สำคัญใน repo

ก่อนแก้อะไรต้องรู้ว่าแต่ละไฟล์คืออะไร:

| Path | คืออะไร | แก้เมื่อไหร่ |
|------|---------|-------------|
| `.claude/skills/<skill-name>/SKILL.md` | **ตัว skill จริง** — AI อ่านและทำตาม | เมื่ออยากเปลี่ยน behavior ของ skill |
| `.claude/commands/<command>.md` | คำสั่งที่ user พิมพ์ (เช่น `/eng-code`) — ส่งต่อไป SKILL.md | เมื่อต้องเปลี่ยน trigger หรือ routing เท่านั้น |
| `.claude/test-cases/*.md` | Sample test case pattern (ไม่ใช่ test จริงของ project) | เมื่ออยากเพิ่ม pattern ตัวอย่าง |
| `.claude-plugin/plugin.json` | Plugin manifest — ชื่อ, คำอธิบาย, **version** ของ plugin | เมื่อ bump version ก่อน release |
| `.claude-plugin/marketplace.json` | Marketplace manifest — source URL + version ที่ใช้ distribute | เมื่อ bump version ก่อน release (ต้องตรงกับ plugin.json) |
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
| QA | `.claude/skills/eng-test/SKILL.md` |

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

โครงสร้างที่ทุก SKILL.md ต้องมีครบ:

```
---
name: <skill-name>          ← ชื่อ skill (ตรงกับชื่อ folder)
description: >              ← AI ใช้ตัดสินใจว่าจะ route มา skill นี้มั้ย
  Use when ...
  Do NOT use for: ...
---

# <skill-name> — <Title>   ← H1 + title
<คำอธิบายสั้น 1 บรรทัด>

## สกิลนี้ทำอะไรบ้าง      ← ต้องอยู่ถัดจาก H1 เสมอ (bullet list สั้นๆ)

## Acceptance Criteria      ← AI รู้ว่างานเสร็จเมื่อไหร่ (checklist)

## Steps                    ← ลำดับขั้นตอนที่ AI ทำตาม

## Do Not                   ← สิ่งที่ห้ามทำ + เหตุผล

## Next                     ← หลังเสร็จไปต่อ skill ไหน
```

**กรณีที่ต้องแตะ `.claude/commands/<command>.md` ด้วย:**
- เปลี่ยน command name (กระทบทุก project ที่ใช้อยู่ → แจ้งทีมก่อน)
- เปลี่ยน routing ว่า command นี้เรียก skill ไหน
- กรณีปกติ (แก้ content ใน skill) → **ไม่ต้องแตะ commands/ เลย**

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

**AI-agnostic checklist** (จาก [`docs/skill-writing-guide.md`](docs/skill-writing-guide.md)):
- [ ] ไม่มีคำสั่ง tool เฉพาะ platform (ไม่มี "use Bash tool", "use Edit tool", "กด Ctrl+K")
- [ ] ใช้ภาษากลาง ("แก้ไขไฟล์", "รันคำสั่ง", "สร้างไฟล์")
- [ ] อธิบาย WHAT + WHY — ไม่ระบุ HOW ที่ขึ้นกับ AI
- [ ] ไม่มี hardcoded project name, repo path, URL
- [ ] ไม่มี test case ที่อ้างอิง business logic จริงของ project ใด

**Quality checklist:**
- [ ] มี Acceptance Criteria ที่ตรวจสอบได้
- [ ] มี step-by-step ที่ AI ทำตามได้โดยไม่ต้องเดา
- [ ] มี output template หรือตัวอย่าง
- [ ] มี Next step ที่ถูกต้อง
- [ ] section `## สกิลนี้ทำอะไรบ้าง` อยู่ถัดจาก H1 ทันที
- [ ] ไม่แก้ไฟล์ที่ไม่เกี่ยวข้องกับ skill นั้น
- [ ] dry-run กับ AI จริงแล้ว (ถ้าทำได้)

---

### Step 8: Bump Version (ถ้า PR นี้เป็น release)

ไม่ต้อง bump version ทุก PR — bump เฉพาะเมื่อ PR นี้จะ release ออกให้ผู้ใช้จริง:

| เหตุการณ์ | Version bump |
|-----------|-------------|
| แก้ typo / คำอธิบาย | ไม่ต้อง bump |
| ปรับ content ใน skill เดิม | `patch` (1.0.4 → **1.0.5**) |
| เพิ่ม step หรือ section ใหม่ในใน skill เดิม | `patch` |
| เพิ่ม skill ใหม่ทั้งตัว | `minor` (1.0.4 → **1.1.0**) |
| เปลี่ยน command name / ลบ skill / เปลี่ยน flow หลัก | `major` (1.0.4 → **2.0.0**) |

**ถ้าต้อง bump — ต้องอัปเดต 2 ไฟล์ให้ตรงกันเสมอ:**

`.claude-plugin/plugin.json`:
```json
{ "version": "1.0.5" }
```

`.claude-plugin/marketplace.json` (อัปเดต 2 จุด):
```json
{
  "metadata": { "version": "1.0.5" },
  "plugins": [{ "version": "1.0.5" }]
}
```

### Step 9: Push + เปิด PR

```bash
git add .claude/skills/<skill-name>/SKILL.md   # ระบุไฟล์ให้ชัด ห้าม git add -A
# ถ้า bump version ด้วย ให้ add ทั้ง 2 ไฟล์ manifest:
# git add .claude-plugin/plugin.json .claude-plugin/marketplace.json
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

### Step 10: Review + Merge + Tag Release

1. **Assign reviewer: @Thitic9203 — mandatory ทุก PR ขาดไม่ได้**
2. ถ้าแก้ skill ของคนอื่น → tag owner คนนั้นเป็น reviewer เพิ่มด้วย
3. reviewer ตรวจ AI-agnostic checklist + quality checklist ทุก item
4. ถ้า PR ผ่าน → squash and merge เข้า main
5. **ถ้า PR นี้ bump version → สร้าง git tag หลัง merge ทันที:**
   ```bash
   git checkout main && git pull origin main
   git tag v1.0.5
   git push origin v1.0.5
   ```
6. หลัง merge → แจ้งทีมใน channel พร้อมลิงก์ PR (และ tag ถ้ามี)

---

### Step 11: Sync ไป Project (หลัง Merge)

หลัง merge เข้า main แล้ว แต่ละ project ดึง update ด้วย:

```bash
# รันจาก root ของ project ที่ต้อง sync
cp -r ../team-pluton-skills/.claude/skills/   .claude/skills/
cp -r ../team-pluton-skills/.claude/commands/ .claude/commands/
```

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
- ❌ commit ตรงเข้า main — ทุกการแก้ต้องผ่าน PR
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
- ✅ แก้ `docs/` (guide, template) — แต่ก็ต้อง PR
