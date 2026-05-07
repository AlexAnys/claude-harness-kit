# Template: software-dev

> Coordinator → Builder → QA。最常用的 Harness 模式，适合 app / library / CLI / feature delivery。

## 何时用

- 你的项目主要做"写代码 → 跑测试 → 部署"
- 单 unit 通常需要 1-3 轮迭代才能 PASS
- 你希望 QA 实际跑产品（不只读 diff）

## 三角色

| 角色 | 工作 | 文件 |
|---|---|---|
| Coordinator | 澄清意图、写 spec、调度、裁决 | `.claude/agents/coordinator.md` |
| Builder | 实现代码、写 build report | `.claude/agents/builder.md` |
| QA | 实际跑产品、按维度评分、写 QA report | `.claude/agents/qa.md` |

## 文件结构

```
your-project/
├── CLAUDE.md                          # 你的项目规则（不动）
├── （你已有的所有代码 / 配置）
├── .claude/
│   ├── settings.json                  # agent: coordinator + hooks
│   ├── agents/
│   │   ├── coordinator.md
│   │   ├── builder.md
│   │   └── qa.md
│   └── hooks/
│       ├── session-start.sh
│       └── stop-qa-gate.sh
└── .harness/
    ├── spec.md                        # 当前任务（Coordinator 写）
    ├── progress.tsv                   # 进度时间序列
    ├── test.md                        # Harness 自检清单
    ├── contracts/                     # （可选）跨 unit 时使用
    ├── reports/                       # build / qa 报告
    └── experience/
        ├── patterns.md                # 高级模式
        └── failures.md                # 故障归因
```

## 5 步上手

1. 在你的项目目录跑 `bash <kit>/scripts/init-harness.sh software-dev .`
2. 编辑 `.harness/spec.md` 写第一个 unit
3. `claude` 启动，自动进 Coordinator
4. 第一次先跑 `.harness/test.md` 验证 Harness 配置正确
5. 与 Coordinator 对话，开始 Coordinator → Builder → QA 循环

## 适配你的项目

### 调整 QA 维度

QA 的评分维度从 `.harness/spec.md` 提取。spec.md 顶部加一节：

```markdown
## QA 评分维度（项目通用）
- 代码质量（CLAUDE.md 约束）：2 分
- 测试覆盖：2 分
- 文档同步：1 分
- 无 console error：1 分
- spec 验收标准：4 分（由当前 unit spec 定义）
```

### 调整 Stop hook

`.claude/hooks/stop-qa-gate.sh` 默认按 agent 角色检查 git diff。如果你不想这么严格，换成 `stop-diff-check.sh`（只做 diff 摘要，不阻断）。

### 增加 Builder 限制

如果 Builder 频繁动你不希望它动的目录（如 `migrations/`），在 `.claude/settings.json` 加 `permissions.deny`：

```json
"permissions": {
  "deny": ["Edit(migrations/**)"]
}
```

## 与其他模式协作

- 项目内某个**重复任务**抽到 `automation-task/` 模板做定时
- 5+ 项目时在最外层加 `orchestrator/` 模板做 portfolio 视图
- experience/patterns.md 跨多个 software-dev 项目共享时，抽到 `~/dev/.shared-harness-experience/`

## 常见调整

### 拆出独立 Planner

planning 复杂时（详见 `docs/02-coordinator-vs-planner.md`），把 `reference/agents/planner.md.template` 拷到 `.claude/agents/planner.md`，调整 coordinator.md 让它先 spawn Planner。

### 用 Sonnet 替代 Opus

Pro 订阅或预算考虑：把所有 agent 的 frontmatter `model: opus[1m]` 改成 `model: sonnet[1m]`。

## 反馈与改进

发现这个模板的具体改进建议时，提 issue 用 `harness-pattern-share` 模板。
