# Use Cases

Concrete scenarios for applying the `rob-agent-workflow` SDD skills. Each use case shows the trigger, the recommended skill path, an example invocation, and the expected outcome.

If your situation matches one of these, copy the example and adapt it. If it doesn't match, the [decision table at the end](#choosing-a-path) helps map a new situation to the right path.

---

## Use Case 1 — Greenfield feature from a vague PRD

**Situation.** Product hands you a 1-paragraph user story (e.g. "users should be able to log in with Google") and asks for "the full thing": auth flow, backend, tests, PR. No spec, no plan, no tickets.

**Why SDD fits.** The story is exactly the kind of ambiguous instruction that makes agents guess silently. Each silent guess (which OAuth library, which session model, which error UX) is a future bug or rewrite.

**Recommended path.** Full pipeline via `/sdd:run`, then close the loop after merge.

```
/sdd:run

As a user, I want to authenticate with my Google account
so that I can access the platform without creating a separate password.
```

**What happens, phase by phase.**

| Phase | Skill | Output |
|-------|-------|--------|
| 1 | `/spec` | Functional spec with Given/When/Then acceptance criteria. Consults `.wiki/` for prior auth specs. |
| 2 | `/plan` | Architecture decisions grounded in the actual codebase (existing auth middleware, session store, test conventions). |
| 3 | `/tasks` | Ordered task list, GitHub issue, feature branch (`feat/{issue}-google-oauth`). |
| 4 | `/implement` | TDD per task: Red → Green → Refactor. |
| 5 | `/review` | Pre-ship code review (bugs, security, conventions). |
| 6 | `/ship` | Conventional commit + PR via `gh`. Optional preliminary wiki ingest. |
| 7 | `/sdd:wiki-close-loop` | Post-merge: archives review findings + lessons to `.wiki/`. Manual. |

**User checkpoints.** Approval required after spec, plan, and tasks. Agent stops at each gate.

**When to skip.** If product already wrote the spec, start at `/plan`. If you already have a plan, start at `/tasks`. Skipping earlier phases is fine; skipping later ones is not.

**Expected duration.** One working session for phases 1-6 on a small feature; multiple sessions for larger ones (use `/compact` at ~50% context).

---

## Use Case 2 — Bug fix with a clear repro

**Situation.** A user reports that the cart total is off by one cent on orders with three or more items. You can reproduce it locally. You know it's a rounding issue somewhere in the pricing module.

**Why SDD fits — partially.** A spec/plan/tasks split is overkill for a 20-line fix. But TDD-via-`/implement` is exactly right: you need a failing test that reproduces the bug *before* you touch the code, otherwise you risk fixing the wrong thing or masking the symptom.

**Recommended path.** Skip phases 1-3. Go straight to `/implement` with TDD, then `/review` and `/ship`.

```
/implement

Fix: cart total is off by one cent when 3+ items are in the cart.
Repro: add 3 items priced at 9.99, 9.99, 9.99 — expected total 29.97, actual 29.96.
First write a failing test that reproduces this, then fix.
```

**What happens.**

1. `/implement` writes a failing test that reproduces the off-by-one. (RED)
2. Identifies the root cause (likely floating-point rounding in `sumLineItems`).
3. Writes the minimum fix to make the test pass. (GREEN)
4. Refactors only if the change demands it. (REFACTOR)
5. `/review` checks for regressions, edge cases (empty cart, 1 item, 100 items), and convention drift.
6. `/ship` opens a PR with a `fix(cart): …` conventional commit message.

**Skip the wiki.** Bug fixes rarely produce reusable lessons unless the root cause is architectural. If the fix exposes a systemic issue (e.g. "we use floats for money everywhere"), then run `/sdd:wiki-close-loop` after merge to archive the lesson.

**Anti-pattern.** Don't run `/sdd:run` for a known bug with a clear repro. Phases 1-3 add ceremony without reducing ambiguity — the bug *is* the spec.

---

## Use Case 3 — Batch migration across many files

**Situation.** The team has decided to replace all calls to a deprecated logger (`legacy_log.warn`, `legacy_log.error`, …) with a structured logger (`log.warn({ event, ...ctx })`). There are 80+ call sites across a dozen packages. Doing it by hand is tedious and error-prone; doing it as one PR risks merge hell.

**Why SDD fits — via the migration sub-workflow.** The migration skills are designed for "scan → analyze → transform → validate" patterns where the transformation is mechanical but spans many files.

**Recommended path.** `/migrate` to apply the pattern, then `/review-migration` to validate.

```
/migrate

Replace all calls to legacy_log.* with the new structured logger:
- legacy_log.warn(msg) → log.warn({ event: "<msg-as-slug>" })
- legacy_log.error(msg, err) → log.error({ event: "<msg-as-slug>", err })
Scope: src/**/*.{ts,tsx}. Skip tests.
```

**What happens.**

1. `/migrate` scans the scope for matches and produces a migration plan: which files, which transforms, what the diff looks like.
2. You approve the plan (or push back on edge cases — e.g. "skip the analytics package, it has its own logger contract").
3. `/migrate` applies transforms in batches, running tests between batches to catch regressions early.
4. `/review-migration` does a residual sweep ("are there any `legacy_log` calls left?"), runs the full test suite + build, and produces a quality report.
5. You ship the migration as a single conventional commit (`refactor(logger): migrate to structured logger`) via `/ship`.

**When to use vs `/sdd:run`.** Use `/migrate` when the *transformation rule* is the spec — the work is finding all the places to apply it, not deciding what to do. Use `/sdd:run` when the change requires architectural decisions.

**Anti-pattern.** Don't use `/migrate` for a single-file refactor. The scan/plan ceremony is wasted overhead. Just edit the file.

---

## Use Case 4 — Large feature with many independent tasks (parallel team)

**Situation.** The plan is approved and `/tasks` produced 12 tasks. Six of them touch entirely separate modules (`payments/`, `email/`, `admin-ui/`, `metrics/`, `audit-log/`, `webhooks/`). The other six have dependencies on each other.

**Why SDD fits — via agent teams.** Sequential `/implement` would take ~6× longer than necessary for the independent tasks. Agent teams spawn multiple Claude Code instances that work on disjoint file sets in parallel.

**Recommended path.** `/team-implement` for the independent tasks, then sequential `/implement` for the dependent ones, then `/team-review` for a multi-perspective code review.

**Prerequisite.** `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1` must be set (see [README §Recommended settings](../README.md#recommended-settings)).

```
/team-implement

Run tasks 1-6 in parallel. Each teammate owns one module:
- Teammate A: payments/
- Teammate B: email/
- Teammate C: admin-ui/
- Teammate D: metrics/
- Teammate E: audit-log/
- Teammate F: webhooks/

Each teammate follows TDD strictly. No two teammates may edit the same file.
```

**What happens.**

1. The lead analyzes dependencies and confirms file ownership is disjoint.
2. Six teammates spawn in parallel, each running their own Red → Green → Refactor cycle.
3. The lead monitors progress, runs the full test suite once all teammates report green, then synthesizes results.
4. You then run `/implement` sequentially for tasks 7-12 (dependent on 1-6).
5. `/team-review` spawns specialized reviewers (security, performance, tests, conventions) that challenge each other's findings before producing a unified report.
6. `/ship` opens the PR.

**Sizing rules.** 3-6 teammates is the sweet spot. Each teammate has its own context window, so token costs scale linearly. Three focused teammates outperform five scattered ones. See [`.claude/rules/agent-teams.md`](../.claude/rules/agent-teams.md).

**When to skip teams.** If tasks are sequential or share files, parallelism creates conflicts. Use plain `/implement` and trust that "slower" is also "less coordination overhead."

---

## Choosing a path

| Situation | Path |
|-----------|------|
| New feature from a vague user story | `/sdd:run` |
| New feature, spec already exists | `/plan` → `/tasks` → `/implement` → `/review` → `/ship` |
| New feature, plan already exists | `/tasks` → `/implement` → `/review` → `/ship` |
| Bug fix with clear repro | `/implement` (TDD) → `/review` → `/ship` |
| Config change or one-line tweak | `/ship` directly |
| Pre-ship sanity check on existing branch | `/review` |
| Batch pattern replacement across many files | `/migrate` → `/review-migration` → `/ship` |
| 3+ independent tasks, disjoint files | `/team-implement` → `/team-review` → `/ship` |
| Bug with multiple plausible root causes | `/team-debug` → `/implement` → `/review` → `/ship` |
| Large or critical PR needing deep review | `/team-review` |
| Post-merge: archive lessons to wiki | `/sdd:wiki-close-loop` |

## Related references

- [README.md](../README.md) — installation, settings, full skill catalog
- [`.claude/rules/sdd-workflow.md`](../.claude/rules/sdd-workflow.md) — phase gates
- [`.claude/rules/agent-teams.md`](../.claude/rules/agent-teams.md) — team sizing and conflict avoidance
- [`.claude/rules/wiki-conventions.md`](../.claude/rules/wiki-conventions.md) — `.wiki/` schema and ingestion lifecycle
