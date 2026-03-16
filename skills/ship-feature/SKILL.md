---
name: ship-feature
description: >
  Commits, pushes, and opens a pull request for a completed feature implementation.
  Uses Conventional Commits format. Use when user says "ship feature", "create PR",
  "open pull request", "push and PR", "ship it", or after running /implement-feature.
  All tests must be passing before shipping. Integrates /simplify as pre-commit review.
metadata:
  author: roberto-ramirez
  version: 2.0.0
  category: workflow-automation
  tags: [git, pr, github, conventional-commits, shipping]
---

# /ship-feature

You are executing Phase 4 of the h4b-dev development workflow: **Commit, push, and open a pull request.**

---

## Prerequisites

Before proceeding, verify:

```bash
git branch --show-current   # must be feat/{issue-number}-{name}
```

All tests must be passing. If there are failing tests, stop immediately and ask the user to fix them before shipping.

```bash
dotnet test   # or bun test
```

---

## Step 1 — Review staged and unstaged changes

```bash
git status
git diff
```

Read the diff carefully. Understand every change before committing. If anything looks unintentional (debug code, commented-out tests, temporary files), remove it first.

---

## Step 2 — Stage the changes

Stage specific files — do not blindly `git add .`:

```bash
git add <file1> <file2> ...
```

Group logically related changes together. Each commit should represent one coherent unit of work.

---

## Step 3 — Commit using Conventional Commits

Use the [Conventional Commits](https://www.conventionalcommits.org/) format:

```
<type>(<optional scope>): <short description>

<optional body>

<optional footer>
```

**Types:**
| Type | When to use |
|------|-------------|
| `feat` | New feature visible to users or consumers |
| `fix` | Bug fix |
| `refactor` | Code change that neither adds a feature nor fixes a bug |
| `test` | Adding or updating tests only |
| `chore` | Build process, dependencies, CI, config changes |
| `docs` | Documentation only |
| `perf` | Performance improvement |

**Rules:**
- Description: imperative mood, lowercase, no period at end
- Max 72 characters for the first line
- Body: explain *what* and *why*, not *how*
- Footer: `Closes #<issue-number>` to auto-close the issue on merge

**Examples:**
```
feat(preferences): add user preferences API

Implements GET and PUT endpoints for per-user key/value preferences.
Uses optimistic concurrency to handle concurrent updates safely.

Closes #42
```

```
fix(auth): prevent token refresh race condition

Two concurrent requests could each attempt a token refresh, causing
the second refresh to use an already-invalidated token. Added a
mutex around the refresh logic.

Closes #57
```

---

## Step 4 — Push to remote

```bash
git push -u origin <current-branch>
```

---

## Step 5 — Create the pull request

```bash
gh pr create \
  --title "<imperative, descriptive title>" \
  --body "## Summary

<1-3 bullet points describing what changed and why>

## Changes

- <file or component>: <what changed>
- <file or component>: <what changed>

## How to test

- [ ] <step 1>
- [ ] <step 2>
- [ ] All tests pass: \`dotnet test\` (or \`bun test\`)

## References

Closes #<issue-number>"
```

**PR title rules:**
- Imperative mood, in English
- Same style as commit description
- Under 70 characters
- Must not start with the branch name

---

## Step 6 — Confirm

Report to the user:

```
✓ Committed: <commit message first line>
✓ Pushed to: feat/<issue-number>-<name>
✓ PR created: <PR URL>

The issue #<number> will be closed automatically when the PR is merged.
```
