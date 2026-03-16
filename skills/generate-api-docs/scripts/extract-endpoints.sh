#!/usr/bin/env bash
# extract-endpoints.sh — Extract controller endpoints from a .NET project
#
# Usage: ./extract-endpoints.sh [project-directory]
# Example: ./extract-endpoints.sh ./src/MyApi

set -euo pipefail

PROJECT_DIR="${1:-.}"

echo ""
echo "API Endpoint Extraction"
echo "═══════════════════════"
echo "  Project: $PROJECT_DIR"
echo ""

# Find all controller files
CONTROLLERS=$(find "$PROJECT_DIR" -path "*/Controllers/*.cs" -type f 2>/dev/null | sort)

if [[ -z "$CONTROLLERS" ]]; then
  echo "  No controllers found in $PROJECT_DIR"
  echo "  Looking for alternative patterns..."
  CONTROLLERS=$(find "$PROJECT_DIR" -name "*Controller.cs" -type f 2>/dev/null | sort)
fi

if [[ -z "$CONTROLLERS" ]]; then
  echo "  Error: No controller files found."
  exit 1
fi

CONTROLLER_COUNT=$(echo "$CONTROLLERS" | wc -l | tr -d ' ')
echo "  Found $CONTROLLER_COUNT controller(s):"
echo ""

TOTAL_ENDPOINTS=0

while IFS= read -r file; do
  CONTROLLER_NAME=$(basename "$file" .cs)
  echo "  ── $CONTROLLER_NAME ──"
  echo "     File: $file"

  # Extract route prefix
  ROUTE=$(grep -oP '\[Route\("([^"]+)"\)\]' "$file" 2>/dev/null | head -1 || echo "  (no route prefix)")
  echo "     Route: $ROUTE"

  # Extract HTTP methods and their routes
  ENDPOINTS=$(grep -nP '\[(Http(Get|Post|Put|Delete|Patch))(\("([^"]*)")?\)?\]' "$file" 2>/dev/null || true)

  if [[ -z "$ENDPOINTS" ]]; then
    echo "     Endpoints: (none found)"
  else
    ENDPOINT_COUNT=$(echo "$ENDPOINTS" | wc -l | tr -d ' ')
    TOTAL_ENDPOINTS=$((TOTAL_ENDPOINTS + ENDPOINT_COUNT))
    echo "     Endpoints: $ENDPOINT_COUNT"

    while IFS= read -r endpoint; do
      LINE=$(echo "$endpoint" | cut -d: -f1)
      ATTR=$(echo "$endpoint" | cut -d: -f2-)
      echo "       L$LINE: $ATTR"
    done <<< "$ENDPOINTS"
  fi

  echo ""
done <<< "$CONTROLLERS"

echo "═══════════════════════"
echo "  Total: $CONTROLLER_COUNT controller(s), $TOTAL_ENDPOINTS endpoint(s)"
