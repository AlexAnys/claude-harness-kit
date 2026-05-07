# 战略简报：本周 portfolio 优先级排序（2026-05-01）

> CoS → Advisor。Sam 周一上午直接问"这周 portfolio 怎么排"。

## 背景

Sam 在周一 10:25 用一句话提问："这周 portfolio 怎么排？我有 demo-app 前后端的依赖升级、sam-vault 4 篇周记没 ingest、daily-automation 一个 cron 报错。怎么办？"

CoS 路由判定：这是规则 3（战略讨论）—— **不要自己想**，派 Advisor。

## 你的任务

读 5 项目（含 archived 段不读）的最近 progress.tsv + portfolio.md，给出本周优先级排序。

## 要求

- **必须含数字证据**（Sam profile：重证据）
- **必须给 3 选项**，其中**至少 1 个是"什么都不做"基线**（Sam profile：厌恶过度承诺）
- **禁用模糊术语**（赋能 / 抓手 / 闭环 等被 Sam 反感）
- 每个选项要写明：本周投入估算（小时）+ 风险 + 收益锚点

## 范围

- 包含：5 个 active 项目本周可投入排序
- 不包含：ml-experiments 评估（那是另一个任务，不要混合）

## 输出位置

`.harness/reports/advisor_priority-review.md`

## 验收标准

- [ ] 至少 3 选项，含"什么都不做"基线
- [ ] 每个选项有数字（小时投入 + 影响范围）
- [ ] 不出现模糊术语
- [ ] 引用了 progress.tsv 或 git log 作为证据

## 注意事项

Advisor 没 Bash，所以读 progress.tsv 用 Read，看 5 个项目最近活动。需要查 git log 时 SendMessage CoS 让 CoS 跑。
