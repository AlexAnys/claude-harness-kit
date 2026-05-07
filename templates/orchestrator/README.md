# Template: orchestrator

> CoS → Advisor → Ops。**项目级 Harness 之上的协调层**。当你有 5+ 项目，每个都有自己的 Harness，需要一个 meta agent 路由请求 + 维护 portfolio 视图时使用。

## 何时用

- 你有 3+ 项目，每个都有自己的 Harness
- 你不想每次跨项目讨论都手动切目录
- 你想要一个 portfolio 视图（哪个项目活跃 / 哪个停滞 / 哪个 frontier 退化）

## 三角色

| 角色 | 工作 | 文件 |
|---|---|---|
| **CoS**（Chief of Staff） | 用户唯一对话方、路由决策、portfolio 维护 | `.claude/agents/cos.md` |
| **Advisor** | 战略分析、写 contracts | `.claude/agents/advisor.md` |
| **Ops** | 跨项目扫描、执行操作、写 reports | `.claude/agents/ops.md` |

## 工具限制即流程强制

| Agent | 没有什么 | 为什么 |
|---|---|---|
| CoS | Edit | 防止 CoS 直接改项目代码绕过项目 Harness |
| Advisor | Bash, Agent | 防止 Advisor 自己执行绕过 Ops |
| Ops | Agent | 防止 Ops 自己派发绕过 CoS |

## 项目结构

```
your-orchestrator/
├── CLAUDE.md                          # orchestrator 规则
├── context/
│   ├── alex-profile.md                # 你的决策模式（可选）
│   └── data-sources.md                # 只读数据源索引
├── .claude/
│   ├── settings.json                  # agent: cos
│   ├── agents/
│   │   ├── cos.md
│   │   ├── advisor.md
│   │   └── ops.md
│   └── hooks/
└── .harness/
    ├── portfolio.md                   # 项目清单 SSoT
    ├── spec.md                        # orchestrator 自身的 spec
    ├── test.md
    ├── progress.tsv
    ├── contracts/                     # CoS → Advisor → Ops 简报
    ├── reports/                       # ops 执行报告
    └── experience/
```

## 5 步上手

1. `bash <kit>/scripts/init-harness.sh orchestrator ~/orchestrator-root`
2. 在 `.harness/portfolio.md` 列出你所有要管理的项目
3. 编辑 `context/data-sources.md` 列出常用数据源（git 路径、API endpoint、文档位置）
4. `claude` 启动，自动进 CoS
5. 试问 "今天 portfolio 状态如何"

## CoS 的 5 大运营规则

详见 `.claude/agents/cos.md`。简版：

| 规则 | 场景 | 操作 |
|---|---|---|
| 1 | 有 Harness 项目 | 三档调度（A 直答 / B 调用项目 agent / C 让用户进项目目录） |
| 2 | 无 Harness 项目 | 临时 TeamCreate，Advisor + Ops 协作 |
| 3 | 战略讨论 | 调度 Advisor，CoS 不自己想 |
| 4 | 信息查询 | CoS 直答（git log / Read） |
| 5 | 通信 | SendMessage 实时 + 文件审计 |

## Portfolio 格式

`.harness/portfolio.md`：

```markdown
# Portfolio

| 项目 | 路径 | Harness | Agents | 状态 | 最近活动 |
|------|------|---------|--------|------|---------|
| project-a | ~/dev/a | software-dev | 3 | active | 2026-05-05 |
| project-b | ~/dev/b | knowledge-wiki | 3 | active | 2026-05-06 |
| project-c | ~/dev/c | none | 0 | pre-harness | 2026-04-12 |
```

## 与项目级 Harness 的关系

Orchestrator **不替代**项目级 Harness，而是在它们之上。每个项目仍有自己的 `.claude/agents/` 与 `.harness/`。CoS 看到 portfolio 后决定何时进入项目级、何时跨项目执行。

## 适配技巧

### 加自动化 portfolio 健康检查
在 `.claude/hooks/session-start.sh` 加扫描所有项目的 progress.tsv，对比基线，自动告警退化项目。

### 跨项目共享 experience
`.harness/experience/` 在 orchestrator 层是**跨项目通用** patterns；项目层各自有项目特定 patterns。

### 与团队 SSO/secrets 集成
`context/data-sources.md` 引用 1Password / Bitwarden Secrets Manager 等，Ops 跨项目执行时按 vault path 取 secrets。
