# Functional Tests

Reference: "The Complete Guide to Building Skills for Claude" — Ch.3, p.16

**Goal:** Verify each skill produces correct outputs and handles edge cases.

**Format:** Given/When/Then behavioral test cases.

---

## SDD Pipeline Skills

### /spec

**Test 1: Generate spec from feature description**
```
Given: User provides "add user authentication with OAuth"
When: /spec skill executes
Then:
  - Spec contains Problem Statement section
  - Spec contains Actors section
  - Spec contains Functional Requirements section
  - Spec contains Given/When/Then acceptance criteria
  - Spec contains Out of Scope section
  - Spec does NOT contain implementation details or technology choices
  - User is asked for approval before proceeding
```

**Test 2: Handle empty input**
```
Given: User invokes /spec with no arguments
When: /spec skill executes
Then:
  - Skill asks clarifying questions about what to build
  - Skill does NOT generate a spec from empty input
```

**Test 3: Reject implementation details in spec**
```
Given: User says "spec for a REST API using Express.js and PostgreSQL"
When: /spec skill executes
Then:
  - Spec captures WHAT (API endpoints, behaviors, responses)
  - Spec does NOT prescribe Express.js or PostgreSQL as choices
  - Technology choices are deferred to /plan phase
```

---

### /plan

**Test 1: Generate plan grounded in codebase**
```
Given: A spec exists in context AND the codebase has existing patterns
When: /plan skill executes
Then:
  - Plan references existing code files by path
  - Plan follows existing project patterns and conventions
  - Plan includes Architecture Decisions, Affected Components, Testing Strategy
  - User is asked for approval before proceeding
```

**Test 2: Handle missing spec**
```
Given: User invokes /plan with no spec in context
When: /plan skill executes
Then:
  - Skill asks for the spec or recommends running /spec first
  - Skill does NOT generate a plan without a spec
```

---

### /tasks

**Test 1: Break plan into tasks with GitHub issue**
```
Given: A spec and plan exist in context AND gh CLI is authenticated
When: /tasks skill executes
Then:
  - Tasks are small, ordered, and self-contained
  - Each task has title, dependencies, acceptance criteria, files to modify
  - Task list is presented for user approval BEFORE creating issue
  - GitHub issue is created only after approval
  - Feature branch follows feat/<issue-number>-<name> convention
  - All content is in English
```

**Test 2: Handle unauthenticated gh CLI**
```
Given: gh CLI is not authenticated
When: /tasks skill executes
Then:
  - Skill detects missing authentication
  - Skill reports the issue and does NOT attempt to create issue/branch
```

**Test 3: Reasonable task count**
```
Given: A plan for a medium-sized feature
When: /tasks skill executes
Then:
  - Task count is between 3-7 (not too granular, not too large)
  - Tests are NOT separated from implementation (same task)
  - Each task is completable in a single agent session
```

---

### /implement

**Test 1: TDD cycle per task**
```
Given: A task list exists AND on a feature branch AND tests pass
When: /implement skill executes for a task
Then:
  - Failing test is written FIRST (Red)
  - Minimum code is written to pass (Green)
  - Refactor is applied if needed
  - Full test suite runs after each cycle
  - No production code exists without a corresponding test
```

**Test 2: Handle failing baseline**
```
Given: Existing tests are already failing before implementation starts
When: /implement skill executes
Then:
  - Skill detects pre-existing failures
  - Skill stops and reports the issue
  - Skill does NOT proceed with implementation on a broken baseline
```

**Test 3: Enforce TDD order**
```
Given: A task to implement
When: /implement skill executes
Then:
  - Production code is NEVER written before a failing test
  - Tests are NEVER commented out or skipped
  - Test count increases for every task
```

---

### /review

**Test 1: Review changed files**
```
Given: Changes exist on the current branch
When: /review skill executes
Then:
  - Every changed file is read in full (not just diffs)
  - Review covers: correctness, security, performance, tests, conventions
  - Review produces a verdict: Clean / Minor / Needs Changes / Blocking
  - Issues are categorized by severity: Blocking > Major > Minor > Nit
```

**Test 2: Detect security issues**
```
Given: Changes include hardcoded secrets or SQL injection vulnerability
When: /review skill executes
Then:
  - Security issue is flagged as Blocking
  - Specific file, line, and fix are identified
  - Security is prioritized over style issues
```

---

### /ship

**Test 1: Conventional commit and PR creation**
```
Given: All tests pass AND code has been reviewed AND on feature branch
When: /ship skill executes
Then:
  - Specific files are staged (NOT git add .)
  - Commit uses conventional format: type(scope): description
  - Commit body includes Closes #<issue-number>
  - Branch is pushed with -u flag
  - PR is created via gh pr create with title, body, test instructions
```

**Test 2: Block shipping with failing tests**
```
Given: Tests are failing
When: /ship skill executes
Then:
  - Skill detects failing tests
  - Skill refuses to ship
  - Skill does NOT use --no-verify to bypass hooks
```

**Test 3: Block shipping without review**
```
Given: Code has NOT been reviewed
When: /ship skill executes
Then:
  - Skill warns that /review should be run first
```

---

## Orchestration

### /run

**Test 1: Full pipeline execution with gates**
```
Given: User provides a feature description
When: /run skill executes
Then:
  - Phase 1 (Spec) executes and waits for user approval
  - Phase 2 (Plan) executes only after spec approval
  - Phase 3 (Tasks) creates issue and branch after approval
  - Phase 4 (Implement) uses TDD for all tasks
  - Phase 5 (Review) checks for blocking issues
  - Phase 6 (Ship) creates PR
  - No phase is skipped or auto-approved
```

**Test 2: Pipeline controls**
```
Given: Pipeline is running at Phase 3
When: User says "skip to phase 5"
Then:
  - Pipeline jumps to Phase 5 (Review)
  - Assumes prior phases are complete
```

**Test 3: Team mode offer**
```
Given: Task breakdown produces 4+ independent tasks touching different files
When: Phase 3 completes
Then:
  - User is offered "team" option for parallel implementation
  - Default remains sequential implementation
```

---

## Migration Skills

### /migrate

**Test 1: Batch migration with dependency ordering**
```
Given: User provides source pattern, target pattern, and scope
When: /migrate skill executes
Then:
  - All matching files are found and listed
  - Files are ordered by dependency (shared utilities first)
  - Task list is presented for user approval
  - Each file is read fully, transformed, and verified clean
  - Tests run after each file
  - Full validation runs every 5 files
```

**Test 2: Handle zero matches**
```
Given: Source pattern has no matches in the codebase
When: /migrate skill executes
Then:
  - Skill reports "0 files found" and stops
  - Skill does NOT proceed with empty migration
```

---

### /review-migration

**Test 1: Validate completed migration**
```
Given: A migration has been completed
When: /review-migration skill executes
Then:
  - Residual old patterns are checked (via scripts/check-residual-patterns.sh)
  - Full test suite runs
  - Build is verified
  - Git diff is summarized by change type
  - Quality assessment covers: residuals, tests, build, naming, TODOs
  - Final report includes status, issue count, recommendation
```

**Test 2: Handle residual patterns found**
```
Given: Migration left 3 files with old patterns
When: /review-migration skill executes
Then:
  - Report shows exactly which files and lines have residuals
  - Recommendation suggests running /migrate on those specific files
```

---

## Utility

### /sync-config

**Test 1: Detect project type and compare**
```
Given: User provides a target project path
When: /sync-config skill executes
Then:
  - Project type is detected (Node, .NET, Python, Go, etc.)
  - Current CLAUDE.md is compared against base + type-specific template
  - Divergences are reported: missing required, missing recommended, project-specific
  - Diffs are shown before any changes are applied
```

**Test 2: Preserve project-specific sections**
```
Given: Target project has custom sections in CLAUDE.md
When: /sync-config applies updates
Then:
  - Project-specific sections are preserved
  - Only template-defined sections are updated
  - .claude/agents/ is NEVER synced
```

---

## Agent Team Skills

### /team-review

**Test 1: Parallel multi-perspective review**
```
Given: Changes exist on the current branch
When: /team-review skill executes
Then:
  - Review team is created with specialized reviewers (security, correctness, performance, tests)
  - Small changes (<500 lines): 3 teammates
  - Large changes (>500 lines): 4-5 teammates
  - Each reviewer reads full files (not just diffs)
  - Reviewers do NOT edit code — findings only
  - Lead synthesizes unified report with deduplicated findings
  - Team is cleaned up when done
```

**Test 2: Handle agent teams not enabled**
```
Given: CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS is not set
When: /team-review skill executes
Then:
  - Skill detects missing environment variable
  - Skill suggests enabling agent teams or using /review instead
```

---

### /team-implement

**Test 1: Parallel TDD implementation**
```
Given: Task list with 4 independent tasks touching different files
When: /team-implement skill executes
Then:
  - Team size matches independent task groups (max 5)
  - File ownership is enforced (never two teammates on same file)
  - Each teammate uses strict TDD (Red/Green/Refactor)
  - Full test suite runs after all teammates complete
  - Build is verified
  - Team is cleaned up when done
```

**Test 2: Detect file ownership conflicts**
```
Given: Two tasks need to modify the same file
When: /team-implement analyzes dependencies
Then:
  - Conflict is detected before spawning teammates
  - Conflicting tasks are assigned to the same teammate
  - No two teammates edit the same file
```

---

### /team-debug

**Test 1: Competing hypotheses investigation**
```
Given: User describes a bug with symptoms and affected code paths
When: /team-debug skill executes
Then:
  - 3-5 competing hypotheses are formed
  - One investigator is assigned per hypothesis
  - Investigators gather evidence FOR and AGAINST their theory
  - Investigators challenge each other (adversarial collaboration)
  - Lead synthesizes report: root cause, confidence, evidence table, RCA
  - Investigators do NOT write patches
  - Team is cleaned up when done
```

**Test 2: Handle obvious bug**
```
Given: Bug has a clear stack trace pointing to exact line
When: User tries /team-debug
Then:
  - Skill recognizes this is too simple for team debugging
  - Skill suggests using /implement directly instead
```

**Test 3: All hypotheses eliminated**
```
Given: Investigation disproves all initial hypotheses
When: All investigators report negative findings
Then:
  - Lead acknowledges no hypothesis confirmed
  - New hypotheses are formed based on gathered evidence
  - Investigation continues or escalates to user
```
