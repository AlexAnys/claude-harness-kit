# Activity Log

> append-only。每次 ingest / lint / synthesis / refactor 都记一行。给人读的版本——机器读 `.harness/progress.tsv`。

---

2026-04-21 14:32 | bootstrap | wiki skeleton 创建（index.md 4 个空表 + log.md）| commit: f8a012c0
2026-04-22 09:15 | ingest | source: foo-paper-2025 | concepts created: [retrieval-augmented-generation] | entities: [tool-nimbusindex（占位）] | r1 PASS（QA 9/10，扣 1：entity 页未实写）
2026-04-29 11:48 | ingest | source: bar-blogpost-2026 | concepts updated: [retrieval-augmented-generation] | entities: [tool-barflow（占位）, tool-nimbusindex（占位）] | r1 PASS（QA 8/10）
2026-05-02 16:20 | query | "组合检索在小语料是否真的失效？" | 直答（无沉淀阈值未触发）| 引用 [[foo-paper-2025]] §6.4
2026-05-04 10:05 | ingest | source: baz-conference-talk | concepts updated: [retrieval-augmented-generation] | entities: [tool-stratus（占位）, tool-barflow（已存在）] | r1 PASS（QA 8/10）
2026-05-04 10:40 | synthesis | trigger: query "总结一下三框架对比" | created: comparison-of-3-frameworks | confidence: medium-high | 引用 3 源
2026-05-05 08:30 | lint | full vault scan | 8 页扫完 | 报告: .harness/reports/lint_2026-05-05.md | 发现 2 处断链（entity 页未实写但被 wikilink）+ 1 处 schema drift（concept 缺 updated 字段—已在本次合并修复） | 评分 7/10 → GAP
2026-05-05 09:15 | fix | concept retrieval-augmented-generation 补 updated 字段 | commit: 91a3bf2e | 部分关闭 lint 第 3 项
2026-05-07 (today) | spec.md 重写：当前任务为修复 entity 断链 | Coordinator 在等用户确认是否启动 ingest-only mode 还是 batch entity creation
