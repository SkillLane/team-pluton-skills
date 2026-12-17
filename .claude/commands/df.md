# /df — qa-jira-tools

format การ์ด Jira เป็น 3 บรรทัด (OPEN Defect P? / Summary / URL) ไว้ copy ลง Discord (อ่าน Jira อย่างเดียว)

## Usage

```
/df <Jira URL หรือ key | หัวข้อ bug>
```

## Examples

```
/df https://<site>.atlassian.net/browse/<KEY>-123
/df <KEY>-123 P1
```

## What AI Does

อ่านและทำตาม `.claude/skills/qa-jira-tools/SKILL.md` หัวข้อคำสั่ง `/df` · อ่าน Jira อย่างเดียว ไม่สร้าง แก้ เปลี่ยน status หรือ comment การ์ด

## Skill File

`.claude/skills/qa-jira-tools/SKILL.md`
