# Failures（低级学习）

> 单次故障的事实记录。**自动累积**——Builder/QA 发现新故障即追加。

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

## 2026-04-15 — 初次跑 SKILL.md Step 5 写"挑 top N"未指定 N，Executor 自己选了 3

**症状**：第一天 digest 只列出 3 个项目（用户期待 5 个）。

**根因**：task-planner 第一次生成 SKILL.md 时 Step 5 写的是"挑 top N，N 视当日数量决定"。LLM Executor 把"视情况"解释成"3 看起来够"。

**修复**：当天 Coordinator 把 SKILL.md Step 5 改成"恰好 5 个"+ 加"找不齐就少交付，不凑数"的例外（后者是 4/29 教训之后再硬化的）。

**触发条件**：SKILL.md 含模糊量化措辞（top N、约、大致、建议）。

**追溯**：`tasks/github-trending-digest/skill/SKILL.md` Step 5（已修复，见 v2 commit）

**类别**：配置（SKILL 措辞）

---

## 2026-04-19 — Executor 写 digest 文件名用了 UTC 日期，凌晨触发时写错

**症状**：4/19 凌晨 02:14 触发的 run（用户笔记本临时唤醒）写出文件名 `digest-2026-04-18.md`，预期是 `digest-2026-04-19.md`。

**根因**：Executor 在 Bash Step 用 `date +%Y-%m-%d`，但 launchd 默认环境无 TZ，进程继承系统默认 UTC。本地时间 02:14 = UTC 18:14（前一天）。

**修复**：plist 加 `EnvironmentVariables/TZ=Asia/Shanghai`。

**触发条件**：launchd 触发 + Bash 内取本地日期；任何非 09:00 触发都可能踩。

**追溯**：`scripts/com.example.github-trending-digest.plist`（当天加 TZ）

**类别**：环境差异

---

## 2026-04-23 — API 响应字段名 summary 临时变成 description，整批 fallback 成空字符串

**症状**：当天 digest 5 个项目摘要全是空。

**根因**：API 上游 bug 把 `summary` 字段名改成 `description`（2 小时后恢复）。Executor 在 Step 4 直接 `item.summary` 取值，拿到 undefined → 空串 → 写到 digest 里。SKILL.md Step 3 当时还没有 schema 校验。

**修复**：SKILL.md Step 3 加 jq 校验 `all(.items[]; .repo and .stars_today and .language and .summary)`，缺字段立即 PARTIAL + memory.md 写 anomaly。

**触发条件**：API 上游做不向后兼容字段重命名；下游不做 schema 校验。

**追溯**：`tasks/github-trending-digest/skill/SKILL.md` Step 3（当天加上）

**类别**：API 变更

---

## 2026-05-06 — GH_TRENDING_API_TOKEN 在 09:00 整点触发 HTTP 429，重试一次仍 429

**症状**：09:00:04 第 1 次请求 429，60 秒后第 2 次 429，run 标 FAILED 无 digest。

**根因**：API 上游似乎被多个客户端在 09:00 整点撞，触发 thundering herd。我的 token 实际配额没用完（`X-RateLimit-Remaining` 在错峰后看是 58/60），但上游全局限流先把所有 09:00 请求拒了。

**修复**：plist `StartCalendarInterval/Minute` 从 0 改 15。5/7 错峰后立即 200。

**触发条件**：任何整点（:00 / :30）+ 第三方共享上游 API + cron 调度。

**追溯**：`scripts/com.example.github-trending-digest.plist`（5/7 改 :15）+ `.harness/experience/patterns.md` P1（沉淀为 pattern）

**类别**：API 变更（上游限流策略变化）+ 配置（调度时间撞峰）
