# Harness 自检清单（knowledge-wiki）

## 配置层
- [ ] `.claude/settings.json` 含 `"agent": "coordinator"`
- [ ] hooks 有执行权限

## Agent 定义
- [ ] coordinator / compiler / qa 三个 agent 文件存在
- [ ] coordinator 工具集不含 Edit
- [ ] qa 工具集不含 Edit、Agent

## 项目层
- [ ] `raw/` 目录存在（你的源放在这里）
- [ ] `wiki/` 目录存在
- [ ] `wiki/index.md` 存在（即使是空骨架）
- [ ] `log.md` 存在
- [ ] CLAUDE.md 定义了 frontmatter schema
- [ ] CLAUDE.md 定义了隐私分层规则

## Harness 状态
- [ ] `.harness/spec.md` 存在
- [ ] `.harness/progress.tsv` 有 header
- [ ] `.harness/experience/patterns.md` 与 `failures.md` 存在
- [ ] `.harness/reports/` 与 `contracts/` 目录存在

## 行为验证

启动 Claude Code，观察：
- [ ] SessionStart hook 显示 wiki 状态（页数、最近 ingest）
- [ ] 默认进 Coordinator
- [ ] 试问"有什么新源没编译？"应触发 Coverage 检查（QA 维度 1）
- [ ] 试问"X 概念在 vault 里有几处？"应做 Query 直处理 + 必要时沉淀

## Hook 验证
模拟 Compiler 改了 raw/ 的情况：
- 预期：你的项目通用规则应阻止改动 raw/（在 settings.json deny 里加 `Edit(raw/**)`）

## 验证完成
所有项 ✓ 后追加 progress.tsv：
```
{ts}	bootstrap	verdict	1	PASS	user		wiki harness self-test passed
```
