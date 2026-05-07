#!/usr/bin/env bash
# Stop hook：在每次 agent session 结束时检查 git diff 是否合规
# 配置在 .claude/settings.json 的 hooks.Stop（type: command）

set -euo pipefail

# 仅检查 git 仓库
if ! git rev-parse --git-dir > /dev/null 2>&1; then
  exit 0
fi

CHANGED=$(git diff --name-only 2>/dev/null || echo "")
STAGED=$(git diff --cached --name-only 2>/dev/null || echo "")
ALL_CHANGED=$(echo -e "$CHANGED\n$STAGED" | sort -u | grep -v '^$' || echo "")

if [ -z "$ALL_CHANGED" ]; then
  # 无变更，直接通过
  exit 0
fi

# 如果定义了 AGENT_NAME（Claude Code 在 hook 上下文里设置），按 agent 检查
AGENT_NAME="${AGENT_NAME:-unknown}"

case "$AGENT_NAME" in
  qa|monitor|reviewer)
    # Evaluator 类 agent 只能改 reports/ 与 progress.tsv
    VIOLATIONS=$(echo "$ALL_CHANGED" | grep -v '^\.harness/reports/' | grep -v '^\.harness/progress\.tsv$' || echo "")
    if [ -n "$VIOLATIONS" ]; then
      echo "❌ Evaluator agent ($AGENT_NAME) 修改了非 reports 文件："
      echo "$VIOLATIONS"
      echo ""
      echo "Evaluator 只能写 reports/ 与 progress.tsv。如发现问题应通过 SendMessage 告诉 Generator 让它修。"
      exit 1
    fi
    ;;
  coordinator|cos)
    # Coordinator 类 agent 只能改 spec / progress / HANDOFF
    VIOLATIONS=$(echo "$ALL_CHANGED" | grep -v '^\.harness/spec\.md$' | grep -v '^\.harness/progress\.tsv$' | grep -v '^\.harness/HANDOFF\.md$' | grep -v '^\.harness/contracts/' | grep -v '^\.harness/portfolio\.md$' || echo "")
    if [ -n "$VIOLATIONS" ]; then
      echo "⚠️ Coordinator/CoS 修改了非 spec/progress/HANDOFF/contracts 文件："
      echo "$VIOLATIONS"
      echo ""
      echo "Coordinator 通常不直接改代码。如需改动请通过 Builder/Generator。"
      echo "如确认需要 Coordinator 直接改，确认后忽略此告警。"
      # warn 不阻止（exit 0），但显示警告
      exit 0
    fi
    ;;
  planner|advisor)
    # Planner 类 agent 不能 Bash，也不能 Edit。仅限 spec/contracts。
    VIOLATIONS=$(echo "$ALL_CHANGED" | grep -v '^\.harness/spec\.md$' | grep -v '^\.harness/intent\.md$' | grep -v '^\.harness/contracts/' || echo "")
    if [ -n "$VIOLATIONS" ]; then
      echo "❌ Planner/Advisor 修改了非 spec/contracts 文件："
      echo "$VIOLATIONS"
      exit 1
    fi
    ;;
  *)
    # Generator/Builder/Compiler/Executor/Ops 等：允许全部
    exit 0
    ;;
esac

exit 0
