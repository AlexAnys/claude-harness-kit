# Portfolio

> 你管理的所有项目的 SSoT（single source of truth）。CoS 在每次状态变化后立即更新。

## 项目清单

| 项目 | 路径 | Harness 类型 | Agents | 状态 | 最近活动 |
|------|------|------------|--------|------|----------|
| (示例) project-a | ~/dev/a | software-dev | 3 | active | 2026-05-05: feat shipped |
| (示例) project-b | ~/vault | knowledge-wiki | 3 | active | 2026-05-06: 12 sources compiled |
| (示例) project-c | ~/dev/c | none | 0 | pre-harness | 2026-04-12 |

> 删除示例行，填你自己的项目。

## 状态枚举
- `active` — 近 7 天有活动
- `idle` — 7-30 天无活动
- `paused` — 用户主动暂停
- `pre-harness` — 还没装 Harness（候选）
- `archived` — 不再维护

## 维护约定
- 新项目 → CoS 在 portfolio 末尾追加
- 状态变化 → CoS 立即更新（同时追加 progress.tsv）
- 路径变化 → CoS 校验并更新
- 删除项目 → 移到下方 archive 段，不直接 rm
