# Common LLM Coding Mistakes

Anti-patterns to avoid during implementation. Derived from [Karpathy's observations](https://x.com/karpathy/status/2015883857489522876) and [forrestchang/andrej-karpathy-skills](https://github.com/forrestchang/andrej-karpathy-skills) (MIT).

---

## 1. Over-abstraction

**Mistake:** User asks "add a function to calculate discount" → LLM builds a Strategy pattern with abstract classes, enums, and a config system.

**Why it happens:** LLMs default to "best practice" patterns regardless of context. A single function doesn't need a class hierarchy.

**Fix:** Write the simplest version first. Add complexity only when a real requirement demands it.

```
❌ DiscountStrategy ABC → PercentageDiscount → FixedDiscount → DiscountConfig → DiscountCalculator
✅ def calculate_discount(amount, percent): return amount * (percent / 100)
```

**Rule:** If the user asked for one thing, deliver one thing. Refactor into patterns later when multiple variants actually exist.

---

## 2. Drive-by refactoring

**Mistake:** User asks "fix the bug where empty emails crash" → LLM also adds type hints, rewrites comments, adds a docstring, and reformats unrelated code.

**Why it happens:** LLMs treat every file touch as an opportunity to "improve" surrounding code. This makes diffs noisy and introduces risk.

**Fix:** Only change lines that directly fix the reported issue. Match existing style exactly — even if you'd write it differently.

```
❌ Fix bug + add docstring + change quote style + add type hints + refactor adjacent function
✅ Fix only the lines that handle empty emails
```

**Rule:** Every changed line must trace directly to the user's request. If you can't explain why a line changed in terms of the task, revert it.

---

## 3. Fix without reproducing

**Mistake:** User reports "sorting breaks with duplicate scores" → LLM immediately changes the sort logic without confirming the bug exists.

**Why it happens:** LLMs jump to solutions. They skip the reproduce → verify → fix → verify cycle.

**Fix (TDD approach):**
1. Write a test that reproduces the reported behavior
2. Run it — confirm it fails (Red)
3. Fix the code
4. Run it — confirm it passes (Green)
5. Run full suite — confirm no regressions

```
❌ Immediately rewrite sort_scores() based on the description
✅ Write test_sort_with_duplicate_scores() → see it fail → fix → see it pass
```

**Rule:** Never fix a bug you haven't reproduced. The test IS the reproduction.

---

## 4. Speculative features

**Mistake:** User asks "save user preferences to database" → LLM adds caching, validation, merge logic, and a notification system.

**Why it happens:** LLMs anticipate future needs and build for them preemptively. This adds code that nobody asked for, nobody will test, and nobody will maintain.

**Fix:** Implement exactly what was requested. If you think something else is needed, mention it — don't build it.

```
❌ PreferenceManager with cache, validator, merge mode, and notification hooks
✅ def save_preferences(db, user_id, preferences): db.execute(...)
```

**Rule:** If the user didn't ask for it, don't build it. Mention it in a comment or suggestion, then move on.

---

## 5. Silent assumption

**Mistake:** User asks "export user data" → LLM assumes JSON format, all fields, file-based output, no pagination — without asking.

**Why it happens:** LLMs try to be helpful by filling in gaps. But silent assumptions compound — each one narrows the solution space in ways the user may not want.

**Fix:** Before implementing, list your assumptions explicitly. If any assumption has multiple valid interpretations, ask.

```
❌ Immediately build export_users() with hardcoded format, fields, and output path
✅ "Before I implement, I'm assuming: JSON format, all non-sensitive fields, paginated API response. Should I adjust any of these?"
```

**Rule:** State assumptions before coding. If multiple interpretations exist, present them — don't pick silently.

---

## Summary

| Anti-pattern | Signal | Fix |
|---|---|---|
| Over-abstraction | Class hierarchy for a single function | Simplest version first |
| Drive-by refactoring | Diff touches unrelated lines | Only change what the task requires |
| Fix without reproducing | No failing test before the fix | Red → Green → Refactor |
| Speculative features | Code for requirements that don't exist | Build only what was asked |
| Silent assumption | No questions before implementation | State assumptions, ask when ambiguous |
