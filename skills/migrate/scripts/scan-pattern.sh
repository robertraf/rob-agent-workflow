#!/usr/bin/env bash
# scan-pattern.sh — Scan for files matching a source pattern for migration
#
# Usage: ./scan-pattern.sh <pattern> [directory] [file-extensions]
# Example: ./scan-pattern.sh "useFormCompat" "src/" "tsx,ts"
#          ./scan-pattern.sh "old_function" "lib/" "py"
#          ./scan-pattern.sh "deprecated_api" "." "go,java"

set -euo pipefail

PATTERN="${1:?Usage: scan-pattern.sh <pattern> [directory] [file-extensions]}"
SEARCH_DIR="${2:-.}"
EXTENSIONS="${3:-*}"

echo ""
echo "Scanning for pattern: \"$PATTERN\""
echo "Directory: $SEARCH_DIR"
echo "Extensions: $EXTENSIONS"
echo "════════════════════════════════════════"
echo ""

# Build include flags
INCLUDE_FLAGS=""
if [[ "$EXTENSIONS" != "*" ]]; then
  IFS=',' read -ra EXT_ARRAY <<< "$EXTENSIONS"
  for ext in "${EXT_ARRAY[@]}"; do
    INCLUDE_FLAGS="$INCLUDE_FLAGS --include=*.${ext}"
  done
fi

# Find matching files
MATCHES=$(eval grep -rl "\"$PATTERN\"" $INCLUDE_FLAGS "$SEARCH_DIR" 2>/dev/null || true)

if [[ -z "$MATCHES" ]]; then
  echo "No files found matching pattern."
  exit 0
fi

COUNT=$(echo "$MATCHES" | wc -l | tr -d ' ')
echo "Found $COUNT file(s):"
echo ""

INDEX=1
while IFS= read -r file; do
  OCCURRENCES=$(grep -c "$PATTERN" "$file" 2>/dev/null || echo "0")
  echo "  $INDEX. $file ($OCCURRENCES occurrences)"
  INDEX=$((INDEX + 1))
done <<< "$MATCHES"

echo ""
echo "Total: $COUNT files with pattern \"$PATTERN\""
