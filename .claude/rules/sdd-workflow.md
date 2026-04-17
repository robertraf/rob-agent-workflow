---
globs: skills/run/** skills/spec/** skills/plan/** skills/ship/** skills/wiki-ingest/** skills/wiki-close-loop/**
---

# SDD Workflow Rules

## SDD Methodology

The core insight: AI coding agents fail because instructions are ambiguous, not because the model is weak.

## Pipeline phases

1. **Spec** (`/spec`) — WHAT to build. Functional, technology-agnostic. Given/When/Then acceptance criteria. Consults `.wiki/` for prior specs.
2. **Plan** (`/plan`) — HOW to build it. Architecture decisions grounded in the actual codebase. Consults `.wiki/` for prior plans.
3. **Tasks** (`/tasks`) — DIVIDE. Small, ordered, self-contained, parallelizable.
4. **Implement** (`/implement`) — BUILD. TDD per task. Red → Green → Refactor.
5. **Review** (`/review`) — CHECK. Code review for bugs, security, performance, conventions.
6. **Ship** (`/ship`) — DELIVER. Conventional commits, PR via `gh`. Optionally ingests preliminary artifacts (spec/plan/tasks) to `.wiki/`.
7. **Close-loop** (`/sdd:wiki-close-loop`) — CONSOLIDATE. Post-merge, archive review findings and lessons learned to `.wiki/`, cross-linked to the preliminary entries.

## `/ship` is NOT terminal

The PR is a live artifact until it merges. Review comments, CI failures, and post-review commits are expected between `/ship` and the merge. Phase 7 runs **after** merge and is **always manual** — there is no automatic hook. This is intentional: lessons are captured only when the user explicitly wants them archived.

## Phase gates

- Do NOT skip phases 1-6. Each reduces ambiguity for the next.
- Phase 7 is optional but recommended for non-trivial features — the wiki compounds value only if it is actually fed.
- A spec must be approved before planning.
- A plan must be approved before task breakdown.
- Tasks must be created as GitHub issues before implementation.
- All tests must pass before shipping.
- Code must be reviewed (`/review`) before shipping.
- Phase 7 runs only after the PR is merged; warnings apply otherwise.

## Quality checks

- Use `/spec` → `spec-reviewer` agent for spec review before approval.
- Use `/plan` → `plan-reviewer` agent for plan review before approval.
- Use `/review` after implementation to catch bugs, security issues, and convention violations.
- Each task must be completable in a single agent session with tests.

## Wiki integration

See `.claude/rules/wiki-conventions.md` for the repo-scoped `.wiki/` knowledge base. `/spec` and `/plan` consult it via `skills/wiki-ingest/scripts/wiki-query.sh` before starting work. `/ship` (Step 9) and `/sdd:wiki-close-loop` feed it. All ingestion is opt-in.
