# claude-harness-kit

> 5 套现成的 multi-agent harnesses，给订阅 Claude Code 的"超级个体"。把一个文件夹拷到自己机器上，在里面打开 Claude Code，整套 agent 团队就能帮你完成它擅长的那类工作（装开源工具、整理知识、跨项目协调、定时任务、生成 agent blueprint）。

---

## English TL;DR

A toolkit of multi-agent Claude Code harnesses, ready to deploy. Each framework is a folder you copy to your machine. Opening Claude Code in that folder activates a coordinator agent that orchestrates a domain-specific team. v0.3.0 ships **two variants** of `opensource-lab` (full / lean) for installing/comparing/maintaining open-source projects; 4 more frameworks are planned. MIT licensed, alternative path for users post-OpenClaw, methodology built on Anthropic's harness design article.

---

## 框架速览

> **v0.3.0 状态**：`opensource-lab` 现在有**两个并存的 framework**（full / lean），按 taste 选一个 cp。其余 4 个 framework 规划中，会在后续版本陆续 ship。

| 框架 | 状态 | 用来做什么 | 角色团队 |
|---|---|---|---|
| **`opensource-lab`** | ✅ ready | 完整 prompt 引导版 —— 友好上手、想看 agent 怎么思考 | 4 角色：coordinator / planner / executor / qa（3 archived: scout/curator/comparator）|
| **`opensource-lab-lean`** | ✅ ready | Boris/Cherny 极简版 —— 最小 prompt + hook 强制，token 省、规则确定 | 同 4 角色，prompt 砍 70% + ARCHITECTURE.md 拆出 + LAN-bind PreToolUse hook |
| `llm-wiki` | 🚧 planned | 把日记 / 笔记 / 网页剪藏编译成结构化知识库，跨源综合 | coordinator / compiler / qa |
| `claude-code-orchestrator` | 🚧 planned | 跨多个项目的 portfolio 协调（你有 5+ 项目时用） | CoS / advisor / ops |
| `automation` | 🚧 planned | 定时任务（每日 / 每周 / 每月 cron）+ executor + reviewer 闭环 | task-planner / task-executor / task-reviewer |
| `meta-harness-blueprints` | 🚧 planned | 批量生产 agent blueprint 的工厂（高级用法） | @planner / @builder / @qa |

## 选 full 还是 lean？（实测对比）

同样的任务（装 multica）跑两次：

| | `opensource-lab` (full) | `opensource-lab-lean` |
|---|---|---|
| CLAUDE.md 大小 | ~150 行 | ~30 行 |
| Friction（用户被迫推） | 1 步 | 1 步 |
| 总耗时 | 53 min | **24 min** (-55%) |
| Planner 耗时 | 11 min（深研究 + 30K plan）| 3-4 min（装机生存研究 + 157 行 plan）|
| 装机前问数 | 2（按配额规则）| **0**（"能默认就默认" 真生效）|
| LAN 安全 | qa 事后抓 + executor 修（12 min 修复循环）| **PreToolUse hook 装机前阻断** 0.0.0.0 binding |
| 适合 | 第一次用 / 想看 agent 思考 / token 不在意 | 自己懂 / 要 token 省 / 要确定性 |

两个 framework **完全独立**，按需 cp 一个就用。看 `frameworks/<name>/README.md` 各自详细说明。

## Prerequisites

| 依赖 | 必要性 | 用途 | 没有的话 |
|---|---|---|---|
| **Claude Code subscription**（含 persistent team / SendMessage） | **必需** | 整个 kit 的运行基础 | 用不了 |
| `bash 4+` + 标准 Unix 工具（find / grep / sed / jq） | **必需** | 部署脚本 + hooks | 部署 fail |
| `bws`（Bitwarden Secrets Manager） | **强烈建议** | secrets 处理 | executor 会降级到 .env plaintext，并在 QA 报告中警告 |
| `docker` + `docker compose` | **Docker 类项目必需** | 装 docker-compose 风格的项目 | 那类项目不可用 |
| `gh`（GitHub CLI） | **建议** | upstream-digest.sh 等 | 部分 script 跑不了 |
| `mise` 或 `asdf` | **建议** | per-project runtime 隔离 | 隔离弱化 |
| `gstack` plugin（含 `/qa-only`、`/browse`） | **建议** | qa 的 web UI 测试 | qa 降级为手动 curl + 浏览器 smoke test |

## 怎么用（5 分钟）

> **重要概念**：这是**两个不同的 Claude Code 实例**。
>
> 1. 在 **kit 仓库根**跑的 `claude` → 你看到的是 **onboarding orchestrator**（kit 自己的 CLAUDE.md），引导你部署框架。
> 2. 部署完后，cd 到部署路径再跑的 `claude` → 你看到的是**已部署 lab 自己的 coordinator**（lab 的 CLAUDE.md），开始管理你的开源项目。
>
> 这两个实例不共享上下文。完成 onboarding 后请 quit + 重启 Claude Code。

### 1. 克隆 + 选 framework

```bash
git clone https://github.com/AlexAnys/claude-harness-kit.git
cd claude-harness-kit
```

### 2. 部署一个 framework 到你的工作目录

```bash
# 完整版（first-time / 想看 agent 思考）
bash scripts/deploy.sh opensource-lab ~/dev/my-lab

# OR 极简版（自己懂 / 省 token / 要确定性）
bash scripts/deploy.sh opensource-lab-lean ~/dev/my-lab
```

### 3. 在部署目录打开 Claude Code

```bash
cd ~/dev/my-lab && claude
```

`my-lab` 自带的 `CLAUDE.md` 让 Claude Code 自动进入 `coordinator` 角色，agent 团队启动。从这一刻起，你只需告诉它"装 https://github.com/some-org/some-tool"，team 会处理 plan / install / QA / onboarding 全流程。

### 4. 验证

```bash
bash scripts/verify-deployment.sh ~/dev/my-lab
```

## 仓库结构

```
claude-harness-kit/
├── README.md                          # 本文件
├── CLAUDE.md                          # Onboarding orchestrator
├── PRINCIPLES.md                      # 不变量 + 反模式（方法论）
├── CHANGELOG.md
├── LICENSE                            # MIT
├── frameworks/
│   ├── opensource-lab/                # ✅ ready — full version
│   └── opensource-lab-lean/           # ✅ ready — Boris/Cherny lean version
├── scripts/
│   ├── deploy.sh                      # bash deploy.sh <framework> <target>
│   └── verify-deployment.sh
└── docs/
    └── install-metaskill.md
```

## 缘起

OpenClaw 被 SRP 禁用之后，订阅 Claude Code 的开发者失去了一条搭建 agent 基础设施的主要路径。本仓库提供另一条——**完全运行在 Claude Code 自身工具体系（Agent / SendMessage / TeamCreate / Hooks）上**。

每个 framework 都是作者在真实项目里跑了数月的实战版本，去除了私人项目记录与敏感配置后发布。`experience/` 层的踩坑与模式都是真实的（项目名脱敏到 shape，技术细节完整保留）。

## 三个核心不变量

详见 [PRINCIPLES.md](./PRINCIPLES.md)：

1. **Planner ≠ Generator** — 写计划的人不能是写实现的人
2. **Generator ≠ Evaluator** — 做事的人不能是判分的人
3. **Agent Teams 必须隔离** — 通过 Coordinator 对齐用户意图

## 致谢 / License

方法论建立在 Anthropic 的 [Harness Design for long-running apps](https://www.anthropic.com/engineering/harness-design-long-running-apps) 文章 + Boris Cherny 的 WHY/WHAT/HOW 框架之上。MIT — fork、改、商用都可以。
