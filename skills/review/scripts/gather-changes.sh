#!/usr/bin/env bash
# gather-changes.sh — Collects all review-relevant data in one pass.
# Usage: ./gather-changes.sh [base-branch]
# Output: structured summary of changes, test results, and stats.

set -euo pipefail

BASE="${1:-main}"
CURRENT=$(git branch --show-current 2>/dev/null || echo "detached")

echo "=== Review Data ==="
echo "Branch: $CURRENT"
echo "Base: $BASE"
echo ""

# --- Changed files ---
echo "=== Changed Files ==="
if git rev-parse --verify "$BASE" >/dev/null 2>&1; then
  git diff --stat "$BASE"...HEAD 2>/dev/null || git diff --stat
else
  git diff --stat
fi
echo ""

# --- Uncommitted changes ---
UNSTAGED=$(git diff --name-only 2>/dev/null | wc -l | tr -d ' ')
STAGED=$(git diff --staged --name-only 2>/dev/null | wc -l | tr -d ' ')
UNTRACKED=$(git ls-files --others --exclude-standard 2>/dev/null | wc -l | tr -d ' ')

echo "=== Working Tree ==="
echo "Unstaged:  $UNSTAGED files"
echo "Staged:    $STAGED files"
echo "Untracked: $UNTRACKED files"
echo ""

# --- Quick checks ---
echo "=== Quick Checks ==="

# Debug code
DEBUG_HITS=$(git diff "$BASE"...HEAD 2>/dev/null | grep -c '^\+.*\(console\.log\|debugger\|print(\|binding\.pry\|import pdb\|Debug\.WriteLine\)' || true)
echo "Debug statements in diff: $DEBUG_HITS"

# TODO/FIXME
TODO_HITS=$(git diff "$BASE"...HEAD 2>/dev/null | grep -c '^\+.*\(TODO\|FIXME\|HACK\|XXX\)' || true)
echo "TODO/FIXME in diff: $TODO_HITS"

# Large files
LARGE_FILES=$(git diff --name-only "$BASE"...HEAD 2>/dev/null | while read -r f; do
  [ -f "$f" ] && wc -l < "$f" || echo 0
done | awk '$1 > 500 { count++ } END { print count+0 }')
echo "Files over 500 lines: $LARGE_FILES"

# Secrets patterns
SECRET_HITS=$(git diff "$BASE"...HEAD 2>/dev/null | grep -ciE '^\+.*(api_key|secret_key|password|token|credential).*=.*['\''"][^'\''"]{8,}' || true)
echo "Possible secrets in diff: $SECRET_HITS"

echo ""
echo "=== Commits ==="
git log "$BASE"..HEAD --oneline 2>/dev/null || echo "(no commits ahead of $BASE)"
