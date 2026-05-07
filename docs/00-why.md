# 为什么需要这套 Harness Infra

## 问题

你订阅了 Claude Code，每个月几十到上百美元。Claude 的能力随每次模型升级在增强，但你日常协作的方式还停留在"单 Claude 跑命令、跑完审一遍、不满意再跑一遍"。这意味着：

1. **你在做反馈环本身**：Claude 写完代码 → 你跑测试 → 你看 diff → 你提意见 → Claude 改 → 你再看。这个循环里只有第一步是 Claude 在工作。
2. **没有跨任务学习**：今天 Claude 踩的坑，下周同类问题里它会再踩一次。你每次都要重新写"这次记得要 X"的提示。
3. **意图与执行混在一起**：你边说需求边看 Claude 改代码。需求模糊时它就猜；猜错了你才发现，已经 1000 行 diff 进去了。

## OpenClaw 的位置

OpenClaw 曾经是这些问题的一种解法——通过 multi-agent + workspace 隔离 + skill 系统让"反馈环、跨任务学习、意图对齐"自动化。但 SRP 把它禁了。

订阅 Claude Code 的"超级个体"现在面前有几条路：

1. 等 OpenClaw 的替代品出现
2. 自己用 Claude Code 原生工具（Agent + Skill + Hook + SendMessage + TeamCreate）搭一套
3. 退回到"单 Claude 跑命令"的工作方式

本仓库走第二条路：**把作者在 5 套生产 Harness 中迭代出的模式抽象出来，做成可一键复制的模板**。

## 这个 Kit 给你解决什么

| 问题 | Kit 怎么解决 |
|---|---|
| 你在做反馈环 | Coordinator/Generator/Evaluator 三角形把反馈环自动化，你只在"意图对齐"和"动态退出"两个节点介入 |
| 没有跨任务学习 | `experience/patterns.md` + `failures.md` 让 Harness 跨任务沉淀经验，定期回写到 prompt |
| 意图执行混在一起 | Coordinator 负责对齐意图，写完 spec 再交给 Generator；spec.md 是合同 |

## 不解决什么

- **不解决"我项目本身有问题"**：Harness 让协作更高效，但代码质量、架构合理性、产品方向是你自己的责任
- **不解决"模型不够聪明"**：Harness 是基础设施，模型能力是另一个变量
- **不解决"你想偷懒"**：Coordinator 仍然要求你说清楚意图

## 为什么是"基础设施"而不是"框架"

框架要求你按它的方式写代码、继承它的类、调它的 API。Harness 不是。

Harness 是：
- **配置约定**：`.claude/settings.json` 里的 `"agent": "coordinator"`
- **文件约定**：`.harness/spec.md`、`progress.tsv`、`reports/` 的格式
- **工具限制**：每个 agent 的工具集
- **prompt 模板**：可以按需删减

它不强制任何代码结构。删除 `.harness/` 目录、删除 `.claude/agents/`，你的项目立刻回到"单 Claude" 状态，没有一行业务代码受影响。

这是 Anthropic Harness Design 文章里"最小化原则"的延续——**每层脚手架都是"模型在某件事上做不好"的隐式声明，会随模型升级过期**。所以脚手架越少越好，越好删除越好。

## 谁不该用

如果你符合以下任何一项，本 Kit 不适合你：

- 你不订阅 Claude Code（重度依赖 Agent / SendMessage / Hook 这些原生工具）
- 你的项目只跑过 1-2 次 Claude Code 会话（先用够 10 次再考虑搭 Harness）
- 你期望开箱即用、零配置（这是基础设施，需要你理解三角色分离才能用好）

## 谁应该用

- 你每月用 Claude Code 跑 50+ 次会话
- 你已经手工写过两三次"再让 Claude 自己审一下"
- 你有 1+ 长期维护的项目（不是一次性 hackathon）
- 你愿意花 30-60 分钟读 PRINCIPLES.md 与 METHODOLOGY.md 再开始

读完那两份就开始 `bash scripts/init-harness.sh`。
