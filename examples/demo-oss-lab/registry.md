# Registry — 已研究工具

> Single source of truth。任何状态变更必须同步 `progress.tsv`。

## 状态定义

- **scouting**：在 intake 列了，还没立项
- **trialing**：plan 已写，setup 进行中
- **active**：评分 ≥ 60/80，进入推荐池
- **archived**：评分 < 60，或上游不再维护，或被同类替代
- **blocked**：环境差异 / 上游 bug，等条件成熟再回归

## 工具表

| 工具 | 类型 | 上游版本 | 评分 | 状态 | Owner | 决策日期 | 卸载验证 |
|---|---|---|---|---|---|---|---|
| FooSearch | 搜索引擎 | v0.14.2 | 67/80 | active | Coordinator | 2026-05-06 | passed |
| BarCLI | CLI 框架 | 1.3.0-rc.4 | 61/80 | active（关注） | Coordinator | 2026-05-05 | passed |
| BazVault | 密钥管理 | v2.1.0 | 38/80 | archived | Coordinator | 2026-05-05 | passed |
| (上周) GlimmerFmt | 配置格式化 | v0.4.1 | 71/80 | active | Coordinator | 2026-04-29 | passed |
| (上周) NovaQueue | 队列服务 | v1.0.0 | 52/80 | blocked | Coordinator | 2026-04-28 | passed |
| (上周) PineLog | 日志聚合 | v3.7.0 | 78/80 | active | Coordinator | 2026-04-27 | passed |

## 候选池（待 plan）

见 `intake/`。当前队列：

- `2026-05-foo-search-candidate.md` → 已转 trialing → active

## 归档原因速查

| 工具 | 归档原因 |
|---|---|
| BazVault | Cost 维度过低（每月预估 $40 license fee 才能商用），Upstream 维度 1/10（仓库 6 个月无 commit） |
| NovaQueue | 上游有未修的 race condition（issue #412），等 fix 后回归（blocked） |

## 历史汇总

- 2026-04 至今扫描：12 个候选 → 6 个进入 trialing → 4 个 active / 1 archived / 1 blocked
- active 池总数：4
- 接纳率（最近 10 项）：60%（目标 ≥ 50%，健康）
