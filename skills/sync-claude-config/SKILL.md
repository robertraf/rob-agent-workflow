---
name: sync-claude-config
description: >
  Synchronizes CLAUDE.md and .claude/ configurations across similar projects.
  Detects divergences between projects of the same type (React frontend, .NET backend,
  docs site) and propagates updates. Use when user says "sync configs", "update CLAUDE.md
  across projects", "standardize agent guides", or "check config consistency".
metadata:
  author: roberto-ramirez
  version: 1.0.0
  category: workflow-automation
  tags: [configuration, claude, sync, cross-project]
---

# /sync-claude-config

You are synchronizing Claude Code configurations: **Detect project type, compare against templates, and propagate updates across similar projects.**

---

## Input

The user will specify:

```
$ARGUMENTS
```

If `$ARGUMENTS` is empty, ask the user:
1. **Mode** — `check` (compare only) or `apply` (propagate changes)
2. **Projects** — List of project directories to sync (or auto-detect from `~/` known repos)

---

## Step 1 — Detect project type

For each project directory, detect the type:

```
Decision Tree:
├── Has *.csproj?
│   └── YES → .NET Backend → use references/dotnet-backend-template.md
├── Has package.json + vite.config.*?
│   └── YES → React Frontend → use references/react-frontend-template.md
├── Has fumadocs.config.* OR docusaurus.config.*?
│   └── YES → Documentation Site → use references/docs-site-template.md
└── NONE → Unknown type, skip or ask user
```

Report detected types:
```
Project Detection
═════════════════
  ~/h4b-web-admin-v2     → React Frontend
  ~/LoyaltyCoreApi        → .NET Backend
  ~/loyalty-core-docs     → Documentation Site
  ~/n1co-issuing-backoffice → React Frontend
  ...
```

---

## Step 2 — Read current configurations

For each project, read:
- `CLAUDE.md` (root-level)
- `.claude/CLAUDE.md` (if exists)
- `.claude/agents/*.md` (agent definitions)
- `.claude/settings.json` (permissions)

---

## Step 3 — Compare against templates

For each project, diff the current CLAUDE.md against the appropriate template:

```
Divergence Report: ~/h4b-web-admin-v2
═════════════════════════════════════════
  Type: React Frontend

  Sections present in template but missing in project:
    - "Testing Commands" section
    - "Commit Conventions" section

  Sections in project but not in template:
    - "Project-specific APIs" (project-specific, keep)

  Sections that differ:
    - "Build Commands" — template uses `bun run build`, project uses `npm run build`
```

---

## Step 4 — Generate sync plan

Based on divergences, propose changes:

```
Sync Plan
═════════

  ~/h4b-web-admin-v2/CLAUDE.md:
    + Add "Testing Commands" section from template
    + Add "Commit Conventions" section from template
    ~ Update "Build Commands" to match template (bun)
    = Keep "Project-specific APIs" (unique to project)

  ~/n1co-issuing-backoffice/CLAUDE.md:
    + Add "Agent Guides" section from template
    = All other sections match template ✓
```

---

## Step 5 — Apply changes (if mode is `apply`)

If the user chose `apply` mode:

1. **Show the diff for each file** before applying
2. **Ask for confirmation** per project (or batch approval)
3. Apply changes, preserving project-specific sections
4. Report results

```
Changes Applied
═══════════════
  ~/h4b-web-admin-v2/CLAUDE.md     — 3 sections updated ✓
  ~/n1co-issuing-backoffice/CLAUDE.md — 1 section added ✓
  ~/LoyaltyCoreApi/CLAUDE.md        — no changes needed ✓
```

---

## Important constraints

- **Never overwrite project-specific sections.** Only sync template sections.
- **Always show diffs before applying.** User must approve changes.
- **Preserve existing agent definitions.** `.claude/agents/` files are project-specific.
- **Template is the source of truth** for shared sections (build commands, testing, conventions).
- **Project is the source of truth** for project-specific sections (APIs, architecture, team-specific notes).
