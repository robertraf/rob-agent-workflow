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

## SDD Pipeline

```
/spec → /plan → /tasks → /implement → /review → /ship
```

Orchestrated: `/sdd` runs all phases with quality gates. See `.claude/rules/sdd-workflow.md` for phase gate rules.

## Skills

| Skill | Purpose |
|-------|---------|
| `/spec` | WHAT to build — functional spec with Given/When/Then |
| `/plan` | HOW to build — architecture decisions grounded in codebase |
| `/tasks` | DIVIDE — small, ordered tasks as GitHub issues |
| `/implement` | BUILD — TDD per task (Red → Green → Refactor) |
| `/review` | CHECK — code review before shipping |
| `/ship` | DELIVER — conventional commits + PR via `gh` |
| `/sdd` | Full pipeline orchestrator |
| `/migrate` | Batch pattern migration |
| `/review-migration` | Validate completed migrations |
| `/sync-config` | Sync CLAUDE.md across projects |

## Key conventions

- Skills live in `skills/{name}/SKILL.md` with YAML frontmatter. See `.claude/rules/skill-conventions.md`.
- Git: conventional commits, `feat/{issue}-{description}` branches. See `.claude/rules/git-conventions.md`.
- Agents: `spec-reviewer`, `plan-reviewer` for quality gates.

## Session management

- Use `/compact` at ~50% context — don't wait for auto-compact.
- Use `Esc Esc` or `/rewind` to undo when the agent goes off-track.
- Use `/rename` for important sessions, `/resume` to continue later.
- Use subagents to offload review and keep main context clean.
- Break tasks small enough to complete in under 50% context usage.
- Use `/sandbox` to reduce permission prompts during development.

## Testing changes locally

```bash
./install.sh --dry-run   # verify symlinks without changes
./install.sh --force     # reinstall all skills
```
