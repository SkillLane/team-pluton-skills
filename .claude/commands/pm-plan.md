# /pm-plan — วางแผน Phase

แตก PRD ออกเป็น phase และ milestone ที่ทำได้จริง

## Usage

```
/pm-plan <milestone or epic>
```

## Examples

```
/pm-plan แตก PRD notification system เป็น phase
/pm-plan วางแผน milestone สำหรับ credit port v2
```

## What AI Does

1. อ่าน PRD ที่ approve แล้ว
2. แตกออกเป็น phase ที่แต่ละ phase ship ได้ด้วยตัวเอง
3. ระบุ milestone, timeline, dependencies
4. present ให้ผู้ใช้ review + approve

## Skill File

`.claude/skills/pm-plan-phase/SKILL.md`

## Next

หลัง approve → `/pm-issue`
