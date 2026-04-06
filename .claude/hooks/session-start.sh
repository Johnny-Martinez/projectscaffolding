#!/usr/bin/env bash
# Session bootstrap hook for {{PROJECT_NAME}}
# Runs at session start to verify environment and inject critical reminders.

set -uo pipefail

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
cd "$PROJECT_DIR"

WARNINGS=""

# --- Verify git context ---
BRANCH=$(git branch --show-current 2>/dev/null || echo "unknown")
TOPLEVEL=$(git rev-parse --show-toplevel 2>/dev/null || echo "unknown")

# Check if this is a worktree (not the main repo)
IS_WORKTREE="false"
if [ -f "$PROJECT_DIR/.git" ] && grep -q "gitdir:" "$PROJECT_DIR/.git" 2>/dev/null; then
  IS_WORKTREE="true"
fi

# --- Check .env exists (worktrees don't inherit it) ---
if [ "$IS_WORKTREE" = "true" ] && [ ! -f "$PROJECT_DIR/.env" ]; then
  MAIN_REPO=$(git worktree list 2>/dev/null | head -1 | awk '{print $1}')
  if [ -n "$MAIN_REPO" ]; then
    WARNINGS="${WARNINGS}WARNING: No .env file in this worktree. Run: cp ${MAIN_REPO}/.env ${PROJECT_DIR}/.env\n"
  else
    WARNINGS="${WARNINGS}WARNING: No .env file in this worktree. Copy .env from the main repo.\n"
  fi
fi

# --- Check node_modules ---
if [ ! -d "$PROJECT_DIR/node_modules" ]; then
  WARNINGS="${WARNINGS}WARNING: No node_modules. Run: npm install\n"
fi

# --- Check for stale branch ---
BEHIND=$(git rev-list --count HEAD..origin/main 2>/dev/null || echo "0")
if [ "$BEHIND" -gt 10 ]; then
  WARNINGS="${WARNINGS}WARNING: Branch is $BEHIND commits behind origin/main. Consider rebasing.\n"
fi

# --- Build context message ---
CONTEXT="Session started. Branch: $BRANCH | Worktree: $IS_WORKTREE | Root: $TOPLEVEL"

if [ -n "$WARNINGS" ]; then
  CONTEXT="$CONTEXT\n\n$WARNINGS"
fi

CONTEXT="$CONTEXT\n\nREMINDERS:\n- Read the relevant CONTRACT-*.md before any code change\n- Use {{TIMEZONE_HELPER}} for all date logic — never new Date()\n- Every API route needs {{AUTH_GUARD_FUNCTION}} or equivalent auth guard\n- Bug fixes under 50 lines, one fix per commit\n- Run the New Feature Checklist after every change\n- Use --profile {{AWS_PROFILE}} for ALL AWS CLI commands"

printf '%b' "$CONTEXT"
