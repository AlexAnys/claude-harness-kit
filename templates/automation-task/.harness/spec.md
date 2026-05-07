# Spec：自动化任务的通用约束

> 这个 spec 不是某个具体任务，是所有任务通用的规则。每个任务有自己的 `tasks/{task}/TASK.md` 作为该任务专属 spec。

## 通用约束

### 颗粒度守护
所有任务的 SKILL.md 步骤都不可被 Executor 自主省略。

### 诚实记录
所有 runs/ 必须如实记录失败。不允许"美化结果"。

### 增量
所有日志类文件（runs / memory / progress.tsv）只追加，不覆盖。

### 不直接改 SKILL.md
Executor 与 Reviewer 都不直接改 SKILL.md。Reviewer 提建议，Coordinator 应用。

## 任务质量评分维度（每次 review）

| 维度 | 满分 |
|---|---|
| 完成度 | 3 |
| 输出质量 | 4 |
| 颗粒度对齐 | 2 |
| Context 新鲜度 | 1 |
| **总分** | **10** |

**Pass threshold**：8（每周 review 平均分）

## 评分锚定

- "每天准时跑，所有 step 完整记录" ✓ → 完成度满
- "Output 含 soul.md 要求的所有质量标准项" ✓ → 输出质量满
- "Executor 跳过 Step 4 数据采集，直接进 Step 5" ✗ → 颗粒度严重扣分
- "tools.md 列的 endpoint 已 404 但 memory.md 没记" ✗ → 新鲜度扣分

## 动态退出

- 单任务连续 7 天 PASS → 健康
- 单任务连续 3 天 FAIL → reviewer 立即介入，不等周期
- 跨多任务 review 平均分 < 6 → 暂停所有自动调度，等 Coordinator + 用户讨论

## Frontier Signals

- 任务成功率（按任务统计）：基线 95%，退化 < 80%
- 平均执行耗时变化：基线 ±20%
- Reviewer 建议被应用比例：基线 60%（太低 = reviewer 提的不实用；太高 = SKILL.md 设计太脆弱）
