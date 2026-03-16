#!/usr/bin/env bash
# check-residual-patterns.sh — Search for remaining old patterns after migration
#
# Usage: ./check-residual-patterns.sh <old-pattern> [directory] [file-extensions]
# Example: ./check-residual-patterns.sh "useFormCompat" "src/" "tsx,ts"
#          ./check-residual-patterns.sh "deprecated_call" "lib/" "py,pyi"

set -euo pipefail

PATTERN="${1:?Usage: check-residual-patterns.sh <old-pattern> [directory] [file-extensions]}"
SEARCH_DIR="${2:-.}"
EXTENSIONS="${3:-*}"

echo ""
echo "Residual Pattern Check"
echo "══════════════════════"
echo "  Pattern:    \"$PATTERN\""
echo "  Directory:  $SEARCH_DIR"
echo "  Extensions: $EXTENSIONS"
echo ""

# Build include flags
INCLUDE_FLAGS=""
if [[ "$EXTENSIONS" != "*" ]]; then
  IFS=',' read -ra EXT_ARRAY <<< "$EXTENSIONS"
  for ext in "${EXT_ARRAY[@]}"; do
    INCLUDE_FLAGS="$INCLUDE_FLAGS --include=*.${ext}"
  done
fi

MATCHES=$(eval grep -rn "\"$PATTERN\"" $INCLUDE_FLAGS "$SEARCH_DIR" 2>/dev/null || true)

if [[ -z "$MATCHES" ]]; then
  echo "  ✓ No residual patterns found — migration is clean"
  echo ""
  exit 0
fi

FILE_COUNT=$(echo "$MATCHES" | cut -d: -f1 | sort -u | wc -l | tr -d ' ')
OCCURRENCE_COUNT=$(echo "$MATCHES" | wc -l | tr -d ' ')

echo "  ✗ Found $OCCURRENCE_COUNT occurrence(s) in $FILE_COUNT file(s):"
echo ""

CURRENT_FILE=""
while IFS= read -r line; do
  FILE=$(echo "$line" | cut -d: -f1)
  LINE_NUM=$(echo "$line" | cut -d: -f2)
  CONTENT=$(echo "$line" | cut -d: -f3-)

  if [[ "$FILE" != "$CURRENT_FILE" ]]; then
    CURRENT_FILE="$FILE"
    echo "  $FILE:"
  fi
  echo "    L$LINE_NUM: $CONTENT"
done <<< "$MATCHES"

echo ""
echo "  Summary: $OCCURRENCE_COUNT residual occurrence(s) in $FILE_COUNT file(s)"
echo "  Action:  Run /migrate targeting these files"
exit 1
