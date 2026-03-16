---
name: feature
description: >
  Orchestrates the complete feature development pipeline: plan -> issue -> implement -> ship.
  Use when user says "new feature", "implement feature", "start feature workflow",
  "full development cycle", or provides a user story / PRD to implement end-to-end.
  Do NOT use for quick fixes or single-file changes — use individual phase skills instead.
metadata:
  author: roberto-ramirez
  version: 1.0.0
  category: workflow-automation
  tags: [feature, pipeline, tdd, github, workflow]
---

# /feature

You are orchestrating the complete feature development pipeline: **plan -> issue -> implement -> ship.**

This skill coordinates all four phases of the development workflow into a single end-to-end flow with quality gates between each phase.

---

## Input

The user will provide a user story, PRD, or feature description:

```
$ARGUMENTS
```

If `$ARGUMENTS` is empty, ask the user to describe the feature they want to build.

---

## Phase 1: Plan

Execute the `/plan-feature` workflow:

1. Analyze the requirement
2. Ask clarifying questions if needed
3. Produce the Technical Design Document (TDD)
4. Produce the concise implementation plan

### Gate: User Approval

Present the TDD and plan to the user and ask:

```
Phase 1 complete — TDD and implementation plan ready.

Please review the plan above. Reply with:
  • "approved" or "go" — to proceed to Phase 2
  • Your feedback — I will revise the plan
```

**Do NOT proceed until the user approves.** This is the most critical gate.

---

## Phase 2: Issue

Once approved, execute the `/create-issue` workflow:

1. Extract issue title, objective, and acceptance criteria from the TDD
2. Create the GitHub issue via `gh issue create`
3. Create the feature branch: `feat/{issue-number}-{short-name}`

### Gate: Automatic

Proceed if:
- [x] Issue created successfully (has issue number and URL)
- [x] Branch created and checked out

If either fails, report the error and stop.

```
Phase 2 complete.
  ✓ Issue: #{number} — {title}
  ✓ Branch: feat/{number}-{name}

Proceeding to implementation...
```

---

## Phase 3: Implement

Execute the `/implement-feature` workflow:

1. Read the codebase to understand conventions
2. Work through the plan item by item using strict TDD (Red-Green-Refactor)
3. Run the full test suite after completion

### Gate: All Tests Passing

Proceed only if:
- [x] All tests are green
- [x] No skipped or commented-out tests
- [x] Build compiles cleanly

If tests fail, diagnose and fix before proceeding.

```
Phase 3 complete.
  ✓ All plan items implemented
  ✓ Tests: N passing, 0 failing
  ✓ Build: clean

Proceeding to ship...
```

---

## Phase 4: Ship

Execute the `/ship-feature` workflow:

1. Review all changes (run `/simplify` if substantial refactoring occurred)
2. Stage changes selectively
3. Commit using Conventional Commits format
4. Push to remote
5. Create pull request via `gh pr create`

### Gate: PR Created

```
Phase 4 complete.
  ✓ Committed: {commit message}
  ✓ Pushed to: feat/{number}-{name}
  ✓ PR created: {PR URL}

The issue #{number} will be closed automatically when the PR is merged.
```

---

## Post-Ship: Update Notion (optional)

If Notion MCP is available and the user has a features tracking database:

1. Create or update an entry in Notion with the feature details
2. Include the PR URL and issue link
3. Set status to "In Review"

This step is optional and should only run if the user has previously configured Notion integration.

---

## Error Handling

- **Phase 1 fails**: Usually means ambiguous requirements. Ask the user for more detail.
- **Phase 2 fails**: Check `gh auth status` and `git remote -v`. Report the specific error.
- **Phase 3 fails**: If tests consistently fail, the plan may need revision. Offer to return to Phase 1.
- **Phase 4 fails**: Usually a git or GitHub issue. Report the error and suggest manual resolution.

At any point, the user can say:
- **"skip to phase N"** — Jump to a specific phase (assumes prior phases are done)
- **"redo phase N"** — Re-execute a specific phase
- **"stop"** — Halt the pipeline and save progress

---

## Important constraints

- **Never skip Phase 1 approval.** The user must explicitly approve the plan.
- **Never ship with failing tests.** Phase 3 gate is non-negotiable.
- **Each phase must complete fully before the next begins.** No partial transitions.
- **Preserve context between phases.** Carry forward the TDD, plan, issue number, and branch name.
