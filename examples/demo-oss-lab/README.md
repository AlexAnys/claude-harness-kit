# Demo：OSS Lab — 开源工具研究流水线

> **完全合成示例**。本 demo 的工具（FooSearch / BarCLI / BazVault）、版本、commit、错误信息全部虚构，用来演示 `templates/operations/` 模式。

## 故事

虚构团队"Lab-East-7"每周扫描 GitHub trending 与 Hacker News，挑 3 个看起来有意思的开源 dev 工具，逐个尝试：clone → 跑 demo → 评估 → 写体验报告 → 推荐 / 归档。一年下来沉淀出一份"我们用过几百个工具"的 first-hand 经验库。

本周扫描清单：

| 工具 | 类型 | 状态 |
|---|---|---|
| FooSearch | 自托管搜索引擎（向量 + BM25 混合） | active（推荐） |
| BarCLI | Bun 写的多命令 CLI 框架 | active（关注） |
| BazVault | Rust 写的本地密钥管理 | archived（重复造轮子） |

## 为什么是 operations 模式

OSS Lab 的特征完美匹配 operations：

1. **持续到来**：trending 榜单每天更新，候选源源不断
2. **从历史中学习**：踩过的坑（如"Node 18 装 Sharp 必失败"）必须沉淀，否则等同每次冷启动
3. **frontier signals 重要**：接纳率突降意味着筛选漏斗有问题（候选源差 / 评分太松）

软件开发模板那种 5 维评分对此场景太粗。OSS Lab 用 **8 维评分**（见 `.harness/spec.md`）才足够区分"能跑但你不想用"和"装完想给同事推荐"。

## 三角色

| 角色 | 在本 demo 中的工作 |
|---|---|
| Coordinator (Planner) | 看 intake、给候选写 plan、裁决要不要进 active |
| Executor | 在隔离 workdir 里跑安装、记 setup-log |
| Monitor (Evaluator) | 8 维打分、写 qa-report、周健康报告 |

## 目录速览

```
demo-oss-lab/
├── README.md                              # 本文件
├── CLAUDE.md                              # 实验室硬规则
├── registry.md                            # 已研究工具表
├── intake/                                # 候选清单
│   └── 2026-05-foo-search-candidate.md
├── projects/                              # 每个工具一个目录
│   ├── foosearch/{plan,setup-log,qa-report}.md
│   └── barcli/{plan,qa-report}.md
└── .harness/
    ├── spec.md                            # pipeline + 8 维评分
    ├── progress.tsv
    ├── runs/foosearch_r1.md
    ├── reports/health_2026-05-07.md
    └── experience/{patterns,failures,playbooks}.md
```

## 用本 demo 学什么

1. **operations 模式如何处理"候选 → 试用 → 决策"**
2. **8 维评分怎么设计**（OSS Lab 标志性）
3. **playbooks**：5 种典型 OSS 项目的"安装范式"，让 Executor 不每次重新摸索
4. **失败积累**：5 条 failures 演示故障如何沉淀，何时升级到 pattern
5. **隔离与可逆**：每个 plan 必须含"卸载命令"（OSS Lab 硬规则）

## 实例闭环

intake/2026-05-foo-search-candidate.md
  → projects/foosearch/plan.md（Planner，含卸载命令）
  → projects/foosearch/setup-log.md（Executor，引用 playbook A）
  → projects/foosearch/qa-report.md（Monitor，8 维 = 67/80）
  → registry.md 改为 active
  → patterns.md 沉淀 P3（"混合搜索引擎首启动需 5min 索引"）

整条链路完全用合成数据，但每一环都按 operations 模板的真实约束设计。
