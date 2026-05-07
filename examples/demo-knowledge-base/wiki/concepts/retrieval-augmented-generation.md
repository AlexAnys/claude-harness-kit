---
type: concept
created: 2026-04-22
updated: 2026-05-04
sources: [foo-paper-2025, bar-blogpost-2026, baz-conference-talk]
confidence: high
---

# Retrieval-Augmented Generation (RAG)

> 跨 3 源的概念综合。每个段落标注证据来源。截至 2026-05-04 的视角。

## 定义（共识）

把外部检索系统 + 生成模型组合，使生成结果以可控的、可审计的源为依据，而非完全依赖参数化记忆。

三个源对此基本无分歧。

## 核心张力：组合 vs. 融合

这是本概念页的关键矛盾点。

| 视角 | 主张 | 来源 | 证据 |
|---|---|---|---|
| 学术（Foo） | 把检索拆成 3 步组合（retrieve >> rerank >> compose）+7.2% nDCG | [[foo-paper-2025]] | §4 实验表 |
| 工程（Baz） | 在 5M+ 文档规模下用 1 步 fused index，p99 延迟优势压倒召回增益 | [[baz-conference-talk]] | 演讲 18:00 起的 production 数据 |
| 中间（Bar） | 在中等规模（~500k 文档）下，NimbusIndex 的 IndexRouter 用 hybrid + sub-question 拼接，相当于一种"轻组合" | [[bar-blogpost-2026]] | 博客对比表 |

**未解问题**：什么 corpus 规模和 query 模式下，组合检索的复杂度是值的？三个源都没给出 sharp 边界。Foo 的 6.4 节甚至自己承认 < 100k 文档时增益消失。

## 工程现实（来自 Bar 博客）

- BarFlow 的 chain abstraction 在 multi-hop 调试时成本高（~600 LOC tracer）
- NimbusIndex 的 query engine 把每步落到 structured event log
- 这两者的差距来自接口稳定性，不是抽象本身——见 [[bar-blogpost-2026]] 的关键段落

## Production 工艺（来自 Baz 演讲）

- Reranker 在长文档（>4k tokens）失灵 → length-normalize
- 全量 reembedding 一次 $50k → LRU + 增量
- offline eval drift ≤ 4 周 → weekly shadow replay
- pipeline def 必须强类型（protobuf），import 风险高

## 出站链接

- [[foo-paper-2025]]
- [[bar-blogpost-2026]]
- [[baz-conference-talk]]
- [[tool-barflow]]
- [[tool-nimbusindex]]
- [[tool-stratus]]
- [[comparison-of-3-frameworks]]

## 待跟进

- 找一份 corpus 规模 200k–1M 的中等 benchmark，看组合 vs. 融合的 cross-over 点
- 关注 NimbusIndex 0.20 release——bar blogpost 提到 IndexRouter 在重构
