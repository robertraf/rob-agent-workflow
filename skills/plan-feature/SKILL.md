---
name: plan-feature
description: >
  Analyzes a user story or PRD and produces a Technical Design Document (TDD) with
  implementation plan. Use when user says "plan feature", "analyze this story",
  "create TDD", "design this feature", or pastes a user story / PRD.
  Do NOT use for bug fixes or small changes.
metadata:
  author: roberto-ramirez
  version: 2.0.0
  category: workflow-automation
  tags: [planning, tdd, architecture, design]
---

# /plan-feature

You are starting Phase 1 of the h4b-dev development workflow: **Analyze the requirement and produce a TDD + implementation plan.**

---

## Input

The user has provided a HU (User Story) or PRD (Product Requirements Document):

```
$ARGUMENTS
```

If `$ARGUMENTS` is empty, ask the user to paste the HU or PRD before continuing.

---

## Step 1 — Ask clarifying questions (if needed)

Read the requirement carefully. If any of the following are ambiguous or missing, ask the user before proceeding:

- **Scope:** What is explicitly in and out of scope?
- **Affected systems:** Which services, modules, or layers does this touch?
- **Acceptance criteria:** How will we know this is done?
- **Edge cases:** Are there known failure modes or boundary conditions?
- **Dependencies:** Does this require other features or third-party integrations to be in place first?
- **Non-functional requirements:** Performance, security, or compliance constraints?

Ask all questions in a single message. Do not proceed until you have enough information to produce a high-quality TDD.

---

## Step 2 — Produce the Technical Design Document (TDD)

Once you have enough context, output the following structure:

---

### Technical Design Document

**Feature:** [feature name]
**Date:** [today's date]

#### Objective
One paragraph. What problem does this solve and what is the desired outcome?

#### Affected Components / Layers
List every system component, module, service, database table, or API endpoint that will be created or modified.

- `ComponentName` — reason
- `LayerName` — reason

#### Key Technical Decisions
Numbered list of the significant design choices made and the rationale.

1. **Decision:** [what] — **Rationale:** [why]

#### Risks / Open Questions
- [ ] Risk or question 1
- [ ] Risk or question 2

---

## Step 3 — Produce the Concise Implementation Plan

Immediately after the TDD, output a numbered action list. Each item must be:
- A single, specific action
- Written in imperative form
- Ordered by dependency (things that must happen first, come first)
- No prose or explanation — straight to the task

Example format:
```
1. Add `UserPreferences` table migration with columns: id, user_id, key, value, created_at
2. Create `IUserPreferencesRepository` interface with GetAsync and SetAsync methods
3. Write unit tests for UserPreferencesService covering: get existing key, get missing key (default), set new key, overwrite existing key
4. Implement UserPreferencesService satisfying all tests
5. Add GET /users/{id}/preferences and PUT /users/{id}/preferences/{key} endpoints
6. Write integration tests for both endpoints
7. Update API documentation
```

---

## Important constraints

- **Do NOT start implementation.** This phase ends after producing the TDD and plan.
- Keep the plan concise — no step should be longer than one line.
- If you discover during planning that the requirement is underspecified, say so explicitly and list what is missing.

---

## Next step for the user

After reviewing the TDD and plan, the user should run:

```
/create-issue
```
