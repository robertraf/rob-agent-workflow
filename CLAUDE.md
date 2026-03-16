# agent-workflow — Claude Context

This repository contains reusable Claude Code skills for the h4b-dev development workflow.

## What this repo is

A collection of skills that implement a complete AI-assisted development cycle plus specialized workflow automations:

**Core pipeline:**
```
/plan-feature → /create-issue → /implement-feature → /ship-feature
```

**Orchestrated pipeline (combines all 4 phases):**
```
/feature
```

**Migration workflow:**
```
/migrate-batch → /review-migration
```

**Utilities:**
```
/generate-api-docs  — Generate MDX docs from .NET controllers
/sync-claude-config — Sync CLAUDE.md across similar projects
/k8s-deploy-check   — Pre-deployment validation
```

Each skill lives in `skills/{skill-name}/SKILL.md`. Skills use YAML frontmatter for auto-triggering.

## How skills work

- Skills are Markdown files that Claude Code loads as slash-command prompts.
- `$ARGUMENTS` is replaced by whatever the user types after the slash command.
- Skills should be self-contained: clear instructions, no assumed external context.

## Conventions when editing skills

- **Language:** All skill content must be in English.
- **Tone:** Direct and imperative. No fluff.
- **TDD first:** `/implement-feature` must enforce test-before-code strictly.
- **Conventional commits:** `/ship-feature` must use the conventional commit format.
- **GitHub CLI:** Use `gh` for all GitHub operations (issues, PRs, branches).

## Conventions when editing skills (frontmatter)

Every SKILL.md must have YAML frontmatter with:
- `name`: kebab-case skill name
- `description`: Multi-line description including trigger phrases and negative triggers
- `metadata`: author, version, category, tags

## Repository structure

```
agent-workflow/
├── README.md                  # Public-facing docs
├── install.sh                 # Symlink installer
├── settings.json              # Recommended Claude permissions
├── CLAUDE.md                  # This file
├── skills/
│   ├── plan-feature/SKILL.md
│   ├── create-issue/SKILL.md
│   ├── implement-feature/SKILL.md
│   ├── ship-feature/SKILL.md
│   ├── feature/
│   │   ├── SKILL.md
│   │   └── references/workflow-phases.md
│   ├── migrate-batch/
│   │   ├── SKILL.md
│   │   ├── scripts/scan-pattern.sh
│   │   ├── scripts/validate-migration.sh
│   │   └── references/migration-patterns.md
│   ├── review-migration/
│   │   ├── SKILL.md
│   │   ├── scripts/check-residual-patterns.sh
│   │   └── references/quality-criteria.md
│   ├── generate-api-docs/
│   │   ├── SKILL.md
│   │   ├── scripts/extract-endpoints.sh
│   │   └── references/{fumadocs,docusaurus}-template.md
│   ├── sync-claude-config/
│   │   ├── SKILL.md
│   │   └── references/{react-frontend,dotnet-backend,docs-site}-template.md
│   └── k8s-deploy-check/SKILL.md
└── agents/                    # Reserved for future specialized agents
```

## Testing changes locally

```bash
./install.sh --dry-run   # verify symlinks without changes
./install.sh --force     # reinstall all skills
```

After reinstalling, open any project and verify the skill is available with `/plan-feature`.

## Branch and PR conventions

- Branch: `feat/{issue-number}-{short-kebab-description}`
- PR title: imperative, descriptive, in English
- PR body: what changed, why, how to test, closes `#{issue-number}`
