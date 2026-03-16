# rob-agent-workflow — Claude Context

This repository contains reusable Claude Code skills implementing Spec Driven Development (SDD).

## What this repo is

A collection of skills that implement a complete AI-assisted development cycle based on SDD methodology — separating WHAT to build (spec) from HOW to build it (plan), then breaking work into self-contained tasks for TDD implementation.

**Core SDD pipeline:**
```
/spec → /plan → /tasks → /implement → /ship
```

**Orchestrated pipeline (all phases with quality gates):**
```
/sdd
```

**Migration workflow:**
```
/migrate → /review-migration
```

**Utility:**
```
/sync-config — Sync CLAUDE.md across similar projects
```

Each skill lives in `skills/{skill-name}/SKILL.md`. Skills use YAML frontmatter for auto-triggering.

## SDD Methodology

The core insight: AI coding agents fail because instructions are ambiguous, not because the model is weak.

1. **Spec** — WHAT to build. Functional, technology-agnostic. Given/When/Then acceptance criteria.
2. **Plan** — HOW to build it. Architecture decisions grounded in the actual codebase.
3. **Tasks** — DIVIDE. Small, ordered, self-contained, parallelizable.
4. **Implement** — BUILD. TDD per task. Red → Green → Refactor.
5. **Ship** — DELIVER. Conventional commits, PR via `gh`.

## How skills work

- Skills are Markdown files that Claude Code loads as slash-command prompts.
- `$ARGUMENTS` is replaced by whatever the user types after the slash command.
- Skills should be self-contained: clear instructions, no assumed external context.
- YAML frontmatter enables auto-triggering based on user intent.

## Conventions when editing skills

- **Language:** All skill content must be in English.
- **Tone:** Direct and imperative. No fluff.
- **Framework agnostic:** Skills must NOT reference specific languages or frameworks. They adapt to whatever project they run in.
- **TDD first:** `/implement` must enforce test-before-code strictly.
- **Conventional commits:** `/ship` must use the conventional commit format.
- **GitHub CLI:** Use `gh` for all GitHub operations (issues, PRs).

## Conventions for frontmatter

Every SKILL.md must have YAML frontmatter with:
- `name`: kebab-case skill name
- `description`: Multi-line description including trigger phrases and negative triggers
- `metadata`: author, version, category, tags

## Repository structure

```
rob-agent-workflow/
├── README.md
├── install.sh
├── settings.json
├── CLAUDE.md
├── skills/
│   ├── spec/SKILL.md                          # Phase 1: Functional spec
│   ├── plan/SKILL.md                          # Phase 2: Technical plan
│   ├── tasks/SKILL.md                         # Phase 3: Task breakdown + gh issue
│   ├── implement/SKILL.md                     # Phase 4: TDD implementation
│   ├── ship/SKILL.md                          # Phase 5: Commit + push + gh pr
│   ├── sdd/
│   │   ├── SKILL.md                           # Full pipeline orchestrator
│   │   └── references/sdd-methodology.md
│   ├── migrate/
│   │   ├── SKILL.md
│   │   └── scripts/{scan-pattern,validate-migration}.sh
│   ├── review-migration/
│   │   ├── SKILL.md
│   │   └── scripts/check-residual-patterns.sh
│   └── sync-config/SKILL.md
└── agents/                                    # Reserved for future agents
```

## Testing changes locally

```bash
./install.sh --dry-run   # verify symlinks without changes
./install.sh --force     # reinstall all skills
```

## Branch and PR conventions

- Branch: `feat/{issue-number}-{short-kebab-description}`
- PR title: imperative, descriptive, in English
- PR body: what changed, why, how to test, closes `#{issue-number}`
