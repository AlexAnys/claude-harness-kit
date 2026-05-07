# demo-knowledge-base — 合成示例：开源 LLM 工具研究 vault

> **完全虚构。** 所有论文、博客、人物、项目名都是化名。本 demo 演示 `templates/knowledge-wiki` 模式的真实运行轨迹。

## 故事

虚构研究员 "Q" 在 2026 年 4 月启动一个个人 vault，跟踪三个开源 LLM 工具的演化：

| 化名（本 demo 使用） | 真实生态位（仅作为定位参考，**不映射到任何真实项目**） |
|---|---|
| **BarFlow** | agent orchestration framework |
| **NimbusIndex** | RAG-focused indexing library |
| **Stratus** | production-oriented RAG/QA pipelines |

Q 在 7 天里 ingest 了 3 份源（一篇论文 + 一篇博客复盘 + 一份会议演讲），在 2026-05-05 跑了一次 lint，发现 2 处断链 + 1 处 frontmatter schema 偏移。这个目录就是 lint 之后、修复之前的快照。

## 它演示了什么

- **三角色协作**：Coordinator 路由 ingest / lint / query；Compiler 走完整 8 步编译流程；QA 跑 7 项 lint 但**不修**问题。
- **append-only 时间线**：`log.md` 与 `.harness/progress.tsv` 互为映射——一个面向人，一个面向机器。
- **wiki 4 层结构**：sources（一源一页）/ concepts（跨源综合）/ entities（人物工具项目）/ synthesis（query 沉淀）。
- **实验层反馈环**：`.harness/experience/patterns.md` 沉淀了 2 条跨 ingest 模式；`failures.md` 累积了 3 次单点故障的根因。
- **frontmatter 严格化**：所有 wiki 页都跑 schema check。`.harness/reports/lint_2026-05-05.md` 报告了 1 个 schema drift。

## 如何用它学习 knowledge-wiki 模式

### 路径 1：从 wiki/ 进入

```
wiki/index.md           ← 4 个表的入口
  ├── sources/          ← 三份合成源摘要
  ├── concepts/         ← 1 个 concept 页（RAG）
  ├── entities/         ← 3 个工具实体页（在 index.md 里登记）
  └── synthesis/        ← 1 份 query 驱动的对比综合
```

读 `concepts/retrieval-augmented-generation.md`，看它怎么从 3 个 source 把视角合并成一个连贯叙述。

### 路径 2：从 .harness/ 进入

```
.harness/
├── spec.md             ← 当前任务（lint 修复）
├── progress.tsv        ← 12 行真实进度
├── reports/
│   ├── compile_foo-paper_r1.md   ← Compiler 报告
│   └── lint_2026-05-05.md        ← QA lint 报告
└── experience/
    ├── patterns.md     ← 2 条提炼的 pattern
    └── failures.md     ← 3 条历史故障
```

读 `lint_2026-05-05.md` → 找到它指出的问题 → 在 wiki 里**亲自找到**对应位置（这是真实的、未修的 lint debt）。

### 路径 3：从 log.md 进入

`log.md` 是人类可读的活动流。从顶向下读，看 5 次 ingest + 1 次 lint 的因果链。

## 与真实使用的差异

| 真实 vault | 本 demo |
|---|---|
| `raw/` 目录有原始日记/剪藏 | 省略——只展示编译产物 |
| `wiki-public/` 导出过的脱敏版 | 省略 |
| `scripts/export-public.sh` | 省略 |
| 几十到几百个 sources 页 | 仅 3 个，足以展示模式 |

如果你想要完整可运行的 vault 骨架，用 `bash scripts/init-harness.sh knowledge-wiki ./your-vault`。本 demo 是阅读材料，不是脚手架。

## 不要这样用

- 不要把这里的虚构论文当真——`foo-paper-2025` 不存在。
- 不要 fork 这个 demo 当作你 vault 的起点（用 init 脚本，不要复制 demo）。
- 不要把这里的 progress.tsv 当成性能基准——时间戳是为故事可信而编的。
