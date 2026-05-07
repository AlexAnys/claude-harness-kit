---
source_files: [raw/baz-talk-transcript.md, raw/baz-talk-slides.pdf]
compiled: 2026-05-04
type: source
tags: [talk, conference, stratus, production, latency, baz-2026]
public: true
---

# Baz et al. 2026: Stratus in Production — A 9-Month Retrospective

> 虚构会议演讲。讲者：Baz, Volkov & Ferreira。会议：合成的 "RAG-Con 2026" 年会主旨演讲。

## 演讲主线

Baz 团队在金融客服领域跑了 [[tool-stratus]] 9 个月，从 prototype 到 production 8M QPD（queries per day），分享 5 条踩过的雷与 4 条获益。

## 5 条踩过的雷

1. **Reranker 在长文档上失灵**：Stratus 默认 reranker 对 > 4k tokens 的 chunk 给分系统性偏低；团队加了 length-normalize 才修。
2. **fused index vs. multi-stage**：他们最初按 [[foo-paper-2025]] 的 3 步 composition 跑，但 p99 latency 不达标。改成 fused index（一次性 BM25 + dense）后 p99 从 2.1s → 740ms。**这点与 Foo 论文的核心论点直接矛盾。**
3. **Versioning hell**：早期把 Stratus 的 pipeline def 直接 import 进 prod，每次升级触发 silent schema change。后来固化在 protobuf 接口里。
4. **Eval drift**：production 流量分布每周漂移，offline eval 的领先指标 4 周内会失真。引入 weekly shadow replay。
5. **Cost spike 来自 embedding renew**：每次模型版本切换，全量 reembedding 一次成本 ~$50k。后来加了 LRU + 增量。

## 4 条收益

1. Stratus 把 retriever interface 作为 **stable contract** 维护——这点直接呼应 [[bar-blogpost-2026]] 的"abstraction needs boundary"段落
2. Production 评估开箱即用（`stratus eval`），8 项内置指标
3. 与 [[tool-nimbusindex]] 互操作：Stratus 可以把 NimbusIndex 当 retriever 节点接入
4. Schema-first：所有 pipeline 节点的 input/output 都强类型

## Q&A 段落（关键摘录）

> 听众问："你们怎么看 Foo et al. 2025 的 composition 论文？"
> Baz：**"我们实测对不上。在小语料确实如他们 6.4 节说的失效，但在我们 5M 文档量级，fused index 的延迟优势压过组合检索的召回增益。可能 Foo 的 benchmark 设计偏向小规模。"**

详见 [[comparison-of-3-frameworks]] 的"延迟-召回权衡"段。

## 与其他源的关系

- 与 [[foo-paper-2025]] 在 composition 必要性上**矛盾**——已在 [[retrieval-augmented-generation]] 中显式标注
- 印证 [[bar-blogpost-2026]] 的 stable interface 主张
- 提供 [[tool-stratus]] 实体页的主要证据来源

## 意外发现

> 演讲 42:15 起讲者展示一个 demo：让 Stratus 的 pipeline 自描述自己（用一个内置的 inspector node 输出整个 DAG 的 JSON）。Q 备注："这是 [[tool-barflow]] 显著缺失的能力——agent harness 化的方向。"
