# Template: meta-harness

> @planner → @builder → @qa。**用 Harness 生成 blueprints**。批量生产 agent 模板的工厂。

## 何时用

- 你要为团队生产 N 个角色化 agent（design / sales / marketing / pm / dev / qa / ...）
- 你做"agent 模板市场"或"agent 蓝图库"
- 你已经有 1-2 个手工 blueprint，想规模化

**绝大多数个人用户用不到这个模板**。如果你不确定，从 `templates/software-dev/` 开始。

## 三角色

| 角色 | 工作 | 文件 |
|---|---|---|
| @planner | 单 blueprint 需求分析 + spec | `.claude/agents/planner.md`（独立 Planner，因为 blueprint 设计需要研究） |
| @builder | 物化模板：生成 SOUL/AGENTS/IDENTITY/TOOLS .tmpl + definition.json | `.claude/agents/builder.md` |
| @qa | 6 维度评分（Schema/Manifest/Templates/Content/Coverage/Onboarding） | `.claude/agents/qa.md` |

## 项目结构

```
your-meta-harness/
├── CLAUDE.md
├── METHODOLOGY.md                     # 你的 blueprint 设计方法论
├── manifest.json                      # 所有 blueprint 中央索引
├── .claude/
│   ├── settings.json                  # agent: planner（在 meta 中是 entry）
│   ├── agents/
│   │   ├── planner.md
│   │   ├── builder.md
│   │   └── qa.md
│   └── hooks/
├── .harness/
│   ├── spec.md                        # 6 维度评分定义
│   ├── test.md
│   ├── progress.tsv
│   ├── contracts/                     # planner → builder 简报
│   ├── reports/                       # build / qa 报告
│   └── experience/
├── blueprints/                        # 生产的 blueprint 库
│   ├── engineering/
│   │   └── frontend-developer/
│   │       ├── definition.json
│   │       ├── SOUL.md.tmpl
│   │       ├── AGENTS.md.tmpl
│   │       ├── IDENTITY.md.tmpl
│   │       └── TOOLS.md.tmpl
│   └── ...
├── units/                             # 可生成的"单位"模板（高级用法）
├── schema/
│   ├── blueprint.schema.json
│   └── manifest.schema.json
└── ops-interface/
    └── INSTRUCTIONS.md                # Onboarding Agent 的物化指令
```

## 5 步上手

1. `bash <kit>/scripts/init-harness.sh meta-harness ~/your-meta-harness`
2. 编辑 `METHODOLOGY.md` 定义你的 blueprint 设计哲学（什么领域、什么规模、什么风格）
3. 编辑 `manifest.json` 占位（暂时空 blueprints）
4. `claude` 启动 → "我要生产一个 frontend-developer blueprint"
5. @planner → @builder → @qa 流水线产出第一个 blueprint

## 三层架构

```
Layer 1: 你做的（这个仓库）
  - definition.json + 4 个 .tmpl
  
Layer 2: Onboarding Agent 做（用户项目目录）
  - 替换 {{var}}
  - 生成 USER.md / HEARTBEAT.md
  - 写入项目
  
Layer 3: Agent 自己（运行时）
  - memory/ 累积
  - skills/ 学到的工具
```

Meta Harness 只做 Layer 1。Onboarding 是另一个 agent 的职责。

## 评分维度

详见 `.harness/spec.md`：

| 维度 | 满分 |
|---|---|
| Schema 有效性 | 2 |
| Manifest 同步 | 1 |
| 模板完整性 | 2 |
| 内容质量 | 3 |
| 参数覆盖 | 1 |
| Onboarding 就绪 | 1 |
| **总分** | **10** |

Pass threshold：8。

## 与 OpenClaw / blueprints 仓库的关系

如果你有像 `openclaw-agent-blueprints` 那样的现成 blueprint 仓库，本模板可以：
- 增量加 .harness/ 与 .claude/ 目录（Overlay 原则）
- 复用既有 blueprints/ + manifest.json + schema/
- 用三角色流水线为新 blueprint 把关质量

## 反模式

❌ **Meta Harness 自己物化到用户项目**：保持职责分离，物化由 Onboarding Agent 做
❌ **跳过 schema 校验**：每个 blueprint 必须通过 schema，否则 manifest.json 失去 SSoT 价值
❌ **滥用占位符**：只有真正项目特定的字段才用 {{var}}，通用内容直接写

## 适配技巧

### 多个领域（domain）的 blueprints
按 `blueprints/{domain}/{slug}/` 组织。@planner 写 contract 时指定 domain，@builder 自动放对位置。

### 跨 blueprint 共享 SOUL 段落
公共段落抽到 `blueprints/_shared/safety-rules.md`，每个 SOUL.md.tmpl 用 `{{include _shared/safety-rules.md}}` 引用。Onboarding 时统一展开。

### 版本控制
每个 blueprint 在 definition.json 有 version 字段。重大改动 bump major。manifest.json 跟踪。
