# Task Registry

> 已注册的所有自动化任务。每个任务都有自己的 `tasks/{name}/` 目录。

| 任务 | 调度 | 状态 | 说明 |
|------|------|------|------|
| (示例) daily-journal | 每天 22:00 | active | 整理 typeless / vault / memory 到 worklog |
| (示例) weekly-retro | 每周一 09:00 | active | 周回顾摘要 |

> 删除示例行，填你自己的任务。

## 状态枚举
- `active` — 调度中
- `paused` — 暂停（plist unloaded）
- `archived` — 已弃用

## 维护约定
- 新任务由 task-planner 在创建后追加这里
- 状态变化由 Coordinator 同步
- 保留状态变化历史 → 在 `.harness/progress.tsv` 追加 event=`task_registered` 等
