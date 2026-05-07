# demo-automation-tasks — 合成示例：定期采集 + 周报式审查

> **完全虚构。** 所有 API endpoint、token 名、项目名、统计数据都是化名或编出来的。本 demo 演示 `templates/automation-task` 模式跑了 3 周后的真实快照。

## 故事

虚构开发者 "K" 在 2026 年 4 月底被一句话刺到："你每天打开 GitHub trending，但每周还是错过一半值得关注的项目"。于是他用 `automation-task` 模式跑两个 cron 任务把这件事自动化：

| 任务 | 调度 | 干什么 |
|---|---|---|
| `github-trending-digest` | 每天 09:00（macOS launchd） | 拉一份当天 trending → 用 LLM 选 5 个最值得追的 → 写到 `outputs/digest-{date}.md` |
| `weekly-stack-overflow-pulse` | 每周一 08:30 | 扫他在 Stack Overflow 关注的 7 个 tag，找出"过去 7 天热度异常的问题"，写一份摘要 |

3 周后的现在（2026-05-07），demo 目录就是这套自动化跑了 22 天后的快照——含成功 run、一次因 API rate limit 失败的 run、修复后再跑成功的 run、以及一份真实的 reviewer 周报。

## 它演示了什么

- **三角色协作的真实节拍**：task-planner 在第 1 天跑了一次（生成了任务结构）；task-executor 每天 09:00 跑一次（22 个 run 报告）；task-reviewer 每周一跑一次（3 份周报，本 demo 只展示最近一份）。
- **诚实记录**：`runs/2026-05-06.md` 是失败 run。它没被美化、没被删除——它是真相。下一天的 run（`2026-05-07.md`）记录了"这次提前 15 分钟到 09:15 错峰，避开了 rate limit"。
- **小步迭代**：`review/2026-05-07.md` 提了正好 3 条优化建议（API 错峰、SKILL Step 4 输出格式校验、给 `memory.md` 加 lesson）。reviewer 没在一份周报里堆 10 条改动。
- **颗粒度守护**：SKILL.md 是 7 步详细指令；run report 也是逐步勾选的——executor 没有跳过任何一步。
- **experience 层**：`.harness/experience/patterns.md` 沉淀了 2 条跨任务可迁移的 pattern；`failures.md` 累积了 4 条单点故障。

## 路径 1：从故事进入（推荐第一次读）

按时间顺序读：

```
tasks/github-trending-digest/runs/2026-05-05.md   ← 普通成功 run
tasks/github-trending-digest/runs/2026-05-06.md   ← 失败：触发了 GH_TRENDING_API_TOKEN rate limit
tasks/github-trending-digest/runs/2026-05-07.md   ← 修复后再跑成功
tasks/github-trending-digest/review/2026-05-07.md ← reviewer 看完 7 天，提 3 条建议
```

## 路径 2：从结构进入

```
tasks/github-trending-digest/
├── TASK.md                ← 任务定义（一次性产出）
├── context/
│   ├── soul.md            ← 服务对象 + 质量标准
│   ├── tools.md           ← 数据源 + 认证（合成 token 名 GH_TRENDING_API_TOKEN）
│   └── memory.md          ← 已累积 5 条教训
├── skill/SKILL.md         ← 7 步执行指令
├── runs/                  ← 3 个示例 run（成功 / 失败 / 修复后成功）
└── review/2026-05-07.md   ← 最近一份周报
```

## 路径 3：从 .harness/ 进入

```
.harness/
├── spec.md             ← 通用约束（来自模板）
├── progress.tsv        ← 25 行真实进度（从初始化到本次 review）
└── experience/
    ├── patterns.md     ← 2 条 pattern（错峰、SKILL 输出校验）
    └── failures.md     ← 4 条历史故障
```

## 与真实使用的差异

| 真实自动化项目 | 本 demo |
|---|---|
| 22 个 run 文件（每天一个） | 仅展示 3 个（普通 / 失败 / 修复后） |
| 3 份周报 | 只放最近一份（`2026-05-07.md`） |
| 真实 API token 在 keychain | 用合成 env 名 `GH_TRENDING_API_TOKEN`，没有真实 token |
| 真实输出在 `outputs/` 目录 | 省略——run 报告里有摘要，不放完整产物 |
| launchd 真在跑 | plist 在 `scripts/`，但路径是 `~/path/to/...` 占位 |

## 不要这样用

- 不要去调 `https://api.github-trending-digest.example/v1/trending`——这个 endpoint 不存在。
- 不要 fork 这个 demo 当作你的自动化项目起点。用 `bash scripts/init-harness.sh automation-task ./your-automation`。
- 不要把这里 progress.tsv 的时间戳当性能基准——它们是为故事编的。
