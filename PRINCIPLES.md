# PRINCIPLES — 10 条核心不变量与 5 个反模式

> 这些是 Harness 设计的不变量。它们不是建议，是不变量：违背任何一条，Harness 都会以可预测的方式失效。
>
> 灵感主要来自 Anthropic 的 [Harness Design for long-running apps](https://www.anthropic.com/engineering/harness-design-long-running-apps)，并在五种生产级 Harness（软件开发、知识编辑、运营、跨项目协调、自动化任务、Meta 生成）的真实迭代中得到验证。

---

## 不变量 1：Planner ≠ Generator

**陈述**：写计划的人不能是写实现的人。

**原因**：边规划边执行时，规划者会把"我刚才怎么做的"反向写进 spec，让 spec 变成对实现细节的束缚。结果是 spec 变成"已经做完的事的事后说明"，对生成阶段失去引导价值。

**实践**：Coordinator/Planner 写"做什么 + 验收标准"；Generator 决定"怎么做"。两者通过文件接力（`spec.md` / `contracts/`）。

---

## 不变量 2：Generator ≠ Evaluator

**陈述**：做事的人不能是判分的人。

**原因**：Agent 评价自己的产出时系统性偏高（self-persuasion bias）。这不是 prompt 写得不好的问题，是 LLM 的结构性偏差。让独立的 Evaluator 单独调教评分严格度，比让 Generator 自我批评有效得多。

**类比**：GAN（生成对抗网络）。Generator 试图通过，Evaluator 试图挑刺，对抗驱动质量。

**实践**：Evaluator 在独立 Agent 中运行，prompt 单独优化，**永远没有 Edit 权限**（见不变量 5）。

---

## 不变量 3：Coordinator = Planner（默认合并）

**陈述**：Coordinator 与 Planner 由同一个 agent 承担。**只有当 planning 工作量大到压垮 Coordinator 时，才拆出独立 Planner**。

**原因**：最小化原则。每多一个 agent 都是"模型在某件事上做不好"的隐式声明，会随模型升级过期。不预先堆砌不需要的组件。

**何时该拆**：
- planning 需要长时间（>30 分钟）研究领域知识
- planning 与意图对齐互相抢上下文
- 一次会话要规划多个并行子任务

**示例**：本仓库 `templates/orchestrator/` 中 CoS 同时承担 Coordinator 与 Advisor 调度；只有在跨 5+ 项目的战略讨论里才把 Advisor 单独拆出来。

---

## 不变量 4：Agent Teams 而不是 Subagent dispatch

**陈述**：Generator 与 Evaluator 必须以**持久化 Team 成员**身份存在，不是一次性 subagent。

**关键区别**：

| 维度 | Subagent（错误用法） | Agent Team member（正确） |
|---|---|---|
| 生命周期 | 短命，做一件事就消亡 | 持久，跨迭代轮次存活 |
| 通信 | 只能通过父级中继 | SendMessage 直接 peer-to-peer |
| 上下文 | 每轮冷启动 | 跨迭代保持上下文 |
| 工具集 | 受限 | 完整能力 |

**为什么**：不隔离时，Coordinator 会变成消息中转站 → 成为瓶颈；Generator↔Evaluator 之间的快速反馈环被破坏；上下文在中转中丢失。

**实践**：用 `TeamCreate` 建立 Team，`SendMessage` 在 Generator 与 Evaluator 之间直接对话，Coordinator 只负责对齐意图与裁决。

---

## 不变量 5：Coordinator 对齐用户意图

**陈述**：Coordinator 是用户与 Team 之间的**唯一**接口。它的首要职责不是分派，而是**对齐**。

**Coordinator 的三个层级**：
1. **澄清**：模糊或多解的请求必须先澄清（"宁可多问一句，不要把错的意图执行得很好"）
2. **写 spec**：把用户意图固化到 `.harness/spec.md`，定义"做什么 + 验收标准"，**不规定怎么做**
3. **裁决**：Generator 完成后用 3 个维度评估意图匹配（意图 / 完整度 / 可操作性），不达标就重新澄清

**强约束**：意图对齐错误是 Coordinator 唯一不可挽回的失败。所有其它失败都可以通过迭代修复，意图错了等于"按错误的目标执行得很好"。

---

## 不变量 6：工具限制即流程强制

**陈述**：通过限制每个 agent 的工具集来强制流程，比写在 prompt 里更可靠。

**典型限制**：

| Agent | 不该有的工具 | 原因 |
|---|---|---|
| Coordinator | Edit、Write（除 spec 外） | 防止协调者压力下跳过 Generator 直接动手 |
| Planner | Bash | 防止规划者自己执行而绕过 Executor |
| Generator | Agent | 防止执行者自己派发 subagent 绕开 Coordinator |
| Evaluator | Edit、Write（除 reports 外） | **最重要**：能改就会偷偷修而不报告 |

**为什么 prompt 不够**：写"你不该 X" 时，模型在压力下仍会 X。把 X 工具拿走才能 100% 保证。

---

## 不变量 7：Overlay 而非替代

**陈述**：Harness 是**增量层**，不是替代品。用户原有的 `CLAUDE.md`、`.github/workflows/`、`tsconfig.json` 都不动。Harness 加在 `.claude/agents/`、`.harness/`、`.claude/settings.json`。

**层次关系**：

```
已有的（不动）              新增的（harness 层）
──────────                ──────────────────
CLAUDE.md                 .claude/agents/coordinator.md
.github/workflows/        .claude/agents/builder.md
package.json              .claude/agents/qa.md
existing scripts/         .claude/settings.json
                          .harness/spec.md
                          .harness/progress.tsv
                          .harness/reports/
                          .harness/experience/
```

**关键点**：CLAUDE.md 是项目历史踩坑总结出的资产，所有 Agent 启动时自动读取。Harness 不重复它，只**让它被更好地执行**。

---

## 不变量 8：文件是审计 + 通信层

**陈述**：所有跨 agent 协作通过两层通信：

| 层 | 介质 | 用途 |
|---|---|---|
| 实时层 | `SendMessage` | 任务交接、即时反馈 |
| 审计层 | `.harness/` 下文件 | spec、progress、reports、experience |

**典型文件**：

| 文件 | 谁写 | 作用 |
|---|---|---|
| `spec.md` | Coordinator | "做什么 + 验收标准"，不规定怎么做 |
| `progress.tsv` | 全员追加 | 时间序列 / 进度 / 评分 |
| `contracts/{topic}.md` | Coordinator/Planner | 给 Generator 的执行简报 |
| `reports/{round}.md` | Generator/Evaluator | 每轮产出与评估 |
| `experience/patterns.md` | Coordinator | 跨任务可复用的高阶模式 |
| `experience/failures.md` | 全员追加 | 故障归因，防止重复踩坑 |

**关键约束**：log/index/spec 的修改不应长期悬空 — 同一次操作的所有变更必须在同一次 commit。

---

## 不变量 9：Experience Layer 反馈环

**陈述**：跨任务学习靠 `experience/` 目录沉淀。这是 Harness 与一次性 prompt 的本质区别。

**两个层级**：

- **低级**（自动累积）：`failures.md` 记录"Issue X 是怎么修的"——直接复用快、易脆化
- **高级**（人工总结）：`patterns.md` 记录"这一类问题通常意味着 Y"——可迁移、抽象，但需要人主动提炼

**反馈到提示**：定期把 `patterns.md` 里成熟的模式回写进 Coordinator/Generator/Evaluator 的 system prompt，让 Harness 真正"学会"。

**前沿信号**：watch 接纳率（PASS rate）、首轮成功率、平均迭代轮数。任意指标退化时自动暂停 + 告警，防止坏 pattern 静默污染。

---

## 不变量 10：Test.md 验收 Harness 自身

**陈述**：每个 Harness 都自带 `.harness/test.md`，第一次打开项目就跑一遍。验收的不是产品，是 **Harness 配置本身**。

**典型检查项**：

- [ ] `.claude/settings.json` 含 `"agent": "coordinator"`，启动会自动进入 Coordinator
- [ ] 三个 agent 的工具集符合不变量 6
- [ ] `progress.tsv` 表头存在且格式正确
- [ ] Stop hook 能正确触发（command 类型，避免 agent 类型递归）
- [ ] 所有 `agent.md` 都标注 `model: opus[1m]`（或项目允许的最高上下文）
- [ ] `experience/` 目录存在且含 patterns.md / failures.md 占位

**为什么重要**：曾经发生过"hook 配置错误导致 agent 团队静默不工作 24 小时"的故障。test.md 在第一次运行时就能发现这类基础设施级 bug。

---

# 反模式（Anti-Patterns）

以下 5 种做法在迭代中反复造成失败，明确禁止。

## 反模式 1：让 Subagent 顶替 Agent Team

**症状**：用 `Agent` 工具反复 spawn subagent 来做 Generator/Evaluator 的工作。

**问题**：每次都冷启动；subagent 之间不能直接通信；Coordinator 上下文会被 subagent 报告塞满。

**正解**：用 `TeamCreate` + `SendMessage`，Generator/Evaluator 持久存在。

---

## 反模式 2：给 Evaluator 任何写代码的工具

**症状**：QA agent 拿到 Edit/Write，发现问题时偷偷改了，不再写 report。

**问题**：反馈环失效。Coordinator 看不到失败，无法决定 spec 是否要重写。

**正解**：Evaluator 工具集只含 Read + Bash（只读验证）+ Write（仅限 reports/）。

---

## 反模式 3：Coordinator 直接动手

**症状**：用户反复催促，Coordinator 跳过 Generator 自己 Edit 文件。

**问题**：未经过 Evaluator 验证；不留 reports/；progress.tsv 没记录；下一次同类任务无经验可循。

**正解**：Coordinator 工具集不给 Edit。Stop hook 检查 git diff，发现 Coordinator 在 own session 改文件就 REVIEW。

---

## 反模式 4：把 Harness 写成"标准库框架"

**症状**：抽象出 BaseAgent、AgentRegistry、HarnessOrchestrator 等类，强制所有项目继承。

**问题**：每层抽象都是"模型在某件事上做不好"的隐式声明，会随模型升级过期。模型升级到 Opus 4.7 + 1M context 后，原本需要的脚手架变成累赘。

**正解**：Harness 是配置 + 文件约定 + 工具限制，**不是代码框架**。每个项目按需取用，按需删除。

---

## 反模式 5：用行数 / 字数规则强制 ceremony

**症状**：写"超过 100 行的改动必须先写 spec"、"超过 5 个文件必须 QA"。

**问题**：行数与风险无关。改 1 行 SQL 可能炸生产，改 500 行重构可能完全安全。

**正解**：让 Agent 自己判断风险等级（轻量/中等/关键），ceremony 跟风险走，不跟行数走。Coordinator 在 spec.md 里标注 risk_level 由 Generator/Evaluator 据此调整严格度。

---

# 速查表

| 不变量 | 一句话 |
|---|---|
| 1 | Planner ≠ Generator |
| 2 | Generator ≠ Evaluator |
| 3 | Coordinator = Planner（默认合并） |
| 4 | 用 Agent Teams，不用 Subagent dispatch |
| 5 | Coordinator 首要职责是对齐意图，不是分派 |
| 6 | 工具限制 > prompt 警告 |
| 7 | Overlay：增量加层，不替代 CLAUDE.md |
| 8 | 文件 = 审计 + 通信 |
| 9 | experience/ 沉淀跨任务学习 |
| 10 | test.md 验收 Harness 自身 |

| 反模式 | 一句话 |
|---|---|
| 1 | Subagent 顶不了 Agent Team |
| 2 | Evaluator 不能有 Edit |
| 3 | Coordinator 不能动手 |
| 4 | Harness 不是代码框架 |
| 5 | Ceremony 跟风险走，不跟行数走 |
