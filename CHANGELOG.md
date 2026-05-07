# Changelog

All notable changes to claude-harness-kit are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] - 2026-05-07

Initial release.

### Added

#### 核心方法论文档
- `PRINCIPLES.md` — 10 条核心不变量 + 5 个反模式
- `METHODOLOGY.md` — 三种典型 Harness 模式（软件开发 / 知识编辑 / 运营）+ Meta Harness 概念
- `README.md` — 中文主体 + 英文 TL;DR + 5 分钟上手指南

#### docs/（深入解释）
- `00-why.md` — 缘起与适用边界
- `01-three-roles.md` — Coordinator / Generator / Evaluator 分离的 why
- `02-coordinator-vs-planner.md` — 默认合并 + 何时拆开
- `03-agent-teams.md` — Agent Teams vs Subagent Dispatch
- `04-overlay-pattern.md` — 在已有项目上叠加而非替代
- `05-tool-restriction.md` — 工具限制即流程强制
- `06-experience-layer.md` — failures.md / patterns.md 反馈环
- `07-meta-harness.md` — 用 Harness 生成 Harness
- `08-faq.md` — 常见疑问

#### templates/（6 套模板）
- `software-dev` — Coordinator → Builder → QA
- `knowledge-wiki` — Coordinator → Compiler → QA
- `operations` — Coordinator → Executor → Monitor
- `orchestrator` — CoS → Advisor → Ops（跨项目协调）
- `automation-task` — task-planner → task-executor → task-reviewer（cron + agent）
- `meta-harness` — @planner → @builder → @qa（生成 blueprints）

#### examples/（5 套合成案例）
- `demo-knowledge-base` — 虚构 LLM 工具研究知识库
- `demo-oss-lab` — 虚构开源工具研究实验室
- `demo-orchestrator` — 虚构开发者管理 5 项目的 portfolio
- `demo-automation-tasks` — 虚构每日 / 每周自动化任务
- `demo-meta-blueprints` — 虚构 blueprint factory（3 个示例 blueprint）

#### scripts/（4 个工具）
- `init-harness.sh` — 一键覆盖到目标项目
- `overlay-existing.sh` — 保守合并（不覆盖任何已存在文件）
- `upgrade-harness.sh` — 模板升级 diff
- `verify-harness.sh` — 跑 test.md 自检

#### reference/（共用资产）
- 8 个 agent prompt 模板（coordinator/planner/builder/compiler/executor/qa/monitor/reviewer）
- 3 个 hook 脚本（session-start / stop-qa-gate / stop-diff-check）
- `settings.json.template`
- 3 个 schema（blueprint / manifest / progress.tsv 格式）

### 缘起说明
本仓库的提议来自一次具体场景：OpenClaw 被 SRP 禁用后，订阅 Claude Code 的开发者失去了一条搭建 agent 基础设施的主要路径。本 kit 提供另一条——**完全运行在 Claude Code 自身工具体系（Agent / SendMessage / TeamCreate / Hooks）上**的多智能体 Harness 模板集。

方法论致敬：[Anthropic Harness Design](https://www.anthropic.com/engineering/harness-design-long-running-apps) 文章。
