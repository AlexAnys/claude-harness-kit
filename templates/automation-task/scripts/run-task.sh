#!/usr/bin/env bash
# 自动化任务运行包装。从 launchd / cron / 手动触发。
# 用法：bash scripts/run-task.sh {task-kebab-name}

set -euo pipefail

TASK_NAME="${1:-}"
if [ -z "$TASK_NAME" ]; then
  echo "Usage: $0 <task-name>" >&2
  exit 2
fi

# 切到自动化项目根目录（脚本所在的上层）
cd "$(dirname "$0")/.."

# 确认任务存在
if [ ! -d "tasks/$TASK_NAME" ]; then
  echo "Task not found: tasks/$TASK_NAME" >&2
  exit 3
fi

# 调用 claude CLI（需要订阅 Claude Code）
# 也可以改成你的具体 CLI 路径
exec claude "执行 $TASK_NAME"
