# Skill：github-trending-digest

> 这是 task-executor 每次跑这个任务读的脚本（不是 bash，是 LLM 步骤说明）。**严格按 7 步执行，不省**。

## Step 1：读取上下文

按顺序 Read：

1. `tasks/github-trending-digest/TASK.md`
2. `tasks/github-trending-digest/context/soul.md`
3. `tasks/github-trending-digest/context/tools.md`
4. `tasks/github-trending-digest/context/memory.md`
5. 最近 3 次 `tasks/github-trending-digest/runs/*.md`（按 ls -t 排序取前 3，恢复执行节奏）

读完后准备一个空的 run report skeleton（Step 7 才写到磁盘）。

## Step 2：调 Trending API

用 Bash 跑：

```bash
curl -sS \
  -H "Authorization: Bearer ${GH_TRENDING_API_TOKEN}" \
  "https://api.github-trending-digest.example/v1/trending?since=daily&spoken_language=zh-CN,en" \
  -o /tmp/trending-${DATE}.json
```

记录：HTTP 状态码、响应字节数、耗时。

**失败处理**：
- HTTP 429（rate limit）：等 60 秒重试 1 次。仍 429 则跳到 Step 7 写 FAILED 报告 + SendMessage Coordinator，**不**继续后续步骤。
- HTTP 401/403：token 失效。立即 FAILED + SendMessage，写 anomaly 到 memory.md。
- 网络超时：等 30 秒重试 1 次，仍失败则 FAILED。

## Step 3：校验响应 schema

用 jq 检查必填字段：

```bash
jq -e '.fetched_at and .since and (.items | length > 0) and all(.items[]; .repo and .stars_today and .language and .summary)' /tmp/trending-${DATE}.json
```

任何字段缺失：
- 立即停止 Step 4-6
- 写 anomaly 到 `context/memory.md`，标 `needs-review`
- run report 标 PARTIAL，记录哪个字段缺
- SendMessage Coordinator："schema drift detected on {date}"

**不要静默 fallback 用空字符串补**。schema 是契约。

## Step 4：按 K 关心方向打分排序

读 `soul.md` 的"K 关心方向"3 个分类。对每个 `items[]`：

1. 用 LLM 判断该项目主要落在哪个分类（agent / RAG / CLI tools / 其他）
2. 同分类内按 `stars_today` 降序
3. 跨分类按"K 关心方向"权重：agent×3, RAG×3, CLI tools×2, 其他×0
4. 综合分数 = 分类权重 × stars_today

记录每个项目的分类标签和综合分数到 run report 的 Step 4 段。

## Step 5：选 Top 5

从 Step 4 排序结果取前 5。

**例外规则**（来自 memory.md 2026-04-29 教训）：
- 如果 K 关心方向（前 3 类）的项目少于 5 个，**只交付实际落在 K 关心方向的数量**
- 例如只有 4 个，就只交付 4 个，**不要凑第 5 个无关项目**
- run report 在 Step 5 段标记"今日只交付 N 个，不凑数"

## Step 6：写 digest 产物

写 `outputs/digest-{YYYY-MM-DD}.md`：

```markdown
# GitHub Trending Digest — {YYYY-MM-DD}

> 今日从 trending 中筛选 5 个对 LLM agent / RAG / CLI dev tools 方向最值得关注的项目。

## 1. {owner/name}
（语言 / 今日 +{stars_today}）

{60-100 字的中文摘要 + 一句"为什么 K 会感兴趣"}

[GitHub]({url})

## 2. ...

（重复 5 次）

---

_生成于 {ISO timestamp} by github-trending-digest_
```

**质量校验**（写完后自检，不通过即 PARTIAL 状态）：
- 文件存在
- 恰好 N 个项目（N 通常 5；Step 5 有例外时 N<5）
- 每段摘要 60-100 个中文字符（用 `wc -m` 校验大致区间，不严格）
- 没出现 emoji、感叹号、夸张词（"震撼"/"颠覆"/"必看"）

## Step 7：写 run report + 更新 memory

`tasks/github-trending-digest/runs/{YYYY-MM-DD}.md` 用 Write 创建（不覆盖：runs 一天一个文件，文件不存在时才写；存在则视为重复触发，立刻 SendMessage Coordinator 报错）。

模板见 `task-executor.md` 里的 Run Report 段，照着填，每个 Step 都勾选 ✓ / ✗ / ⚠。

如果 Step 2-6 中遇到了**新教训**（不在 memory.md 已有的 5 条里），用 Edit 在 `context/memory.md` 的"教训"段顶部追加一条（**只 append，不覆盖已有**）。

最后 SendMessage Coordinator：
```
github-trending-digest run done, status={SUCCESS|PARTIAL|FAILED}, top5_delivered={N}
```

## 颗粒度守护提示

- 即使你觉得 Step 3 schema 校验对今天的响应"明显多余"，也要做。这是**契约校验**，不是噪音。
- 即使你觉得 Step 4 的打分排序对今天的 trending"看一眼就知道前 5 是哪几个"，也要把分数写到 run report 里——下次 reviewer 才有数据复盘。
- 不要合并 Step 6 和 Step 7（写 digest + 写 run report）。两个产物用途不同，分开记录。
