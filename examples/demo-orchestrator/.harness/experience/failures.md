# Failures（低级学习）

> 单次故障的事实记录。**自动累积**——Ops 发现新故障即追加。
> 本 demo 累积 3 条历史 failure（部分发生在 2 周窗口之前，作为长期教训保留）。

## 格式

```markdown
## YYYY-MM-DD — 一句话症状

**症状**：（具体现象）

**根因**：（最终定位的原因）

**修复**：（怎么解决的）

**触发条件**：（什么情况下复现）

**追溯**：commit hash 或 file:line

**类别**：（依赖 / 版本 / 配置 / 边界条件 / API 变更 / 环境差异 / 其他）
```

---

## 2026-04-15 — Portfolio.md 路径过期导致 Advisor 报告读到陈旧 progress

**症状**：
Advisor 给 priority-review 报告引用了 demo-app-frontend 的 progress.tsv，但行数与 Sam 看到的不符。Sam 反馈"你给的数字不对"。

**根因**：
demo-app-frontend 在 2026-04-12 被 Sam 从 `~/projects/web` 移到 `~/dev/demo-app-frontend`，CoS 没及时更新 portfolio.md。Advisor 读了旧路径下的旧 progress 快照（旧目录还存在但已废弃）。

**修复**：
- CoS 立刻校验 portfolio.md 5 个项目路径，更新 demo-app-frontend
- 加 SessionStart hook：每次启动时 `ls $PATH` 校验 portfolio 路径
- Advisor 重新读新路径生成报告

**触发条件**：项目移目录但没通知 CoS。

**追溯**：portfolio.md 该行 commit 之前；CoS prompt 当时没"路径变化必须校验"硬规则。

**类别**：配置 / 环境差异

---

## 2026-04-22 — Ops 跨项目扫描时误改了 demo-app-backend 的 active 工作区

**症状**：
跨项目脚本扫描结束后，Sam 在 demo-app-backend 跑 `git status` 发现 `requirements.txt` 被修改了（多了一行注释），但她没动过这个文件。

**根因**：
Ops 当时跑了一个跨项目"标准化"脚本，里面有一段 sed 给所有 `requirements.txt` / `package.json` / `Cargo.toml` 顶部加注释行。Ops 没先 `git status` 检查 demo-app-backend 工作区状态——而 Sam 当时正在该项目修一个 bug，未提交改动被这一行注释干扰。

**修复**：
- Ops 立刻 git checkout 该文件，恢复原状
- Ops prompt 加硬规则："修改前 git status，工作区不干净就跳过该项目，写报告说明"
- 跨项目脚本里的"批量加注释"动作被永久删除（违反"宁可只读不写"原则）

**触发条件**：Ops 跨项目脚本在用户有未提交改动的项目里运行。

**追溯**：Ops 当时的 prompt 缺少 git status 前置检查。

**类别**：边界条件 / 流程

**衍生影响**：
直接驱动了 Sam profile 里的"怕跨项目误改"——本 demo 中所有跨项目操作前 CoS 都会显式 confirm 路径，是这次故障的余响。

---

## 2026-04-30 — sam-vault lint 在 frontmatter 里把 archived 项目的引用报为断链

**症状**：
sam-vault 跑 lint 时报告 `wiki/synthesis/2025-q4-recap.md` 的 frontmatter `mentioned_projects: [legacy-script-runner]` 是断链——legacy-script-runner 在 portfolio 里查不到。

**根因**：
那时 legacy-script-runner 还没归档（active 状态），但 vault 的 lint 规则里"项目引用必须在 portfolio 当前活跃段"。把 archived 排除在校验范围之外的逻辑没写。后来 2026-05-05 Sam 决定归档时，复原了这个 bug。

**修复**：
- vault 的 frontmatter schema 把"`mentioned_projects` 允许 archived 段"加入合法范围
- portfolio.md 的 archive 段必须保留历史项目的 path（即使已归档），方便 vault 回溯
- 本 demo 的 portfolio.md 保留了 legacy-script-runner archive 行

**触发条件**：vault 引用了一个之后会被归档的项目。

**追溯**：vault 项目自己的 lint 规则；orchestrator 层只是观察方。

**类别**：API 变更 / 跨项目协作约定

---

## 累积统计

3 条 failure 全部为"流程/边界条件"类，与"代码 bug"类无关。这与 orchestrator 层的工作性质一致——它本身不写代码，只协调。

如果同类问题积累 3+ 次（例如未来再出现 2 次跨项目误改），考虑提炼到 patterns.md。
