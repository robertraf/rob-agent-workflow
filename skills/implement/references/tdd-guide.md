# TDD Quick Reference

This file is a reference for the `/implement` skill. Claude reads this when it needs a refresher on TDD mechanics.

## The Cycle

```
RED → GREEN → REFACTOR → repeat
```

### RED: Write a failing test

1. Pick the next behavior from the task's acceptance criteria
2. Write one test that specifies that behavior
3. Run the test suite — confirm it **fails for the right reason**
4. If the test passes without new code, the test is wrong

**What "fails for the right reason" means:**
- The test should fail because the behavior doesn't exist yet
- NOT because of a syntax error, import error, or unrelated failure
- A `NotImplementedException` or `undefined function` is a valid Red state
- A compilation error is NOT — fix it so the test can actually run and fail

### GREEN: Write the minimum code

1. Write the simplest code that makes the failing test pass
2. Do not anticipate future tests — solve only the current one
3. Hardcoded returns are acceptable in Green if they pass the test
4. Run the test suite — ALL tests must be green

**What "minimum" means:**
- If the test expects `return true` for a specific case, literally `return true` is valid Green
- The next test will force you to generalize — that's the point
- Do not add error handling, validation, or edge case logic until a test demands it

### REFACTOR: Clean up

1. Look for duplication between production code and test code
2. Rename anything unclear
3. Extract methods if a function does too many things
4. Simplify conditionals
5. Run the test suite — still green

**When to skip Refactor:**
- Only when the code is genuinely clean and readable after Green
- "I don't see anything to refactor" after 2 seconds of thought is not enough — take 10 seconds

## Common TDD Anti-Patterns

| Anti-pattern | Why it's bad | Fix |
|---|---|---|
| Test after code | Tests become proof of what you wrote, not specifications of what's needed | Delete the code, write the test, watch it fail |
| Testing internals | Couples tests to implementation, breaks on refactor | Test observable behavior (inputs → outputs, side effects) |
| One giant test | Hard to know what broke when it fails | One assertion per behavior, descriptive names |
| Mocking everything | Tests pass but nothing actually works | Mock boundaries (external services, I/O), not internal logic |
| Skipping Red | You don't know if the test can actually catch failures | Always see the test fail before writing code |

## When TDD Feels Hard

- **"I don't know what test to write"** → You don't understand the requirement. Re-read the acceptance criteria or ask the user.
- **"The test requires too much setup"** → The design has too many dependencies. Consider restructuring.
- **"I need to test a private method"** → Test the public method that calls it. If the private method is complex enough to need its own tests, it should be its own module.
- **"This is just a config change, no test needed"** → If the config change affects behavior, test the behavior. If it truly doesn't affect behavior, you probably don't need TDD for it.
