#!/usr/bin/env bash
# wiki-query-tests.sh — Tests for wiki-query.sh
# Usage: ./tests/wiki-query-tests.sh
# Exit 0 = all pass, Exit 1 = failures.

set -uo pipefail

SCRIPT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/skills/wiki-ingest/scripts/wiki-query.sh"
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

# Seed a .wiki/index.md with some sample entries
seed_wiki() {
  mkdir -p .wiki
  cat > .wiki/index.md <<'EOF'
# Wiki Index

## Specs
- [User authentication renewal](spec-2026-03-12-user-auth-renewal.md) — JWT refresh flow (2026-03-12, PR #42)
- [Payment processing](spec-2026-02-01-payment-processing.md) — Stripe integration for checkout (2026-02-01, PR #30)

## Plans
- [User authentication renewal](plan-2026-03-12-user-auth-renewal.md) — implementation referencing JwtService (2026-03-12, PR #42)

## Lessons
- [Checkout race condition](lessons-2026-02-10-checkout-race.md) — double-charge prevention with optimistic locking (2026-02-10, PR #30)
EOF
}

echo "=== wiki-query.sh tests ==="

# Test 1: no .wiki/ → exit 2
echo "Test: no wiki returns exit 2"
setup_tmp
bash "$SCRIPT" anything >/dev/null 2>&1
rc=$?
[[ $rc -eq 2 ]] && pass "exit 2 when no wiki" || fail "expected exit 2, got $rc"
teardown_tmp

# Test 2: no matches → exit 1, empty stdout
echo "Test: no matches returns exit 1"
setup_tmp
seed_wiki
OUT=$(bash "$SCRIPT" kubernetes terraform 2>/dev/null)
rc=$?
[[ $rc -eq 1 ]] && pass "exit 1 when no matches" || fail "expected exit 1, got $rc"
[[ -z "$OUT" ]] && pass "no output when no matches" || fail "output should be empty, got: $OUT"
teardown_tmp

# Test 3: single match → exit 0, prints the line
echo "Test: single match"
setup_tmp
seed_wiki
OUT=$(bash "$SCRIPT" payment 2>/dev/null)
rc=$?
[[ $rc -eq 0 ]] && pass "exit 0 on match" || fail "expected exit 0, got $rc"
echo "$OUT" | grep -q "Payment processing" && pass "output contains matched entry" || fail "output missing match: $OUT"
teardown_tmp

# Test 4: case-insensitive
echo "Test: case-insensitive matching"
setup_tmp
seed_wiki
OUT=$(bash "$SCRIPT" PAYMENT 2>/dev/null)
[[ $? -eq 0 ]] && pass "case-insensitive exit 0" || fail "case-insensitive failed"
echo "$OUT" | grep -q "Payment processing" && pass "case-insensitive match" || fail "case mismatch"
teardown_tmp

# Test 5: multiple tokens, rank by match count
echo "Test: ranks by token match count"
setup_tmp
seed_wiki
# "authentication" hits entries containing "authentication"; "renewal" narrows further
OUT=$(bash "$SCRIPT" authentication renewal 2>/dev/null)
rc=$?
[[ $rc -eq 0 ]] && pass "exit 0 for multi-token" || fail "expected exit 0, got $rc"
FIRST=$(echo "$OUT" | head -1)
echo "$FIRST" | grep -q "renewal" && pass "highest-ranked result contains 'renewal'" || fail "rank order wrong: $FIRST"
teardown_tmp

# Test 6: tokens shorter than 4 chars are ignored
echo "Test: short tokens ignored"
setup_tmp
seed_wiki
# "jwt" is 3 chars — should be ignored, leaving nothing to match
OUT=$(bash "$SCRIPT" jwt 2>/dev/null)
rc=$?
[[ $rc -eq 1 ]] && pass "short-only query → exit 1" || fail "expected exit 1 for short tokens, got $rc"
teardown_tmp

# Test 7: stopwords filtered
echo "Test: stopwords filtered"
setup_tmp
seed_wiki
# "with" is a stopword; "payment" matches
OUT=$(bash "$SCRIPT" with payment 2>/dev/null)
rc=$?
[[ $rc -eq 0 ]] && pass "stopword + real token → exit 0" || fail "stopword handling failed"
teardown_tmp

# Test 8: query-only stopwords → no matches
echo "Test: only stopwords → exit 1"
setup_tmp
seed_wiki
bash "$SCRIPT" with the and >/dev/null 2>&1
rc=$?
[[ $rc -eq 1 ]] && pass "only stopwords → exit 1" || fail "stopwords should filter to empty, got $rc"
teardown_tmp

echo ""
echo "═══════════════════════════════════════"
echo "  PASS: $PASS   FAIL: $FAIL"
echo "═══════════════════════════════════════"
[[ $FAIL -eq 0 ]] && exit 0 || exit 1
