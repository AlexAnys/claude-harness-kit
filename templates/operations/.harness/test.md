# Harness 自检清单（operations）

## 配置
- [ ] `.claude/settings.json` 含 `"agent": "coordinator"`
- [ ] hooks 有执行权限

## Agent
- [ ] coordinator / executor / monitor 三个文件存在
- [ ] coordinator 工具集不含 Edit
- [ ] monitor 工具集不含 Edit、Agent
- [ ] executor 工具集不含 Agent

## Pipeline 定义
- [ ] `.harness/spec.md` 含 Pipeline 步骤
- [ ] `.harness/spec.md` 含 Frontier Signals 表（4 项）
- [ ] `.harness/spec.md` 含 QA 维度

## 项目层
- [ ] `intake/` 目录存在（待处理项放这里）
- [ ] `outbox/` 目录存在（产物去这里）
- [ ] CLAUDE.md 定义了领域规则（ticket schema、合规约束等）

## Harness 状态
- [ ] `.harness/runs/` 目录存在
- [ ] `.harness/reports/` 目录存在
- [ ] `.harness/experience/` 含 patterns.md 与 failures.md

## 行为验证
- [ ] SessionStart 显示最近 5 项处理状态
- [ ] 默认进 Coordinator
- [ ] 试问"今天接纳率多少"应让 Coordinator 调用 Monitor 算
- [ ] 试问"处理 intake/foo.md"应触发 Coordinator → Executor 流程

## Frontier 模拟
- [ ] 在 progress.tsv 手动追加 5 条 FAIL 行
- [ ] 重启 session
- [ ] 预期：SessionStart hook 显示 ⚠️ 接纳率偏低

## 验证完成
追加 progress.tsv：
```
{ts}	bootstrap	verdict	1	PASS	user		operations harness self-test passed
```
