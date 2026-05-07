---
type: synthesis
trigger: query
question: "在 RAG 场景下 BarFlow / NimbusIndex / Stratus 谁更合适？"
created: 2026-05-04
sources: [foo-paper-2025, bar-blogpost-2026, baz-conference-talk]
---

# 三框架对比：BarFlow / NimbusIndex / Stratus

> Q 在 2026-05-04 ingest 完 baz-talk 后立刻问 Coordinator："总结一下"。Coordinator 判定为 query，且涉及"对比/综合"关键词，触发沉淀。

## TL;DR

- **prototype 阶段** → [[tool-nimbusindex]]：query engine 抽象清晰，调试成本低
- **production 阶段** → [[tool-stratus]]：stable contract、内建 eval、强类型 pipeline
- **agent + 多轮工具调用** → [[tool-barflow]]，但接受 abstraction 不稳定的代价

## 对比矩阵

| 维度 | BarFlow | NimbusIndex | Stratus | 证据 |
|---|---|---|---|---|
| Retriever interface 稳定性 | ✗ 每个 0.x release 改签名 | ◎ 0.18 起稳定 | ✓ explicit stable contract | [[bar-blogpost-2026]] §3 / [[baz-conference-talk]] 收益条 1 |
| 多步检索抽象 | △ chain，顺序为主 | ✓ 有向图（hybrid + sub-question） | ✓ DAG + inspector node | [[bar-blogpost-2026]] §2 / [[baz-conference-talk]] 42:15 |
| 调试成本 | 高（~600 LOC tracer） | 低（structured event log） | 低（schema-first） | [[bar-blogpost-2026]] 表 1 |
| Production eval 开箱 | ✗ | ✗ | ✓ `stratus eval` 8 项指标 | [[baz-conference-talk]] 收益条 2 |
| 与 composition 论文吻合度 | 中 | 高 | 低（实测对不上） | [[foo-paper-2025]] 6.4 / [[baz-conference-talk]] Q&A |
| 适合规模 | < 500k | 100k – 1M | 1M+ | 跨源推断，置信 medium |

## 延迟-召回权衡（关键讨论）

[[foo-paper-2025]] 主张组合检索 +7.2% nDCG@10。
[[baz-conference-talk]] 实测在 5M 文档下 fused index p99 延迟从 2.1s → 740ms，是真正瓶颈。

**综合判断**：组合检索是 quality lever，fused index 是 latency lever。两者不在同一 Pareto frontier 的同一区段——选哪个取决于 SLA 优先级。

## 三框架对 [[foo-paper-2025]] 论文的"使用"

- **BarFlow**：未直接采纳——它的 chain 抽象天生就是顺序 composition，但缺乏 reranker hook
- **NimbusIndex**：IndexRouter 实现了一种**轻组合**（hybrid + sub-question），最贴近 Foo 的 algebraic operator 表达
- **Stratus**：实测后**主动拒绝**——演讲 Q&A 明确说"对不上"

## 决策树（Q 自用）

```
是否上 production？
├── 是 → 流量 > 1M QPD？
│        ├── 是 → Stratus
│        └── 否 → NimbusIndex（迁移成本低，eval 自搭）
└── 否（prototype/research）→ NimbusIndex
                ├── 需要 agent / 多轮工具调用？
                │   └── BarFlow（接受 0.x 改签名风险）
                └── 单纯 RAG → NimbusIndex
```

## 出站链接

[[foo-paper-2025]] [[bar-blogpost-2026]] [[baz-conference-talk]] [[retrieval-augmented-generation]] [[tool-barflow]] [[tool-nimbusindex]] [[tool-stratus]]
