#!/usr/bin/env bash
# init-harness.sh — Overlay a Harness template onto a target project.
#
# Usage:
#   bash init-harness.sh <template> <target-dir>
#
# Templates: software-dev | knowledge-wiki | operations | orchestrator | automation-task | meta-harness
#
# Behavior:
#   - Creates .claude/agents/, .claude/hooks/, .claude/settings.json (merge if exists)
#   - Creates .harness/ with full template structure
#   - Appends a "## Harness Layer" section to existing CLAUDE.md (or creates one)
#   - NEVER overwrites existing files in .harness/ (errors if conflict)

set -euo pipefail

# -------- args --------
TEMPLATE="${1:-}"
TARGET="${2:-}"

if [ -z "$TEMPLATE" ] || [ -z "$TARGET" ]; then
  cat >&2 <<EOF
Usage: bash init-harness.sh <template> <target-dir>

Templates: software-dev | knowledge-wiki | operations | orchestrator | automation-task | meta-harness

Example:
  bash init-harness.sh software-dev ~/dev/your-project
EOF
  exit 2
fi

# -------- locate kit --------
KIT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
TEMPLATE_DIR="$KIT_DIR/templates/$TEMPLATE"

if [ ! -d "$TEMPLATE_DIR" ]; then
  echo "❌ Template not found: $TEMPLATE_DIR" >&2
  echo "Available templates:" >&2
  ls "$KIT_DIR/templates" >&2
  exit 3
fi

# -------- validate target --------
if [ ! -d "$TARGET" ]; then
  echo "❌ Target directory not found: $TARGET" >&2
  exit 4
fi

cd "$TARGET"
TARGET_ABS="$(pwd)"
echo "→ Target: $TARGET_ABS"
echo "→ Template: $TEMPLATE"
echo ""

# -------- check conflicts --------
CONFLICTS=()
if [ -d ".harness" ]; then
  CONFLICTS+=(".harness/")
fi
if [ -f ".claude/settings.json" ]; then
  if grep -q '"agent"' ".claude/settings.json" 2>/dev/null; then
    CONFLICTS+=(".claude/settings.json (already has 'agent' field)")
  fi
fi

if [ ${#CONFLICTS[@]} -gt 0 ]; then
  echo "⚠️  Conflicts detected:" >&2
  printf '   - %s\n' "${CONFLICTS[@]}" >&2
  echo "" >&2
  echo "Use 'overlay-existing.sh' for conservative merge, or remove the conflicts and retry." >&2
  exit 5
fi

# -------- copy .claude/ --------
mkdir -p ".claude/agents" ".claude/hooks"

if [ -d "$TEMPLATE_DIR/.claude/agents" ]; then
  cp -r "$TEMPLATE_DIR/.claude/agents/." ".claude/agents/"
  echo "✓ .claude/agents/ ($(ls .claude/agents | wc -l | tr -d ' ') files)"
fi

if [ -d "$TEMPLATE_DIR/.claude/hooks" ]; then
  cp -r "$TEMPLATE_DIR/.claude/hooks/." ".claude/hooks/"
  chmod +x .claude/hooks/*.sh 2>/dev/null || true
  echo "✓ .claude/hooks/ ($(ls .claude/hooks | wc -l | tr -d ' ') files)"
fi

# settings.json: merge or copy
if [ -f ".claude/settings.json" ]; then
  echo "ℹ️  .claude/settings.json exists — manual merge required."
  echo "   Template version copied to .claude/settings.json.harness-kit"
  cp "$TEMPLATE_DIR/.claude/settings.json" ".claude/settings.json.harness-kit"
else
  cp "$TEMPLATE_DIR/.claude/settings.json" ".claude/settings.json"
  echo "✓ .claude/settings.json"
fi

# -------- copy .harness/ --------
cp -r "$TEMPLATE_DIR/.harness" "."
echo "✓ .harness/"

# -------- copy template-specific top-level files --------
# Only copy files NOT already present (Overlay)
for f in registry.md manifest.json METHODOLOGY.md; do
  if [ -f "$TEMPLATE_DIR/$f" ] && [ ! -f "$f" ]; then
    cp "$TEMPLATE_DIR/$f" "."
    echo "✓ $f"
  fi
done

# Special dirs (orchestrator: context/; automation-task: tasks/, scripts/; meta-harness: blueprints/, units/, schema/, ops-interface/)
for d in context tasks scripts blueprints units schema ops-interface; do
  if [ -d "$TEMPLATE_DIR/$d" ] && [ ! -d "$d" ]; then
    cp -r "$TEMPLATE_DIR/$d" "."
    echo "✓ $d/"
  fi
done

# -------- CLAUDE.md handling --------
HARNESS_NOTE="## Harness Layer

This project uses claude-harness-kit ($TEMPLATE template).

- Default agent: see .claude/settings.json
- Spec: .harness/spec.md
- Self-test: bash <kit>/scripts/verify-harness.sh ."

if [ -f "CLAUDE.md" ]; then
  if ! grep -q "## Harness Layer" "CLAUDE.md"; then
    echo "" >> "CLAUDE.md"
    echo "$HARNESS_NOTE" >> "CLAUDE.md"
    echo "✓ CLAUDE.md (appended Harness Layer section)"
  else
    echo "ℹ️  CLAUDE.md already has Harness Layer section, skipped"
  fi
else
  echo "# $(basename "$TARGET_ABS")" > "CLAUDE.md"
  echo "" >> "CLAUDE.md"
  echo "$HARNESS_NOTE" >> "CLAUDE.md"
  echo "✓ CLAUDE.md (created)"
fi

# -------- success --------
echo ""
echo "✅ Harness initialized: $TEMPLATE in $TARGET_ABS"
echo ""
echo "Next steps:"
echo "  1. Review .harness/spec.md (current task placeholder)"
echo "  2. Run self-test: bash $KIT_DIR/scripts/verify-harness.sh ."
echo "  3. Start Claude Code: claude"
