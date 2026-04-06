#!/usr/bin/env bash
set -euo pipefail

# ── Project Scaffolding Setup ──────────────────────────────
# Reads variables.env and replaces all {{VARIABLE}} placeholders
# across every file in this directory tree.
#
# Usage:
#   1. Edit variables.env with your project values
#   2. Run: bash setup.sh
#   3. Review the changes, then delete setup.sh and variables.env

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VARS_FILE="${SCRIPT_DIR}/variables.env"

if [[ ! -f "$VARS_FILE" ]]; then
  echo "ERROR: variables.env not found in ${SCRIPT_DIR}"
  exit 1
fi

echo "=== Project Scaffolding Setup ==="
echo ""

# ── Parse variables ────────────────────────────────────────
declare -A VARS
while IFS='=' read -r key value; do
  # Skip comments and blank lines
  [[ -z "$key" || "$key" =~ ^[[:space:]]*# ]] && continue
  # Trim whitespace
  key="$(echo "$key" | xargs)"
  value="$(echo "$value" | sed 's/^[[:space:]]*//')"
  [[ -z "$key" ]] && continue
  VARS["$key"]="$value"
done < "$VARS_FILE"

echo "Loaded ${#VARS[@]} variables from variables.env"
echo ""

# ── Show what will be replaced ─────────────────────────────
echo "Variables to apply:"
for key in $(echo "${!VARS[@]}" | tr ' ' '\n' | sort); do
  printf "  %-30s = %s\n" "{{${key}}}" "${VARS[$key]}"
done
echo ""

read -rp "Proceed with replacement? [y/N] " confirm
if [[ "$confirm" != "y" && "$confirm" != "Y" ]]; then
  echo "Aborted."
  exit 0
fi

# ── Replace placeholders ──────────────────────────────────
count=0
while IFS= read -r -d '' file; do
  # Skip this script, variables.env, binary files, and .git
  [[ "$file" == "$0" ]] && continue
  [[ "$file" == "$VARS_FILE" ]] && continue
  [[ "$file" == *".git/"* ]] && continue

  # Check if file is text (skip binaries)
  if ! file --mime "$file" 2>/dev/null | grep -q "text/"; then
    continue
  fi

  changed=false
  for key in "${!VARS[@]}"; do
    placeholder="{{${key}}}"
    value="${VARS[$key]}"
    if grep -qF "$placeholder" "$file" 2>/dev/null; then
      # Use | as sed delimiter to avoid issues with / in values
      sed -i '' "s|${placeholder}|${value}|g" "$file"
      changed=true
    fi
  done

  if $changed; then
    ((count++))
    echo "  Updated: ${file#$SCRIPT_DIR/}"
  fi
done < <(find "$SCRIPT_DIR" -type f -print0)

echo ""
echo "=== Done! Updated $count files ==="
echo ""
echo "Next steps:"
echo "  1. Review the changes (git diff or just browse the files)"
echo "  2. Delete setup.sh and variables.env"
echo "  3. git init && git add -A && git commit -m 'Initial project scaffolding'"
echo "  4. Start building!"

# ── Make shell scripts executable ─────────────────────────
find "$SCRIPT_DIR" -name "*.sh" -exec chmod +x {} \;
