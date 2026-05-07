# Template: operations

> Coordinator → Executor → Monitor。处理持续到来的事项（issue / ticket / event）。

## 何时用

- 你有一类**持续到来**的事项：issue triage、support tickets、PR reviews、data ops
- 你需要从历史中学习，避免重复处理同一类问题
- 你希望 frontier signal（接纳率、平均轮数）能即时检测 pipeline 退化

## 三角色

| 角色 | 工作 | 文件 |
|---|---|---|
| Coordinator | 路由、人机交互、frontier signal 解读 | `.claude/agents/coordinator.md` |
| Executor | 处理单项 (Plan → Execute → Verify) | `.claude/agents/executor.md` |
| Monitor | 模式漂移检测、统计接纳率、写 health report | `.claude/agents/monitor.md` |

## 项目结构

```
your-ops-project/
├── CLAUDE.md
├── intake/                            # 待处理项（issue dump、ticket export）
├── outbox/                            # 已处理产物
├── .claude/
│   ├── settings.json
│   ├── agents/
│   │   ├── coordinator.md
│   │   ├── executor.md
│   │   └── monitor.md
│   └── hooks/
└── .harness/
    ├── spec.md                        # pipeline 定义 + frontier signals
    ├── test.md
    ├── progress.tsv
    ├── runs/                          # 每项处理记录
    ├── reports/
    │   ├── health_*.md                # Monitor 周报
    │   └── alert_*.md                 # 即时告警
    └── experience/
        ├── patterns.md                # 高级模式（人工提炼）
        └── failures.md                # 低级故障（自动累积）
```

## 5 步上手

1. `bash <kit>/scripts/init-harness.sh operations ./your-ops-project`
2. 编辑 `.harness/spec.md` 定义 pipeline 步骤与 frontier signals
3. 编辑 CLAUDE.md 定义你的领域规则（如 ticket schema）
4. 把第一批 intake 放到 `intake/`
5. `claude` 启动 → Coordinator 路由

## Pipeline 设计

`.harness/spec.md` 顶部定义：

```markdown
## Pipeline 步骤
1. intake：读 ticket
2. classify：在 patterns.md 找匹配
3. execute：按 pattern 或 first-encounter
4. verify：自检 checklist
5. record：写 runs/

## Frontier Signals
- 接纳率：基线 85%，退化 <60%
- 平均轮数：基线 1.5，退化 >3
- First-encounter 占比：基线 <20%，退化 >40%
```

## experience 是定义特征

Operations Harness **必须**有学习机制，否则就只是一个 cron job。Monitor 周期性检查模式漂移，Coordinator 周期性把成熟 pattern 反馈到 prompt。

## 与其他模式协作

- 单项处理涉及代码改动 → 临时切到 software-dev 模式
- pipeline 启动是定时的 → 用 automation-task 包一层 cron 触发
- 跨 5+ pipeline → orchestrator 视图

## 适配技巧

### 把 Executor 拆成多个领域专家
不同 ticket type 用不同 expert agent：

```
.claude/agents/
├── coordinator.md
├── executor-bug.md      # 处理 bug 类
├── executor-feature.md  # 处理 feature 类
├── executor-question.md # 处理 question 类
└── monitor.md
```

Coordinator 在 classify 步骤决定 spawn 哪个 expert。

### 给 Monitor 自动告警
Monitor 检测到接纳率突降时，可以通过 webhook（在 `.claude/hooks/` 加触发脚本）发 Slack 通知。
