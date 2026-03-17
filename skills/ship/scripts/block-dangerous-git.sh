#!/usr/bin/env bash
# block-dangerous-git.sh — PreToolUse hook script for /ship skill.
#
# Blocks destructive git operations during shipping. Can be wired as
# a PreToolUse hook in settings.json:
#
#   "hooks": {
#     "PreToolUse": [
#       {
#         "matcher": "Bash",
#         "hooks": ["skills/ship/scripts/block-dangerous-git.sh"]
#       }
#     ]
#   }
#
# Exit codes:
#   0 = allow the command
#   2 = block the command (sends feedback message to agent)

set -euo pipefail

# Read the tool input from stdin
INPUT=$(cat)

# Extract the command from the JSON input
COMMAND=$(echo "$INPUT" | grep -o '"command":"[^"]*"' | head -1 | sed 's/"command":"//;s/"$//' || true)

# Block dangerous git operations
if echo "$COMMAND" | grep -qE 'git\s+push\s+.*--force'; then
  echo "BLOCKED: git push --force is not allowed during shipping. Use regular push."
  exit 2
fi

if echo "$COMMAND" | grep -qE 'git\s+reset\s+--hard'; then
  echo "BLOCKED: git reset --hard is not allowed during shipping. Use git stash or git checkout for specific files."
  exit 2
fi

if echo "$COMMAND" | grep -qE 'git\s+add\s+(-A|\.)'; then
  echo "BLOCKED: git add -A / git add . is not allowed. Stage specific files by name."
  exit 2
fi

if echo "$COMMAND" | grep -qE 'git\s+commit\s+.*--no-verify'; then
  echo "BLOCKED: --no-verify is not allowed. Fix the pre-commit hook issue instead."
  exit 2
fi

# Allow everything else
exit 0
