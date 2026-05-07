# claude-harness-kit

> 给订阅 Claude Code 的"超级个体"用的多智能体 Harness 基础设施。30 分钟搭好你项目里 Coordinator/Generator/Evaluator 三角，把执行 + 自检的反馈环交给 Claude，把精力放回最高价值的宏观决策。

---

## English TL;DR

**What is this**: A toolkit that lets Claude Code subscribers stand up production-grade multi-agent harnesses (Coordinator → Generator → Evaluator) in any project, in under 30 minutes.

**Why it exists**: After OpenClaw was disabled by SRP, Claude Code subscribers lost a major path to building agentic infrastructure. This kit is one alternative — battle-tested patterns distilled from 5+ production harnesses, packaged as templates anyone can clone and adapt.

**Three invariants** that anchor everything:
- **Planner ≠ Generator** — the writer of the spec must not be the writer of the implementation
- **Generator ≠ Evaluator** — the doer must not be the judge
- **Agent Teams must be isolated** — coordinated only through a Coordinator that aligns intent

**What's inside**: 10 principles, 6 templates (software dev / knowledge wiki / operations / orchestrator / automation tasks / meta-harness), 5 synthetic examples, init/overlay/upgrade scripts. Everything is MIT licensed.

**Get started**: `bash scripts/init-harness.sh software-dev ~/dev/your-project`

---

## 缘起

OpenClaw 被 SRP 禁用之后，订阅 Claude Code 的开发者失去了一个主要的"agentic 基础设施"路径。本仓库不是 OpenClaw 的复刻，而是另一条路：**让你只用 Claude Code 自己的 Agent + Skill + Hook 体系，在 30 分钟内为任意项目搭好生产级多智能体 Harness**。

它把作者在 5 套生产 Harness 中迭代出的模式抽象出来，做成可一键复制的模板：

- LLM Wiki（个人知识编译）
- Open Source Lab（开源项目研究）
- Claude Code Orchestrator（跨项目协调）
- Daily Journal Automation（每日定时任务）
- OpenClaw Agent Blueprints（agent 模板批量生产）

每套都被剥离掉项目特定知识、脱敏后做成模板。你的项目从中选一种最匹配的，5 分钟内可以跑起来。

---

## 三个核心不变量

这是 Harness 设计的硬约束，**违反任何一条都会以可预测的方式失效**：

### (a) Planner ≠ Generator
写计划的人不能是写实现的人。否则 spec 会被实现细节污染，沦为"事后说明"，对生成阶段失去引导价值。

### (b) Generator ≠ Evaluator
做事的人不能是判分的人。LLM 评价自己产出时存在结构性偏高（self-persuasion bias），让独立 Evaluator 单独调教评分严格度比让 Generator 自我批评有效得多。类比 GAN：Generator 试图通过，Evaluator 试图挑刺，对抗驱动质量。

### (c) Agent Teams 必须隔离 + Coordinator 对齐意图
Generator 与 Evaluator 必须以**持久化 Team 成员**身份存在，通过 SendMessage 直接对话，**不是一次性 subagent**。Coordinator 是用户与 Team 之间的唯一接口，首要职责是**对齐意图**——宁可多问一句，不要把错的目标执行得很好。

完整 10 条不变量见 [PRINCIPLES.md](./PRINCIPLES.md)。

---

## 5 分钟上手

### 1. 克隆这个仓库

```bash
git clone https://github.com/AlexAnys/claude-harness-kit.git
cd claude-harness-kit
```

### 2. 选一个模板

```
software-dev      # 写代码 / 跑测试 / 部署
knowledge-wiki    # 整理笔记 / 知识库 / vault
operations        # 处理持续到来的事项（issue / ticket）
orchestrator      # 协调多个项目的 portfolio
automation-task   # 定期 cron 任务
meta-harness      # 批量生产 agent 模板
```

模式选择决策树见 [METHODOLOGY.md](./METHODOLOGY.md)。

### 3. 一键 init 到你的项目

```bash
bash scripts/init-harness.sh software-dev ~/dev/your-project
```

这会在 `~/dev/your-project/` 下增量创建：

```
.claude/agents/{coordinator,builder,qa}.md
.claude/settings.json
.harness/{spec.md, progress.tsv, test.md, experience/, contracts/, reports/}
```

不会动你已有的 `CLAUDE.md`、`package.json`、`.github/workflows/` 等任何文件（**Overlay 原则**）。

### 4. 启动 Claude Code

```bash
cd ~/dev/your-project
claude
```

由于 `.claude/settings.json` 中预设了 `"agent": "coordinator"`，你会自动进入 Coordinator。它会：
1. 读 `CLAUDE.md`（你的项目历史规则）
2. 读 `.harness/spec.md`（当前任务）
3. 与你澄清意图，然后调度 Builder 执行
4. Builder 完成后由 QA 独立评估
5. 写入 `.harness/progress.tsv` 与 `.harness/reports/`

### 5. 第一次运行先跑 test.md

```bash
claude "请按照 .harness/test.md 验收 Harness 配置"
```

确保三角色工具集、settings.json、hook 都正常。

---

## 仓库结构

```
claude-harness-kit/
├── README.md                  # 你正在读的文件
├── PRINCIPLES.md              # 10 不变量 + 5 反模式
├── METHODOLOGY.md             # 6 种 Harness 模式 + 决策树
├── docs/                      # 9 篇深入解释
├── templates/                 # 6 套现成模板
│   ├── software-dev/
│   ├── knowledge-wiki/
│   ├── operations/
│   ├── orchestrator/
│   ├── automation-task/
│   └── meta-harness/
├── examples/                  # 5 套合成案例（运行即所得）
│   ├── demo-knowledge-base/
│   ├── demo-oss-lab/
│   ├── demo-orchestrator/
│   ├── demo-automation-tasks/
│   └── demo-meta-blueprints/
├── scripts/
│   ├── init-harness.sh        # 一键覆盖到目标项目
│   ├── overlay-existing.sh    # 在已有项目上叠加（保留 CLAUDE.md）
│   ├── upgrade-harness.sh     # 升级模板版本
│   └── verify-harness.sh      # 跑 test.md 自检
├── reference/                 # 跨模板共用的原子资产
│   ├── agents/                # 8 个 agent prompt 模板
│   ├── hooks/                 # SessionStart / Stop hook 配方
│   ├── settings.json.template
│   └── schemas/               # blueprint / manifest schema
├── manifest.json              # 模板版本注册表
└── CLAUDE.md                  # 让仓库自身也走 Harness
```

---

## 6 种模式速览

| 模式 | 三角色 | 适用 |
|---|---|---|
| **software-dev** | Coordinator → Builder → QA | app / library / CLI / feature |
| **knowledge-wiki** | Coordinator → Compiler → QA | personal wiki / 笔记 / vault |
| **operations** | Coordinator → Executor → Monitor | triage / support / pipeline |
| **orchestrator** | CoS → Advisor → Ops | 跨 5+ 项目 portfolio |
| **automation-task** | task-planner → task-executor → task-reviewer | cron + agent |
| **meta-harness** | @planner → @builder → @qa | blueprint factory |

---

## 与 OpenClaw / Claude Code 的关系

- **不依赖 OpenClaw**：本 kit 完全运行在 Claude Code 自身的 Agent / Skill / Hook 体系上。
- **不替代 Claude Code**：它增强 Claude Code 的协作模式，让你的项目从"单 Claude 跑命令"升级到"多 agent 团队 + 反馈环"。
- **致敬 OpenClaw 思想**：Coordinator/Builder/QA 三角分离的实践经验来自 OpenClaw 时期的多 agent 编排，本 kit 把这套思想适配到了 Claude Code 原生工具链。

---

## 适合谁

- ✅ **订阅 Claude Code Pro / Max** 想搭 agent 基础设施的开发者
- ✅ **个人开发者**有 1+ 项目希望减少手工 babysit
- ✅ **小团队**希望用统一方法论协作多个 Claude Code 实例
- ❌ 没有 Claude Code 订阅的用户（本 kit 重度依赖 Agent / SendMessage / Hook）
- ❌ 期望 zero-config 框架的用户（这是配置 + 文件约定，不是代码框架）

---

## 贡献

- 提交模板：见 `.github/ISSUE_TEMPLATE/new-template-request.md`
- 分享你迭代出的 pattern：见 `.github/ISSUE_TEMPLATE/harness-pattern-share.md`
- 报告 bug：见 `.github/ISSUE_TEMPLATE/bug-report.md`

详见 [CONTRIBUTING.md](./CONTRIBUTING.md)。

---

## 致谢

- Anthropic 的 [Harness Design for long-running apps](https://www.anthropic.com/engineering/harness-design-long-running-apps) 文章奠定了核心方法论
- OpenClaw 的多 agent 编排实践提供了三角色分离的早期验证场地
- 5 套生产 Harness 的真实迭代提供了模板的原始素材

---

## License

MIT — 见 [LICENSE](./LICENSE)。

最大化"超级个体"自由复用：fork、改、发布、商用都可以。
