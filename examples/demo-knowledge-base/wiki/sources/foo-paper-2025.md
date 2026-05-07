---
source_files: [raw/foo-paper-2025.pdf, raw/foo-paper-2025-notes.md]
compiled: 2026-04-22
type: source
tags: [paper, rag, retrieval, academic, foo-2025]
public: true
---

# Foo et al. 2025: Compositional Retrieval Patterns

> 虚构论文摘要。原文是 Q 在 arXiv 上看到的（合成场景）。

## 核心论点

Foo, Mendoza & Iqbal (2025) 提出 RAG 系统中的"组合检索（compositional retrieval）"：把单次检索拆成 3 步——粗筛、精排、上下文整合——并证明在 BEIR 子集上比 single-shot 检索的 nDCG@10 平均提升 7.2%。

## 主要贡献

1. **Composition Operator**：把检索器视为可组合的 algebraic operator，支持 `retrieve >> rerank >> compose` 链式表达
2. **Hybrid Cost Model**：在召回质量与端到端延迟之间提供 Pareto frontier 工具
3. **Open benchmark**：发布 *CompRAG-Bench*（虚构基准），含 12 个领域 × 4 种检索难度

## 与其他源的关系

- 与 [[bar-blogpost-2026]] 的迁移结论吻合：Foo 的"compose"步骤正是 BarFlow→NimbusIndex 切换中**消失**的环节，博客把它列为问题 3 之首
- 与 [[baz-conference-talk]] 的 production 经验**矛盾**：Foo 主张在线分 3 步，Stratus 团队在 talk 里展示他们用 1 步 fused index 跑生产，p99 延迟反而更低

## 意外发现

> 原文第 6.4 节实测：当 corpus 规模 < 100k 文档时，组合检索的 nDCG 增益**消失**（甚至下降 1.1%）。Foo 把这归因于 reranker 在小语料上过拟合 ground-truth distribution，但没给出修复方案。这与 [[tool-nimbusindex]] 的 default config 有冲突——NimbusIndex 推荐对所有规模都启用 rerank。

详见 [[retrieval-augmented-generation]] 的"组合 vs. 融合"段落。

## 引用链

- 引用 Karpathy 2024 的 "Software 3.0" 综述（虚构编号）
- 被 [[bar-blogpost-2026]] 在脚注 12 引用
- 被 [[baz-conference-talk]] 的 Q&A 段落点名（讲者表示"实测对不上"）
