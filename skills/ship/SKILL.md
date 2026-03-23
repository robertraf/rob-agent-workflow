---
name: ship
description: >
  Commits, pushes, and opens a pull request for completed work. Uses Conventional Commits
  format and gh CLI for PR creation. Use when user says "ship", "create PR", "open pull
  request", "push", "ship it", "commit and PR", or after running /implement.
  Do NOT use without running /review first or with failing tests.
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

Run the pre-ship check script to validate readiness:

```bash
${CLAUDE_SKILL_DIR}/scripts/pre-ship-check.sh [test-command]
```

This checks: feature branch, debug code, secrets, .env files, and optionally runs tests. If any check fails, fix before proceeding.

If the script is not available, verify manually:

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

## Step 4 — Verify repository and push to remote

Before pushing, confirm you are in the correct repository:

```bash
git remote get-url origin   # verify this is the expected repository
```

**In multi-repo projects** (e.g., frontend + backend), show the remote URL to the user and confirm before pushing. A push to the wrong remote is hard to undo and creates confusion.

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

**Language rule:** All commit messages, PR titles, and PR descriptions must be written in English, regardless of the language the user communicates in. This is non-negotiable — Git history and PRs are the shared record across teams and sessions.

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

## Gotchas

These are common failure modes when shipping. Watch for them:

- **Commit messages that describe the diff, not the intent.** "Update auth.ts" tells the reviewer nothing. "fix(auth): reject expired tokens instead of silently renewing" tells them everything. The commit message explains WHY, not WHAT — the diff already shows what.
- **Staging everything with `git add .`** Despite the constraint, Claude defaults to this when there are many files. Always list files explicitly — this forces you to review what's being committed and catches accidental inclusions (.env, debug files, unrelated changes).
- **Vague PR titles.** "Fix bug" or "Update code" are not PR titles. The PR title should read like a changelog entry: "fix(checkout): prevent double-charge when user clicks pay twice."
- **Forgetting `Closes #issue` in PR body.** Without this, the issue stays open after merge and someone has to manually close it. Always extract the issue number from the branch name and include it.
- **Bundling unrelated fixes.** "While I was in there, I also fixed..." creates PRs that are hard to review and hard to revert. If you noticed another bug, note it — don't fix it in this PR.
- **Shipping without running tests first.** Claude sometimes assumes tests pass because they passed during implementation. Dependencies, environment, or other changes may have broken them since. Always re-run before shipping.
- **Pushing to the wrong repository.** In multi-repo projects, always verify `git remote get-url origin` before pushing. A push to the wrong remote creates duplicate branches and confusion. Use absolute paths for all git operations when working across repos.
- **Writing commits or PR descriptions in the user's language.** Even if the user communicates in Spanish, Portuguese, or another language, all commit messages, PR titles, and PR bodies must be in English. Git history is the shared record — it must be universally readable.

---

## Important constraints

- **Never ship with failing tests.**
- **Never use `--no-verify`** to skip pre-commit hooks. Fix the issue instead.
- **Never `git add .` or `git add -A`** without reviewing what's being staged.
- **One PR per feature/issue.** Don't bundle unrelated changes.

---

## On-demand hook

This skill includes a PreToolUse hook script that blocks dangerous git operations:

```
scripts/block-dangerous-git.sh
```

Blocks: `git push --force`, `git reset --hard`, `git add .`, `--no-verify`.

To activate it project-wide, add to your `settings.json`:

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": ["skills/ship/scripts/block-dangerous-git.sh"]
      }
    ]
  }
}
```
