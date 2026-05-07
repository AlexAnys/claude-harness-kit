# METHODOLOGY — 三种典型 Harness + Meta Harness

> Harness 不是单一架构，是按场景适配的**模式族**。本文档定义 6 种生产级模式（包含 3 种基础 + 3 种扩展）以及它们的 Meta 形态。

---

## 全景图

```
                              意图层（用户）
                                   │
                               Coordinator
                            （对齐意图 + 写 spec）
                                   │
              ┌────────────────────┴────────────────────┐
              │                                         │
          Generator ←─── SendMessage + 文件 ───→ Evaluator
       （做事的人）                              （判分的人）
              │                                         │
              └──────────── experience/ ←──────────────┘
                          （跨任务学习）
```

不变的是这个三角；**变的是三个角色的"内容"**——按场景填充。

---

## 1. 软件开发 Harness（Software Dev）

**模式**：Coordinator → Builder → QA

| 角色 | 工具集 | 职责 |
|---|---|---|
| Coordinator | Read, Write(spec/contracts), Bash, Agent, SendMessage | 澄清需求、写 spec、调度 |
| Builder | Read, Write, Edit, Bash, SendMessage | 实现代码、写 build report |
| QA | Read, Bash, Write(reports), SendMessage | 实际跑产品、写评分 report |

**典型循环**：

```
Plan → Build → Verify ─── PASS → git commit → next unit
                       └─ FAIL → 与上轮相同？
                                 ├─ NO  → Builder 修，再 verify
                                 └─ YES → spec 错了，回到 Plan
```

**关键约束**：
- QA 必须**用产品**，不只看 diff（UI 跑 Playwright，CLI 实际执行，API 实际调）
- 动态退出：连续 2 轮 clean pass → 交付；连续 3 轮同问题 → 重写 spec
- Few-shot 评分锚定：3-5 个明确 PASS/FAIL 示例校准 QA 严格度

**适用**：app 开发、library、CLI、feature delivery

**模板路径**：`templates/software-dev/`

---

## 2. 知识编辑 Harness（Knowledge Wiki）

**模式**：Coordinator → Compiler → QA

| 角色 | 工具集 | 职责 |
|---|---|---|
| Coordinator | Read, Write, Bash, Agent | 意图分类（Ingest/Query/Lint）、路由、Query 直处理 |
| Compiler | Read, Write, Edit, Bash | 读 raw → 提取信号 → 创建 sources/ 摘要 → 更新 concepts/entities/synthesis → 建链接 |
| QA | Read, Bash, Write(reports) | 7 项 lint：覆盖/断链/孤儿/格式/索引/矛盾/过时 |

**核心特征**：**wiki-is-blackboard**——编译产物本身就是通信层。Compiler 写的页被 QA 读，Index 是进度指标，Log 是历史。

**三层架构**：

```
raw/        # 不可变源（日记、笔记、笔记导出、网页快照）
  ↓ ingest
wiki/       # 编译产物（4 类页面）
  ├── sources/      # 一源一页
  ├── concepts/     # 跨源综合
  ├── entities/     # 人物/工具/项目
  └── synthesis/    # query 驱动沉淀
  ↑ lint
log.md      # append-only 时间线
```

**Frontmatter Schema**：

```yaml
sources/:
  source_files: [raw/foo.md]
  compiled: 2026-05-07
  type: source

concepts/:
  type: concept
  sources: [src1, src2]
  confidence: high|medium|low

synthesis/:
  type: synthesis
  trigger: query|lint|manual
  question: "触发的问题"
```

**关键约束**：filed-back loop——用户问的高价值问题，答案应该成为永久制品（synthesis 页），而不是聊天回复。否则 wiki 不复合，同问题被重复研究。

**适用**：personal wiki、研究笔记、知识库、Obsidian vault

**模板路径**：`templates/knowledge-wiki/`

---

## 3. 运营 Harness（Operations）

**模式**：Coordinator → Executor → Monitor

| 角色 | 工具集 | 职责 |
|---|---|---|
| Coordinator | Read, Write, Bash, Agent | 任务路由、人机交互、frontier signal 解读 |
| Executor | Read, Write, Edit, Bash | 处理单项（issue、ticket、event） |
| Monitor | Read, Bash, Write(reports) | 模式漂移检测、统计接纳率、写 health report |

**核心特征**：**experience layer 是定义特征**。运营 Harness 必须有学习机制。

**二级学习**：

```
低级（自动）：failures.md 记"Issue #42 是这样修的"
              → 类似问题快速重放，但易脆化

高级（人工）：patterns.md 记"标签不匹配通常意味着 ticket 标题偏离意图"
              → 慢但可迁移
              ↓ 反馈
              更新 Executor 提示 + Monitor 提示
```

**持续循环**：
- 不自动终止，靠人工决策停止
- 内部单项仍走 Plan→Execute→Verify + 动态退出
- Frontier 监控：接纳率下降即自动暂停 + 告警

**适用**：issue triage、support response、data ops、ongoing pipelines

**模板路径**：`templates/operations/`

---

## 4. 跨项目协调（Orchestrator）

**模式**：CoS（Chief of Staff） → Advisor → Ops

这是**项目级 Harness 之上的协调层**。当你有 5+ 个项目，每个都有自己的 Harness，需要一个 meta agent 来路由请求与维护 portfolio 视图时使用。

| Agent | 工具集 | 职责 |
|---|---|---|
| CoS | Agent, SendMessage, Read, Write(portfolio), Bash, TeamCreate | 用户唯一对话方、路由决策、写 portfolio.md |
| Advisor | Read, Write（**没 Bash**） | 战略分析、写 contracts |
| Ops | Read, Write, Edit, Bash（**没 Agent**） | 跨项目扫描、写 reports |

**5 大运营规则**：

1. **有 Harness 的项目**：三档调度（A 信息查询直答；B 轻量改动调用项目自身 agent；C 重要变更建议进入项目目录走完整 Harness）
2. **无 Harness 项目**：临时 TeamCreate，Advisor + Ops 协作完成
3. **战略讨论**：调度 Advisor，不要 CoS 自己想
4. **纯信息查询**：CoS 直答（git log / file read）
5. **双层通信**：SendMessage 实时 + `.harness/contracts/` `.harness/reports/` 审计

**为什么 Advisor 没 Bash、Ops 没 Agent**：工具限制即流程强制。Advisor 要 Bash 就会自己执行绕过 Ops；Ops 要 Agent 就会自己派发绕过 CoS。

**适用**：portfolio management、chief of staff、多项目并行

**模板路径**：`templates/orchestrator/`

---

## 5. 自动化任务（Automation Task）

**模式**：task-planner → task-executor → task-reviewer

cron + agent 的标准范式。每天 / 每周定时跑的"daily-journal"、"weekly retro"、"morning briefing"等。

| 角色 | 调用时机 | 输入 | 输出 |
|---|---|---|---|
| task-planner | 一次性（任务初次定义） | 需求描述 | TASK.md + context/{soul,tools,memory}.md + skill/SKILL.md |
| task-executor | 每次定时触发 | context/ + SKILL.md | runs/YYYY-MM-DD.md |
| task-reviewer | 周期性（每周一次） | 最近 N 次 runs/ | review/YYYY-MM-DD.md + 优化建议 |

**目录结构**：

```
tasks/{task-kebab-name}/
├── TASK.md           # 来源 / 调度 / 目标 / 步骤 / 成功标准 / 失败处理
├── context/
│   ├── soul.md       # "为谁服务、输出质量标准、执行态度"
│   ├── tools.md      # 工具/端点/路径（含认证）
│   └── memory.md     # 执行统计 / 经验教训 / 已知问题
├── skill/SKILL.md    # 完整执行指令
├── runs/             # 执行日志
└── review/           # 审查报告
```

**触发**：launchd（macOS）或 cron（Linux）→ `claude "执行 {task-name}"` → 进入 task-executor。

**核心原则**：
- **颗粒度守护**：Executor 不能自作主张省步骤；Reviewer 是"颗粒度警察"
- **诚实记录**：失败即记失败，不美化
- **小步迭代**：每次审查最多 3 个优化建议

**适用**：daily journal、weekly retro、morning brief、定期数据采集

**模板路径**：`templates/automation-task/`

---

## 6. Meta Harness（生成 Harness 的 Harness）

**模式**：用 Plan→Build→QA Harness 来批量生成 agent blueprints / 子 Harness。

**典型场景**：你有 18 个不同领域的 agent 模板要生产 → 不能一个个手写 → 用 Meta Harness 批量产出 + 评分 + 迭代。

**三层架构**：

```
Layer 1: 模板定义（机器可读 + 人可读）
  ├── definition.json     # 元数据、参数、onboarding 问题
  ├── SOUL.md.tmpl        # 人格 / 职责 / 红线
  ├── AGENTS.md.tmpl      # 工作流
  └── TOOLS.md.tmpl       # 工具指导

Layer 2: 物化（Onboarding Agent 执行）
  ├── 替换 {{var}} 占位符
  ├── 生成项目特定的 USER.md / HEARTBEAT.md
  └── 写入项目目录

Layer 3: 运行时积累
  ├── memory/         # 每次会话积累
  └── skills/         # Agent 学到的工具
```

**Harness 自身**：用 Plan→Build→QA 来管理 18 个 blueprint 的质量。

| Agent | 输入 | 输出 |
|---|---|---|
| @planner | 单个 blueprint 的需求 | `.harness/contracts/{slug}.md` |
| @builder | contract | `units/{slug}/` 完整模板文件 |
| @qa | units/{slug}/ + spec.md 评分维度 | `.harness/reports/qa_{slug}.md` + 0-10 分 |

**评分维度**（示例 6 维）：
- Schema 有效性 (2 分)
- Manifest 同步 (1 分)
- 模板完整性 (2 分)
- 内容质量 (3 分)
- 参数覆盖 (1 分)
- Onboarding 就绪 (1 分)

**适用**：blueprint factory、scaffold generator、agent 模板批量生产

**模板路径**：`templates/meta-harness/`

---

## 模式选择决策树

```
你的项目主要做什么？
│
├── 写代码 / 跑测试 / 部署
│   → 1. Software Dev Harness
│
├── 整理笔记 / 编译知识 / 维护 wiki
│   → 2. Knowledge Wiki Harness
│
├── 处理一类持续到来的事项（issue / ticket / event）
│   → 3. Operations Harness
│
├── 协调多个项目，需要 portfolio 视图
│   → 4. Orchestrator Harness
│
├── 定期跑 cron 任务（每天 / 每周 / 每月）
│   → 5. Automation Task Harness
│
└── 批量生产 agent 模板 / scaffold
    → 6. Meta Harness
```

**可叠加**：单个项目可以用多种模式。例如：
- 主项目用 Software Dev Harness
- 项目内的"weekly health report"用 Automation Task Harness
- 5 个并行项目之上用 Orchestrator Harness

---

## Meta Harness 与普通 Harness

| 维度 | 普通 Harness（项目级） | Meta Harness（方法论级） |
|---|---|---|
| 作用对象 | 一个项目的工作流 | 多个项目的 Harness 设计本身 |
| 反馈源 | 项目执行成功/失败 | 真实项目设计成果 + 用户迭代反馈 |
| 优化循环 | Plan→Build→QA→Commit | 原则提炼→参考实现→用户测试→改进原则 |
| 产出 | 代码、文档、进度记录 | 模板、参考样板、评估方法 |

本仓库 `claude-harness-kit` 自身就是一个 Meta Harness 的产物——它把"如何设计 Harness"这件事的方法论沉淀成可复制的模板与脚本。

---

## 升级路径建议

**新手起步**：从最小可工作 Harness 开始
- 单个项目 → `templates/software-dev/` 直接 init
- 不要预先开 Orchestrator（除非你已有 3+ 项目）

**进阶**：加 Experience Layer
- 跑了 5+ 轮后开始填 `experience/patterns.md`
- 每月一次把 patterns 回写进 system prompt

**专家**：跨项目协调
- 当 3+ 项目都有 Harness 时，加 Orchestrator
- 当某类任务每周重复 → 抽到 Automation Task

**领域专家**：用 Meta Harness 批量生产
- 当你需要为团队生产 N 个角色化 agent 时启用 Meta Harness
- 但请确认确实需要——大多数个人用户永远用不上 Meta Harness
