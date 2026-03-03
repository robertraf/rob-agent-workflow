# agent-workflow — Claude Context

This repository contains reusable Claude Code skills for the h4b-dev development workflow.

## What this repo is

A collection of four skills that implement a complete AI-assisted development cycle:

```
/plan-feature → /create-issue → /implement-feature → /ship-feature
```

Each skill lives in `skills/{skill-name}/SKILL.md`.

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
│   └── ship-feature/SKILL.md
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
