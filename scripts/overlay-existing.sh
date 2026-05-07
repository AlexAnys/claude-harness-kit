#!/usr/bin/env bash
# overlay-existing.sh — Conservative overlay onto a project that ALREADY has its own .claude/ or .harness/.
#
# Usage: bash overlay-existing.sh <template> <target-dir>
#
# Difference from init-harness.sh:
#   - NEVER overwrites any existing file
#   - Reports conflicts as "skipped" instead of erroring
#   - Outputs a summary of what got copied vs skipped

set -euo pipefail

TEMPLATE="${1:-}"
TARGET="${2:-}"

if [ -z "$TEMPLATE" ] || [ -z "$TARGET" ]; then
  echo "Usage: bash overlay-existing.sh <template> <target-dir>" >&2
  exit 2
fi

KIT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
TEMPLATE_DIR="$KIT_DIR/templates/$TEMPLATE"

[ -d "$TEMPLATE_DIR" ] || { echo "Template not found: $TEMPLATE_DIR" >&2; exit 3; }
[ -d "$TARGET" ] || { echo "Target not found: $TARGET" >&2; exit 4; }

cd "$TARGET"

COPIED=()
SKIPPED=()

# Walk template tree; copy only if dest doesn't exist
while IFS= read -r src; do
  rel="${src#$TEMPLATE_DIR/}"
  dest="./$rel"
  if [ -e "$dest" ]; then
    SKIPPED+=("$rel")
  else
    mkdir -p "$(dirname "$dest")"
    cp "$src" "$dest"
    COPIED+=("$rel")
  fi
done < <(find "$TEMPLATE_DIR" -type f)

# chmod hooks
chmod +x .claude/hooks/*.sh 2>/dev/null || true

# Report
echo "=== Overlay Summary ==="
echo "Copied (${#COPIED[@]}):"
printf '  ✓ %s\n' "${COPIED[@]:-}"
echo ""
echo "Skipped (${#SKIPPED[@]} — already exist):"
printf '  ⊘ %s\n' "${SKIPPED[@]:-}"

if [ ${#SKIPPED[@]} -gt 0 ]; then
  echo ""
  echo "ℹ️  Manual merge may be needed for skipped files."
  echo "    Compare: diff $TEMPLATE_DIR/<file> ./<file>"
fi
