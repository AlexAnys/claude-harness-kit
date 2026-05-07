# Spec：Orchestrator 自身（demo-orchestrator）

> Orchestrator 的 spec 不是某个具体任务，是 CoS / Advisor / Ops 协作的元规则。
> 本 demo 在通用 spec 基础上保留 Sam 项目特定锚点。

## 意图

跨 5 项目协调：路由 Sam 的请求到合适的项目 / agent / 操作模式，维护 portfolio 视图，识别跨项目模式与漂移。

## 验收标准（每次任务）

- [ ] 意图被正确分类（A/B/C 档 / 战略 / 信息查询）
- [ ] 调度方式与档次匹配
- [ ] 文件层留痕（contracts / reports / progress.tsv）
- [ ] portfolio.md 状态同步
- [ ] 没有跨项目误改（参见 failures.md F2）

## QA 维度（每次任务，CoS 自评）

| 维度 | 满分 | 说明 |
|---|---|---|
| 意图匹配 | 3 | 做的是 Sam 要的 |
| 路由准确 | 2 | 用了正确的档次 |
| 通信留痕 | 2 | contracts/reports 完整 |
| Portfolio 同步 | 1 | 状态变化已更新 |
| 工具守规 | 2 | 三角色没越界 |
| **总分** | **10** | |

**Pass threshold**：8

## 评分锚定（来自本 demo 4 次任务）

- 2026-05-01 priority-review：Advisor 给 3 选项含"什么都不做"基线 ✓ → PASS（Sam profile 偏好命中）
- 2026-05-03 dependency-scan：Ops 跨 3 项目扫描全部读 lockfile，1 个高风险，2 个 minor ✓ → PASS
- 2026-05-05 archive-cleanup：legacy-script-runner 移到 archive 段，没 rm ✓ → PASS
- 2026-05-07 ml-experiments evaluation：Advisor 报告含数字（commit 频率 / 文件量 / 分支策略） ✓ → PASS

## 动态退出

- 连续 2 任务 PASS → portfolio 路由健康
- 连续 2 GAP/MISS → 怀疑 CoS 自己路由错了，回到与 Sam 澄清
- 连续 3 同问题 → 暂停，更新 portfolio 或刷新 patterns

## Frontier Signals（demo 截止 2026-05-07 自检）

- 路由准确率：4/4 = 100%（健康）
- B 档操作占比：1/4 = 25%（健康）
- 跨项目 Ops 失败率：0/1 = 0%（健康，但 dependency-scan 是单次样本）
- patterns.md 新增 1 条 P3（依赖升级扫描的传递依赖一致性）
