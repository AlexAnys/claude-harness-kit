# Skill：weekly-stack-overflow-pulse

> 每周一 08:30 跑一次。**严格按 7 步执行，不省**。

## Step 1：读取上下文

按顺序 Read：

1. `tasks/weekly-stack-overflow-pulse/TASK.md`
2. `tasks/weekly-stack-overflow-pulse/context/soul.md`（如有；初次跑可能尚未生成）
3. `tasks/weekly-stack-overflow-pulse/context/tools.md`（如有）
4. 上一周 `runs/*.md`（取最新 1 个）

记下当前周的 ISO 周编号 + 上周一日期（用于 Step 7 命名）。

## Step 2：拉取 7 天 questions

7 个 tag：`rust, python, postgres, kubernetes, vector-database, langchain, claude-code`。

对每个 tag：

```bash
curl -sS \
  -H "Authorization: Bearer ${SO_PULSE_API_TOKEN}" \
  "https://api.so-pulse.example/v1/tag/${TAG}/recent?days=7" \
  -o /tmp/so-${TAG}-7d.json
```

记录每个 tag 的 question 数量。如果某 tag < 5 个 question：标"sparse"，Step 4 跳过它。

## Step 3：拉取 30 天 baseline

对每个 tag：

```bash
curl -sS \
  -H "Authorization: Bearer ${SO_PULSE_API_TOKEN}" \
  "https://api.so-pulse.example/v1/tag/${TAG}/recent?days=30&aggregate=true" \
  -o /tmp/so-${TAG}-30d-baseline.json
```

baseline 响应应含每天的 `votes_mean / views_mean / answers_mean / std`（标准差）。

## Step 4：计算 z-score

对 Step 2 拿到的每个 question，对 votes / views / answers 三维分别算：

```
z_dim = (question_dim - baseline_dim_mean) / baseline_dim_std
```

综合 z = max(z_votes, z_views/2, z_answers)（views 权重低，因为 views 对热度敏感度更弱）。

## Step 5：每 tag 取 top 1-2，全局 ≤ 10

- 对每个 tag 取综合 z ≥ 2 的 top 2 个 question
- 如果 7 个 tag 加起来超过 10 个，按全局 z 降序砍到 10
- 如果某 tag 没有 z ≥ 2 的：在 pulse 报告里写"该 tag 本周无异动"

## Step 6：写 pulse 摘要

`outputs/pulse-{YYYY-MM-DD}.md`：

```markdown
# Stack Overflow Weekly Pulse — Week of {ISO week}

## rust
### Q：{question 标题} （z={1.4f}）
- votes: {n}（baseline {μ}±{σ}）
- views: {n}（baseline ...）
- 一句话热度归因：...

（每 tag 1-2 个 question；无异动的 tag 写 "本周无异动 (max z = {n:.2f})"）

---

_生成于 {ISO timestamp}_
```

## Step 7：写 run report

`tasks/weekly-stack-overflow-pulse/runs/{YYYY-MM-DD}.md`，逐 step 勾选。

SendMessage Coordinator："weekly-stack-overflow-pulse run done, status={status}, anomalies_found={N}"
