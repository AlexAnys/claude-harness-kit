# Template: knowledge-wiki

> Coordinator → Compiler → QA。适合个人知识库 / 笔记 / Obsidian vault / 研究档案。

## 何时用

- 你有大量 raw 输入（日记、剪藏、笔记导出、网页快照）需要编译成结构化 wiki
- 同一信息会被多次引用，需要跨源综合
- 你希望 query 的高价值答案沉淀成永久制品（不只是聊天回复）

## 三角色

| 角色 | 工作 | 文件 |
|---|---|---|
| Coordinator | 意图分类（Ingest / Query / Lint）、路由、Query 直处理 | `.claude/agents/coordinator.md` |
| Compiler | 读 raw → 8 步编译（提取/创建/链接/索引/log） | `.claude/agents/compiler.md` |
| QA | 7 项 lint：覆盖/断链/孤儿/格式/索引/矛盾/过时 | `.claude/agents/qa.md` |

## 项目结构（示意）

```
your-vault/
├── CLAUDE.md                          # 你的项目规则（schema 定义、隐私规则）
├── raw/                               # 不可变源层（你的输入）
│   ├── journals/
│   ├── webclips/
│   └── assets/
├── wiki/                              # 编译产物层（4 类页面）
│   ├── index.md                       # 内容目录
│   ├── sources/                       # 一源一页
│   ├── concepts/                      # 跨源综合
│   ├── entities/                      # 人物/工具/项目
│   └── synthesis/                     # query 驱动沉淀
├── log.md                             # append-only 时间线
├── wiki-public/                       # 导出版（隐私过滤后）
├── scripts/
│   └── export-public.sh
├── .claude/
│   ├── settings.json
│   ├── agents/
│   │   ├── coordinator.md
│   │   ├── compiler.md
│   │   └── qa.md
│   └── hooks/
└── .harness/
    ├── spec.md                        # 编译/lint 任务定义
    ├── test.md
    ├── progress.tsv
    ├── reports/
    └── experience/
```

## 5 步上手

1. `bash <kit>/scripts/init-harness.sh knowledge-wiki ./your-vault`
2. 在 vault 根创建 `raw/` 目录，放第一批源
3. 在 `wiki/index.md` 创建初始空骨架（4 个表头）
4. 编辑 `CLAUDE.md` 定义 schema、隐私规则
5. `claude` 启动 → "请编译 raw/foo.md"

## Frontmatter Schema

详见 `docs/02-coordinator-vs-planner.md`（不是这里——我应该说见 `reference/agents/compiler.md.template`）。

简版：

```yaml
# sources/
source_files: [raw/foo.md]
compiled: 2026-05-07
type: source

# concepts/
type: concept
sources: [src1, src2]
confidence: high|medium|low

# synthesis/
type: synthesis
trigger: query|lint|manual
question: "..."
```

## 隐私分层

源文件 frontmatter `public: false` → 整页排除导出
段落级隐私 → `<!-- PRIVATE -->...<!-- /PRIVATE -->`
替换规则 → 在 `scripts/export-public.sh` 维护

## 与其他模式协作

- **research workflow**：raw 来自 web scraping → 用 `automation-task` 模板做定时抓取，落到 `raw/`
- **多 vault**：跨 5+ vault 用 `orchestrator` 模板做总览
- **batch ingest**：用 `meta-harness` 模式生成多个领域专用的 compiler agent

## 适配技巧

### 调整 QA 维度
默认 7 项 lint 在 `.harness/spec.md` 里。如果你的 vault 有领域特定要求（学术引用格式、医学术语审查），加到维度里。

### 调整 Compiler 提取规则
不同领域的"信号"不同。修改 `.claude/agents/compiler.md` 的"提取信号"段，加领域特定的关键词列表。

### Query 沉淀阈值
Coordinator 默认对所有 query 都尝试沉淀。如果 vault 大到 query 太频繁，改 `.claude/agents/coordinator.md` 加阈值（例：query 含 "对比 / 综合 / 矛盾" 时沉淀；其他直答）。
