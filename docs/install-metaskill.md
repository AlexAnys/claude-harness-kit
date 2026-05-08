# Installing MetaSkill (`harness-design`)

The kit's "Path B" (build a custom harness for a project that doesn't match any of the 5 pre-built frameworks) relies on the **`harness-design` Claude Code skill**, which we refer to as **MetaSkill** for short.

This skill is **not bundled with this repo**. It's a separate Claude Code skill that lives in your local `~/.claude/skills/harness-design/` directory.

## Why it's separate

- The skill is reusable across many projects, not specific to this kit.
- Anthropic and the community publish skills via the Claude Code Skill Hub (or your own private skills dir).
- Bundling it would create a duplicate of an asset that has its own versioning and update path.

## Installing

You have two paths.

### Path 1: From the official skill repository (preferred when available)

```bash
# Replace with the actual published skill location once it exists
claude skill install harness-design
```

> If `harness-design` is not yet on a public skill registry, use Path 2.

### Path 2: From a local clone

```bash
git clone <harness-design-skill-repo> ~/.claude/skills/harness-design
```

Then verify:

```bash
ls ~/.claude/skills/harness-design/SKILL.md
```

If the file exists, the skill is installed. Restart Claude Code (or open a new session) and try `/harness-design` in any project folder.

## Using

Once installed, `harness-design` works **inside your project**, not inside this kit. The flow is:

```bash
cd ~/dev/your-unique-project
claude
> /harness-design
```

The skill will:
1. Ask about your project's domain, scope, and reliability requirements.
2. Walk you through three-role separation decisions (Coordinator / Generator / Evaluator).
3. Decide whether to default to two-agent or three-agent layout.
4. Scaffold `.claude/agents/`, `.claude/hooks/`, `.harness/` in your project.

When done, you'll have a working harness tailored to your project — same shape as the pre-built frameworks in this kit, but customized to your domain.

## When to use MetaSkill vs a pre-built framework

| Use a pre-built framework | Use MetaSkill |
|---|---|
| Your project matches: knowledge vault / OSS install lab / cross-project portfolio / cron task / blueprint factory | Your project is something else (medical NLP, fine-tuning pipeline, IoT firmware build, etc.) |
| You want fast time-to-running (5 min) | You're OK spending 20-40 min answering scoping questions |
| You want pre-baked playbooks + experience layer | You'd rather start from a clean methodology and accumulate your own |
| You're new to multi-agent harnesses | You've used at least one of the pre-built frameworks already |

If you're unsure: try a pre-built framework first. If it doesn't fit after a week of use, switch to MetaSkill and design a custom one.

## Troubleshooting

- `/harness-design` not recognized → skill not installed. Verify `~/.claude/skills/harness-design/SKILL.md` exists.
- Skill runs but produces an unworkable scaffold → check the project has a clear domain. MetaSkill struggles with vague requirements ("just make me an AI assistant"). Pre-write a one-paragraph project intent before invoking it.
