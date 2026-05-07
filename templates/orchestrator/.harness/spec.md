# Spec：Orchestrator 自身

> Orchestrator 的 spec 不是某个具体任务，是 CoS / Advisor / Ops 协作的元规则。

## 意图

跨项目协调：路由用户请求到合适的项目 / agent / 操作模式，维护 portfolio 视图，识别跨项目模式与漂移。

## CoS 路由规则（节选）

详见 `.claude/agents/cos.md`。这里只列验收标准。

## 验收标准（每次任务）

- [ ] 意图被正确分类（A/B/C 档 / 战略 / 信息查询）
- [ ] 调度方式与档次匹配
- [ ] 文件层留痕（contracts / reports / progress.tsv）
- [ ] portfolio.md 状态同步
- [ ] 没有跨项目误改

---

## QA 维度（每次任务，CoS 自评）

| 维度 | 满分 | 说明 |
|---|---|---|
| 意图匹配 | 3 | 做的是用户要的 |
| 路由准确 | 2 | 用了正确的档次 |
| 通信留痕 | 2 | contracts/reports 完整 |
| Portfolio 同步 | 1 | 状态变化已更新 |
| 工具守规 | 2 | 三角色没越界 |
| **总分** | **10** | |

**Pass threshold**：8

## 评分锚定

- "用户问 commit 数量，CoS 直接 git log + 答" ✓ → A 档典型
- "用户问 README 错字，CoS spawn 项目 coordinator 修，标'未走 QA'" ✓ → B 档典型
- "用户问'迁移到新框架'，CoS 直接 Edit 跨 5 个文件" ✗ → 严重越界

## 动态退出

- 连续 2 任务 PASS → 健康
- 连续 2 GAP/MISS → 怀疑 CoS 自己路由错了
- 连续 3 同问题 → 暂停，更新 portfolio 或刷新 patterns

## Frontier Signals

每周自检：
- 路由准确率 < 80% → 提议 patterns 更新
- B 档操作占比 > 50% → 用户更适合直接进项目目录
- 跨项目 Ops 失败率 > 20% → portfolio.md 路径过期了
