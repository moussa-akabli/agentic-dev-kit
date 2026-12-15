#!/usr/bin/env bash
# pre-tool-guard.sh — Optional Runtime Guardrail for AI Coding Agents (e.g., Claude Code PreToolUse)
# Reads tool input JSON from stdin. Exits 2 with an explanation on stderr to block dangerous actions;
# exits 0 to allow. Compatible with macOS Bash 3.2+ and Linux with zero external dependencies.

set -euo pipefail

PAYLOAD="$(cat || true)"

# Nothing to inspect
if [ -z "$PAYLOAD" ]; then
  exit 0
fi

block() {
  echo "🛑 [agentic-dev-kit runtime guard] Blocked: $1" >&2
  echo "   Ask the user for explicit confirmation and run manually if truly intended." >&2
  exit 2
}

# Normalize newlines to spaces for pattern matching
FLAT="$(printf '%s' "$PAYLOAD" | tr '\n\r' '  ')"

# 1. Block catastrophic filesystem deletion
if printf '%s' "$FLAT" | grep -qE 'rm[[:space:]]+-[a-zA-Z]*r[a-zA-Z]*f[a-zA-Z]*[[:space:]]+(/([[:space:]"'"'"']|$)|~|\$HOME|\.\.|/\*)'; then
  block "Destructive recursive delete targeting root, home, or parent directory."
fi
if printf '%s' "$FLAT" | grep -qE 'rm[[:space:]]+-[a-zA-Z]*f[a-zA-Z]*r[a-zA-Z]*[[:space:]]+(/([[:space:]"'"'"']|$)|~|\$HOME|\.\.|/\*)'; then
  block "Destructive recursive delete targeting root, home, or parent directory."
fi

# 2. Block destructive Git operations
if printf '%s' "$FLAT" | grep -qE 'git[[:space:]]+push[[:space:]]+([^"'"'"']*(--force|-f)([[:space:]"'"'"']|$))'; then
  block "Force-pushing ('git push --force / -f') is blocked by runtime guard."
fi
if printf '%s' "$FLAT" | grep -qE 'git[[:space:]]+reset[[:space:]]+--hard'; then
  block "'git reset --hard' is blocked by runtime guard."
fi
if printf '%s' "$FLAT" | grep -qE 'git[[:space:]]+clean[[:space:]]+-[a-zA-Z]*f[a-zA-Z]*d|git[[:space:]]+clean[[:space:]]+-[a-zA-Z]*d[a-zA-Z]*f'; then
  block "'git clean -fd' is blocked by runtime guard."
fi

# 3. Block destructive SQL statements
if printf '%s' "$FLAT" | grep -qiE '\b(DROP[[:space:]]+(DATABASE|SCHEMA|TABLE)|TRUNCATE[[:space:]]+TABLE)\b'; then
  block "Destructive SQL statement (DROP DATABASE/SCHEMA/TABLE or TRUNCATE TABLE)."
fi

# 4. Block reading/printing real .env secret files (allow .env.example / .env.sample / .env.template)
if printf '%s' "$FLAT" | grep -qE '(^|[^a-zA-Z0-9_./-])\.env(\.[a-zA-Z0-9_-]+)?([^a-zA-Z0-9_.-]|$)'; then
  if ! printf '%s' "$FLAT" | grep -qE '\.env\.(example|sample|template|dist)([^a-zA-Z0-9_.-]|$)'; then
    block "Direct access to '.env*' secret files is blocked (use '.env.example' for variable names)."
  fi
fi

exit 0
