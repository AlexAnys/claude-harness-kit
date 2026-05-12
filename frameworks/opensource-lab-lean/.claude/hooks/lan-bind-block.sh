#!/usr/bin/env bash
# PreToolUse hook — block docker compose / port-binding tool calls that expose to 0.0.0.0
#
# Cherny principle: absolute rules go into hooks (deterministic), not prompts (suggestive).
# This catches "executor binds container ports to 0.0.0.0" — a recurring class of bug
# that the LAN-exposure failures.md row documents.
#
# Input on stdin: { "tool": "Bash", "parameters": { "command": "..." } }
# Exit 0 = allow. Non-zero = block. Stderr prints user-visible reason.

set -u

# Read stdin JSON
input=$(cat)
tool=$(echo "$input" | jq -r '.tool // empty')
cmd=$(echo "$input" | jq -r '.parameters.command // empty')

# Only intercept Bash tool calls
if [[ "$tool" != "Bash" ]]; then
  exit 0
fi

# Pattern 1: docker compose up / docker run with -p flag that exposes 0.0.0.0
# Patterns to catch:
#   docker compose up ...  (if compose yml has ports without 127.0.0.1: prefix)
#   docker run -p PORT:PORT  (without 127.0.0.1: prefix)
#   docker run -p 0.0.0.0:PORT:PORT  (explicit)

# Check 1: explicit 0.0.0.0 bind
if echo "$cmd" | grep -qE '0\.0\.0\.0:[0-9]+:'; then
  echo "::lab-hook::BLOCK Cannot bind container port to 0.0.0.0 — LAN exposure risk." >&2
  echo "::lab-hook::FIX use '127.0.0.1:<port>:<port>' instead." >&2
  exit 1
fi

# Check 2: docker run -p without bind IP prefix (e.g., -p 8080:8080)
if echo "$cmd" | grep -qE 'docker[[:space:]]+run[[:space:]]'; then
  # Find -p arguments
  if echo "$cmd" | grep -qE '(-p|--publish)[[:space:]]+[0-9]+:[0-9]+'; then
    echo "::lab-hook::BLOCK docker run -p PORT:PORT defaults to 0.0.0.0 — LAN exposure risk." >&2
    echo "::lab-hook::FIX use '-p 127.0.0.1:PORT:PORT' instead." >&2
    exit 1
  fi
fi

# Check 3: docker compose up — read compose file mentioned in command, look for unscoped ports
if echo "$cmd" | grep -qE 'docker[[:space:]]+compose.*\b(up|start|create)'; then
  # Extract compose file path (-f arg) and cwd hint
  compose_file=$(echo "$cmd" | grep -oE '\-f[[:space:]]+[^[:space:]]+' | head -1 | awk '{print $2}')
  # Default fallback
  if [[ -z "$compose_file" ]]; then
    for candidate in docker-compose.yml compose.yml docker-compose.selfhost.yml; do
      if [[ -f "$candidate" ]]; then
        compose_file="$candidate"
        break
      fi
    done
  fi

  if [[ -n "$compose_file" && -f "$compose_file" ]]; then
    # Look for "ports:" entries without 127.0.0.1: prefix
    # Heuristic: lines like '- "8080:8080"' or '- "${PORT}:8080"' WITHOUT 127.0.0.1
    if grep -qE '^\s*-\s+"?[^"]*[0-9$\{][^:]*:[0-9]+(/.+)?"?\s*$' "$compose_file" 2>/dev/null && \
       ! grep -qE '127\.0\.0\.1:' "$compose_file" 2>/dev/null; then
      echo "::lab-hook::BLOCK $compose_file has ports without 127.0.0.1: prefix — LAN exposure risk." >&2
      echo "::lab-hook::FIX prepend '127.0.0.1:' to all 'ports:' entries, or use override.yml." >&2
      echo "::lab-hook::FILE $compose_file" >&2
      exit 1
    fi
  fi
fi

exit 0
