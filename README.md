# claude-harness-kit

> 5 套现成的 multi-agent harnesses，给订阅 Claude Code 的"超级个体"。把一个文件夹拷到自己机器上，在里面打开 Claude Code，整套 agent 团队就能帮你完成它擅长的那类工作（装开源工具、整理知识、跨项目协调、定时任务、生成 agent blueprint）。

---

## English TL;DR

A toolkit of multi-agent Claude Code harnesses, ready to deploy. Each framework is a folder you copy to your machine. Opening Claude Code in that folder activates a coordinator agent that orchestrates a domain-specific team. v0.2.0 ships `opensource-lab` (7-agent team for installing/comparing/maintaining open-source projects); 4 more frameworks are planned. MIT licensed, alternative path for users post-OpenClaw, methodology built on Anthropic's harness design article.

---

## 框架速览

> **v0.2.0 状态**：只有 `opensource-lab` 完整可部署。其余 4 个 framework 规划中，会在后续版本陆续 ship。

| 框架 | 状态 | 用来做什么 | 角色团队 |
|---|---|---|---|
| **`opensource-lab`** | ✅ ready | 发现 / 安装 / 对比 / 维护开源项目，每个项目隔离在各自文件夹里 | 7 角色：coordinator / scout / planner / executor / qa / curator / comparator |
| `llm-wiki` | 🚧 planned | 把日记 / 笔记 / 网页剪藏编译成结构化知识库，跨源综合 | coordinator / compiler / qa |
| `claude-code-orchestrator` | 🚧 planned | 跨多个项目的 portfolio 协调（你有 5+ 项目时用） | CoS / advisor / ops |
| `automation` | 🚧 planned | 定时任务（每日 / 每周 / 每月 cron）+ executor + reviewer 闭环 | task-planner / task-executor / task-reviewer |
| `meta-harness-blueprints` | 🚧 planned | 批量生产 agent blueprint 的工厂（高级用法） | @planner / @builder / @qa |

`frameworks/opensource-lab/` 下是**完整、可直接拷贝**的——`.claude/agents/` (7 个角色)、`.claude/hooks/`、scripts (6 个 OSS Lab 专属)、`.harness/{experience,templates}` 全部就位。

## Prerequisites

| 依赖 | 必要性 | 用途 | 没有的话 |
|---|---|---|---|
| **Claude Code subscription**（含 persistent team / SendMessage） | **必需** | 整个 kit 的运行基础 | 用不了 |
| `bash 4+` + 标准 Unix 工具（find / grep / sed / jq） | **必需** | 部署脚本 + hooks | 部署 fail |
| `bws`（Bitwarden Secrets Manager） | **opensource-lab 强烈建议** | Playbook B/D/E 的 secrets 处理 | executor 会降级到 .env plaintext，并在 QA 报告中警告 |
| `docker` + `docker compose` | **Playbook D 必需** | 装 docker-compose 风格的项目 | Playbook D 不可用 |
| `gh`（GitHub CLI） | **建议** | upstream-digest.sh、Playbook E 的 `gh repo create` | upstream-digest 跑不了；Playbook E 要手动 |
| `mise` 或 `asdf` | **建议** | `.tool-versions` 的 per-project runtime 隔离 | 隔离弱化（runtime pin 仅文档化） |
| `gstack` plugin（含 `/qa-only`、`/browse`） | **建议** | qa.md 的 web UI 测试 | qa.md 降级为手动 curl + 浏览器 smoke test |

部署后跑 `bash scripts/preflight.sh` 自动检查（v0.2.1 起）。

## 怎么用（5 分钟）

> **重要概念**：这是**两个不同的 Claude Code 实例**。
>
> 1. 在 **kit 仓库根**跑的 `claude` → 你看到的是 **onboarding orchestrator**（kit 自己的 CLAUDE.md），引导你部署框架。
> 2. 部署完后，cd 到部署路径再跑的 `claude` → 你看到的是**已部署 lab 自己的 coordinator**（lab 的 CLAUDE.md），开始管理你的开源项目。
>
> 这两个实例不共享上下文。完成 onboarding 后请 quit + 重启 Claude Code。

### 1. 克隆这个仓库

```bash
git clone https://github.com/AlexAnys/claude-harness-kit.git
cd claude-harness-kit
```

### 2. 在仓库根打开 Claude Code

```bash
claude
```

仓库根的 `CLAUDE.md` 是 **onboarding orchestrator**——Claude Code 会立刻欢迎你并给三个选项：

- (a) 部署 opensource-lab 到你选的路径
- (b) 用 **MetaSkill**（你的 `harness-design` skill）为某个独特项目搭建定制 harness
- (c) 先读 `PRINCIPLES.md` 了解方法论

### 3a. 部署 opensource-lab

```bash
bash scripts/deploy.sh opensource-lab ~/dev/my-lab
```

脚本把 `frameworks/opensource-lab/` 完整拷到 `~/dev/my-lab/`。然后：

```bash
cd ~/dev/my-lab && claude
```

`my-lab` 自带的 `CLAUDE.md` 让 Claude Code 自动进入 `coordinator` 角色，6+1 agent 团队启动。从这一刻起，你只需告诉它"装 https://github.com/some-org/some-tool"，team 会处理 scout / plan / install / QA / 注册到 registry 的全流程。

### 3b. 定制 harness（MetaSkill 路径）

如果你的项目不匹配 opensource-lab（比如要做"医学论文翻译流水线"），用你已有的 `harness-design` skill：

```bash
cd ~/dev/your-project
claude
> /harness-design
```

详见 `docs/install-metaskill.md`。

### 4. 验证

```bash
bash scripts/verify-deployment.sh ~/dev/my-lab
```

跑一组检查：agent 工具集是否对、hook 是否可执行、`.harness/` 是否齐全、settings.json 是否含 `"agent": "coordinator"` 等。

## 仓库结构

```
claude-harness-kit/
├── README.md                          # 本文件
├── CLAUDE.md                          # Onboarding orchestrator（Claude Code 在仓库根打开时读这个）
├── PRINCIPLES.md                      # 10 不变量 + 5 反模式（方法论）
├── CHANGELOG.md
├── LICENSE                            # MIT
├── frameworks/                        # ⬅ 主体内容
│   └── opensource-lab/                # ✅ ready (33 文件)
├── scripts/
│   ├── deploy.sh                      # bash deploy.sh <framework> <target>
│   └── verify-deployment.sh           # bash verify-deployment.sh <target>
└── docs/
    └── install-metaskill.md           # 怎么安装 / 引用 harness-design skill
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

方法论建立在 Anthropic 的 [Harness Design for long-running apps](https://www.anthropic.com/engineering/harness-design-long-running-apps) 文章之上。MIT — fork、改、商用都可以。
