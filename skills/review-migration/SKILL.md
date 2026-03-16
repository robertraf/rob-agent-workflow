---
name: review-migration
description: >
  Validates completed batch migrations for consistency and correctness. Checks for
  residual old patterns, runs tests, verifies build, and generates a migration report.
  Use when user says "review migration", "validate migration", "check migration status",
  "verify batch changes", or after running /migrate-batch.
metadata:
  author: roberto-ramirez
  version: 1.0.0
  category: workflow-automation
  tags: [migration, validation, review, quality]
---

# /review-migration

You are validating a completed or in-progress batch migration: **Check for correctness, residual patterns, and overall quality.**

---

## Input

The user will specify:

```
$ARGUMENTS
```

If `$ARGUMENTS` is empty, ask the user to provide:
1. **Old pattern** — What was migrated from? (e.g., `useFormCompat`, `CSS modules`, `HeroUI`)
2. **New pattern** — What was migrated to? (e.g., `@tanstack/react-form`, `Tailwind`, `shadcn/ui`)
3. **Scope** — Directory or glob to check (default: entire project)

---

## Step 1 — Check for residual old patterns

Search the entire codebase for any remaining usage of the old pattern:

```bash
# Run the residual pattern check script if available
./scripts/check-residual-patterns.sh "<old-pattern>" "<scope>"

# Or manually:
grep -rn "OLD_IMPORT_PATTERN" --include="*.tsx" --include="*.ts" src/
grep -rn "OLD_USAGE_PATTERN" --include="*.tsx" --include="*.ts" src/
```

Report findings:
```
Residual Pattern Check
══════════════════════
  Old imports found:   N files
  Old API usage found: N occurrences
```

If residuals are found, list each file and line number.

---

## Step 2 — Run the full test suite

```bash
# Frontend
bun test

# Backend
dotnet test
```

Report results:
```
Test Suite
══════════
  Total:   N tests
  Passed:  N ✓
  Failed:  N ✗
  Skipped: N
```

If tests fail, list each failure with file and error message.

---

## Step 3 — Verify build

```bash
# Frontend
bun run build

# Backend
dotnet build --no-restore
```

Report:
```
Build
═════
  Status: ✓ successful (or ✗ failed)
  Warnings: N
  Errors: N
```

---

## Step 4 — Diff summary

Analyze the git diff to categorize changes:

```bash
git diff --stat
git diff --name-only
```

Group changes by type:
```
Changes Summary
═══════════════
  Import changes:     N files — replaced old imports with new
  API usage changes:  N files — updated function/component calls
  Type changes:       N files — updated TypeScript types
  Test updates:       N files — updated test expectations
  Config changes:     N files — updated build/lint config
  New files:          N files — new utilities/components added
  Deleted files:      N files — removed obsolete code
```

---

## Step 5 — Visual regression check (optional)

If the migration involves UI components and Chrome DevTools MCP is available:

1. Navigate to key pages affected by the migration
2. Take screenshots of critical UI states
3. Compare with baseline (if available)
4. Flag any visual differences

```
Visual Regression (optional)
════════════════════════════
  Pages checked:    N
  Differences found: N
  Screenshots: [paths]
```

---

## Step 6 — Quality assessment

Evaluate the migration quality based on `references/quality-criteria.md`:

```
Quality Assessment
══════════════════
  ✓ No residual old patterns
  ✓ All tests passing
  ✓ Build successful
  ✓ Consistent naming conventions
  ✓ No TODO/FIXME related to migration left behind
  ✓ TypeScript strict mode — no new type errors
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
  Diff coverage:   N files changed

  Issues found:    N
  [list any issues]

  Recommendation:  Ready to ship (or: Fix N issues first)
```

---

## What to do with issues

- **Residual patterns**: Run `/migrate-batch` again targeting only the files with residuals
- **Test failures**: Investigate if they are migration-related or pre-existing
- **Build errors**: Usually missing imports or type mismatches — fix inline
- **Visual regressions**: Compare component props between old and new patterns
