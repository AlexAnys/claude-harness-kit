# Spec：（pipeline 定义）

## Pipeline 类型
（issue triage / support response / data ops / 其他）

## 处理范围
（每项是什么、典型 input、典型 output）

## Pipeline 步骤
1. intake：读单项（issue body / ticket text / event payload）
2. classify：在 patterns.md 找匹配
3. execute：按 pattern 执行 / first-encounter 自由处理
4. verify：自检
5. record：写 runs/{item_id}_r{N}.md + 追加 progress.tsv

## 验收标准（每项）
- [ ] 处理符合 pattern 或被标 first-encounter
- [ ] 验证 checklist 全过
- [ ] runs/ 文件完整（输入 / 决策 / 操作 / 验证）
- [ ] 必要的外部副作用已确认（API call / file write）

---

## Frontier Signals

| 信号 | 健康基线 | 退化阈值 | 行动 |
|---|---|---|---|
| 接纳率 | 85% | <60% 持续 5 项 | Monitor 立即告警 |
| 平均轮数 | 1.5 | >3 持续 5 项 | 重审 patterns |
| 同问题复发率 | <10% | >30% | 提议新 pattern |
| First-encounter 占比 | <20% | >40% | patterns 没跟上变化 |

## QA 维度（每项 0-10）

| 维度 | 满分 | 说明 |
|---|---|---|
| 完整度 | 3 | 所有步骤跑完 |
| 输出质量 | 3 | 符合领域规则 |
| 颗粒度 | 2 | 没省步骤 |
| 文档同步 | 1 | runs/ 写完整 |
| 副作用确认 | 1 | 外部操作可追溯 |
| **总分** | **10** | |

**Pass threshold**：8

## 评分锚定（few-shot）

- "ticket 已正确分到 P3 pattern，符合所有验证项" ✓ → 满分
- "标 first-encounter 但 runs 详细记了决策路径" ✓ → 满分
- "Executor 跳过 verify 步骤" ✗ → 关键扣分（颗粒度警察介入）

## 动态退出

- 连续 2 项 PASS → 继续 pipeline
- 连续 3 项同问题 fail → 暂停，让 Coordinator 重写 spec 或更新 patterns
- frontier 退化 → 全停，等人工
