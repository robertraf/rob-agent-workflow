---
globs: "**"
---

# Git and PR Conventions

## Branch naming

- Feature branches: `feat/{issue-number}-{short-kebab-description}`
- Example: `feat/42-add-user-auth`

## Conventional commits

Format: `type(scope): description`

Types: `feat`, `fix`, `docs`, `style`, `refactor`, `test`, `chore`, `ci`

## Pull requests

- PR title: imperative, descriptive, in English
- PR body: what changed, why, how to test, closes `#{issue-number}`
- Use `gh pr create` for all PR operations
