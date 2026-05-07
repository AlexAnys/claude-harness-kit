# Meta Harness：用 Harness 生成 Harness

## 一句话

Meta Harness 是**用来生成、迭代、评估其他 Harness 或 agent blueprint 的 Harness**。它本身仍然遵守三角色分离。

## 何时需要 Meta Harness

绝大多数个人用户**永远用不到 Meta Harness**。它的典型场景是：

- 你要为团队生产 N 个角色化 agent（design / sales / marketing / pm / dev / qa / ...）
- 你要批量给多个项目生成基础 Harness（10+ 项目，手写不现实）
- 你在做"agent 模板市场"或"agent 蓝图库"

如果你只为自己的 1-3 个项目搭 Harness，用 `templates/software-dev/` 或 `templates/knowledge-wiki/` 就够了。

## 三层架构

```
Layer 1: 模板定义（机器可读 + 人可读）
  ├── definition.json     # 元数据、参数、onboarding 问题
  ├── SOUL.md.tmpl        # 人格 / 职责 / 红线
  ├── AGENTS.md.tmpl      # 工作流
  └── TOOLS.md.tmpl       # 工具指导

         ↓ 物化（Onboarding Agent 执行）

Layer 2: 项目特定实例
  ├── 替换 {{var}} 占位符
  ├── 生成项目特定的 USER.md / HEARTBEAT.md
  └── 写入项目目录

         ↓ 运行时积累

Layer 3: 自我迭代
  ├── memory/         # 每次 session 累积
  └── skills/         # Agent 学到的工具
```

## Meta Harness 自身的三角色

| 角色 | 职责 | 工具集 |
|---|---|---|
| **@planner** | 单个 blueprint 的需求分析 + spec | Read, Write(contracts/), SendMessage |
| **@builder** | 物化模板：生成 SOUL.md / AGENTS.md / TOOLS.md / definition.json | Read, Write, Edit, Bash, SendMessage |
| **@qa** | 6 维评分（Schema / Manifest / Templates / Content / Coverage / Onboarding） | Read, Bash, Write(reports/), SendMessage |

## 评分维度示例

```yaml
# .harness/spec.md 中的 QA 评分维度

dimensions:
  schema_validity:
    weight: 2
    check: "definition.json 通过 schema/blueprint.schema.json 校验"
  manifest_sync:
    weight: 1
    check: "manifest.json 中已登记此 blueprint"
  template_completeness:
    weight: 2
    check: "SOUL/AGENTS/IDENTITY/TOOLS 4 份模板齐全且非空"
  content_quality:
    weight: 3
    check: "SOUL.md 80-120 行，AGENTS.md 含 Every Session/任务处理/交付物"
  parameter_coverage:
    weight: 1
    check: "definition.json 中 onboarding_questions 覆盖所有 {{var}}"
  onboarding_ready:
    weight: 1
    check: "ops-interface/INSTRUCTIONS.md 含可执行的 onboarding 流程"

total: 10
pass_threshold: 8
```

## 物化（Materialization）流程

Meta Harness 的"产出"不是直接的 agent，是**可被物化的模板**。

物化由 Onboarding Agent（独立 agent，不是 Meta Harness 内部的）在用户项目目录执行：

```
用户项目目录
  ↓ 用户运行 onboarding
Onboarding Agent
  ↓ 读 ops-interface/INSTRUCTIONS.md
  ↓ 读 blueprint 的 definition.json
  ↓ 询问用户项目特定参数（{{tech_stack}} / {{team_size}} / ...）
  ↓ 替换占位符
  ↓ 生成 .claude/agents/<role>.md 等文件
完成
```

Meta Harness **不直接接触用户项目**，只生产模板。物化是另一个 agent 的职责。这保证：
1. Meta Harness 的开发不影响生产环境
2. Onboarding Agent 可以独立优化（adapter pattern）
3. 同一个 blueprint 可以适配不同物化策略

## 与 manifest.json 的关系

每个 blueprint 必须在 manifest.json 注册：

```json
{
  "blueprints": [
    {
      "id": "engineering/frontend-developer",
      "version": "1.2.0",
      "path": "blueprints/engineering/frontend-developer",
      "qa_score": 9,
      "qa_date": "2026-04-23",
      "compatible_models": ["opus[1m]", "sonnet[1m]"]
    }
  ]
}
```

manifest.json 是 SSoT（single source of truth）。改任何 blueprint 都要更新它。QA agent 的"manifest_sync"维度专门检查这一点。

## experience/ 在 Meta Harness 的应用

跨多个 blueprint 的迭代会沉淀模式：

- "中国市场领域的 agent 都需要额外的合规模块" → 加到 `templates/meta-harness/SOUL.md.tmpl` 的 region-specific 段落
- "技术栈类 agent 普遍需要 onboarding 时问 4 个问题" → 在 `definition.json` schema 加 default questions
- "Sales 类 agent 反复出现的红线遗漏" → 写到 `experience/patterns.md`

这些 patterns 反馈到 Meta Harness 的 builder.md prompt，下次生成 blueprint 自动覆盖。

## 反模式：Meta Harness 自己物化

❌ Meta Harness 内部的 @builder 直接写 `.claude/agents/foo.md` 到用户项目

正确：@builder 只写 `blueprints/<slug>/AGENTS.md.tmpl`。物化由 Onboarding Agent 在用户项目目录另行执行。

为什么：保持职责分离，避免 Meta Harness 误覆盖用户已有配置。

## 与本仓库的关系

`claude-harness-kit` 自己**就是 Meta Harness 的一种产物**——它把"如何设计 Harness"这件事的方法论沉淀成可复制的模板与脚本。

但它不是用 `templates/meta-harness/` 生成的，是手工迭代出来的。`templates/meta-harness/` 提供给那些**自己也想做 Harness 模板库**的高级用户。

普通用户无视它即可。
