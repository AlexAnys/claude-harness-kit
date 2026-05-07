# Harness 自检清单（orchestrator）

## 配置
- [ ] `.claude/settings.json` 含 `"agent": "cos"`（**注意是 cos 不是 coordinator**）
- [ ] hooks 有执行权限

## Agent
- [ ] cos.md / advisor.md / ops.md 三个文件存在
- [ ] cos 工具集不含 Edit
- [ ] advisor 工具集不含 Bash、Agent、Edit
- [ ] ops 工具集不含 Agent

## Portfolio
- [ ] `.harness/portfolio.md` 存在
- [ ] portfolio 含 header（项目 / 路径 / Harness / Agents / 状态 / 最近活动）
- [ ] 每个项目路径都真实存在（`ls $PATH` 通过）

## Context
- [ ] `context/data-sources.md` 存在（即使是占位）
- [ ] `context/alex-profile.md` 可选（你的决策偏好）

## 行为验证
- [ ] SessionStart 显示 portfolio 状态
- [ ] 默认进 CoS
- [ ] 试问"今天 portfolio 状态" → 应给出表格摘要
- [ ] 试问"resume-arsenal commit 数" → A 档直答
- [ ] 试问"X 项目优先级怎么排" → 应调度 Advisor

## 工具守规验证
- 切到 Advisor 模式（spawn 后）尝试跑 git log → 应被拒（Advisor 没 Bash）
- 切到 Ops 模式尝试 spawn agent → 应被拒（Ops 没 Agent）

## 验证完成
追加 progress.tsv：
```
{ts}	bootstrap	verdict	1	PASS	user		orchestrator harness self-test passed
```
