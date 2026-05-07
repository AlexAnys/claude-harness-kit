# Agent Teams ≠ Subagent Dispatch

## 一句话

Generator 与 Evaluator 必须以**持久化 Team 成员**身份存在，**不是一次性 subagent**。

## 关键差异

| 维度 | Subagent（错误用法） | Agent Team member（正确） |
|---|---|---|
| 生命周期 | 短命，做一件事就消亡 | 持久，跨迭代轮次存活 |
| 通信 | 只能通过父级中继 | SendMessage 直接 peer-to-peer |
| 上下文 | 每轮冷启动 | 跨迭代保持上下文 |
| 工具集 | 受限 | 完整能力 |
| 状态 | 无状态 | 累积状态（patterns / failures 内化） |

## 错误用法的具体症状

如果你用 `Agent` 工具反复 spawn subagent 来扮演 Generator/Evaluator：

1. **Coordinator 上下文爆炸**：每次 subagent 完成后把整个 report 塞回 Coordinator 上下文，几轮就把 Coordinator 撑爆
2. **Generator 与 Evaluator 之间无法直接对话**：Evaluator 想问 "这一行你为什么这么写"，必须先返回 Coordinator，Coordinator 转给新 spawn 的 Generator subagent，subagent 重新读 report 才能回答——5 个回合的事变 15 个回合
3. **跨轮上下文丢失**：第 1 轮 Evaluator 发现"边界条件 X 没处理"，第 2 轮 Generator 修了，第 3 轮 Evaluator（新 subagent）又把"X 没处理"重新报告了一次——它不记得已经验证过

## 正确用法

```
Coordinator
  ↓ TeamCreate("software-dev")
Coordinator
  ↓ spawn Generator (persistent)
Coordinator
  ↓ spawn Evaluator (persistent)
  
Generator ←─── SendMessage ───→ Evaluator
  （直接对话，不经过 Coordinator）
  
Coordinator 监听 TaskList，在以下时机介入：
  - 意图漂移
  - 连续 3 轮同问题
  - Generator/Evaluator 卡死
```

## SendMessage 的两种用法

### 实时协作

```
Generator: "我在 utils/parser.ts 加了边界处理，请验证"
Evaluator: "收到，开始跑测试"
（5 分钟后）
Evaluator: "测试 PASS，但 input 长度 0 时报 NaN，建议补 guard"
Generator: "好，5 分钟"
```

这种对话**不进入 Coordinator 的上下文**，直到 Coordinator 主动问 progress 或者 Evaluator 写 report。

### 求助 / escalate

```
Generator: "@coordinator: spec 里说要支持 IE11，但项目 package.json 已经没有 polyfill。是改 spec 还是装回来？"
```

显式 @ Coordinator 时才介入。

## 文件 + 消息的双层通信

| 层 | 介质 | 用途 | 持久性 |
|---|---|---|---|
| 实时层 | SendMessage | 任务交接、即时反馈、求助 | 仅本会话 |
| 审计层 | `.harness/` 文件 | spec、reports、progress、experience | 跨会话 |

**约束**：每轮重要交接（"开始 Build"、"验证完成"）必须**两层都用**。SendMessage 用来通知，文件用来留痕。下次 session 启动时只看文件就能恢复状态。

## 何时仍然用 Subagent

不是所有 Generator/Evaluator 都必须是 persistent Team。轻量级场景可以：

- **A 档（30 秒内）**：Coordinator 直接答（git log、grep、文件 read）—— 不 spawn 任何 agent
- **B 档（3-5 分钟）**：spawn 一次性 Generator subagent，做完就消亡（不需要反馈环）
- **C 档（10+ 分钟 / 多轮迭代）**：TeamCreate + persistent Generator + persistent Evaluator

模板 `templates/orchestrator/` 里 CoS 的"5 大运营规则"详细规定了如何分档。

## 工具速查

| 操作 | 工具 |
|---|---|
| 建立 Team | `TeamCreate(team_name)` |
| 在 Team 内 spawn 持久成员 | `Agent({name, ...})` 配合 team_name |
| 直接对话 | `SendMessage({to: <name>, ...})` |
| 监听 Team 任务 | `TaskList` / `TaskGet` |
| 让成员退出 | `TaskStop` 或自然结束会话 |

具体用法见 Claude Code 文档；本 Kit 的 `templates/` 在 `.claude/agents/coordinator.md` 里有完整的 spawn 模板。
