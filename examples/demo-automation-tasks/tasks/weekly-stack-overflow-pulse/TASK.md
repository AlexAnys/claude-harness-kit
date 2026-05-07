# Task：weekly-stack-overflow-pulse

## 来源

> "我在 SO 上 follow 了 7 个 tag（rust, python, postgres, kubernetes, vector-database, langchain, claude-code），但每周登一次也只看到 hot question 排序，看不到'这周热度比平时高'的异动。" — K，2026-04-21 对话

## 调度

- 触发：launchd（macOS）
- 频率：每周一 08:30
- 触发器配置：`scripts/com.example.weekly-stack-overflow-pulse.plist`
- 也可以手动：`bash scripts/run-task.sh weekly-stack-overflow-pulse`

## 目标

每周一 08:30 抓 K 关注的 7 个 tag 在过去 7 天的所有 question → 找出"votes / views / answers 同比 30 天均值高 ≥2σ"的问题 → 生成一份每 tag 1-2 个、总共 ≤10 个异动问题的摘要。

## 步骤（高层；详细在 SKILL.md）

1. 读 context（soul / tools / memory）+ 上一周报告
2. 拉取 7 个 tag 在过去 7 天的 questions（合成 endpoint `https://api.so-pulse.example/v1/tag/{tag}/recent?days=7`）
3. 拉取每 tag 过去 30 天 baseline 统计（同 endpoint 但 `days=30&aggregate=true`）
4. 计算每个 question 的 z-score（基于 votes、views、answers 三维度）
5. 每 tag 取 z-score ≥ 2 的 top 1-2，全局 ≤ 10
6. 写 pulse 摘要到 `outputs/pulse-{YYYY-MM-DD}.md`
7. 写 run report 到 `runs/{date}.md`

## 成功标准

- [ ] 准时跑（08:30 ± 5 分钟）
- [ ] 7 步完整记录
- [ ] pulse 文件存在，每 tag 至少检索过（即使本周该 tag 无异动也要在报告里说明）
- [ ] 总异动问题数 ≤ 10（避免噪音）
- [ ] 每个异动问题给出 z-score 数值（让 K 能判断信号强度）

## 失败处理

- 失败重试次数：1（间隔 120 秒）
- API 失败：FAILED + SendMessage Coordinator
- 某个 tag 数据稀疏（< 5 个 question）：跳过该 tag 但不算 task 失败，run report 标 PARTIAL

## 输出位置

- 主产物：`outputs/pulse-{YYYY-MM-DD}.md`
- 日志：`tasks/weekly-stack-overflow-pulse/runs/{YYYY-MM-DD}.md`
