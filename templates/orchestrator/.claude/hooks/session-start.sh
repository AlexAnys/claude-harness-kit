#!/usr/bin/env bash
# SessionStart hook：每次 Claude Code session 启动时显示 Harness 状态
# 配置在 .claude/settings.json 的 hooks.SessionStart

set -euo pipefail

HARNESS_DIR=".harness"

if [ ! -d "$HARNESS_DIR" ]; then
  echo "## Harness Not Initialized"
  echo "Run: bash scripts/init-harness.sh <template> ."
  exit 0
fi

echo "## Harness Status"

# 1. 显示 spec 标题
if [ -f "$HARNESS_DIR/spec.md" ]; then
  TITLE=$(head -1 "$HARNESS_DIR/spec.md" | sed 's/^# //')
  echo "**当前 spec**：$TITLE"
fi

# 2. 显示最近 5 行 progress
if [ -f "$HARNESS_DIR/progress.tsv" ]; then
  echo ""
  echo "**最近活动**："
  tail -5 "$HARNESS_DIR/progress.tsv" | awk -F'\t' '{printf "  - %s | %s | %s\n", $1, $3, $5}'
fi

# 3. 显示 HANDOFF（上一会话留下的）
if [ -f "$HARNESS_DIR/HANDOFF.md" ]; then
  echo ""
  echo "**上次会话留言**："
  cat "$HARNESS_DIR/HANDOFF.md"
fi

# 4. Frontier signals 简要
if [ -f "$HARNESS_DIR/progress.tsv" ]; then
  TOTAL=$(tail -50 "$HARNESS_DIR/progress.tsv" | wc -l | tr -d ' ')
  PASS=$(tail -50 "$HARNESS_DIR/progress.tsv" | awk -F'\t' '$5 == "PASS"' | wc -l | tr -d ' ')
  if [ "$TOTAL" -gt 0 ]; then
    RATE=$((PASS * 100 / TOTAL))
    echo ""
    echo "**最近 50 项 PASS 率**：${RATE}%"
    if [ "$RATE" -lt 50 ]; then
      echo "⚠️ 接纳率偏低，建议 Coordinator 检查 spec 与 patterns"
    fi
  fi
fi
