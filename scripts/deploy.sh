#!/usr/bin/env bash
# deploy.sh — Copy a pre-built framework verbatim to a target folder.
#
# Usage:
#   bash scripts/deploy.sh <framework> <target-dir>
#
# Frameworks: opensource-lab | llm-wiki | claude-code-orchestrator | automation | meta-harness-blueprints
#
# Behavior:
#   - Verifies the framework exists.
#   - Refuses to overwrite if target already has .harness/.
#   - Recursively copies frameworks/<framework>/ → <target>/
#   - chmod +x the hooks and scripts inside the deploy.

set -euo pipefail

FRAMEWORK="${1:-}"
TARGET="${2:-}"

if [ -z "$FRAMEWORK" ] || [ -z "$TARGET" ]; then
  cat >&2 <<EOF
Usage: bash scripts/deploy.sh <framework> <target-dir>

Frameworks:
  opensource-lab            — install/manage open-source projects
  llm-wiki                  — knowledge vault compiler
  claude-code-orchestrator  — cross-project portfolio coordinator
  automation                — scheduled task framework
  meta-harness-blueprints   — agent blueprint factory

Example:
  bash scripts/deploy.sh opensource-lab ~/dev/my-lab
EOF
  exit 2
fi

KIT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
SRC_DIR="$KIT_DIR/frameworks/$FRAMEWORK"

if [ ! -d "$SRC_DIR" ]; then
  echo "❌ Framework not found: $FRAMEWORK" >&2
  echo "Available frameworks:" >&2
  ls "$KIT_DIR/frameworks" >&2
  exit 3
fi

# Expand ~ in target
TARGET="${TARGET/#\~/$HOME}"

if [ -d "$TARGET/.harness" ]; then
  echo "❌ Target already has .harness/ — refusing to overwrite." >&2
  echo "   Target: $TARGET" >&2
  echo "   Either pick a different target, or rm -rf $TARGET/.harness first if you really want." >&2
  exit 4
fi

mkdir -p "$TARGET"

# Copy contents (use trailing /. so even hidden top-level entries come)
cp -R "$SRC_DIR/." "$TARGET/"

# Make hooks + scripts executable
[ -d "$TARGET/.claude/hooks" ] && chmod +x "$TARGET/.claude/hooks"/*.sh 2>/dev/null || true
[ -d "$TARGET/scripts" ] && chmod +x "$TARGET/scripts"/*.sh 2>/dev/null || true

# Framework-specific post-install: create lifecycle subdirectories the framework expects
case "$FRAMEWORK" in
  opensource-lab)
    mkdir -p "$TARGET/projects/_scouting" "$TARGET/projects/_archive"
    : > "$TARGET/projects/_scouting/.gitkeep"
    : > "$TARGET/projects/_archive/.gitkeep"
    ;;
esac

# Dependency preflight (warning only — never blocks)
echo ""
echo "→ Dependency preflight (these are recommended for $FRAMEWORK):"
case "$FRAMEWORK" in
  opensource-lab)
    DEPS=(bash jq)                            # hard
    SOFT_DEPS=(bws docker gh mise gstack)     # soft (warn only)
    ;;
  *)
    DEPS=(bash)
    SOFT_DEPS=()
    ;;
esac

MISSING_HARD=()
MISSING_SOFT=()
for c in "${DEPS[@]}"; do
  command -v "$c" >/dev/null 2>&1 || MISSING_HARD+=("$c")
done
for c in "${SOFT_DEPS[@]}"; do
  command -v "$c" >/dev/null 2>&1 || MISSING_SOFT+=("$c")
done

if [ ${#MISSING_HARD[@]} -gt 0 ]; then
  echo "  ❌ Missing hard dependencies: ${MISSING_HARD[*]}"
  echo "     The framework will not work without these. Install before opening Claude Code."
fi
if [ ${#MISSING_SOFT[@]} -gt 0 ]; then
  echo "  ⚠️  Missing soft dependencies: ${MISSING_SOFT[*]}"
  echo "     Some playbooks/agents will degrade gracefully. See README.md → Prerequisites."
fi
if [ ${#MISSING_HARD[@]} -eq 0 ] && [ ${#MISSING_SOFT[@]} -eq 0 ]; then
  echo "  ✓ All dependencies present."
fi

# Count files for the success message
FILE_COUNT=$(find "$TARGET" -type f ! -name ".gitkeep" 2>/dev/null | wc -l | tr -d ' ')

cat <<EOF

✅ Deployed: $FRAMEWORK → $TARGET ($FILE_COUNT files)

Next steps:

  1. (optional) Install any missing soft dependencies above.
  2. cd "$TARGET"
  3. claude

The framework's own CLAUDE.md will activate its coordinator agent on first turn.
On first session, ask the coordinator to run \`test.md\` checks before doing anything else.

Verify the deploy any time with:

  bash $KIT_DIR/scripts/verify-deployment.sh "$TARGET"

If "I told it to install X but nothing happened" — see CLAUDE.md → Recovery.

EOF
