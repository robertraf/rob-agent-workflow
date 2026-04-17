#!/usr/bin/env bash
# wiki-init-tests.sh — Tests for wiki-init.sh
# Usage: ./tests/wiki-init-tests.sh
# Exit 0 = all pass, Exit 1 = failures.

set -uo pipefail

SCRIPT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/skills/wiki-ingest/scripts/wiki-init.sh"
PASS=0
FAIL=0

pass() { echo "  ✓ $*"; PASS=$((PASS + 1)); }
fail() { echo "  ✗ $*"; FAIL=$((FAIL + 1)); }

setup_tmp() {
  TMPDIR=$(mktemp -d)
  cd "$TMPDIR"
}
teardown_tmp() {
  cd /
  rm -rf "$TMPDIR"
}

echo "=== wiki-init.sh tests ==="

# Test 1: creates .wiki/ with all required files from empty dir
echo "Test: creates full structure when absent"
setup_tmp
bash "$SCRIPT" >/dev/null 2>&1
[[ -d .wiki ]] && pass "created .wiki/" || fail "missing .wiki/"
[[ -f .wiki/index.md ]] && pass "created index.md" || fail "missing index.md"
[[ -f .wiki/log.md ]] && pass "created log.md" || fail "missing log.md"
[[ -f .wiki/CLAUDE.md ]] && pass "created CLAUDE.md" || fail "missing CLAUDE.md"
grep -q "^# Wiki Index" .wiki/index.md && pass "index.md has header" || fail "index.md missing header"
grep -q "^# Wiki Log" .wiki/log.md && pass "log.md has header" || fail "log.md missing header"
grep -q "Wiki Conventions" .wiki/CLAUDE.md && pass "CLAUDE.md has content" || fail "CLAUDE.md empty"
teardown_tmp

# Test 2: idempotent — re-run preserves existing content
echo "Test: idempotent — preserves user content"
setup_tmp
bash "$SCRIPT" >/dev/null 2>&1
echo "- [Custom entry](page.md) — custom note" >> .wiki/index.md
echo "## [2026-04-17] test | Custom" >> .wiki/log.md
bash "$SCRIPT" >/dev/null 2>&1
grep -q "Custom entry" .wiki/index.md && pass "index.md content preserved" || fail "index.md was overwritten"
grep -q "Custom" .wiki/log.md && pass "log.md content preserved" || fail "log.md was overwritten"
teardown_tmp

# Test 3: partial existing — creates only missing files
echo "Test: partial existing — creates only missing"
setup_tmp
mkdir .wiki
echo "# Wiki Index" > .wiki/index.md
echo "custom content" >> .wiki/index.md
bash "$SCRIPT" >/dev/null 2>&1
[[ -f .wiki/log.md ]] && pass "created missing log.md" || fail "missing log.md"
[[ -f .wiki/CLAUDE.md ]] && pass "created missing CLAUDE.md" || fail "missing CLAUDE.md"
grep -q "custom content" .wiki/index.md && pass "existing index.md untouched" || fail "existing index.md overwritten"
teardown_tmp

# Test 4: exit 0 always
echo "Test: exit 0 on success and re-run"
setup_tmp
bash "$SCRIPT" >/dev/null 2>&1
[[ $? -eq 0 ]] && pass "exit 0 first run" || fail "exit not 0"
bash "$SCRIPT" >/dev/null 2>&1
[[ $? -eq 0 ]] && pass "exit 0 second run" || fail "exit not 0 on re-run"
teardown_tmp

echo ""
echo "═══════════════════════════════════════"
echo "  PASS: $PASS   FAIL: $FAIL"
echo "═══════════════════════════════════════"
[[ $FAIL -eq 0 ]] && exit 0 || exit 1
