# Failures（低级学习）

> 单次故障记录。**自动累积**——Compiler/QA 发现新故障即追加。

## 格式
```markdown
## YYYY-MM-DD — 一句话症状

**症状**：（具体现象）
**根因**：（原因）
**修复**：（方案）
**触发条件**：（复现条件）
**追溯**：相关页面或 commit
**类别**：（schema / 链接 / 索引 / 隐私 / 格式 / 内容 / 其他）
```

---

## 2026-04-22 — Foo 论文 §6.4 的反直觉数据被遗漏

**症状**：第 1 轮 compile 输出的 source 摘要没提"小语料增益消失"。
**根因**：compiler 按论文 abstract + intro 提取信号，没读到 §6.4 的 footnote 实验。
**修复**：第 2 轮重读 §6 全章，把这点加为"意外发现"段第 1 句。这后来成为 [[retrieval-augmented-generation]] 概念页的关键张力点。
**触发条件**：长论文（>20 页）且关键反例藏在结果章中后段。
**追溯**：`wiki/sources/foo-paper-2025.md` 的"意外发现"段。
**类别**：内容

---

## 2026-04-29 — bar-blogpost 引用脚注 12 漏标

**症状**：第 1 轮 compile 时，未在 source 摘要中标注 bar-blogpost 引用了 [[foo-paper-2025]]。
**根因**：blog HTML 的 footnote 渲染嵌套在 `<aside>` 标签里，compiler 在 plaintext 提取时丢失。
**修复**：在 source 页"与其他源的关系"段补"引用 [[foo-paper-2025]] 作为理论支撑（脚注 12）"。
**触发条件**：raw 来源是网页剪藏（非 markdown），含非线性引用结构。
**追溯**：`wiki/sources/bar-blogpost-2026.md` lines 27-29
**类别**：链接

---

## 2026-05-05 — concept 页缺 `updated` 字段

**症状**：full lint 时 schema check 报 `wiki/concepts/retrieval-augmented-generation.md` 缺 `updated:` frontmatter 字段。
**根因**：第 2 次 ingest（bar-blogpost）和第 3 次 ingest（baz-talk）触发概念页内容更新，但 compiler 第 4 步只改了 body，没同步 frontmatter `updated` 字段。
**修复**：补 `updated: 2026-05-04`，commit `91a3bf2e`。同时 P1 pattern 候选：每次 concept body 改动后 frontmatter `updated` 必须强制刷新。
**触发条件**：concept 页被多次 ingest 触发更新，且更新发生在 body 而非元数据层。
**追溯**：`.harness/reports/lint_2026-05-05.md` 问题 2
**类别**：schema
