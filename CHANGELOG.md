# Changelog

All notable changes to claude-harness-kit are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.2.0] - 2026-05-08

**Major pivot**: from "abstract templates + synthetic examples" to "real frameworks, redacted to publish".

After v0.1.0, user feedback was that the abstract `templates/` + synthetic `examples/` approach lost the unique value of each real harness. v0.2.0 instead ships **the actual production frameworks** the author has been running since early 2026, with sensitive data (paths, project names, bws UUIDs, vault content) redacted but technical lessons preserved verbatim.

### Added

- `frameworks/opensource-lab/` — full 7-agent open-source project lab (33 files):
  - 7 agent definitions (coordinator / scout / planner / executor / qa / curator / comparator)
  - 6 OSS Lab specific scripts (similarity-check / reverify / port-registry / disk-audit / archive / upstream-digest)
  - `.harness/experience/{failures,patterns,playbooks,runtimes}.md` — battle-tested lessons (project names anonymized to shapes)
  - 5 Playbooks (A: Node SSG / B: Bun CLI+DB / C: Python uv / D: Docker Compose / E: Build-from-scratch)
  - 8-dimension scorecard
  - Stop hook qa-gate.sh for lifecycle drift detection
  - **Recovery section in CLAUDE.md** — user-level runbook for the bootstrap silent-failure mode
  - **Graceful degradation in qa.md** — fallback table for when gstack `/qa-only` is not installed
  - **BLOCKED state in planner.md** — explicit handling of missing hard dependencies
  - `scripts/preflight.sh` — dependency check (hard / soft / Claude Code team file / bws)

- `scripts/deploy.sh` — copy a framework verbatim to a target folder, run dependency preflight, auto-create lifecycle subdirs (`projects/_scouting/`, `projects/_archive/`)
- `scripts/verify-deployment.sh` — 29-check structural verification of a deployed framework
- `docs/install-metaskill.md` — guide for installing the `harness-design` skill (Path B for custom harnesses)

### Changed

- `README.md` — rewritten for the frameworks/ structure. Adds Prerequisites table (hard / soft deps + degradation behavior), clarifies the two-Claude-instance flow (kit-root vs deployed-lab).
- `CLAUDE.md` (kit root) — rewritten as **onboarding orchestrator**. First-turn template gives 3 paths: deploy, MetaSkill, or read methodology.
- `PRINCIPLES.md` — kept verbatim from v0.1.0; the methodology backbone hasn't changed.

### Removed

- `templates/` — the 6 abstract templates were the wrong abstraction (lost each real harness's unique structure: 7-vs-3 agents, 8-dim vs 5-dim scorecards, 5 playbooks vs generic, etc.)
- `examples/` — synthetic demos no longer needed; deployed frameworks ARE the examples
- `reference/` — was supporting templates/, no longer needed
- `docs/` (most) — was elaborating templates concept; only `docs/install-metaskill.md` remains
- `scripts/init-harness.sh`, `overlay-existing.sh`, `upgrade-harness.sh`, `verify-harness.sh` — replaced by `deploy.sh` + `verify-deployment.sh`

### UX validation

Two rounds of independent agent testing simulating a fresh Claude Code user deploying OSS Lab + walking through a multica install:
- Round 1: 8.5/10 — identified 9 friction points (1 CRITICAL, 3 HIGH, 3 MEDIUM, 2 LOW)
- Round 2 (after fixes): 9.2/10 — all CRITICAL + HIGH resolved, 2 LOW remaining (then fixed)

### Notes for v0.2.x roadmap

- v0.3.0+: ship the other 4 frameworks (`llm-wiki`, `claude-code-orchestrator`, `automation`, `meta-harness-blueprints`) following the same redaction methodology.
- The pivot makes future frameworks straightforward — copy real harness, redact, write framework README, smoke-test deploy.

---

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
