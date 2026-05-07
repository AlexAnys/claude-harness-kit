# Onboarding Agent Instructions（demo-meta-blueprints）

> 这是给**外部 Onboarding Agent** 读的指令——它在用户项目目录跑，把这里的 blueprint 物化成可用的 agent 配置。

## 角色定位

你（Onboarding Agent）：
- **不是** demo-meta-blueprints 内部的 agent
- 是用户项目目录里的独立 session
- 读这个仓库的 `blueprints/` + 本文件
- 在用户项目目录创建 `.claude/agents/{slug}.md` 等文件

## 物化流程（generic）

### Step 1：选择 blueprint

读 `manifest.json`，让用户选 blueprint id。当前可选：

| id | 复杂度 | 推荐场景 |
|---|---|---|
| `code-reviewer` | 完整 | 工程团队需要 PR review 自动化 |
| `customer-support-responder` | 中等 | 客服团队首触应答 |
| `blog-drafter` | 简化 | 内容团队博客初稿 |

### Step 2：读 blueprint

```
blueprints/{domain}/{slug}/
  definition.json
  SOUL.md.tmpl
  AGENTS.md.tmpl     # blog-drafter 简化版没有
  IDENTITY.md.tmpl   # blog-drafter 简化版没有
  TOOLS.md.tmpl      # blog-drafter 简化版没有
```

注意：`blog-drafter` 故意只产出 `definition.json` + `SOUL.md.tmpl`，演示"最小可用"下限。物化时如果某个 .tmpl 缺失，跳过它，不要报错。

### Step 3：询问 onboarding_questions

按 `definition.json` 的 `onboarding_questions` 数组，逐一询问用户。
- 显示 question
- 如有 default：建议但允许覆盖
- 如有 options：以选择题形式问

### Step 4：替换占位符

读所有存在的 .tmpl 文件入内存，替换 `{{var}}`：
- `{{tech_stack}}` → 用户回答 1
- `{{brand_voice}}` → 用户回答 2
- ...

如果某个 `{{var}}` 在 .tmpl 里出现但 `onboarding_questions` 没有对应项——这是 blueprint 的 bug，不要硬塞默认值，应该报错并指明该 var 名。

### Step 5：写到用户项目

```
{user-project}/.claude/agents/
└── {slug}.md           # 合并 SOUL + AGENTS + TOOLS

{user-project}/USER.md  # 项目特定上下文（占位）
{user-project}/HEARTBEAT.md  # 会话状态
```

合并策略：
- agent 文件 = SOUL.md.tmpl 内容 + AGENTS.md.tmpl 内容 + TOOLS.md.tmpl 内容
- frontmatter 用 IDENTITY.md.tmpl 提供的字段（name / emoji / vibe / model）
- 如 IDENTITY 缺失，用 definition.json 的 name/role 推导

### Step 6：注册到用户项目的 manifest

如果用户项目用 manifest.json 跟踪 agent：

```json
{
  "agents": [
    {
      "name": "code-reviewer",
      "blueprint_id": "code-reviewer",
      "blueprint_version": "1.0.0",
      "onboarded": "2026-05-07"
    }
  ]
}
```

## 三个 blueprint 的特殊提示

### code-reviewer
- onboarding_questions 中 `escalation_channel` 是必答（影响 P0 升级路径）
- 物化后建议用户在 `.claude/settings.json` 设 `tools.forbidden: ["Agent"]` 强制工具边界

### customer-support-responder
- 必答：`max_refund_amount`（决定可代表公司同意的退款上限）
- 物化后 USER.md 里要写公司全名（SOUL 里有 `{{company_name}}`）

### blog-drafter
- 简化版，只问 2 个问题：`brand_voice` + `target_audience`
- 物化后只生成 `.claude/agents/blog-drafter.md`，没有 IDENTITY/TOOLS 单独文件

## 不做

- 不修改 demo-meta-blueprints 仓库本身（这里是 read-only）
- 不在用户项目目录之外创建文件
- 不静默覆盖用户已存在的 `.claude/agents/*.md`（询问用户）

## 与 Meta Harness 的关系

demo-meta-blueprints 只生产 blueprint。Onboarding 是物化阶段，是另一个 agent 的工作。两者通过 schema + 本 INSTRUCTIONS.md 解耦。
