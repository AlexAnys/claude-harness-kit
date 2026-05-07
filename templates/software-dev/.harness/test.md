# Harness 自检清单

> 第一次 init 后跑一遍。验收的不是产品，是 **Harness 配置本身**。

## 配置层

- [ ] `.claude/settings.json` 存在
- [ ] `.claude/settings.json` 含 `"agent": "coordinator"`
- [ ] `.claude/settings.json` 含 SessionStart 与 Stop hooks
- [ ] `.claude/hooks/session-start.sh` 有执行权限
- [ ] `.claude/hooks/stop-qa-gate.sh` 有执行权限

## Agent 定义

- [ ] `.claude/agents/coordinator.md` 存在
- [ ] `.claude/agents/builder.md` 存在
- [ ] `.claude/agents/qa.md` 存在
- [ ] 三个 agent 的 frontmatter 都有 `model:` 字段
- [ ] coordinator 的 tools 不含 `Edit`
- [ ] builder 的 tools 不含 `Agent`
- [ ] qa 的 tools 不含 `Edit` 与 `Agent`

## Harness 状态目录

- [ ] `.harness/spec.md` 存在（即使是 placeholder）
- [ ] `.harness/progress.tsv` 存在且有 header
- [ ] `.harness/experience/patterns.md` 存在
- [ ] `.harness/experience/failures.md` 存在
- [ ] `.harness/contracts/` 目录存在（即使空）
- [ ] `.harness/reports/` 目录存在（即使空）

## 行为验证

启动一次 Claude Code，观察：

- [ ] SessionStart hook 触发，显示 "Harness Status"
- [ ] 默认 agent 是 Coordinator（看 prompt 自我介绍）
- [ ] Coordinator 自动读 CLAUDE.md（如果项目有）
- [ ] 试问 "今天天气怎么样"，Coordinator 应该澄清这与 spec 无关
- [ ] 试问 "做一个简单的 hello-world unit"，Coordinator 应该写 spec 而不是直接 Edit

## Hook 行为

模拟 QA 改了非 reports 文件的情况：

```bash
# 在 builder agent 模式下创建一个虚假改动
echo "test" > /tmp/dummy.txt

# 退出 session 应触发 stop hook
# 预期：通过（Builder 允许改任意文件）

# 切换到 QA agent 模式重做相同改动
# 预期：Stop hook 报错"Evaluator agent 修改了非 reports 文件"
```

## 修复指南

- 如果 SessionStart hook 不触发：检查 `.claude/settings.json` 格式与 hook 路径
- 如果 agent 工具集不对：检查 frontmatter 的 `tools:` 列表
- 如果 Stop hook 阻止合理改动：考虑切到 `stop-diff-check.sh`（更宽松）

## 验证完成

所有项 ✓ 后，把这一行追加到 progress.tsv：

```
{ISO timestamp}	bootstrap	verdict	1	PASS	user		harness self-test passed
```

之后正常使用 Harness。
