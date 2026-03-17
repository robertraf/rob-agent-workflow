---
name: tasks
description: >
  Breaks a spec and plan into small, ordered, self-contained tasks. Each task is
  completable in a single agent session with tests. Creates a GitHub issue and feature
  branch. Use when user says "break into tasks", "create tasks", "task breakdown",
  "decompose", "create issue", or after running /plan.
  Requires gh CLI authenticated and a Git repository.
allowed-tools: Read, Glob, Grep, Bash
argument-hint: "[path to plan or plan content]"
metadata:
  author: roberto-ramirez
  version: 1.0.0
  category: sdd
  tags: [tasks, decomposition, github, sdd]
---

# /tasks

You are breaking down the plan into executable tasks: **Divide and conquer.**

Each task must be self-contained and unambiguous. The agent should not need to make assumptions or search for missing context. If a task requires the agent to guess, it's not ready yet.

---

## Input

You need the spec and plan from `/spec` and `/plan`. If they are not in context:

```
$ARGUMENTS
```

If `$ARGUMENTS` is empty and no spec/plan is in context, ask the user to paste them before continuing.

---

## Step 1 — Verify prerequisites

```bash
gh auth status          # GitHub CLI authenticated
git remote -v           # Has a GitHub remote
git branch --show-current  # On a clean branch
```

If any check fails, report and stop.

---

## Step 2 — Break the plan into tasks

From the plan, create an ordered task list. Each task must be:

- **Self-contained**: All context needed is embedded in the task description
- **Single-session**: Completable in one agent session (roughly one commit's worth of work)
- **Testable**: Produces a verifiable change with tests
- **Ordered by dependency**: Tasks that others depend on come first
- **Parallelizable where possible**: Note which tasks can run concurrently

### Task format

```
### Task N: [imperative description]

**Depends on:** [task numbers, or "none"]
**Parallel:** [yes/no — can run alongside other tasks]

**What to do:**
1. [specific action]
2. [specific action]
3. [specific action]

**Acceptance criteria:**
- [ ] [testable criterion from spec]
- [ ] [testable criterion]
- [ ] Tests pass

**Files to create/modify:**
- `path/to/file` — [what changes]
```

### Guidelines for good tasks

- A task should touch **one concern**. "Add the data model AND the API endpoint AND the tests" is too big. Split it.
- Each task should leave the codebase in a **working state**. No half-finished features.
- Include **test writing** in the same task as the feature it tests — don't separate "write code" from "write tests."
- If the plan has N steps, you likely need N±2 tasks. Don't inflate artificially.
- Check: is the agent creating unnecessary abstractions? Could 3 tasks become 2?

---

## Step 3 — Present the task list for review

Show the complete task list and ask the user:

```
Task breakdown complete — N tasks identified.

  Task 1: [title]
  Task 2: [title] (depends on 1)
  Task 3: [title] (parallel with 2)
  ...

Parallelism: Tasks [X, Y] can run concurrently.
Estimated commits: N

Review the tasks above. Reply with:
  • "go" — to create the GitHub issue and branch
  • Your feedback — I will revise the breakdown
```

**Do NOT create the issue until the user approves the task breakdown.**

---

## Step 4 — Create GitHub issue

Once approved, create the GitHub issue with the full spec, plan, and task checklist:

```bash
gh issue create \
  --title "<imperative title from spec>" \
  --body "## Spec

<functional spec summary — objective + acceptance criteria>

## Plan

<technical plan summary — architecture decisions + affected components>

## Tasks

- [ ] Task 1: [title]
- [ ] Task 2: [title]
- [ ] Task 3: [title]
...

## References

- Spec produced by: /spec
- Plan produced by: /plan" \
  --label "<feature|bug|chore>"
```

Capture the issue number and URL.

---

## Step 5 — Create the feature branch

```bash
git checkout -b feat/<issue-number>-<short-kebab-name>
```

Where:
- `<issue-number>` is the GitHub issue number
- `<short-kebab-name>` is a 2-5 word kebab-case summary

---

## Step 6 — Confirm

```
✓ Tasks: N tasks defined
✓ Issue: #<number> — <title> (<URL>)
✓ Branch: feat/<number>-<name>

──────────────────────────────────────────────
Next steps:

  1. Run /clear  (fresh context for implementation)
  2. Enable auto-accept mode
  3. Run /implement  (paste the tasks if asked)
──────────────────────────────────────────────
```

---

## Gotchas

These are common failure modes when breaking down tasks. Watch for them:

- **Separating tests from implementation.** "Task 3: Write tests for the new service" as a standalone task is wrong. Tests and implementation belong in the same task — that's how TDD works.
- **Tasks that aren't self-contained.** If a task says "continue from Task 2" or "using the service created in Task 1" without describing what that service does, the implementing agent will guess. Embed all needed context.
- **Too many micro-tasks.** If you have 12 tasks for a feature that touches 4 files, you've over-decomposed. The coordination overhead will exceed the benefit. Aim for 3-7 tasks for most features.
- **Overlapping file ownership.** Two tasks that both modify `src/services/auth.ts` will create merge conflicts when parallelized. Restructure so each task owns distinct files.
- **Wrong dependency order.** Data models and interfaces should come before the code that uses them. If Task 3 depends on Task 1's types but you didn't mark the dependency, the implementing agent will fail.
- **Inflating tasks to match plan steps.** Not every plan step needs its own task. If two plan steps touch the same file and make sense together, combine them.

---

## Important constraints

- **Every task must be self-contained.** If you remove all other tasks, a developer should still understand exactly what this one requires.
- **Don't create busywork tasks.** "Set up project structure" or "create boilerplate" are not tasks unless they involve real decisions.
- **Tasks are the last checkpoint.** After this, code gets written. Make sure the breakdown is pragmatic.
- **The user must approve before creating the issue.** The task breakdown is the contract.
