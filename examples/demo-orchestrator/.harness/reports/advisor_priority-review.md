# Advisor Report：本周 portfolio 优先级（2026-05-01）

## 任务（来自 contract）

读 5 项目 progress.tsv + portfolio，给本周优先级 3 选项含"什么都不做"基线。引证据，不空话。

## 工具守规说明

我（Advisor）**没有 Bash**——这次所有"看项目状态"的动作都用 Read 读 portfolio.md 和 5 个项目的 `.harness/progress.tsv`（路径在 portfolio 里登记）。需要看 git log 时我 SendMessage CoS，让 CoS 用 Bash 跑后把结果回贴。本任务里 CoS 跑了 3 次 git log（demo-app-frontend / demo-app-backend / daily-automation），结果在下方"证据"段。

## 证据

| 项目 | 最近 7 天 commit 数 | 最近 7 天 progress.tsv 行数 | 关键事件 |
|---|---|---|---|
| demo-app-frontend | 4 | 8 | react-router 6.22 → 6.24 PR 准备中 |
| demo-app-backend | 6 | 11 | fastapi 0.114 → 0.115 PR 已 review，待合 |
| sam-vault | 0（vault 是 manual ingest） | 0（4 篇待 ingest） | 4 篇周记积压 |
| daily-automation | 2 | 5 | cron 报错：周二的 npm-audit 任务 502 |
| ml-experiments | 1 | n/a（pre-harness） | 不在本次范围 |

## 三选项

### 选项 A：聚焦 demo-app-backend fastapi 升级（推荐）

**投入**：本周 4-6 小时（含 QA）。
**理由**：fastapi 0.115 已经被 review 过，离合并最近；阻塞 demo-app-frontend 的 typed-fetch 调整。
**风险**：低。lockfile 已锁定，QA 已 PASS。
**收益锚点**：合并后解锁 frontend 4 处 type 调整，本周内可同步上 frontend PR。

### 选项 B：跨项目轻量依赖扫描 + 修一个 cron

**投入**：本周 3-4 小时。
**理由**：daily-automation 的 cron 报错是已知 npm-audit 502，可能跨项目有同类传递依赖问题。先扫一遍找高风险，再决定是否升。
**风险**：中。扫描本身只读无风险；但发现高风险后可能被吸进去做大升级。约束：本周只扫不升。
**收益锚点**：本周末产出 1 份 dependency-scan 报告 + cron 修好。

### 选项 C：什么都不做（基线）

**投入**：0。
**理由**：5 项目全部 active，没有任何阻塞用户的事。fastapi 升级即使不做也能跑。vault 4 篇积压不构成数据丢失。
**风险**：sam-vault 写作流可能再次 idle 化；fastapi 0.114 暴露面继续 1 周，但无 CVE。
**收益锚点**：把这周还给 Sam 做主营产品功能。

## 推荐

**选项 A**。理由：阻塞链最短（backend 不合 → frontend 卡 4 处），且 Sam profile 偏好"先解阻塞"。如果 Sam 周一就想顺便扫一下依赖，叠加选项 B 的扫描部分（不含升级）。

## 自检

- [x] 3 选项含"什么都不做"基线
- [x] 每选项有数字（投入小时、风险、commit 数）
- [x] 没用模糊术语（手动检查："赋能/抓手/闭环/生态"全无）
- [x] 引用了 progress.tsv 与 git log 数字

## 待 CoS 拍板

- 选 A 还是 A+B？
- 如果 A+B，依赖扫描要不要把 sam-vault 也加进去（即使它没 lockfile）？
