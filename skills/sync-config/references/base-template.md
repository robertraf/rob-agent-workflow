# Base CLAUDE.md Template

This template defines sections that every project CLAUDE.md should have, regardless of language or framework. The `/sync-config` skill compares project CLAUDE.md files against this template.

Sections marked `[REQUIRED]` must exist. Sections marked `[RECOMMENDED]` should exist but are not blockers.

---

## Required Sections

### [REQUIRED] What this project is

One paragraph describing the project. Helps Claude understand the domain and make better suggestions.

```markdown
## What this project is

[Project name] is a [type of project] that [what it does]. It is used by [who uses it] to [primary use case].
```

### [REQUIRED] Key conventions

Project-wide rules that Claude must follow. These override Claude's defaults.

```markdown
## Key conventions

- [Convention 1: e.g., "All public APIs must have JSDoc/XML doc comments"]
- [Convention 2: e.g., "Use conventional commits for all commits"]
- [Convention 3: e.g., "Tests go in __tests__/ directories, not alongside source"]
```

### [REQUIRED] Testing

How to run tests and what testing patterns to follow.

```markdown
## Testing

- Run all tests: `[test command]`
- Run single test: `[single test command]`
- Test framework: [framework name]
- Coverage: [threshold if any]
```

### [REQUIRED] Building

How to build the project.

```markdown
## Building

- Build: `[build command]`
- Dev server: `[dev command, if applicable]`
- Lint: `[lint command, if applicable]`
```

---

## Recommended Sections

### [RECOMMENDED] Session management

```markdown
## Session management

- Use `/compact` at ~50% context — don't wait for auto-compact.
- Use subagents to offload review and keep main context clean.
- Break tasks small enough to complete in under 50% context usage.
```

### [RECOMMENDED] Project structure

Brief overview of the directory layout so Claude knows where things go.

```markdown
## Project structure

- `src/` — source code
- `tests/` — test files
- `docs/` — documentation
```

### [RECOMMENDED] Common tasks

Recipes for frequent operations.

```markdown
## Common tasks

- Add a new feature: [steps or skill to use]
- Fix a bug: [steps or skill to use]
- Deploy: [steps]
```
