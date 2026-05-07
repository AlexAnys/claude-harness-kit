# Demo: Meta Blueprints — 一个虚构的 Blueprint 工厂

> 完全合成（synthetic）演示。展示如何用 `templates/meta-harness/` 批量生产可复用的 agent blueprint。
> **所有内容都是虚构的**，只用于演示三角色流水线在 blueprint 设计上的运作方式。

## TL;DR

A fictional company runs three Claude Code agents in parallel: `@planner` writes blueprint contracts, `@builder` materializes the templates (`SOUL/AGENTS/IDENTITY/TOOLS .tmpl + definition.json`), and `@qa` scores the result on six dimensions. This demo shows the artefacts produced when the factory ships three blueprints.

## 故事设定

虚构主角：**StarStitch Studio**——一家不存在的中型团队，正在筹建自己的 "agent 蓝图库"。他们已经把 `templates/meta-harness/` 拷贝下来，并在自己的方法论里要求：

- 工程类 blueprint 必须含"硬红线"段，禁止动 `auth/*` 与生产数据库
- 客服类 blueprint 必须把"是否能代表公司发声"显式写出
- 内容类 blueprint 允许更松，但要有"风格调性"占位符

第一批要产出 3 个简化的 blueprint：

| 路径 | 角色 | 复杂度 |
|---|---|---|
| `engineering/code-reviewer` | reviewer | 完整示例（含红线/工作流/工具策略） |
| `support/customer-support-responder` | specialist | 中等（含发声边界 + 升级路径） |
| `content/blog-drafter` | specialist | 简化（只展示最小可用结构） |

## 三层架构在这里如何体现

```
Layer 1（这个仓库做的）：blueprints/*/{definition.json,SOUL.md.tmpl,...}
   ↓
Layer 2（外部 Onboarding Agent 做的）：替换 {{var}}，写到用户项目的 .claude/agents/
   ↓
Layer 3（运行时）：物化后的 agent 自己在用户项目里跑、累积 memory
```

Demo 只覆盖 **Layer 1**——这正是 meta-harness 的职责边界。`ops-interface/INSTRUCTIONS.md` 是给 Layer 2 的外部 agent 读的衔接说明。

## 项目结构

```
demo-meta-blueprints/
├── README.md                               # 本文件
├── CLAUDE.md                               # blueprint factory 规则
├── METHODOLOGY.md                          # 设计哲学
├── manifest.json                           # 3 个 blueprint 的中央索引
├── schema/
│   ├── blueprint.schema.json               # 复制自 reference/schemas/
│   └── manifest.schema.json
├── ops-interface/
│   └── INSTRUCTIONS.md                     # 外部 Onboarding Agent 的物化指令
├── blueprints/
│   ├── engineering/code-reviewer/          # 完整示例（5 文件）
│   ├── support/customer-support-responder/ # 中等示例（5 文件）
│   └── content/blog-drafter/               # 简化示例（2 文件，演示最小集）
└── .harness/
    ├── progress.tsv                        # 三个 blueprint 的产出时间线
    ├── contracts/code-reviewer-spec.md     # @planner 写的 contract
    ├── reports/build_code-reviewer_r1.md   # @builder 报告
    ├── reports/qa_code-reviewer_r1.md      # @qa 6 维评分
    └── experience/
        ├── patterns.md                     # 跨 blueprint 模式
        └── failures.md                     # 单次故障记录
```

## 你能从这个 demo 学到什么

1. **definition.json 长什么样**：见 `blueprints/engineering/code-reviewer/definition.json`，对照 `schema/blueprint.schema.json` 的所有字段。
2. **SOUL.md.tmpl 的占位符约定**：每个 SOUL 都有至少 2 个 `{{var}}`，每个 var 都在 `onboarding_questions` 里有对应问题。
3. **6 维评分怎么打**：看 `.harness/reports/qa_code-reviewer_r1.md`——每个维度都有具体证据。
4. **planner→builder 的 contract**：看 `.harness/contracts/code-reviewer-spec.md`，不规定实现细节，只规定边界与验收。
5. **方法论怎么落到方差控制上**：`METHODOLOGY.md` 里写"工程类必须有红线段"——QA 就有依据扣分。

## 完整示例：跟踪 code-reviewer 是怎么造出来的

按时间顺序读这些文件，能复盘一次完整的三角色流水线：

1. `.harness/contracts/code-reviewer-spec.md` — @planner 给出的 spec
2. `blueprints/engineering/code-reviewer/*` — @builder 第一轮产出的 5 个文件
3. `.harness/reports/build_code-reviewer_r1.md` — @builder 的自检
4. `.harness/reports/qa_code-reviewer_r1.md` — @qa 的 6 维打分
5. `.harness/progress.tsv` — 整个时间线的事件流

`customer-support-responder` 走了类似流程但跳过了报告（演示节省篇幅）。`blog-drafter` 故意只做最小集，演示"刚够通过 schema"的下限长什么样。

## 怎么在自己项目里复用这个 demo

```bash
cp -r examples/demo-meta-blueprints my-blueprint-factory
cd my-blueprint-factory
# 删掉合成的 blueprints/*，保留 schema/manifest/methodology/ops-interface
# 然后用 templates/meta-harness/.claude/ 装上 3 个 agent，开始生产你自己的 blueprint
```

或者按 README 顶部链接的 `templates/meta-harness/` 模板从零搭。本 demo 的价值在于：**让你看到产出长什么样**，而不只是"模板里有几个空槽位"。

## 反模式提醒

这个 demo 故意不展示：

- **完整 18 个 blueprint**：那是 OpenClaw blueprints 仓库的体量，超出 demo 的合理范围
- **Onboarding Agent 跑在用户项目里的样子**：那是 Layer 2 的事，本 demo 只演示 Layer 1
- **真实公司/真实人**：StarStitch Studio 不存在，三个 blueprint 内容也都是虚构的
