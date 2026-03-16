# Feature Workflow Phases

Detailed reference for each phase of the `/feature` pipeline, including gates, expected outputs, and error handling.

---

## Phase 1: Plan (`/plan-feature`)

### Purpose
Analyze the user story or PRD and produce a Technical Design Document (TDD) with a concrete implementation plan.

### Inputs
- User story, PRD, or feature description
- Current codebase context (read relevant files)

### Outputs
- Technical Design Document (TDD):
  - Objective
  - Affected components/layers
  - Key technical decisions with rationale
  - Risks and open questions
- Numbered implementation plan (imperative, dependency-ordered steps)

### Gate: User Approval
- **Required**: The user must explicitly approve the plan
- **Retry**: If the user provides feedback, revise and re-present
- **Block**: Do not proceed to Phase 2 without approval

### Common issues
- Ambiguous requirements → ask clarifying questions
- Too many unknowns → recommend a spike/investigation before planning
- Scope too large → suggest splitting into multiple features

---

## Phase 2: Issue (`/create-issue`)

### Purpose
Create a GitHub issue from the approved plan and set up the feature branch.

### Inputs
- Approved TDD and implementation plan from Phase 1
- GitHub repository (from `git remote -v`)
- Authenticated `gh` CLI

### Outputs
- GitHub issue (number + URL) with:
  - Title (imperative mood)
  - Objective
  - Acceptance criteria (checklist)
  - Implementation plan
- Feature branch: `feat/{issue-number}-{short-name}`

### Gate: Automatic
- Proceed if issue and branch created successfully
- Fail if `gh` CLI errors or git operations fail

### Common issues
- `gh auth` not authenticated → prompt user to run `gh auth login`
- Remote not set → check `git remote -v`
- Branch naming conflict → increment or adjust name

---

## Phase 3: Implement (`/implement-feature`)

### Purpose
Implement the feature using strict Test-Driven Development.

### Inputs
- Implementation plan from Phase 1
- Active feature branch from Phase 2
- Codebase context

### Outputs
- All plan items implemented
- All tests passing (new + existing)
- Clean build

### Gate: All Tests Passing
- **Required**: Zero test failures, zero skipped tests related to the feature
- **Retry**: If tests fail, diagnose and fix before proceeding
- **Block**: Do not proceed to Phase 4 with any red tests

### TDD Rules (non-negotiable)
1. Red → Write failing test first
2. Green → Minimum code to pass
3. Refactor → Clean up, re-run tests
4. Repeat → Next behavior

### Common issues
- Test is hard to write → design may need revision (return to Phase 1)
- Unexpected dependency → add to plan and implement first
- Flaky existing tests → note them but do not mask with skips

---

## Phase 4: Ship (`/ship-feature`)

### Purpose
Commit, push, and create a pull request.

### Inputs
- Completed implementation with all tests green
- Feature branch with all changes

### Outputs
- Git commit(s) using Conventional Commits format
- Branch pushed to remote
- Pull request created with:
  - Descriptive title
  - Summary of changes
  - How to test
  - `Closes #{issue-number}`

### Gate: PR Created
- Succeed when PR URL is returned
- Fail if push or PR creation fails

### Pre-commit checks
1. Review diff for unintentional changes (debug code, temp files)
2. Run `/simplify` for substantial implementations
3. Stage files selectively (not `git add .`)

### Common issues
- Pre-commit hooks fail → fix the issue, don't skip with `--no-verify`
- Push rejected → pull and rebase, or check branch protection rules
- PR template missing info → ensure all sections are filled

---

## Post-Ship: Notion Update (optional)

### Purpose
Track the feature in Notion for team visibility.

### Prerequisites
- Notion MCP available and authenticated
- User has a features/tasks database in Notion

### Actions
1. Search for existing page matching the feature
2. If found → update status to "In Review", add PR link
3. If not found → create new page with feature details
4. Set fields: title, status, PR URL, issue URL, date

### This step is skipped if:
- Notion MCP is not available
- User has not configured Notion integration
- User explicitly says to skip
