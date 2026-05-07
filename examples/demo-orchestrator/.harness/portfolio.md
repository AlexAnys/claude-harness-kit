# Portfolio

> Sam 管理的所有项目的 SSoT。CoS 在每次状态变化后立即更新。
> 本 demo 为合成数据。截止 2026-05-07T21:30。

## 项目清单

| 项目 | 路径 | Harness 类型 | Agents | 状态 | 最近活动 |
|------|------|------------|--------|------|----------|
| demo-app-frontend | `~/dev/demo-app-frontend` | software-dev | 3 | active | 2026-05-06: react-router 6.22 → 6.24 升级 PR 合并 |
| demo-app-backend | `~/dev/demo-app-backend` | software-dev | 3 | active | 2026-05-04: fastapi 0.115 升级，QA PASS |
| sam-vault | `~/notes/sam-vault` | knowledge-wiki | 3 | active | 2026-05-05: 4 篇周记 ingest，lint PASS |
| daily-automation | `~/dev/daily-automation` | automation-task | 3 | active | 2026-05-07: 跨项目依赖扫描 cron 加入 |
| ml-experiments | `~/dev/ml-experiments` | none | 0 | pre-harness | 2026-05-07: Advisor 评估完成，候选 software-dev |

## 状态枚举
- `active` — 近 7 天有活动
- `idle` — 7-30 天无活动
- `paused` — Sam 主动暂停
- `pre-harness` — 还没装 Harness（候选）
- `archived` — 不再维护

## 维护约定
- 新项目 → CoS 在 portfolio 末尾追加
- 状态变化 → CoS 立即更新（同时追加 progress.tsv）
- 路径变化 → CoS 校验并更新
- 删除项目 → 移到下方 archive 段，不直接 rm

## 状态变化日志（最近 14 天）

- 2026-04-26: sam-vault 从 idle → active（Sam 重启每周写作流）
- 2026-05-05: legacy-script-runner 从 active → archived（Sam 决定停维护）
- 2026-05-07: ml-experiments 状态保留为 pre-harness（Advisor 报告产出，等 Sam 拍板装哪种 harness）

## Archive

| 项目 | 路径 | 归档日期 | 原因 |
|------|------|---------|------|
| legacy-script-runner | `~/dev/legacy-script-runner` | 2026-05-05 | Sam 决定停维护；逻辑已被 daily-automation 接管 |
