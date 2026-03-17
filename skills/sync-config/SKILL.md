---
name: sync-config
description: >
  Synchronizes CLAUDE.md and .claude/ configurations across similar projects. Detects
  project type, compares against templates, and propagates updates. Use when user says
  "sync configs", "update CLAUDE.md across projects", "standardize configs", or
  "check config consistency".
argument-hint: "[target project path]"
metadata:
  author: roberto-ramirez
  version: 1.0.0
  category: workflow-automation
  tags: [configuration, claude, sync, cross-project]
---

# /sync-config

You are synchronizing Claude Code configurations: **Detect project type, compare against templates, propagate updates.**

---

## Input

```
$ARGUMENTS
```

If `$ARGUMENTS` is empty, ask the user:
1. **Mode** — `check` (compare only) or `apply` (propagate changes)
2. **Projects** — List of project directories to sync

---

## Step 1 — Detect project type

For each project directory, detect the type by examining config files, project files, and structure. Common indicators:

- Build tool configs (package.json, *.csproj, Cargo.toml, go.mod, pyproject.toml, etc.)
- Framework configs (vite.config, next.config, angular.json, etc.)
- Language markers (tsconfig.json, .eslintrc, rustfmt.toml, etc.)

Report detected types:
```
Project Detection
═════════════════
  ~/project-a → [detected type]
  ~/project-b → [detected type]
  ...
```

---

## Step 2 — Read current configurations

For each project, read:
- `CLAUDE.md` (root-level)
- `.claude/CLAUDE.md` (if exists)
- `.claude/agents/*.md` (agent definitions)

---

## Step 3 — Compare against templates

Compare each project's CLAUDE.md against the appropriate template in `references/`:

```
Divergence Report: ~/project-a
═════════════════════════════════
  Type: [detected type]

  Sections in template but missing in project:
    - [section name]

  Sections in project but not in template:
    - [section name] (project-specific, keep)

  Sections that differ:
    - [section name] — [what's different]
```

---

## Step 4 — Apply changes (if mode is `apply`)

1. Show diff for each file before applying
2. Ask for confirmation per project
3. Apply changes, preserving project-specific sections
4. Report results

---

## Important constraints

- **Never overwrite project-specific sections.** Only sync template sections.
- **Always show diffs before applying.** User must approve changes.
- **Preserve existing agent definitions.** `.claude/agents/` files are project-specific.
