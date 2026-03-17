---
name: review-migration
description: >
  Validates completed batch migrations for consistency and correctness. Checks for
  residual old patterns, runs tests, verifies build, and generates a quality report.
  Use when user says "review migration", "validate migration", "check migration status",
  "verify batch changes", or after running /migrate.
argument-hint: "[migration to validate]"
metadata:
  author: roberto-ramirez
  version: 1.0.0
  category: workflow-automation
  tags: [migration, validation, review, quality]
---

# /review-migration

You are validating a completed migration: **Check for correctness, residual patterns, and overall quality.**

---

## Input

The user will specify:

```
$ARGUMENTS
```

If `$ARGUMENTS` is empty, ask the user to provide:
1. **Old pattern** — What was migrated from?
2. **New pattern** — What was migrated to?
3. **Scope** — Directory or glob to check (default: entire project)

---

## Step 1 — Check for residual old patterns

Search the codebase for any remaining usage of the old pattern:

```bash
grep -rn "<old-pattern>" --include="*.<ext>" <scope>/
```

Report:
```
Residual Pattern Check
══════════════════════
  Old imports found:   N files
  Old API usage found: N occurrences
```

If residuals found, list each file and line number.

---

## Step 2 — Run the full test suite

```bash
# Use the project's test command
```

Report:
```
Test Suite
══════════
  Total:   N tests
  Passed:  N ✓
  Failed:  N ✗
  Skipped: N
```

---

## Step 3 — Verify build

```bash
# Use the project's build command
```

Report:
```
Build
═════
  Status:   ✓ successful (or ✗ failed)
  Warnings: N
  Errors:   N
```

---

## Step 4 — Diff summary

Analyze the git diff:

```bash
git diff --stat
git diff --name-only
```

Group changes by type:
```
Changes Summary
═══════════════
  Import changes:     N files
  API usage changes:  N files
  Type changes:       N files
  Test updates:       N files
  Config changes:     N files
  New files:          N files
  Deleted files:      N files
```

---

## Step 5 — Quality assessment

```
Quality Assessment
══════════════════
  ✓ No residual old patterns
  ✓ All tests passing
  ✓ Build successful
  ✓ Consistent naming conventions
  ✓ No TODO/FIXME related to migration left behind
  ✓ No commented-out old code (deleted, not commented)
  ✗ [Any issues found]
```

---

## Final Report

```
Migration Review: [old] → [new]
═══════════════════════════════════════
  Status:          ✓ PASS (or ✗ NEEDS ATTENTION)

  Residual check:  ✓ 0 old patterns found
  Tests:           ✓ N/N passing
  Build:           ✓ clean
  Files changed:   N

  Issues found:    N
  [list any issues]

  Recommendation:  Ready to ship (or: Fix N issues first)
```

---

## What to do with issues

- **Residual patterns**: Run `/migrate` targeting only the files with residuals
- **Test failures**: Investigate if migration-related or pre-existing
- **Build errors**: Usually missing imports or type mismatches — fix inline
