# Harness 自检清单（automation-task）

## 配置
- [ ] `.claude/settings.json` 含 `"agent": "coordinator"`
- [ ] hooks 有执行权限

## Agent
- [ ] coordinator / task-planner / task-executor / task-reviewer 四个文件存在
- [ ] coordinator 工具集不含 Edit
- [ ] task-planner 工具集不含 Bash、Edit
- [ ] task-executor 工具集不含 Agent
- [ ] task-reviewer 工具集不含 Edit、Agent

## 项目层
- [ ] `tasks/` 目录存在
- [ ] `scripts/` 目录存在（含 run-task.sh）
- [ ] `registry.md` 存在（任务清单）

## Harness 状态
- [ ] `.harness/spec.md` 含通用约束 + QA 维度
- [ ] `.harness/progress.tsv` 有 header
- [ ] `.harness/experience/{patterns,failures}.md` 存在

## 行为验证
- [ ] SessionStart 显示 registry.md 内容（已注册任务）
- [ ] 默认进 Coordinator
- [ ] 试问"我要做一个新任务" → Coordinator 应调度 task-planner
- [ ] 试问"执行 {task-name}" → 应直接进 task-executor

## 调度验证
对每个已注册任务：
- [ ] 触发脚本存在（plist 或 cron entry）
- [ ] `bash scripts/run-task.sh {task-name}` 能跑通
- [ ] 第一次手动触发，run report 完整生成

## 验证完成
追加 progress.tsv：
```
{ts}	bootstrap	verdict	1	PASS	user		automation-task harness self-test passed
```
