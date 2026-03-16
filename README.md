# rob-agent-workflow

> AI-guided development workflow skills for Claude Code — from product requirement to merged PR.

My personal set of Claude Code skills for a consistent, AI-guided development process — from product requirement to merged PR, plus specialized workflow automations for batch migrations, API docs generation, and more.

---

## Skills Overview

### Core Pipeline

```
HU/PRD → TDD → Concise Plan → GitHub Issue → Branch → [/clear + auto-accept] → TDD Implementation → Push → PR
```

| Phase | Skill | What it does |
|-------|-------|--------------|
| 1 | `/plan-feature` | Reads HU/PRD → asks clarifying questions → produces TDD + numbered implementation plan |
| 2 | `/create-issue` | Creates GitHub issue in English → creates feature branch → reminds you to `/clear` |
| 3 | `/implement-feature` | Follows strict TDD cycle (red → green → refactor) until all tests pass |
| 4 | `/ship-feature` | Conventional commits → push → PR with issue link |

Or use `/feature` to orchestrate all 4 phases in a single end-to-end pipeline with quality gates.

```
┌──────────────────────────────────────────────────────────────────┐
│                          DEVELOPMENT CYCLE                        │
│                                                                  │
│  ┌─────────────┐    ┌─────────────┐    ┌──────────────────────┐ │
│  │ /plan-feature│───▶│/create-issue│───▶│  /clear + auto-accept│ │
│  │             │    │             │    │  (fresh context)     │ │
│  │ HU/PRD ──▶  │    │ Issue + Branch    └──────────┬───────────┘ │
│  │ TDD + Plan  │    │ created      │               │             │
│  └─────────────┘    └─────────────┘               ▼             │
│                                          ┌──────────────────┐   │
│                                          │/implement-feature│   │
│                                          │                  │   │
│                                          │ test → code →    │   │
│                                          │ refactor (×N)    │   │
│                                          └────────┬─────────┘   │
│                                                   │             │
│                                                   ▼             │
│                                          ┌──────────────────┐   │
│                                          │  /ship-feature   │   │
│                                          │                  │   │
│                                          │ commit + push +  │   │
│                                          │ PR created       │   │
│                                          └──────────────────┘   │
└──────────────────────────────────────────────────────────────────┘
```

### Migration Workflow

| Skill | What it does |
|-------|--------------|
| `/migrate-batch` | Scan → analyze → migrate files from one pattern to another (CSS→Tailwind, HeroUI→shadcn, useFormCompat→TanStack Form) |
| `/review-migration` | Validate completed migrations: residual pattern check, tests, build, quality report |

### Utility Skills

| Skill | What it does |
|-------|--------------|
| `/generate-api-docs` | Extract endpoints from .NET controllers → generate Fumadocs or Docusaurus MDX pages |
| `/sync-claude-config` | Detect project type → compare CLAUDE.md against templates → sync across projects |
| `/k8s-deploy-check` | Pre-deploy validation: tests, build, config comparison, breaking API detection, changelog |

---

## Installation

### Prerequisites

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) installed
- `~/.claude/skills/` directory (created automatically by Claude Code)

### Install

```bash
git clone https://github.com/h4b-dev/rob-agent-workflow.git
cd rob-agent-workflow
./install.sh
```

This symlinks each skill directory into `~/.claude/skills/` so Claude Code can discover them.

### Options

```bash
./install.sh --dry-run   # Preview what would be symlinked (no changes)
./install.sh --force     # Overwrite existing skills without prompting
```

### Uninstall

Remove the symlinks from `~/.claude/skills/`:

```bash
for skill in ~/.claude/skills/{plan-feature,create-issue,implement-feature,ship-feature,feature,migrate-batch,review-migration,generate-api-docs,sync-claude-config,k8s-deploy-check}; do
  rm -f "$skill"
done
```

---

## Usage

### Core Pipeline

#### Phase 1 — Plan the feature

```
/plan-feature

<paste your HU or PRD here>
```

Claude will ask clarifying questions if needed, then produce:
- A **Technical Design Document (TDD)**
- A **numbered, concise implementation plan**

#### Phase 2 — Create issue and branch

```
/create-issue
```

Claude will:
- Create a GitHub issue (English, imperative title, acceptance criteria)
- Create the branch `feat/{issue-number}-{short-name}`
- Remind you to run `/clear` and enable auto-accept before implementing

#### Phase 3 — Implement (start a fresh session)

> **Important:** Run `/clear` and enable auto-accept mode before this step.

```
/implement-feature
```

Paste the plan from Phase 1 if it's not in context. Claude follows strict TDD:
write a failing test → make it pass → refactor → repeat.

#### Phase 4 — Ship

```
/ship-feature
```

Claude stages, commits (conventional format), pushes, and opens a PR linking the issue.

#### All-in-one

```
/feature <paste your HU or PRD>
```

Runs all 4 phases sequentially with quality gates between each. User approval required after Phase 1.

### Migration Workflow

```
/migrate-batch convert all useFormCompat files to TanStack Form in src/components
```

Then validate:

```
/review-migration useFormCompat src/components
```

### Utility Skills

```
/generate-api-docs                    # Auto-detect project and format
/sync-claude-config check             # Compare configs across projects
/k8s-deploy-check staging             # Pre-deploy validation for staging
```

---

## Skill Structure

Each skill follows the Claude Code skills format with YAML frontmatter:

```
skills/{skill-name}/
├── SKILL.md                 # Main skill file with frontmatter + instructions
├── scripts/                 # Helper shell scripts (optional)
│   └── *.sh
└── references/              # Reference documents loaded on demand (optional)
    └── *.md
```

Frontmatter enables auto-triggering based on user intent:

```yaml
---
name: skill-name
description: >
  What this skill does. Use when user says "trigger phrase 1",
  "trigger phrase 2". Do NOT use for negative cases.
metadata:
  author: roberto-ramirez
  version: 1.0.0
  category: workflow-automation
  tags: [relevant, tags]
---
```

---

## Recommended Settings

Copy `settings.json` to your project's `.claude/settings.json` or merge into your global `~/.claude/settings.json` to pre-approve the Git and GitHub CLI commands these skills need.

---

## Contributing

1. Fork this repo and create a branch: `feat/{issue}-{description}`
2. Add or update a skill under `skills/{skill-name}/SKILL.md`
3. Include YAML frontmatter with `name`, `description` (with trigger phrases), and `metadata`
4. Test locally with `./install.sh --dry-run`
5. Submit a PR — title in imperative form, body in English

Skill files follow the [Claude Code skills format](https://docs.anthropic.com/en/docs/claude-code/skills).

---

## References

- [mattpocock/skills](https://github.com/mattpocock/skills) — skills pattern inspiration
- [brianlovin/agent-config](https://github.com/brianlovin/agent-config) — install.sh pattern
- [Claude Code Skills docs](https://docs.anthropic.com/en/docs/claude-code/skills)
- [Conventional Commits](https://www.conventionalcommits.org/)
- [The Complete Guide to Building Skills for Claude](https://www.anthropic.com) — skill architecture patterns
