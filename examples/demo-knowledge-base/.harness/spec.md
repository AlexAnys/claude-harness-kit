# Spec：修复 lint 2026-05-05 报告中的 entity 断链

> Coordinator 在 2026-05-05 lint 之后重写。当前快照：等待用户确认执行模式。

## 意图（What）

修复 `.harness/reports/lint_2026-05-05.md` 指出的 2 处 entity 断链：
1. `wiki/concepts/retrieval-augmented-generation.md` 与 `wiki/synthesis/comparison-of-3-frameworks.md` 中的 `[[tool-barflow]]` / `[[tool-nimbusindex]]` / `[[tool-stratus]]` 三处 wikilink 没有实际的 entity 页对应。
2. `wiki/index.md` 的 Entities 表登记了 3 行，但 `wiki/entities/` 目录下没有对应文件。

## 验收标准

- [ ] `wiki/entities/tool-barflow.md` 创建，frontmatter 完整（type: entity 必填）
- [ ] `wiki/entities/tool-nimbusindex.md` 创建
- [ ] `wiki/entities/tool-stratus.md` 创建
- [ ] 每个 entity 页至少 2 个出站 wikilinks（指向 sources/ 与 concepts/）
- [ ] 每个 entity 页至少 1 个入站链接验证（grep wikilink target 必须命中至少 1 处）
- [ ] `wiki/index.md` 的 Entities 表行数与 `ls wiki/entities/*.md | wc -l` 一致
- [ ] `log.md` append 一行 fix 记录
- [ ] `.harness/progress.tsv` append 对应 PASS 行

## 风险

- **medium**：跨多个已有概念页 refactor。entity 页内容必须从 3 份 sources 综合，引入新内容；与 [[retrieval-augmented-generation]] 已有结论不能矛盾。

## 不在范围

- 不修改 raw/ 内容（raw 是不可变源层，本 demo 中 raw/ 也未实际具化）
- 不重新 ingest 已编译过的 sources
- 不在本次任务中跑 query 沉淀

---

## QA 7 项 lint 维度（继承自模板）

| 维度 | 满分 | 检查 |
|---|---|---|
| 覆盖 | 1 | raw/ 中所有应编译的源都有对应 sources/（本次 N/A） |
| 断链 | 2 | 所有 wikilinks 都指向存在的页 |
| 孤儿页 | 1 | 没有入站链接的页（除 index 外）应被标记或合并 |
| 格式 | 2 | frontmatter schema 通过；文件名规范 |
| 索引一致性 | 2 | wiki/index.md 计数与实际页数匹配 |
| 矛盾标注 | 1 | 多源矛盾点已显式标注 |
| 过时 | 1 | sources/ 摘要与 raw/ 当前版本对齐 |
| **总分** | **10** | |

**Pass threshold**：8

## QA 评分锚定（few-shot）

- "新源摘要含明确的'意外发现'一节" ✓ → 给满（已在 3 个 source 页验证）
- "wikilinks 都点到现存页面" ✗ → 关键扣分（这正是当前任务要修的）
- "entity 页 frontmatter 缺 type 字段" ✗ → 中度扣分
- "index.md 的 Entities 计数与实际不符" ✗ → 关键扣分

## 动态退出

- 3 个 entity 页全部创建 + lint 复跑 PASS → 完成
- 单个 entity 页 lint 失败 → SendMessage 给 Compiler 指明，不上升给 Coordinator
- 用户在执行中改了 spec（例：要求 entity 页加更多字段）→ Coordinator 重新澄清
