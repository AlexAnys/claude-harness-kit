# 工具限制即流程强制

## 一句话

通过限制每个 agent 的工具集来强制流程，比写在 prompt 里更可靠。

## 为什么 prompt 不够

写 "你不该 X" 在 prompt 里时，模型在压力下仍会 X。

观察过的真实场景：
- Coordinator prompt 里写 "不要直接 Edit 代码"，用户催"快"时它会跳过 Generator 自己改
- QA prompt 里写 "不要修代码"，看到 typo 时它会"顺手"修了
- Planner prompt 里写 "不要执行命令"，遇到不确定的依赖版本时它会 `pnpm list` 一下

这些都不是 prompt 写得不好。是 LLM 在压力或不确定时的默认行为。

把工具拿走是唯一能 100% 阻止的办法。

## 标准限制矩阵

| Agent | 应有 | 不该有 | 原因 |
|---|---|---|---|
| **Coordinator** | Read / Write(spec) / Bash / Agent / SendMessage | Edit / Write(任意) | 防止协调者压力下跳过 Generator 直接动手 |
| **Planner**（独立时） | Read / Write(spec) / SendMessage | Bash / Edit | 防止规划者自己执行绕过 Executor |
| **Generator/Builder** | Read / Write / Edit / Bash / SendMessage | Agent | 防止执行者自己派发 subagent 绕开 Coordinator |
| **Evaluator/QA** | Read / Bash / Write(reports) / SendMessage | Edit / Write(任意) | **最重要**：能改就会偷偷修而不报告 |
| **CoS**（Orchestrator） | Agent / SendMessage / Read / Write(portfolio) / Bash / TeamCreate | Edit | 防止 CoS 自己改项目代码 |
| **Advisor** | Read / Write(contracts) / SendMessage | Bash / Agent | 防止 Advisor 自己执行/派发 |
| **Ops** | Read / Write / Edit / Bash / SendMessage | Agent | 防止 Ops 自己派发 |

## 工具集在 .claude/agents/*.md 里的写法

Claude Code 的 agent 定义文件 frontmatter 支持声明工具集：

```markdown
---
name: qa
description: Independent quality reviewer for software dev harness
model: opus[1m]
tools:
  - Read
  - Bash
  - SendMessage
  - Write          # 仅写 reports/，由 prompt 内部约束
---

# QA Agent

## 你的工具
- Read：读所有文件
- Bash：运行测试、跑 e2e
- Write：仅写到 .harness/reports/qa_*.md

## 你**没有**
- Edit：发现问题只上报，不修代码
- Agent：你不能 spawn subagent

如果你试图 Edit 任何文件，Claude Code 会拒绝你。这是设计。
```

## "Write 限定路径" 的折中

理想情况下 Write 应该按路径限制——但 Claude Code 当前的 tools 配置不直接支持子路径限制。所以采用两层约束：

1. **prompt 层**：明确告诉 agent "Write 只写 .harness/reports/qa_*.md"
2. **hook 层**：Stop hook 检查 git diff，发现 QA agent 改了 reports 之外的文件就 REVIEW 标记

这样即使模型违规，commit 之前会被发现。

## hook 层的 enforcement

`.claude/settings.json` 里的 Stop hook 是最后防线：

```json
{
  "hooks": {
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "bash .claude/hooks/qa-gate.sh"
          }
        ]
      }
    ]
  }
}
```

`qa-gate.sh` 内容：

```bash
#!/usr/bin/env bash
# 检查 QA agent 是否在 reports 之外动了文件

CHANGED=$(git diff --name-only)
QA_VIOLATIONS=$(echo "$CHANGED" | grep -v "^\.harness/reports/" | grep -v "^\.harness/progress.tsv$")

if [ -n "$QA_VIOLATIONS" ] && [ "$AGENT_NAME" = "qa" ]; then
  echo "❌ QA agent 修改了非 reports 文件："
  echo "$QA_VIOLATIONS"
  exit 1
fi
```

## 为什么用 command 类型 hook 而不是 agent 类型

agent 类型的 Stop hook 会无限递归：

```
QA 完成 session → Stop hook 触发 → spawn 评审 agent → 评审 agent 完成 → Stop hook 再触发 → spawn ...
```

死循环。所以所有质量门都用 `command` 类型——退出码 0 = 通过，非 0 = 阻止。

## 测试工具限制是否生效

`.harness/test.md` 第一项检查就是这个：

```markdown
- [ ] Coordinator 工具集不含 Edit
- [ ] QA 工具集不含 Edit / Agent
- [ ] Builder 工具集不含 Agent
- [ ] Stop hook 是 command 类型，不是 agent 类型
```

第一次跑 Harness 之前先跑 test.md，确保配置正确。

## 当限制太严

少数情况下确实需要破例。例如：
- QA 发现一个 1 字 typo，让 Generator 修又显得 ceremony 过重

正解 1：**承认 ceremony 跟风险走**，1 字 typo 让 QA 写一行 "修复 typo: line 42, 'recieve' → 'receive'" 进 report，Coordinator 直接调度 Generator 修。
正解 2：在 spec.md 里允许 trivial fix exception，但要求 QA 在 report 里记录。

错误解法：把 Edit 给回 QA。一旦给了就再也收不回，反馈环长期被破坏。
