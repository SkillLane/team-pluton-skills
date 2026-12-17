# /jd — qa-jira-tools

draft การ์ด Bug จากหัวข้อสั้นๆ ไว้ copy ไปสร้างเอง (Title, Description, Environment, Steps, Expected, Actual)

## Usage

```
/jd <Jira URL หรือ key | หัวข้อ bug>
```

## Examples

```
/jd <ระบบ> <อาการสั้นๆ>
/jd <ระบบ> กดสร้างข้อสอบไม่ได้
```

## What AI Does

อ่านและทำตาม `.claude/skills/qa-jira-tools/SKILL.md` หัวข้อคำสั่ง `/jd` · อ่าน Jira อย่างเดียว ไม่สร้าง แก้ เปลี่ยน status หรือ comment การ์ด

## Skill File

`.claude/skills/qa-jira-tools/SKILL.md`
