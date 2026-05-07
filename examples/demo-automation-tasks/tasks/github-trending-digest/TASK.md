# Task：github-trending-digest

## 来源

> "我每天早上打开 GitHub trending，但每周还是错过一半值得关注的项目。我想要每天早上有一份'帮我已经筛过一遍'的摘要，5 个项目就够，太多看不完。" — K，2026-04-14 对话

## 调度

- 触发：launchd（macOS）
- 频率：每天 09:15（**注**：原本 09:00，2026-05-07 reviewer 建议后改 09:15 错峰避开 API rate limit 高峰）
- 触发器配置：`scripts/com.example.github-trending-digest.plist`
- 也可以手动：`bash scripts/run-task.sh github-trending-digest`

## 目标

每天 09:15 抓一份 GitHub trending 数据 → LLM 选出 5 个对 K 最值得关注的项目 → 生成一份 ~400 字 markdown 摘要写到 `outputs/digest-{date}.md`，再 SendMessage 给 Coordinator。

## 步骤（高层；详细在 SKILL.md）

1. 读 context（soul / tools / memory）+ 最近 3 次 runs
2. 调 trending API（`https://api.github-trending-digest.example/v1/trending`）
3. 校验响应 schema（必须含 `items[].repo, stars_today, language, summary`）
4. 用 LLM 按 soul.md 的"K 关心的方向"打分排序
5. 挑 top 5，每个写一段 80 字以内
6. 写 digest 到 `outputs/digest-{date}.md`，含日期 / 5 项 / 简短结语
7. 写 run report 到 `runs/{date}.md`，更新 memory.md（如有新教训）

## 成功标准

- [ ] 准时跑（09:15 ± 2 分钟内启动）
- [ ] 7 步全部跑完，run report 每步勾选
- [ ] digest 文件存在，含恰好 5 个项目
- [ ] 每个项目摘要在 60-100 字之间（soul.md 的颗粒度约束）
- [ ] 至少 3 个项目落在 K 关心的方向（agent / RAG / dev tools）

## 失败处理

- 失败重试次数：2（间隔 60 秒）
- 临时失败（网络、429）：retry，仍失败则 run 标 FAILED 并写明
- 持续失败：SendMessage Coordinator，**不**生成"假装成功"的 digest
- API schema 变更：不静默 fallback，写 anomaly 到 memory.md，标 needs-review

## 输出位置

- 主产物：`outputs/digest-{YYYY-MM-DD}.md`（demo 里省略，实际跑会有）
- 日志：`tasks/github-trending-digest/runs/{YYYY-MM-DD}.md`
- 异常累积：`tasks/github-trending-digest/context/memory.md`
