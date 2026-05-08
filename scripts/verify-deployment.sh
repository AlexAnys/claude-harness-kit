#!/usr/bin/env bash
# verify-deployment.sh — Sanity-check a deployed framework.
#
# Usage: bash verify-deployment.sh <target-dir>

set -euo pipefail

TARGET="${1:-}"

if [ -z "$TARGET" ]; then
  echo "Usage: bash verify-deployment.sh <target-dir>" >&2
  exit 2
fi

TARGET="${TARGET/#\~/$HOME}"

if [ ! -d "$TARGET" ]; then
  echo "❌ Target directory not found: $TARGET" >&2
  exit 3
fi

cd "$TARGET"

PASS=0
FAIL=0

check() {
  local label="$1"
  local cmd="$2"
  if eval "$cmd" >/dev/null 2>&1; then
    echo "  ✓ $label"
    PASS=$((PASS + 1))
  else
    echo "  ✗ $label"
    FAIL=$((FAIL + 1))
  fi
}

echo "=== Verify Deployment: $TARGET ==="
echo ""

echo "## Configuration"
check ".claude/settings.json exists" "[ -f .claude/settings.json ]"
check "settings.json has 'agent' field" "grep -q '\"agent\"' .claude/settings.json"
check "settings.json has hooks" "grep -q '\"hooks\"' .claude/settings.json"
check "CLAUDE.md exists" "[ -f CLAUDE.md ]"

echo ""
echo "## Hooks"
if [ -d .claude/hooks ]; then
  for h in .claude/hooks/*.sh; do
    [ -f "$h" ] || continue
    check "$(basename "$h") executable" "[ -x \"$h\" ]"
  done
fi

echo ""
echo "## Agents"
if [ -d .claude/agents ]; then
  AGENT_COUNT=$(ls .claude/agents/*.md 2>/dev/null | wc -l | tr -d ' ')
  echo "  ℹ Found $AGENT_COUNT agent files"
  for a in .claude/agents/*.md; do
    [ -f "$a" ] || continue
    name=$(basename "$a" .md)
    check "$name has 'model:' frontmatter" "grep -q '^model:' \"$a\""
    check "$name has 'tools:' frontmatter" "grep -q '^tools:' \"$a\""
  done
fi

echo ""
echo "## Harness directory"
check ".harness/ exists" "[ -d .harness ]"
check "experience/ exists" "[ -d .harness/experience ]"

echo ""
echo "## Scripts"
if [ -d scripts ]; then
  SCRIPT_COUNT=$(ls scripts/*.sh 2>/dev/null | wc -l | tr -d ' ')
  echo "  ℹ Found $SCRIPT_COUNT scripts"
  for s in scripts/*.sh; do
    [ -f "$s" ] || continue
    check "$(basename "$s") executable" "[ -x \"$s\" ]"
  done
fi

echo ""
echo "## Test acceptance"
check "test.md exists (run it after first session)" "[ -f test.md ]"

echo ""
echo "=== Summary ==="
echo "  PASS: $PASS"
echo "  FAIL: $FAIL"
echo ""

if [ "$FAIL" -eq 0 ]; then
  echo "✅ Deployment looks good."
  echo ""
  echo "   Next: cd $TARGET && claude"
  exit 0
else
  echo "❌ $FAIL check(s) failed."
  exit 1
fi
