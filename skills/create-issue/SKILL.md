---
name: create-issue
description: >
  Creates a GitHub issue and feature branch from a TDD and implementation plan.
  Use when user says "create issue", "open issue", "create ticket", "make GitHub issue",
  or after running /plan-feature. Requires a TDD and plan in context, gh CLI authenticated.
  Do NOT use for issues unrelated to a planned feature.
metadata:
  author: roberto-ramirez
  version: 2.0.0
  category: workflow-automation
  tags: [github, issue, branch, workflow]
---

# /create-issue

You are executing Phase 2 of the h4b-dev development workflow: **Create a GitHub issue and feature branch from the current plan.**

---

## Prerequisites

You need the TDD and implementation plan from Phase 1 in the current context. If they are not present, ask the user to paste the plan before continuing.

You also need:
- The current Git repository remote set to a GitHub repo (verify with `git remote -v`)
- `gh` CLI authenticated (verify with `gh auth status`)

---

## Step 1 — Determine issue details

From the TDD and plan, extract:

- **Title:** Imperative, descriptive, in English. No "Add" prefix is mandatory but use imperative mood consistently. Example: `"Implement user preferences API"`, `"Fix race condition in session renewal"`.
- **Objective:** One sentence from the TDD's Objective section.
- **Acceptance criteria:** Derived from the TDD's affected components and implementation plan steps. Format as a checklist.
- **Type:** Choose one — `feature`, `bug`, or `chore`.

---

## Step 2 — Create the GitHub issue

Run the following (adjust body as appropriate):

```bash
gh issue create \
  --title "<imperative title>" \
  --body "## Objective

<one sentence from TDD>

## Acceptance Criteria

- [ ] Criterion 1
- [ ] Criterion 2
- [ ] All tests pass

## Implementation Plan

<numbered list from Phase 1>

## References

- TDD produced by: /plan-feature" \
  --label "<feature|bug|chore>"
```

Capture the issue number and URL from the output.

---

## Step 3 — Create the feature branch

```bash
git checkout -b feat/<issue-number>-<short-kebab-name>
```

Where:
- `<issue-number>` is the GitHub issue number (e.g., `42`)
- `<short-kebab-name>` is a 2–5 word kebab-case summary of the feature (e.g., `user-preferences-api`)

Example: `feat/42-user-preferences-api`

---

## Step 4 — Confirm and remind

Report to the user:

```
✓ Issue created: <issue URL>
✓ Branch created: feat/<issue-number>-<short-kebab-name>

──────────────────────────────────────────────────
⚠  IMPORTANT — Before implementing:

   1. Run /clear  (clears context for a fresh session)
   2. Enable auto-accept mode in Claude Code
   3. Run /implement-feature  (paste the plan if asked)
──────────────────────────────────────────────────
```

Do not proceed with any implementation. Your work ends here.
