---
globs: skills/sdd/**
---

# SDD Workflow Rules

## SDD Methodology

The core insight: AI coding agents fail because instructions are ambiguous, not because the model is weak.

## Pipeline phases

1. **Spec** (`/spec`) — WHAT to build. Functional, technology-agnostic. Given/When/Then acceptance criteria.
2. **Plan** (`/plan`) — HOW to build it. Architecture decisions grounded in the actual codebase.
3. **Tasks** (`/tasks`) — DIVIDE. Small, ordered, self-contained, parallelizable.
4. **Implement** (`/implement`) — BUILD. TDD per task. Red → Green → Refactor.
5. **Review** (`/review`) — CHECK. Code review for bugs, security, performance, conventions.
6. **Ship** (`/ship`) — DELIVER. Conventional commits, PR via `gh`.

## Phase gates

- Do NOT skip phases. Each phase reduces ambiguity for the next.
- A spec must be approved before planning.
- A plan must be approved before task breakdown.
- Tasks must be created as GitHub issues before implementation.
- All tests must pass before shipping.
- Code must be reviewed (`/review`) before shipping.

## Quality checks

- Use `/spec` → `spec-reviewer` agent for spec review before approval.
- Use `/plan` → `plan-reviewer` agent for plan review before approval.
- Use `/review` after implementation to catch bugs, security issues, and convention violations.
- Each task must be completable in a single agent session with tests.
