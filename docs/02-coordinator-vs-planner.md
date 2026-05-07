# Coordinator = Planner 默认合并

## 一句话

Coordinator 与 Planner **默认是同一个 agent**。只在 planning 工作量大到压垮 Coordinator 时才拆。

## 为什么默认合并

最小化原则。每多一个 agent 都是"模型在某件事上做不好"的隐式声明，会随模型升级过期。Opus 4.6 + 1M context 已经能在一次会话里做完澄清+规划，不需要把它们拆给两个 agent。

历史上 harness 设计文档曾经写"Planner 是独立角色"——那是 Claude 3.x 时代的产物。当时模型上下文只有 200k，澄清意图的对话和规划本身会互抢上下文。模型升级后这个约束消失了。

## 何时该拆

把 Planner 独立出来的 3 个信号：

### 信号 1：planning 需要长时间研究领域知识

例：要做一个税务计算工具，Coordinator 需要花 30 分钟读相关法规、税率表、边界条件。这段时间用户在等，会觉得 Coordinator "卡住"了。

解法：Coordinator 收到需求 → SendMessage 给 Planner → Planner 后台研究 → Planner 出 plan.md → Coordinator 给用户做最终澄清。

### 信号 2：要规划多个并行子任务

例：要重构一个有 5 个子模块的项目。每个子模块都需要独立 spec。

如果一个 Coordinator 同时维护 5 个 spec，上下文会被撑爆，澄清意图的能力会下降。

解法：Coordinator 与用户对齐"重构总目标" → spawn 5 个 Planner 各写一个子模块 spec → 收回 5 份 spec → 串联调度。

### 信号 3：澄清意图与规划互相抢上下文

例：你在问 "我要做一个新的 dashboard"，Coordinator 一边问你"图表类型？数据源？刷新频率？"，一边脑内规划 "应该用 Recharts 还是 D3？要不要加 Suspense？"。

这种交叉会让 Coordinator 两件事都做不好——澄清不深入，规划不细致。

解法：Coordinator 专注澄清直到 5 个核心问题都问到位 → 把澄清结果交给 Planner → Planner 专注出实现规划。

## 拆分后的接口

```
用户
  ↓ 说需求
Coordinator
  - 澄清歧义
  - 提取 5W1H
  - 写 .harness/intent.md（高层意图）
  ↓ SendMessage("write plan based on intent.md")
Planner
  - 读 intent.md + CLAUDE.md
  - 研究领域 / 探索代码库
  - 写 .harness/spec.md（执行规划）
  ↓ SendMessage("plan ready")
Coordinator
  - 检查 spec 是否覆盖所有 intent
  - GAP → 退回 Planner 补
  - PASS → 调度 Generator
```

## 不要拆的常见误用

❌ **"为了符合标准 Harness 模式"**：方法论是工具，不是教条
❌ **"未来可能需要"**：YAGNI，等你真的撑不住了再拆
❌ **"Coordinator 会更专注"**：Coordinator 本来就该多任务（澄清 + 调度），合理范围内的多任务是它的本职

## 拆分清单

如果你决定拆，确保：

- [ ] Planner 的工具集**不含 Bash**（防止它自己执行绕过 Generator）
- [ ] Planner 的产出只有文件（`.harness/spec.md`），不直接 Edit 用户代码
- [ ] Coordinator 仍然是用户的唯一对话方
- [ ] `experience/patterns.md` 记下了你为什么拆，以便未来反思

## 与 Orchestrator 的区别

`templates/orchestrator/` 里的 CoS / Advisor 关系不是 Coordinator / Planner 关系：

| | Coordinator/Planner | CoS/Advisor |
|---|---|---|
| 层级 | 项目级 | 跨项目级 |
| Advisor/Planner 的工作 | 单项目的执行规划 | 跨项目战略分析、portfolio 优先级 |
| 何时使用 | planning 复杂时 | 你有 3+ 项目，需要 portfolio 视图 |

不要混用。如果你需要 Orchestrator，从 `templates/orchestrator/` init；如果你只需要把 Planner 拆出来，参考 `docs/01-three-roles.md` 末尾的 4-agent 变种。
