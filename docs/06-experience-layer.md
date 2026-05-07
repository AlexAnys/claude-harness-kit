# Experience Layer：跨任务沉淀学习

## 一句话

`experience/` 目录是 Harness 与一次性 prompt 的本质区别。它让今天踩的坑下周不会再踩。

## 两个层级

### 低级（自动累积）：failures.md

记录"Issue X 是怎么修的"。每次失败由 Generator 或 Evaluator 追加一行。

格式：

```markdown
## 2026-04-28 — better-sqlite3 在 Node 25 上编译失败

**症状**：`pnpm install` 报 `node-gyp` 错误，找不到 Python 3.13 头文件。

**根因**：better-sqlite3 v11.0 还不支持 Node 25 的 ABI 变化。

**修复**：改用 `node:sqlite`（Node 22+ 内置）。

**触发条件**：Node ≥ 25 + better-sqlite3 < 11.5.0

**追溯**：projects/gbrain/setup-log.md L42-58

**类别**：版本冲突
```

特点：
- 直接复用快（下次遇到一样症状秒解）
- 易脆化（Node 25.1 也许就修了，导致 failure 记录过期）

### 高级（人工总结）：patterns.md

记录"这一类问题通常意味着 Y"。需要人主动从多个 failures 提炼。

格式：

```markdown
## P3：原生模块在 Node major 版本切换后频繁失败

**观察**：
- 2026-04-28：better-sqlite3 失败（见 failures.md L42）
- 2026-05-15：sharp 失败（见 failures.md L78）
- 2026-06-02：bcrypt 失败（见 failures.md L120）

**模式**：每次 Node major 版本升级，原生 C++ 模块都会有 1-3 个月的滞后。

**应对**：
1. 项目初始化时优先选纯 JS 替代品（node:sqlite, jimp, bcryptjs）
2. 必须用原生模块时锁 Node 版本到 LTS 而不是 latest
3. CI 矩阵要测多个 Node 版本提早发现

**反馈到 prompt**：在 Builder agent 的"启动时"步骤加一条"检查 package.json 的原生模块清单是否兼容当前 Node major"。
```

特点：
- 慢（需要积累多个 failure 才能识别 pattern）
- 可迁移（应用到没遇到过的具体技术栈）
- 需要人工提炼（LLM 自己提的 pattern 经常是过拟合）

## 反馈环：从 experience 到 prompt

experience/ 不应该只是档案。每月一次（或每 50 个 failures 一次）做以下事：

1. 读 patterns.md
2. 找出对当前 prompt 还没体现的 pattern
3. 在对应 agent 的 system prompt 里加一句话
4. 在 patterns.md 里标 `applied_to_prompt: 2026-05-07`

例：把 P3 反馈到 builder.md 的 "## 启动时" 增加一行：
> "如果项目用了原生 C++ 模块（better-sqlite3、sharp、bcrypt），先确认 Node 主版本与模块兼容矩阵。"

这样 Builder 下次启动就会自动检查，不需要 user 提醒。

## Frontier Signals

experience layer 的副产品：通过 progress.tsv 的统计信号监控 Harness 健康。

| 信号 | 含义 | 健康基线 | 退化阈值 |
|---|---|---|---|
| 首轮 PASS 率 | spec 写得好不好 | 60% | < 30% 持续 5 unit |
| 平均迭代轮数 | Builder/QA 反馈环效率 | 1.5 | > 3 持续 5 unit |
| 同问题复发率 | experience 是否在反馈到 prompt | < 10% | > 30% |
| Coordinator 介入率 | 自主性 | 20% | > 50% |

任意指标退化时自动暂停 + 告警，防止坏 pattern 静默污染整个管道。

实现：写一个 `verify-harness.sh` 跑 progress.tsv 统计，超过阈值就在 SessionStart hook 里显示 ⚠️。

## experience 不该写什么

❌ 一次性的代码细节："line 42 改成 X 就好了"——属于 commit message 与 git history
❌ 项目特定的架构决策："我们用 Postgres 不用 MongoDB"——属于 ADR / docs/
❌ 用户偏好："用户喜欢简洁回复"——属于全局 memory 或 CLAUDE.md
❌ 临时调试记录："试了 A 不行，又试了 B 也不行"——属于 reports/ 而不是 experience

experience 只记**跨项目跨时间可复用的东西**。

## 跨项目共享 experience

如果你有多个项目，可以把 patterns.md 抽出来共享：

```
~/dev/.shared-harness-experience/
├── patterns.md      # 跨项目通用模式
└── failures.md      # 跨项目通用故障

~/dev/project-a/.harness/experience/
├── patterns.md      # 项目特定模式
└── failures.md      # 项目特定故障
```

agent 启动时读两层：通用层 + 项目层。通用层模式优先级更高（已经多项目验证）。

## 何时归档 / 删除 experience

failures.md 容易膨胀。建议：

- 6 个月没人引用的 failure → 移到 `experience/archive/failures-2026Q1.md`
- 已经被 pattern 总结过的 failure → 在 failures.md 里用 `→ see patterns.md P3` 替代详细描述
- 修复方式过期的 failure（如"Node 25 不支持"在 Node 26 出来后）→ 标 `outdated: true`

patterns.md 极少需要删除——pattern 本身就是耐久的。但要定期校验：每个 pattern 还成立吗？

## 真实样例

本仓库 `examples/demo-oss-lab/.harness/experience/` 包含合成的 failures + patterns 数据，可以直接看格式。
