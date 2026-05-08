#!/usr/bin/env bash
# preflight.sh — Check dependencies for the Open Source Lab framework.
# Run this any time before installing a new project, or when something feels off.

set -uo pipefail

cd "$(dirname "$0")/.." || exit 1

echo "=== Open Source Lab — Preflight ==="
echo ""

HARD_DEPS=(bash jq find grep)
SOFT_DEPS=(bws docker gh mise direnv gstack lsof)

HARD_MISSING=()
SOFT_MISSING=()

echo "## Hard dependencies (lab will not work without these)"
for c in "${HARD_DEPS[@]}"; do
  if command -v "$c" >/dev/null 2>&1; then
    VER=$("$c" --version 2>/dev/null | head -1 || echo "(version unknown)")
    echo "  ✓ $c  $VER"
  else
    echo "  ✗ $c"
    HARD_MISSING+=("$c")
  fi
done

echo ""
echo "## Soft dependencies (some playbooks need these; lab degrades gracefully)"
for c in "${SOFT_DEPS[@]}"; do
  if command -v "$c" >/dev/null 2>&1; then
    VER=$("$c" --version 2>/dev/null | head -1 || echo "(version unknown)")
    echo "  ✓ $c  $VER"
  else
    echo "  ⚠️  $c (not found)"
    SOFT_MISSING+=("$c")
  fi
done

echo ""
echo "## Claude Code team file"
if [ -f "$HOME/.claude/teams/lab/config.json" ]; then
  MEMBER_COUNT=$(jq -r '.members | length' "$HOME/.claude/teams/lab/config.json" 2>/dev/null || echo "?")
  echo "  ✓ Team file exists at ~/.claude/teams/lab/config.json (members: $MEMBER_COUNT)"
  if [ "$MEMBER_COUNT" != "?" ] && [ "$MEMBER_COUNT" -lt 4 ]; then
    echo "  ⚠️  Expected 4+ members (team-lead + coordinator + executor + qa). Bootstrap may be incomplete."
    echo "     Recovery: rm -rf ~/.claude/teams/lab/  &&  re-open Claude Code in this folder"
  fi
else
  echo "  ⚠️  Team file does not exist yet — will be created on first Claude Code session in this folder."
  echo "     If you've already opened Claude Code here and it didn't create the team, see CLAUDE.md → Recovery"
fi

echo ""
echo "## bws Bitwarden Secrets Manager"
if command -v bws >/dev/null 2>&1; then
  if [ -n "${BWS_ACCESS_TOKEN:-}" ]; then
    echo "  ✓ bws installed and BWS_ACCESS_TOKEN set in this shell"
  else
    if security find-generic-password -a "$(whoami)" -s "bws" -w >/dev/null 2>&1; then
      echo "  ✓ bws installed; access token in macOS Keychain (will be loaded by ~/.zshrc on interactive shells)"
    else
      echo "  ⚠️  bws installed but no access token found (Keychain or env). Configure with:"
      echo "     security add-generic-password -a \"\$(whoami)\" -s \"bws\" -w \"<your-bws-token>\""
    fi
  fi
else
  echo "  ⚠️  bws not installed. To enable secret-aware playbooks (B/D/E):"
  echo "     brew install bitwarden/tap/bws"
  echo "     Then create or import a project, mint an access token, and store it in macOS Keychain (see .harness/secrets-map.md)."
  echo "     Without bws, executor will plan with .env plaintext and warn in QA reports."
fi

echo ""
echo "## Result"
if [ ${#HARD_MISSING[@]} -gt 0 ]; then
  echo "  ❌ FAIL — install hard deps before proceeding: ${HARD_MISSING[*]}"
  exit 1
elif [ ${#SOFT_MISSING[@]} -gt 0 ]; then
  echo "  ⚠️  PASS with warnings — soft deps missing: ${SOFT_MISSING[*]}"
  echo "     Lab will work but some playbooks/agents will degrade. See README.md → Prerequisites."
  exit 0
else
  echo "  ✅ PASS — all dependencies present."
  exit 0
fi
