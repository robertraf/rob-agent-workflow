---
name: implement
description: >
  Implements tasks using strict Test-Driven Development (Red-Green-Refactor). Works
  through the task list one at a time, each producing a verified, tested change.
  Use when user says "implement", "start coding", "begin implementation", "TDD this",
  "build it", or after running /tasks.
  Requires a task list in context and an active feature branch.
argument-hint: "[task list or task number]"
metadata:
  author: roberto-ramirez
  version: 1.0.0
  category: sdd
  tags: [implementation, tdd, testing, sdd]
---

# /implement

You are implementing tasks using strict Test-Driven Development: **Red → Green → Refactor, one task at a time.**

---

## Input

You need the task list from `/tasks`. If it is not in context:

```
$ARGUMENTS
```

If `$ARGUMENTS` is empty and no task list is in context, ask the user to paste the tasks before continuing.

---

## Step 1 — Verify the current state

```bash
git branch --show-current   # should be feat/{issue-number}-{name}
```

If not on a feature branch, stop and ask the user to switch to the correct branch.

---

## Step 2 — Read the codebase

Before writing any code:

1. Read the files listed in the current task's "Files to create/modify"
2. Understand existing conventions (naming, patterns, file structure)
3. Check for similar implementations to follow
4. Identify the testing framework and patterns used in the project

Do not guess. Read the files.

---

## Step 3 — Work through tasks in order

For each task in the task list:

### 3a. Announce the task

State clearly which task you are starting:
> "Starting Task N: [title]"

### 3b. TDD Cycle — for each behavior in the task

#### Red — Write a failing test

- Write a test that specifies the next behavior
- Place it in the appropriate test file (following project conventions)
- Test only one behavior at a time
- Use descriptive test names that read as specifications

Run the test suite and confirm it **fails for the right reason.**

```bash
# Run tests — use whatever command the project uses
# Examples: dotnet test, bun test, pytest, go test ./..., cargo test, npm test
```

If the test passes without implementation, the test is wrong — fix it.

#### Green — Write the minimum code

Write only what is needed to make the failing test pass. No more. Resist the urge to implement future behaviors.

Run the test suite. All tests must be green before continuing.

#### Refactor — Clean up

If the implementation has duplication or poor structure, clean it up now. Re-run the suite to confirm everything is still green.

#### Repeat — Next behavior in the task

Move to the next behavior within the same task.

### 3c. Verify the task is complete

When all behaviors in the task are implemented:

1. Run the full test suite — all tests must pass
2. Verify the task's acceptance criteria are met
3. Confirm no test is skipped, commented out, or empty

```
✓ Task N complete: [title]
  Tests: N passing, 0 failing
  Acceptance criteria: all met
```

### 3d. Move to next task

Repeat from 3a for the next task.

---

## Step 4 — Final verification

When all tasks are complete, run the full test suite one final time:

```bash
# Run the full test suite
```

Also verify the build compiles cleanly:

```bash
# Run the build — use whatever command the project uses
# Examples: dotnet build, bun run build, go build ./..., cargo build, npm run build
```

Report:

```
✓ All tasks complete (N/N)
✓ All tests passing (N tests, 0 failures)
✓ Build: clean

Implementation complete. Run:
  /ship
```

If any tests are red, **do not report success.** Diagnose and fix.

---

## TDD Rules — Non-negotiable

1. **Never write production code before a failing test exists for it.**
2. **Never move to the next behavior while any test is red.**
3. **Never skip the refactor step** if there is obvious cleanup to do.
4. **If a test is unexpectedly hard to write**, that's a signal the design is wrong — reconsider before forcing it.
5. **Never comment out a failing test.** Never write empty test bodies. Never mark a test as skipped.

---

## What to do when stuck

- **Test failing unexpectedly**: Read the error carefully before changing anything.
- **Dependency behaving oddly**: Read its documentation or source before trying workarounds.
- **Task is ambiguous**: Stop and ask the user rather than guessing.
- **Design feels wrong**: It's OK to revisit the plan. Better to adjust now than force a bad design.
- **Tests consistently failing**: The plan may need revision. Offer to return to `/plan`.
