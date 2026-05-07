#!/usr/bin/env bash
# verify-harness.sh — Run the self-test on a target project's Harness setup.
#
# Usage: bash verify-harness.sh [target-dir]   (default: .)

set -euo pipefail

TARGET="${1:-.}"
cd "$TARGET"
TARGET_ABS="$(pwd)"

echo "=== Harness Verification: $TARGET_ABS ==="
echo ""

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

echo "## Configuration"
check ".claude/settings.json exists" "[ -f .claude/settings.json ]"
check "settings.json contains 'agent' field" "grep -q '\"agent\"' .claude/settings.json"
check "settings.json contains hooks" "grep -q '\"hooks\"' .claude/settings.json"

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

  # Tool restriction enforcement
  if [ -f .claude/agents/qa.md ]; then
    if awk '/^---$/{f++} f==1 && /^tools:/{intools=1} f==1 && intools && /Edit/{print "FOUND"; exit}' .claude/agents/qa.md | grep -q "FOUND"; then
      echo "  ✗ qa.md has Edit tool (FORBIDDEN)"
      FAIL=$((FAIL + 1))
    else
      echo "  ✓ qa.md has no Edit tool"
      PASS=$((PASS + 1))
    fi
  fi
fi

echo ""
echo "## Harness Directory"
check ".harness/ exists" "[ -d .harness ]"
check ".harness/spec.md exists" "[ -f .harness/spec.md ]"
check ".harness/progress.tsv exists" "[ -f .harness/progress.tsv ]"
check ".harness/test.md exists" "[ -f .harness/test.md ]"
check ".harness/experience/ exists" "[ -d .harness/experience ]"
check ".harness/experience/patterns.md exists" "[ -f .harness/experience/patterns.md ]"
check ".harness/experience/failures.md exists" "[ -f .harness/experience/failures.md ]"
check ".harness/reports/ exists" "[ -d .harness/reports ]"

# progress.tsv header
if [ -f .harness/progress.tsv ]; then
  HEADER=$(head -1 .harness/progress.tsv)
  EXPECTED="timestamp	unit	event	round	status	actor	duration_s	note"
  if [ "$HEADER" = "$EXPECTED" ]; then
    echo "  ✓ progress.tsv has correct header"
    PASS=$((PASS + 1))
  else
    echo "  ✗ progress.tsv header malformed"
    FAIL=$((FAIL + 1))
  fi
fi

echo ""
echo "## CLAUDE.md"
check "CLAUDE.md exists" "[ -f CLAUDE.md ]"

echo ""
echo "=== Summary ==="
echo "  PASS: $PASS"
echo "  FAIL: $FAIL"

if [ "$FAIL" -eq 0 ]; then
  echo ""
  echo "✅ Harness configuration is valid."
  exit 0
else
  echo ""
  echo "❌ $FAIL check(s) failed. Review the output above."
  exit 1
fi
