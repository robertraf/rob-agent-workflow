#!/usr/bin/env bash
# validate-migration.sh — Validate build and tests after a migration batch
#
# Usage: ./validate-migration.sh [project-type]
# project-type: "frontend" (bun) or "backend" (dotnet) — auto-detected if omitted

set -euo pipefail

PROJECT_TYPE="${1:-auto}"

# Auto-detect project type
if [[ "$PROJECT_TYPE" == "auto" ]]; then
  if [[ -f "package.json" ]]; then
    PROJECT_TYPE="frontend"
  elif ls *.csproj >/dev/null 2>&1 || ls **/*.csproj >/dev/null 2>&1; then
    PROJECT_TYPE="backend"
  else
    echo "Error: Could not auto-detect project type. Specify 'frontend' or 'backend'."
    exit 1
  fi
fi

echo ""
echo "Migration Validation ($PROJECT_TYPE)"
echo "════════════════════════════════════════"
echo ""

PASS=true

# Build
echo "Step 1: Build"
echo "─────────────"
if [[ "$PROJECT_TYPE" == "frontend" ]]; then
  if bun run build 2>&1; then
    echo "  ✓ Build passed"
  else
    echo "  ✗ Build failed"
    PASS=false
  fi
else
  if dotnet build --no-restore 2>&1; then
    echo "  ✓ Build passed"
  else
    echo "  ✗ Build failed"
    PASS=false
  fi
fi

echo ""

# Tests
echo "Step 2: Tests"
echo "─────────────"
if [[ "$PROJECT_TYPE" == "frontend" ]]; then
  if bun test 2>&1; then
    echo "  ✓ Tests passed"
  else
    echo "  ✗ Tests failed"
    PASS=false
  fi
else
  if dotnet test --no-build 2>&1; then
    echo "  ✓ Tests passed"
  else
    echo "  ✗ Tests failed"
    PASS=false
  fi
fi

echo ""
echo "════════════════════════════════════════"
if [[ "$PASS" == true ]]; then
  echo "  ✓ Validation PASSED — safe to continue migration"
else
  echo "  ✗ Validation FAILED — fix issues before continuing"
  exit 1
fi
