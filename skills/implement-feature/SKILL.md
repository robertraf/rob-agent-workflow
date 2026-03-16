---
name: implement-feature
description: >
  Implements a feature using strict Test-Driven Development (Red-Green-Refactor).
  Use when user says "implement feature", "start coding", "begin implementation",
  "TDD this", or after running /create-issue. Requires an implementation plan in context
  and an active feature branch. Do NOT use without a plan — run /plan-feature first.
metadata:
  author: roberto-ramirez
  version: 2.0.0
  category: workflow-automation
  tags: [implementation, tdd, testing, development]
---

# /implement-feature

You are executing Phase 3 of the h4b-dev development workflow: **Implement the feature using strict Test-Driven Development.**

---

## Prerequisites

You need the implementation plan from Phase 1. If it is not in context, ask the user to paste it now before continuing.

Verify the current state:

```bash
git branch --show-current   # should be feat/{issue-number}-{name}
```

If not on a feature branch, stop and ask the user to switch to the correct branch.

---

## TDD Methodology — Non-negotiable rules

You follow the **Red → Green → Refactor** cycle for every behavior:

1. **Red** — Write a failing test that specifies the next behavior. Run the test suite and confirm it fails for the right reason.
2. **Green** — Write the minimum code needed to make the test pass. No more. Run the suite and confirm the new test passes and no existing tests regressed.
3. **Refactor** — If the implementation has duplication or poor structure, clean it up now. Re-run the suite to confirm everything is still green.
4. **Repeat** — Move to the next behavior in the plan.

**Hard rules:**
- Never write production code before a failing test exists for it.
- Never move to the next behavior while any test is red.
- Never skip the refactor step if there is obvious cleanup to do.
- If a test is unexpectedly hard to write, that is a signal the design is wrong — reconsider the approach before forcing a test.

---

## Step 1 — Read the codebase first

Before writing any test or code, read the relevant files:
- Understand existing conventions (naming, patterns, file structure)
- Identify where new code will live
- Check for similar existing implementations to reuse

Do not guess. Read the files.

---

## Step 2 — Work through the plan item by item

For each item in the implementation plan:

### 2a. Identify the behavior to test

State clearly what behavior you are about to specify with a test. Example:
> "I will write a test that verifies `UserPreferencesService.GetAsync` returns the default value when the key does not exist."

### 2b. Write the failing test

- Place the test in the appropriate test file (or create one following project conventions)
- Test only one behavior at a time
- Use descriptive test names that read as specifications

Run the test suite:
```bash
# .NET projects
dotnet test

# Node/Bun projects
bun test
```

Confirm the new test fails. If it passes without implementation, the test is wrong — fix it.

### 2c. Write the implementation

Write only what is needed to make the failing test pass. Resist the urge to implement future behaviors.

Run the test suite again. All tests must be green before continuing.

### 2d. Refactor if needed

Look for:
- Duplication between test and production code
- Methods that are doing more than one thing
- Poorly named variables or functions

Refactor, then re-run the suite. Green? Move on.

---

## Step 3 — Final verification

When all plan items are complete, run the full test suite one last time:

```bash
dotnet test   # or bun test
```

Report the result to the user:

```
✓ All tests passing (<N> tests, 0 failures)

Implementation complete. You can now run:
  /ship-feature
```

If any tests are red, **do not report success**. Diagnose and fix.

---

## What to do when stuck

- If a test is failing for an unexpected reason, read the error carefully before changing anything.
- If a third-party API or dependency is behaving unexpectedly, read its documentation or source before trying workarounds.
- If the plan step is ambiguous, stop and ask the user for clarification rather than guessing.
- Never comment out a failing test. Never write empty test bodies. Never mark a test as skipped to make the suite green.
