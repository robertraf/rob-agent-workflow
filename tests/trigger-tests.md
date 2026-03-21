# Triggering Tests

Reference: "The Complete Guide to Building Skills for Claude" — Ch.3, p.15

**Goal:** Ensure each skill loads at the right times.

**How to test:** Run each query in Claude Code and verify the correct skill is loaded (shown in the system prompt). Check that unrelated queries do NOT trigger the skill.

---

## SDD Pipeline Skills

### /spec

**Should trigger:**
- "Write a spec for user authentication"
- "Define requirements for a shopping cart feature"
- "What should this feature do?"
- "Specify the acceptance criteria for file uploads"

**Should NOT trigger:**
- "How should I architect the database?" (plan)
- "Write the code for login" (implement)
- "Plan the technical implementation" (plan)

---

### /plan

**Should trigger:**
- "Plan how to build this feature"
- "Create a technical plan for the auth system"
- "How should we architect this?"
- "Design the solution for the spec above"

**Should NOT trigger:**
- "Write a functional spec" (spec)
- "Implement the feature" (implement)
- "Create tasks from this plan" (tasks)

---

### /tasks

**Should trigger:**
- "Break this into tasks"
- "Create tasks from the plan"
- "Decompose this into implementable pieces"
- "Create a GitHub issue for this work"

**Should NOT trigger:**
- "Write a technical plan" (plan)
- "Start implementing" (implement)
- "Review my code" (review)

---

### /implement

**Should trigger:**
- "Implement the tasks"
- "Start coding task 1"
- "TDD this feature"
- "Build it"

**Should NOT trigger:**
- "Write a spec for this" (spec)
- "Plan the architecture" (plan)
- "Ship the code" (ship)

---

### /review

**Should trigger:**
- "Review my code"
- "Check these changes before I ship"
- "Code review the current branch"
- "Review before creating the PR"

**Should NOT trigger:**
- "Review the spec" (spec-reviewer agent)
- "Review the migration results" (review-migration)
- "Ship the code" (ship)

---

### /ship

**Should trigger:**
- "Ship it"
- "Create a PR"
- "Open a pull request for this work"
- "Commit and push these changes"

**Should NOT trigger:**
- "Review the code first" (review)
- "Write more tests" (implement)
- "Break this into tasks" (tasks)

---

## Orchestration

### /sdd

**Should trigger:**
- "New feature: add user profiles"
- "Build this end to end from this PRD"
- "Full development cycle for notifications"
- "Start a new feature from this user story"

**Should NOT trigger:**
- "Fix this one-line bug" (too small for SDD)
- "Update the README" (simple edit)
- "Change the config value" (simple edit)

---

## Migration Skills

### /migrate

**Should trigger:**
- "Migrate all files from CommonJS to ESM"
- "Batch migration of old API to new API"
- "Convert all class components to hooks"
- "Replace pattern across all files in src/"

**Should NOT trigger:**
- "Refactor this single file" (too small)
- "Review the migration results" (review-migration)
- "Change one import" (too small)

---

### /review-migration

**Should trigger:**
- "Validate the migration is complete"
- "Check if all old patterns are gone"
- "Verify the batch changes worked"
- "Review the migration results"

**Should NOT trigger:**
- "Migrate the files" (migrate)
- "Review my code changes" (review)
- "Ship the changes" (ship)

---

## Utility

### /sync-config

**Should trigger:**
- "Sync CLAUDE.md across my projects"
- "Standardize configs between repos"
- "Check config consistency across projects"
- "Update CLAUDE.md to match the template"

**Should NOT trigger:**
- "Write a CLAUDE.md from scratch" (not sync)
- "Review my code" (review)
- "Migrate files" (migrate)

---

## Agent Team Skills

### /team-review

**Should trigger:**
- "Do a thorough team review of this PR"
- "Parallel code review with multiple perspectives"
- "Deep multi-perspective review of these changes"
- "Use agent teams to review security and performance"

**Should NOT trigger:**
- "Quick review of this small change" (review)
- "Review the spec" (spec-reviewer)
- "Implement in parallel" (team-implement)

---

### /team-implement

**Should trigger:**
- "Implement these 5 tasks in parallel"
- "Team implement the independent tasks"
- "Use agent teams to build the modules"
- "Parallel implementation of the task list"

**Should NOT trigger:**
- "Implement task 1" (implement — sequential)
- "Review the code" (review)
- "Debug this issue" (team-debug)

---

### /team-debug

**Should trigger:**
- "Debug this with competing hypotheses"
- "Parallel investigation of this intermittent bug"
- "Team debug: random 500 errors in production"
- "Use agent teams to investigate the root cause"

**Should NOT trigger:**
- "Fix this obvious typo" (too simple)
- "The error says TypeError at line 42" (clear stack trace)
- "Implement a new feature" (implement)
