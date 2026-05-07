# Spec：（当前编译/lint 任务）

> Coordinator 在每次 ingest/lint 时重写本文件。

## 意图（What）
（当前任务：编译 raw/X.md 到 wiki / 跑 lint / 综合 query Y）

## 验收标准
- [ ] sources/{slug}.md 已创建，frontmatter 完整
- [ ] 至少更新 2 个 concepts/ 页面
- [ ] 至少更新 1 个 entities/ 页面
- [ ] 出站 wikilinks ≥ 2
- [ ] index.md 计数同步
- [ ] log.md 已 append

## 风险
- low：单源编译
- medium：多源综合（涉及矛盾标注）
- high：跨多个已有概念页 refactor

## 不在范围
- 修改 raw/ 内容（raw 是不可变源层）

---

## QA 7 项 lint 维度

| 维度 | 满分 | 检查 |
|---|---|---|
| 覆盖 | 1 | raw/ 中所有应编译的源都有对应 sources/ |
| 断链 | 2 | 所有 wikilinks 都指向存在的页 |
| 孤儿页 | 1 | 没有入站链接的页（除 index 外）应被标记或合并 |
| 格式 | 2 | frontmatter schema 通过；文件名规范 |
| 索引一致性 | 2 | wiki/index.md 计数与实际页数匹配 |
| 矛盾标注 | 1 | 多源矛盾点已显式标注 |
| 过时 | 1 | sources/ 摘要与 raw/ 当前版本对齐（mtime 检查） |
| **总分** | **10** | |

**Pass threshold**：8

## QA 评分锚定（few-shot）

- "新源摘要含明确的'意外发现'一节" ✓ → 给满
- "wikilinks 都点到现存页面" ✓ → 给满
- "concepts 页缺 confidence frontmatter" ✗ → 中度扣分
- "index.md 计数与实际不符" ✗ → 关键扣分

## 动态退出

- 连续 2 次 ingest PASS → 进入 lint phase
- 单次 lint 找出 ≥ 5 个问题 → 暂停 ingest，先修
- log.md 与 index.md 不同步超过 1 次 ingest → 立即修复
