#!/usr/bin/env bash
# upgrade-harness.sh — Compare a project's Harness with the kit's current template version.
#
# Usage: bash upgrade-harness.sh <template> <target-dir>
#
# Behavior:
#   - Computes diff between template/<template>/ and target's .claude + .harness
#   - Outputs a 3-way summary: same / changed / new-from-template
#   - DOES NOT auto-apply. User reviews diffs and decides.

set -euo pipefail

TEMPLATE="${1:-}"
TARGET="${2:-}"

if [ -z "$TEMPLATE" ] || [ -z "$TARGET" ]; then
  echo "Usage: bash upgrade-harness.sh <template> <target-dir>" >&2
  exit 2
fi

KIT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
TEMPLATE_DIR="$KIT_DIR/templates/$TEMPLATE"

[ -d "$TEMPLATE_DIR" ] || { echo "Template not found: $TEMPLATE_DIR" >&2; exit 3; }
[ -d "$TARGET" ] || { echo "Target not found: $TARGET" >&2; exit 4; }

cd "$TARGET"
TARGET_ABS="$(pwd)"

echo "=== Upgrade Diff: $TEMPLATE @ $TARGET_ABS ==="
echo ""

UNCHANGED=()
CHANGED=()
NEW_IN_TEMPLATE=()
LOCAL_ONLY=()

# Compare template files
while IFS= read -r src; do
  rel="${src#$TEMPLATE_DIR/}"
  dest="./$rel"

  # Skip experience/ (user content, never upgraded)
  if [[ "$rel" == .harness/experience/* ]]; then
    continue
  fi
  # Skip progress.tsv (user content)
  if [[ "$rel" == .harness/progress.tsv ]]; then
    continue
  fi

  if [ ! -e "$dest" ]; then
    NEW_IN_TEMPLATE+=("$rel")
  elif ! cmp -s "$src" "$dest"; then
    CHANGED+=("$rel")
  else
    UNCHANGED+=("$rel")
  fi
done < <(find "$TEMPLATE_DIR" -type f)

# Files in target but not in template
while IFS= read -r dest; do
  rel="${dest#./}"
  src="$TEMPLATE_DIR/$rel"
  # Skip non-harness files
  if [[ ! "$rel" =~ ^(\.claude|\.harness|CLAUDE\.md|registry\.md|manifest\.json|METHODOLOGY\.md) ]]; then
    continue
  fi
  if [ ! -e "$src" ] && [[ ! "$rel" == .harness/experience/* ]] && [[ ! "$rel" == .harness/progress.tsv ]]; then
    LOCAL_ONLY+=("$rel")
  fi
done < <(find ./.claude ./.harness -type f 2>/dev/null || true)

# Report
echo "## Unchanged (${#UNCHANGED[@]}) — already up to date"
[ ${#UNCHANGED[@]} -eq 0 ] || printf '  = %s\n' "${UNCHANGED[@]}"
echo ""
echo "## Changed (${#CHANGED[@]}) — review diff before applying"
[ ${#CHANGED[@]} -eq 0 ] || printf '  ~ %s\n' "${CHANGED[@]}"
echo ""
echo "## New in template (${#NEW_IN_TEMPLATE[@]}) — consider adding"
[ ${#NEW_IN_TEMPLATE[@]} -eq 0 ] || printf '  + %s\n' "${NEW_IN_TEMPLATE[@]}"
echo ""
echo "## Local only (${#LOCAL_ONLY[@]}) — your customizations, kept as-is"
[ ${#LOCAL_ONLY[@]} -eq 0 ] || printf '  ! %s\n' "${LOCAL_ONLY[@]}"

echo ""
echo "## Next steps"
echo ""
echo "Review changed files (example):"
if [ ${#CHANGED[@]} -gt 0 ]; then
  echo "  diff $TEMPLATE_DIR/${CHANGED[0]} ${CHANGED[0]}"
fi
echo ""
echo "Apply a specific upgrade (manual):"
echo "  cp $TEMPLATE_DIR/<rel-path> ./<rel-path>"
echo ""
echo "Apply all new template files (safe):"
if [ ${#NEW_IN_TEMPLATE[@]} -gt 0 ]; then
  echo "  bash $KIT_DIR/scripts/overlay-existing.sh $TEMPLATE $TARGET_ABS"
fi
echo ""
echo "ℹ️  experience/ and progress.tsv are NEVER touched by upgrade."
