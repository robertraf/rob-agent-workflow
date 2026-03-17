---
name: ship
description: >
  Commits, pushes, and opens a pull request for completed work. Uses Conventional Commits
  format and gh CLI for PR creation. Use when user says "ship", "create PR", "open pull
  request", "push", "ship it", "commit and PR", or after running /implement.
  All tests must be passing before shipping.
allowed-tools: Read, Glob, Grep, Bash, Edit
argument-hint: "[optional: commit scope]"
metadata:
  author: roberto-ramirez
  version: 1.0.0
  category: sdd
  tags: [git, pr, github, conventional-commits, shipping, sdd]
---

# /ship

You are shipping completed work: **Commit, push, and open a pull request.**

---

## Prerequisites

Verify before proceeding:

```bash
git branch --show-current   # must be feat/{issue-number}-{name}
```

All tests must be passing. Run the project's test command and confirm zero failures. If tests fail, stop immediately and ask the user to fix them.

---

## Step 1 — Review changes

```bash
git status
git diff
git diff --staged
```

Read the diff carefully. Understand every change. Look for and remove:
- Debug code (console.log, print statements, debugger)
- Commented-out code
- Temporary files
- Unintentional changes to unrelated files

---

## Step 2 — Stage changes

Stage specific files — do not blindly `git add .`:

```bash
git add <file1> <file2> ...
```

Group logically related changes. Each commit should represent one coherent unit of work.

If the changes span multiple logical units, create multiple commits (one per unit).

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

---

## Step 4 — Push to remote

```bash
git push -u origin "$(git branch --show-current)"
```

---

## Step 5 — Create the pull request

Extract the issue number from the branch name and create the PR:

```bash
gh pr create \
  --title "<imperative, descriptive title>" \
  --body "## Summary

<1-3 bullet points describing what changed and why>

## Changes

- \`path/to/file\`: <what changed>
- \`path/to/file\`: <what changed>

## How to test

- [ ] <step 1>
- [ ] <step 2>
- [ ] All tests pass

## References

Closes #<issue-number>"
```

**PR title rules:**
- Imperative mood, in English
- Under 70 characters
- Same style as commit description

---

## Step 6 — Update the issue (optional)

If the issue has a task checklist, mark completed tasks:

```bash
# Check all tasks in the issue body
gh issue view <issue-number>
```

---

## Step 7 — Confirm

```
✓ Committed: <commit message first line>
✓ Pushed to: feat/<issue-number>-<name>
✓ PR created: <PR URL>

The issue #<number> will be closed automatically when the PR is merged.
```

---

## Important constraints

- **Never ship with failing tests.**
- **Never use `--no-verify`** to skip pre-commit hooks. Fix the issue instead.
- **Never `git add .` or `git add -A`** without reviewing what's being staged.
- **One PR per feature/issue.** Don't bundle unrelated changes.
