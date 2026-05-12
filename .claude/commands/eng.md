# /eng — Engineering Orchestrator

สั่ง Engineering skill ที่ต้องการโดยตรง

## Subcommands

| Command | Description |
|---------|-------------|
| `/eng:system-design` | ออกแบบ system architecture |
| `/eng:coding` | เขียน / แก้ code |
| `/eng:pr-review` | review PR ก่อน merge |
| `/eng:deploy` | deploy pipeline (staging → prod) |

## Usage

```
/eng:system-design <feature หรือ component ที่ต้องออกแบบ>
/eng:coding <ticket หรือ งานที่ต้องทำ>
/eng:pr-review <PR number หรือ branch>
/eng:deploy
```

## Skill Files

- `.claude/skills/eng-system-design/SKILL.md`
- `.claude/skills/eng-coding/SKILL.md`
- `.claude/skills/eng-pr-review/SKILL.md`
- `.claude/skills/eng-deploy/SKILL.md`
