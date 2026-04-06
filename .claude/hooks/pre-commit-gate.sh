#!/usr/bin/env bash
# Pre-commit gate for Claude Code
# Runs full typecheck + test suite before allowing git commit.
# Used as a PreToolUse hook — outputs JSON to block or allow.

set -uo pipefail

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
cd "$PROJECT_DIR"

ERRORS=""

# --- Typecheck ---
echo "Running typecheck..." >&2
if ! TSC_OUTPUT=$(npx tsc --noEmit 2>&1); then
  ERRORS="TYPECHECK FAILED:\n$(echo "$TSC_OUTPUT" | tail -20)"
fi

# --- Tests ---
echo "Running tests..." >&2
if ! TEST_OUTPUT=$(npm run test 2>&1); then
  if [ -n "$ERRORS" ]; then
    ERRORS="$ERRORS\n\n"
  fi
  ERRORS="${ERRORS}TESTS FAILED:\n$(echo "$TEST_OUTPUT" | tail -20)"
fi

# --- Decision ---
if [ -n "$ERRORS" ]; then
  REASON=$(printf '%s' "$ERRORS" | tr '\n' ' ' | cut -c1-500 | python3 -c 'import json,sys; print(json.dumps(sys.stdin.read()))[1:-1]' 2>/dev/null || printf 'Typecheck or tests failed (see stderr)')
  echo "{\"permissionDecision\": \"deny\", \"permissionDecisionReason\": \"Pre-commit gate failed. $REASON\"}"
  exit 0
fi

# Success — no output means allow
exit 0
