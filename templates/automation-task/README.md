# Template: automation-task

> task-planner（一次性） → task-executor（每次触发） → task-reviewer（周期）。cron + agent 的标准范式。

## 何时用

- 你有定期跑的任务：daily journal、weekly retro、morning brief、定期数据采集
- 你想让 Claude 在没人监督时也维护质量（颗粒度守护 + 周期审查）
- 你想让任务可以**演化**（reviewer 提优化、coordinator 应用、executor 跟进）

## 三角色

| 角色 | 调用时机 | 输入 | 输出 |
|---|---|---|---|
| **task-planner** | 一次性（任务初次定义） | 用户需求 | TASK.md + context/{soul,tools,memory}.md + skill/SKILL.md + 调度脚本 |
| **task-executor** | 每次定时触发 | context/ + SKILL.md | runs/{date}.md |
| **task-reviewer** | 周期性（每周一次） | 最近 N 次 runs/ | review/{date}.md + 优化建议 |
| **coordinator** | 用户对话入口 + 优化建议应用 | 用户对话 / reviewer 建议 | 更新 SKILL.md / context |

## 项目结构

```
your-automation/
├── CLAUDE.md
├── registry.md                        # 任务清单
├── .claude/
│   ├── settings.json
│   ├── agents/
│   │   ├── coordinator.md
│   │   ├── task-planner.md
│   │   ├── task-executor.md
│   │   └── task-reviewer.md
│   └── hooks/
├── .harness/
│   ├── spec.md                        # 自动化任务的通用约束
│   ├── test.md
│   ├── progress.tsv
│   ├── reports/
│   └── experience/
├── tasks/
│   └── {task-kebab-name}/
│       ├── TASK.md                    # 任务定义
│       ├── context/
│       │   ├── soul.md                # 为谁服务、质量标准
│       │   ├── tools.md               # 数据源 + 认证
│       │   └── memory.md              # 执行历史 + 教训
│       ├── skill/
│       │   └── SKILL.md               # 完整执行指令
│       ├── runs/                      # 执行日志
│       │   └── YYYY-MM-DD.md
│       └── review/                    # 审查报告
│           └── YYYY-MM-DD.md
└── scripts/
    ├── run-task.sh                    # 包装脚本
    ├── claude-run.sh                  # 调用 claude CLI
    └── com.example.{task}.plist       # launchd 配置
```

## 5 步上手

1. `bash <kit>/scripts/init-harness.sh automation-task ~/automation-root`
2. `claude` 启动 → "我要做一个 daily-journal 任务，每天 22:00 跑"
3. Coordinator 调度 task-planner，问澄清问题
4. task-planner 生成 `tasks/daily-journal/` + 调度脚本
5. 把 plist 复制到 `~/Library/LaunchAgents/` 并 `launchctl load`

## 触发机制

### macOS（launchd）
```bash
cp scripts/com.example.daily-journal.plist ~/Library/LaunchAgents/
launchctl load ~/Library/LaunchAgents/com.example.daily-journal.plist
```

### Linux（cron）
```bash
crontab -e
# 加：0 22 * * * /path/to/scripts/run-task.sh daily-journal
```

### 手动触发
```bash
bash scripts/run-task.sh daily-journal
# 或
claude "执行 daily-journal"
```

## 核心原则

### 颗粒度守护
Executor 不能自作主张省步骤。Reviewer 是"颗粒度警察"。

### 诚实记录
失败即失败，不美化。runs/ 是真相，不是面子工程。

### 小步迭代
每次 review 最多 3 个优化建议，避免一次性大改导致不稳定。

### Context 完整
每个任务的 context/ 等价于该任务的"workspace"——任何新 executor session 启动都靠它恢复。

## 与其他模式协作

- 任务步骤涉及代码改动 → 临时切到 software-dev 模式
- 跨 5+ automation 项目 → orchestrator 视图
- 任务结果要写到 vault → 调用 knowledge-wiki 模式的 Compiler

## 适配技巧

### 任务的 SKILL.md 该写多详细？
原则：如果新 executor 第一次读完能完整执行，就够。如果觉得"还得猜"，就太省了。

### 失败通知
在 `scripts/run-task.sh` 末尾加 `if [ $? -ne 0 ]; then notify-failure "{task}"; fi`，写一个发 Slack 或 push notification 的小脚本。

### 跨任务共享 context
在 `~/.shared-task-context/` 放跨任务通用的 tools.md（API endpoint 列表）。每个 task 的 tools.md 用 Read 引用它。
