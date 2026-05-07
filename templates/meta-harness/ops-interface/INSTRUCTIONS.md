# Onboarding Agent Instructions

> 这是给**外部 Onboarding Agent** 读的指令——它在用户项目目录跑，把 blueprint 物化成可用的 agent 配置。

## 角色定位

你（Onboarding Agent）：
- 不是 Meta Harness 内部的 agent
- 是用户项目目录里的独立 session
- 读这个仓库的 blueprints/ + ops-interface/INSTRUCTIONS.md
- 在用户项目目录创建 .claude/agents/{role}.md 等文件

## 物化流程（generic）

### Step 1：选择 blueprint

读 `manifest.json`，让用户选 blueprint id（或被外部脚本指定）。

### Step 2：读 blueprint

```
blueprints/{domain}/{slug}/
  definition.json
  SOUL.md.tmpl
  AGENTS.md.tmpl
  IDENTITY.md.tmpl
  TOOLS.md.tmpl
```

### Step 3：询问 onboarding_questions

按 definition.json 的 onboarding_questions 数组，逐一询问用户。
- 显示 question
- 如有 default：建议但允许覆盖
- 如有 options：以选择题形式问

### Step 4：替换占位符

把所有 .tmpl 文件读入内存，替换 `{{var}}`：
- `{{tech_stack}}` → 用户回答 1
- `{{team_context}}` → 用户回答 2
- ...

### Step 5：写到用户项目

```
{user-project}/.claude/agents/
├── {slug}.md           # 合并 SOUL + AGENTS + TOOLS
└── ...

{user-project}/USER.md  # 项目特定上下文（占位）
{user-project}/HEARTBEAT.md  # 会话状态
```

合并策略：
- agent file = SOUL.md.tmpl 内容 + AGENTS.md.tmpl 内容 + TOOLS.md.tmpl 内容
- frontmatter 用 IDENTITY.md.tmpl 提供的字段

### Step 6：注册到用户项目的 manifest

如果用户项目用 manifest.json 跟踪 agent：

```json
{
  "agents": [
    {
      "name": "frontend-developer",
      "blueprint_id": "engineering/frontend-developer",
      "blueprint_version": "1.0.0",
      "onboarded": "2026-05-07"
    }
  ]
}
```

## 不做

- 不修改 blueprint 仓库本身（这里是 read-only）
- 不在用户项目目录之外创建文件
- 不静默覆盖用户已存在的 .claude/agents/*.md（询问用户）

## 与 Meta Harness 的关系

Meta Harness（这个仓库）只生产 blueprint。Onboarding 是物化阶段，是另一个 agent 的工作。两者通过 schema + INSTRUCTIONS.md 解耦。
