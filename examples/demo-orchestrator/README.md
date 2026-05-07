# demo-orchestrator — 合成示例：5 项目个人 portfolio 的 CoS 协调

> **完全虚构。** 用户 "Sam"、5 个项目、所有路径与日期都是为故事可信而编的化名。本 demo 演示 `templates/orchestrator` 模式（CoS → Advisor → Ops）在 2 周内的真实运行轨迹。

## 故事

虚构开发者 **Sam** 在 2026-04 月底装好了 orchestrator harness。她有 5 个项目：

| 项目（化名） | 路径（化名） | Harness 类型 | 角色 |
|---|---|---|---|
| **demo-app-frontend** | `~/dev/demo-app-frontend` | software-dev | 主营产品 SPA |
| **demo-app-backend** | `~/dev/demo-app-backend` | software-dev | 主营产品 API |
| **sam-vault** | `~/notes/sam-vault` | knowledge-wiki | 个人知识库 |
| **daily-automation** | `~/dev/daily-automation` | automation-task | cron 调度的日常脚本 |
| **ml-experiments** | `~/dev/ml-experiments` | none（pre-harness） | 候选项目，还没装 Harness |

2 周（2026-04-26 → 2026-05-07）里，CoS 协调了 4 次跨项目任务：

1. **2026-05-01 周一战略讨论** — Sam 问"这周 portfolio 怎么排"，CoS 派发 Advisor。
2. **2026-05-03 跨项目依赖升级扫描** — Advisor 写 contract，Ops 跨 demo-app-frontend / demo-app-backend / daily-automation 扫描 lockfile。
3. **2026-05-05 archived 项目清理** — 旧的 `legacy-script-runner` 被移到 archive 段，sam-vault 状态从 idle 切回 active。
4. **2026-05-07 pre-harness 项目评估** — Sam 问"ml-experiments 该装哪种 harness"，CoS 派发 Advisor 做评估。

这个目录就是 2026-05-07 周报写完之后的快照。

## 它演示了什么

- **三角色协作**：CoS 路由 + 意图对齐；Advisor 写战略简报与执行 contract；Ops 跨项目扫描与执行。三者工具集互不重叠（`cos.md` / `advisor.md` / `ops.md`）。
- **三档调度**：`progress.tsv` 里能找到 A 档（直答 commit 数）、B 档（spawn 项目 coordinator 改 README 错字）、C 档（让 Sam 进项目目录走完整 Harness）三种 case。
- **CoS 5 大运营规则**：4 次任务每次都体现一条以上：规则 1（三档调度）、规则 2（pre-harness 项目临时 TeamCreate）、规则 3（战略问题派 Advisor）、规则 4（信息查询 CoS 直答）、规则 5（双层通信）。
- **portfolio 是 SSoT**：`portfolio.md` 5 行、状态字段动态变化；2 周内 sam-vault 从 idle → active、legacy-script-runner 从 active → archived。
- **跨项目实验层**：`.harness/experience/patterns.md` 沉淀了 3 条跨项目模式；`failures.md` 累积 3 次跨项目操作翻车的根因。

## 如何用它学习 orchestrator 模式

### 路径 1：从 portfolio.md 进入

读 `.harness/portfolio.md`。这是 CoS 的雷达屏。每行就是 CoS 在做路由决策时要 mental model 的一个 unit。注意 archive 段——`legacy-script-runner` 不直接删除，而是移到下方留痕。

### 路径 2：从 contracts → reports 链路进入

```
.harness/contracts/cos-to-advisor_priority-review-2026-05-01.md
  → .harness/reports/advisor_priority-review.md
  → .harness/reports/weekly_2026-05-07.md（最终汇总）

.harness/contracts/advisor-to-ops_dependency-scan-2026-05-03.md
  → .harness/reports/ops_dependency-scan.md
```

跟着两条 contract → report 链读，能看到 Advisor 的"我没 Bash 所以读 lockfile"、Ops 的"我没 Agent 所以自己跑 grep"两种工具守规体现。

### 路径 3：从 progress.tsv 进入

`.harness/progress.tsv` 20 行，覆盖 4 次任务 + 日常路由。`status` 字段有 PASS / GAP / SKIP；`actor` 字段能看出 cos / advisor / ops 各自的工作量分布。

### 路径 4：从 experience/ 进入

`patterns.md` 3 条 pattern 对应 3 次重复观察；`failures.md` 3 条 failure 都是真实 ops 翻车。其中 F2（Ops 误改 active 项目工作区）直接驱动了 Ops prompt 里的"修改前 git status"硬规则。

## 与真实使用的差异

| 真实 orchestrator | 本 demo |
|---|---|
| 5-15 个项目，几十次跨项目任务 | 5 个项目，4 次任务，足以展示模式 |
| `.harness/HANDOFF.md` 跨 session 留言 | 省略——只展示主线轨迹 |
| 私人 1Password / Bitwarden 集成 | 省略 |
| portfolio 含真实 git 路径 | 全部 `~/dev/demo-*` 化名 |

如果你想要完整可运行的 orchestrator 骨架，用 `bash scripts/init-harness.sh orchestrator ~/your-orchestrator-root`。本 demo 是阅读材料，不是脚手架。

## 不要这样用

- 不要把 Sam 当真——她是化名。
- 不要 fork 这个 demo 当作你 orchestrator 的起点（用 init 脚本）。
- 不要把这里的 progress.tsv 时间戳当性能基准——它们为故事可信而编的。
