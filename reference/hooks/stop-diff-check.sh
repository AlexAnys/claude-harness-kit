#!/usr/bin/env bash
# Stop hook 简化版：只做 diff 摘要，不做 agent 角色检查
# 适合不开启严格 enforcement 的项目

set -euo pipefail

if ! git rev-parse --git-dir > /dev/null 2>&1; then
  exit 0
fi

CHANGED=$(git diff --stat 2>/dev/null || echo "")
STAGED=$(git diff --cached --stat 2>/dev/null || echo "")

if [ -z "$CHANGED" ] && [ -z "$STAGED" ]; then
  exit 0
fi

echo "## Diff Summary"

if [ -n "$CHANGED" ]; then
  echo ""
  echo "**Unstaged changes**："
  echo "$CHANGED"
fi

if [ -n "$STAGED" ]; then
  echo ""
  echo "**Staged changes**："
  echo "$STAGED"
fi

# 检查危险文件
SENSITIVE=$(git diff --name-only --cached 2>/dev/null | grep -E '\.(env|secret|key|pem|p12)$|credentials|password' || echo "")
if [ -n "$SENSITIVE" ]; then
  echo ""
  echo "🚨 检测到可能的敏感文件被 staged："
  echo "$SENSITIVE"
  echo "提交前请确认。"
fi

exit 0
