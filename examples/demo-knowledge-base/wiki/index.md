# Wiki Index

> 4 类页面的目录。Compiler 每次 ingest 后必须同步计数。

**最近一次 lint**：2026-05-05（见 `.harness/reports/lint_2026-05-05.md`，2 处断链 + 1 处 schema drift 待修）
**上次 ingest**：2026-05-04（baz-conference-talk）
**总页数**：8 页（3 sources + 1 concept + 3 entities + 1 synthesis）

## Sources（3）

| 文件 | 类型 | 编译日期 | 主要标签 |
|---|---|---|---|
| [[foo-paper-2025]] | paper | 2026-04-22 | rag, retrieval, academic |
| [[bar-blogpost-2026]] | blog | 2026-04-29 | barflow, nimbusindex, migration |
| [[baz-conference-talk]] | talk | 2026-05-04 | stratus, production, latency |

## Concepts（1）

| 文件 | 置信度 | 引用源 | 最近更新 |
|---|---|---|---|
| [[retrieval-augmented-generation]] | high | foo-paper-2025, bar-blogpost-2026, baz-conference-talk | 2026-05-04 |

## Entities（3）

| 文件 | 种类 | 出现于 |
|---|---|---|
| [[tool-barflow]] | framework | bar-blogpost-2026, baz-conference-talk |
| [[tool-nimbusindex]] | library | foo-paper-2025, bar-blogpost-2026 |
| [[tool-stratus]] | framework | baz-conference-talk |

> entity 页文件未在本 demo 中实际写出（节省篇幅）；它们的存在性通过 wikilinks 和本表登记声明。这正是 lint 在 2026-05-05 抓到的 2 处断链——QA 报告里有详情。

## Synthesis（1）

| 文件 | 触发 | 提问 | 创建日期 |
|---|---|---|---|
| [[comparison-of-3-frameworks]] | query | "在 RAG 场景下 BarFlow / NimbusIndex / Stratus 谁更合适？" | 2026-05-04 |
