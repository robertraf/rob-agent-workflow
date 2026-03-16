# Spec Driven Development — Methodology Reference

## Core Principle

AI coding agents don't fail because the model is weak. They fail because the instructions are ambiguous. SDD eliminates ambiguity systematically through four steps.

## The Four Steps

### 1. Specify (WHAT)
- Functional, technology-agnostic
- Given/When/Then acceptance criteria
- Defines behavior, not implementation
- The agent writes the spec, the human reviews and corrects

### 2. Plan (HOW)
- Technical layer: architecture, data models, testing strategy
- Grounded in the actual codebase (reads existing patterns)
- Where developer expertise matters most
- References existing conventions, doesn't invent new ones

### 3. Tasks (DIVIDE)
- Small, ordered, self-contained
- Each completable in one agent session
- Each produces a verifiable change with tests
- Parallelizable where dependencies allow

### 4. Implement (BUILD)
- One task at a time
- Strict TDD: Red → Green → Refactor
- The agent has everything it needs — no guessing

## Maturity Levels

| Level | Name | Description |
|-------|------|-------------|
| 1 | Spec-First | Write spec before coding, discard after delivery |
| 2 | Spec-Anchored | Spec lives in repo, evolves with code |
| 3 | Spec-as-Source | Spec is primary artifact, code regenerated to match |

## When NOT to use full SDD

- Quick bug fixes (just use /implement)
- Config changes (just use /ship)
- Single-file changes
- Exploratory prototyping

## Key Insight

> "It's far easier to correct a spec than to write it from scratch."

Use the agent to draft specs. Your job is review and correction, not authoring from zero.
