# Task Registry

> 已注册的所有自动化任务。每个任务都有自己的 `tasks/{name}/` 目录。

| 任务 | 调度 | 状态 | 说明 |
|------|------|------|------|
| github-trending-digest | 每天 09:15（已错峰） | active | 抓 GitHub trending → 选 5 个最值得追的 → 写 daily digest |
| weekly-stack-overflow-pulse | 每周一 08:30 | active | 扫 7 个关注 tag → 找过去 7 天热度异常的问题 |

## 状态枚举
- `active` — 调度中
- `paused` — 暂停（plist unloaded）
- `archived` — 已弃用

## 维护历史

- 2026-04-15: `github-trending-digest` 注册（task-planner 初始设计，09:00 触发）
- 2026-04-22: `weekly-stack-overflow-pulse` 注册（08:30 周一触发）
- 2026-05-07: `github-trending-digest` 触发时间从 09:00 调到 09:15（reviewer 建议 1 应用，避开 API 高峰）

## 维护约定
- 新任务由 task-planner 在创建后追加这里
- 状态变化由 Coordinator 同步
- 保留状态变化历史 → 在 `.harness/progress.tsv` 追加 event=`task_registered` / `task_rescheduled`
