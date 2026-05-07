# Patterns（高级学习）

> 跨 ingest 任务可迁移的模式。**人工总结**。

## 格式
```markdown
## P{N}：（标题）

**观察**：跨多次 ingest 的现象
**模式**：抽象规律
**应对**：编译/QA 流程的调整
**反馈到 prompt**：（哪个 agent + 什么修改）
**applied_to_prompt**: YYYY-MM-DD
```

---

## P1：单源 entity 静默累积成 debt

**观察**：在 2026-04-22 / 04-29 / 05-04 三次 ingest 中，compiler 都按"单源证据不足"原则把 tool entity 页保留为 index.md 行，未实写文件。lint 在 2026-05-05 才发现 3 个 entity 都已达到"≥ 2 源"的回填条件，累积 7 天未处理。

**模式**：每次 ingest 都做"局部最优"决策（单源不创 entity 是合理的），但整体决策依赖跨 ingest 状态（这个 entity 是不是已经被多个源提到了），compiler 没有这个跨 ingest 视野。

**应对**：在 compiler 的第 5 步（更新实体页）加一个反向检查——"我这次没创的 entity，在 wiki/index.md 的 Entities 表里是否已经登记？如果是，它累计被多少 source 引用？≥ 2 立即创建"。

**反馈到 prompt**：compiler.md 第 5 步加 30 字 checklist：
> 检查 stub：if entity in index.md 且 sum(出现 source) ≥ 2 → 立即写 entity 页，不再 stub

**applied_to_prompt**: 2026-05-07（草拟，等用户决策）

---

## P2：矛盾点在 concept 页比在 source 页更值钱

**观察**：foo-paper 与 baz-talk 在"组合 vs. 融合"上的矛盾点，在两份 source 摘要里各自只是"意外发现"段的一句话。但在 concept 页 [[retrieval-augmented-generation]] 里把它们并列、加规模约束、加 Pareto frontier 视角后，变成 Q 在 query 沉淀时的核心论据。

**模式**：source 页是"忠实摘要"，concept 页是"跨源辨析"。矛盾点的真正价值在跨源段落出现时才浮现。

**应对**：QA 维度 6（矛盾标注）从"是否存在"升级为"是否在 concept 页中显式呈现，而非仅在 source 页脚注一句"。

**反馈到 prompt**：qa.md 维度 6 锚定例：
> "矛盾点仅在 source 页提及" → 0.5 分
> "矛盾点在 concept 页有独立段落 + 出现源指向" → 1 分（满）

**applied_to_prompt**: 待评估（需要至少 2 次新 ingest 验证规则不过严）
