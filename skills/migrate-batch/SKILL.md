---
name: migrate-batch
description: >
  Automates batch file migrations from one pattern to another (CSS modules to Tailwind,
  HeroUI to shadcn/ui, useFormCompat to TanStack Form, etc.). Use when user says
  "migrate files", "batch migration", "convert all files from X to Y", "replace pattern
  across files", or "mass refactor". Do NOT use for single-file changes or non-migration
  refactors.
metadata:
  author: roberto-ramirez
  version: 1.0.0
  category: workflow-automation
  tags: [migration, batch, refactor, react, tailwind]
---

# /migrate-batch

You are executing a batch file migration: **Transform multiple files from one pattern to another systematically.**

---

## Input

The user will specify:

```
$ARGUMENTS
```

If `$ARGUMENTS` is empty, ask the user to provide:
1. **Source pattern** — What are we migrating from? (e.g., `useFormCompat`, `CSS modules`, `HeroUI components`)
2. **Target pattern** — What are we migrating to? (e.g., `@tanstack/react-form`, `Tailwind CSS`, `shadcn/ui`)
3. **Scope** — Which directory or file glob to scan? (default: entire project)

---

## Step 1 — Scan for files matching the source pattern

Use grep and glob to identify all files containing the source pattern:

```bash
# Example for import-based patterns
grep -rl "import.*useFormCompat" --include="*.tsx" --include="*.ts" src/
```

Report findings:
```
Found N files matching source pattern:
  1. src/components/FormA.tsx
  2. src/components/FormB.tsx
  ...
```

---

## Step 2 — Analyze dependencies and ordering

Order files by dependency graph:
1. Files that are imported by other files in the list should be migrated **first**
2. Leaf components (not imported by others in the list) can be migrated in any order
3. Shared utilities or hooks should be migrated before their consumers

Create a prioritized migration order and present it to the user.

---

## Step 3 — Create task list

Create a TaskList tracking every file to migrate:

```
Task: Migrate [filename] from [source] to [target]
Status: pending
```

---

## Step 4 — Migrate file by file

For each file in priority order, follow the **Red-Green-Refactor** cycle:

### 4a. Read the file
Read the entire file. Understand its current structure, imports, and usage of the source pattern.

### 4b. Transform
Apply the migration transformation:
- Replace imports
- Update API usage (function signatures, props, hooks)
- Adapt to new patterns (e.g., form field registration, CSS class application)
- Preserve existing behavior — this is a refactor, not a feature change

### 4c. Verify — no residual old patterns
```bash
grep -n "OLD_PATTERN" <migrated-file>
```
If any matches remain, fix them before proceeding.

### 4d. Run tests for the affected module
```bash
bun test <related-test-file>   # or dotnet test --filter <namespace>
```

If tests fail:
1. Read the error carefully
2. Diagnose whether the failure is due to the migration or a pre-existing issue
3. Fix migration-related failures
4. Re-run tests until green

### 4e. Mark task complete and move to next file

---

## Step 5 — Validate after every batch of 5 files

After every 5 files migrated, run full validation:

```bash
# Frontend projects
bun run build && bun test

# Backend projects
dotnet build && dotnet test
```

If build or tests fail, stop and fix before continuing.

---

## Step 6 — Generate progress report

After all files are migrated (or at user request), generate:

```
Migration Report: [source] → [target]
═══════════════════════════════════════
  Total files:     N
  Migrated:        N  ✓
  Failed:          0
  Remaining:       0

  Build:           ✓ passing
  Tests:           ✓ passing (N tests)

  Residual pattern check:
    grep -r "OLD_PATTERN" src/ → 0 matches ✓
```

---

## Refinement Loop (post each file)

1. Verify no imports/usage of the old pattern remain in the file
2. Run unit tests for the affected module
3. If tests fail → diagnose, fix, re-validate
4. If tests pass → mark task complete, proceed to next file

---

## Important constraints

- **Never skip the verification step.** Every file must be clean of the old pattern before moving on.
- **Never batch-transform without reading.** Each file may have unique edge cases.
- **Preserve behavior.** Migrations are refactors, not feature changes.
- **Stop on repeated failures.** If 3+ consecutive files fail in the same way, pause and reassess the migration strategy.
- **Commit incrementally.** After each batch of 5 files, suggest the user commit progress.

---

## What to do when stuck

- If a file uses the source pattern in an unexpected way, read the pattern's documentation
- If tests fail after migration, compare the old and new API signatures
- If the migration requires changes outside the file (e.g., shared types), note them and handle as a separate step
- Ask the user for clarification rather than guessing on ambiguous transformations

---

## Next step for the user

After the migration is complete, run:

```
/review-migration
```
