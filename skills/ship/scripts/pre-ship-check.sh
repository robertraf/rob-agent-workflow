#!/usr/bin/env bash
# pre-ship-check.sh — Validates the working tree is ready to ship.
# Usage: ./pre-ship-check.sh [test-command]
# Exit 0 = ready to ship, Exit 1 = issues found.

set -euo pipefail

ERRORS=0

echo "=== Pre-Ship Checks ==="

# 1. On a feature branch?
BRANCH=$(git branch --show-current 2>/dev/null || echo "detached")
if [[ "$BRANCH" == "main" || "$BRANCH" == "master" || "$BRANCH" == "detached" ]]; then
  echo "FAIL: On branch '$BRANCH' — must be on a feature branch"
  ERRORS=$((ERRORS + 1))
else
  echo "OK:   Branch '$BRANCH'"
fi

# 2. No unstaged changes forgotten?
UNSTAGED=$(git diff --name-only 2>/dev/null | wc -l | tr -d ' ')
STAGED=$(git diff --staged --name-only 2>/dev/null | wc -l | tr -d ' ')
if [[ "$UNSTAGED" -gt 0 && "$STAGED" -eq 0 ]]; then
  echo "WARN: $UNSTAGED unstaged files but nothing staged — did you forget to stage?"
elif [[ "$UNSTAGED" -gt 0 ]]; then
  echo "WARN: $UNSTAGED unstaged files will not be committed"
fi

# 3. No debug code in staged changes?
DEBUG_HITS=$(git diff --staged 2>/dev/null | grep -c '^\+.*\(console\.log\|debugger\|binding\.pry\|import pdb\|Debug\.WriteLine\)' || true)
if [[ "$DEBUG_HITS" -gt 0 ]]; then
  echo "FAIL: $DEBUG_HITS debug statements in staged changes"
  git diff --staged 2>/dev/null | grep -n '^\+.*\(console\.log\|debugger\|binding\.pry\|import pdb\|Debug\.WriteLine\)' | head -5
  ERRORS=$((ERRORS + 1))
else
  echo "OK:   No debug statements"
fi

# 4. No secrets in staged changes?
SECRET_HITS=$(git diff --staged 2>/dev/null | grep -ciE '^\+.*(api_key|secret_key|password|token|credential).*=.*['\''"][^'\''"]{8,}' || true)
if [[ "$SECRET_HITS" -gt 0 ]]; then
  echo "FAIL: $SECRET_HITS possible secrets in staged changes"
  ERRORS=$((ERRORS + 1))
else
  echo "OK:   No obvious secrets"
fi

# 5. No .env files staged?
ENV_FILES=$(git diff --staged --name-only 2>/dev/null | grep -c '\.env' || true)
if [[ "$ENV_FILES" -gt 0 ]]; then
  echo "FAIL: .env file(s) staged — remove from staging"
  ERRORS=$((ERRORS + 1))
else
  echo "OK:   No .env files staged"
fi

# 6. Run tests if command provided
if [[ -n "${1:-}" ]]; then
  echo ""
  echo "=== Running Tests ==="
  if eval "$1"; then
    echo "OK:   Tests pass"
  else
    echo "FAIL: Tests failed"
    ERRORS=$((ERRORS + 1))
  fi
fi

echo ""
if [[ "$ERRORS" -gt 0 ]]; then
  echo "RESULT: $ERRORS issue(s) found — fix before shipping"
  exit 1
else
  echo "RESULT: Ready to ship"
  exit 0
fi
