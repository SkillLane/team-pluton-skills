# Docs Reorganization Design

**Date:** 2026-05-27  
**Status:** Approved  
**Goal:** Eliminate overlapping content across README, CONTRIBUTING, docs/, and Wiki — each piece of information has exactly one home, others use links.

---

## Problem

The same content appears in multiple places:

| Content | Appears in |
|---------|-----------|
| Directory structure tree | README.md, CONTRIBUTING.md, docs/README.md, docs/AI Agent Flow.md |
| Who Owns What / Ownership | CONTRIBUTING.md, docs/README.md, docs/skill-writing-guide.md |
| Contributor workflow (step-by-step) | CONTRIBUTING.md (Steps 0-11), docs/skill-writing-guide.md (6-step summary) |
| AI-Agnostic + Quality Checklist | CONTRIBUTING.md Step 7, docs/skill-writing-guide.md |
| Getting Started / Setup | README.md, docs/AI Agent Flow.md, Wiki/Setup-Guide, Wiki/Home |
| Slash Commands table | README.md, docs/AI Agent Flow.md, Wiki/Skill-Reference |
| AI Compatibility | README.md, Wiki/Setup-Guide |
| Updating the Standard | README.md, Wiki/Setup-Guide |
| Project description + Principles | README.md, Wiki/Home |

---

## Design: Single Source of Truth

### Responsibility Split

```
README.md        → "What is this?" — visitor/user ที่เพิ่งเจอ repo
CONTRIBUTING.md  → "How to contribute?" — workflow ของ contributor (branch, PR, version, rules)
docs/            → Technical reference — versioned กับ code, authoritative
Wiki             → Extended guides — editable โดยตรงบน GitHub
```

### Canonical Locations

| Content | Single Source | Remove From |
|---------|--------------|-------------|
| Project description + Principles | README.md | Wiki/Home |
| Directory structure tree | README.md | docs/README.md, CONTRIBUTING.md |
| Slash Commands quick-reference | README.md | — |
| Slash Commands with "When to Use" | docs/AI Agent Flow.md | — *(different table, different purpose — both stay)* |
| Ownership table | CONTRIBUTING.md | docs/README.md, docs/skill-writing-guide.md |
| Contributor workflow (Steps 0-11) | CONTRIBUTING.md | docs/skill-writing-guide.md Workflow section |
| SKILL.md format + checklists | docs/skill-writing-guide.md | CONTRIBUTING.md Steps 4 & 7 *(link instead)* |
| Detailed setup guide | Wiki/Setup-Guide | docs/AI Agent Flow.md "How to Use", README Getting Started |
| AI Compatibility | Wiki/Setup-Guide | README.md |
| Updating the Standard | Wiki/Setup-Guide | README.md |

---

## Changes Per File

### README.md
- **Remove:** Getting Started Steps 1-5 (detailed) → replace with Quick Start (3-line bash snippet + link to `Wiki/Setup-Guide`)
- **Remove:** "Updating the Standard" section → link to `Wiki/Setup-Guide`
- **Remove:** AI Compatibility section → link to `Wiki/Setup-Guide`
- **Keep:** description, principles, structure tree, slash commands quick-reference table, contributing links, references

### CONTRIBUTING.md
- **Remove:** SKILL.md skeleton from Step 4 → link to `docs/skill-writing-guide.md`
- **Remove:** AI-agnostic + quality checklists from Step 7 → link to `docs/skill-writing-guide.md`
- **Keep:** Ownership table, Steps 0-11 (full workflow), version bump guide, rules

### docs/skill-writing-guide.md
- **Remove:** "Who Writes What" table → link to `CONTRIBUTING.md`
- **Remove:** "Workflow สำหรับแก้ไข Skill" section → link to `CONTRIBUTING.md`
- **Keep:** 5 required sections, AI-agnostic checklist, quality checklist, good/bad examples, What Not to Include, SKILL.md Examples by role

### docs/README.md
- **Remove:** "Who Owns What" table → link to `CONTRIBUTING.md`
- **Remove:** "Repo Structure" tree → link to `README.md`
- **Remove:** "How to Write a New Skill" steps → link to `CONTRIBUTING.md`
- **Keep:** Reading order section + brief description of each file in docs/

### docs/AI Agent Flow.md
- **Remove:** "How to Use in Your Project" (Steps 1-6) → add brief note linking to `Wiki/Setup-Guide`
- **Keep:** Slash Commands table (with "When to Use" column — this is flow-context content, not duplicate of README), Universal Pattern, Work Types, Coding Loop, Deploy Pipeline, Usage Examples

### Wiki/Home.md
- **Remove:** description, principles, quick start bash snippet, usage examples → replace with one-liner + link to repo README
- **Keep:** Wiki page index, Latest Release section, References

### Wiki/Setup-Guide.md, Flow-Diagram.md, Skill-Reference.md, Changelog.md
- No structural changes — these are already the canonical source for their content
- Wiki/Flow-Diagram.md: add link to `docs/AI Agent Flow.md` for full mermaid diagrams

---

## Navigation Paths (Verification)

| Persona | Path |
|---------|------|
| นักพัฒนา project ใหม่ | README → Quick Start → Wiki/Setup-Guide |
| Contributor แก้ skill | README → CONTRIBUTING.md → docs/skill-writing-guide.md |
| เข้าใจ flow ทั้งระบบ | README → Slash Commands → docs/AI Agent Flow.md → Wiki/Flow-Diagram |
| New to repo ไม่รู้จะเริ่มไหน | docs/README.md → reading order → docs/ files |
| Browse ผ่าน GitHub Wiki | Wiki/Home → Setup-Guide / Skill-Reference / Flow-Diagram / Changelog |

---

## What Does NOT Change

- เนื้อหาทั้งหมดยังอยู่ครบ — ไม่มีอะไรถูกลบทิ้ง
- เฉพาะ duplicate copies ที่ถูกแทนที่ด้วย link
- ไฟล์ที่ไม่ได้อยู่ในรายการข้างต้นไม่ถูกแตะ
