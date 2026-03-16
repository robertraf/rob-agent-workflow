#!/usr/bin/env bash
# validate-migration.sh — Run build + tests to validate migration integrity
#
# Usage: ./validate-migration.sh <build-command> <test-command>
# Example: ./validate-migration.sh "bun run build" "bun test"
#          ./validate-migration.sh "dotnet build" "dotnet test"
#          ./validate-migration.sh "go build ./..." "go test ./..."
#          ./validate-migration.sh "cargo build" "cargo test"

set -euo pipefail

BUILD_CMD="${1:?Usage: validate-migration.sh <build-command> <test-command>}"
TEST_CMD="${2:?Usage: validate-migration.sh <build-command> <test-command>}"

echo ""
echo "Migration Validation"
echo "════════════════════════════════════════"
echo ""

PASS=true

echo "Step 1: Build ($BUILD_CMD)"
echo "─────────────"
if eval "$BUILD_CMD" 2>&1; then
  echo "  ✓ Build passed"
else
  echo "  ✗ Build failed"
  PASS=false
fi

echo ""

echo "Step 2: Tests ($TEST_CMD)"
echo "─────────────"
if eval "$TEST_CMD" 2>&1; then
  echo "  ✓ Tests passed"
else
  echo "  ✗ Tests failed"
  PASS=false
fi

echo ""
echo "════════════════════════════════════════"
if [[ "$PASS" == true ]]; then
  echo "  ✓ Validation PASSED"
else
  echo "  ✗ Validation FAILED — fix issues before continuing"
  exit 1
fi
