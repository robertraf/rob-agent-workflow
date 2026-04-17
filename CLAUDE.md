# rob-agent-workflow — Claude Context

This repository contains reusable Claude Code skills implementing Spec Driven Development (SDD).

## What this repo is

A collection of skills that implement a complete AI-assisted development cycle based on SDD methodology — separating WHAT to build (spec) from HOW to build it (plan), then breaking work into self-contained tasks for TDD implementation.

**Core SDD pipeline:**
```
/spec → /plan → /tasks → /implement → /review → /ship → /sdd:wiki-close-loop
```

**Orchestrated pipeline (all phases with quality gates):**
```
/sdd:run
```

**Migration workflow:**
```
/migrate → /review-migration
```

**Agent teams (parallel work):**
```
/team-review → /team-implement → /team-debug
```

**Wiki (second brain, per-repo):**
```
/sdd:wiki-ingest       — write SDD artifacts to .wiki/ (--preliminary | --final)
/sdd:wiki-close-loop   — post-merge consolidation of review findings and lessons
```

**Utility:**
```
/sync-config — Sync CLAUDE.md across similar projects
```

Each skill lives in `skills/{skill-name}/SKILL.md`. Skills use YAML frontmatter for auto-triggering.

## SDD Pipeline

```
/spec → /plan → /tasks → /implement → /review → /ship → /sdd:wiki-close-loop
```

Orchestrated: `/sdd:run` runs phases 1-6 with quality gates. Phase 7 (close-loop) is manual by design. See `.claude/rules/sdd-workflow.md` for phase gate rules.

**`/ship` is not terminal** — the PR is a live artifact until merge. Post-review changes are expected; Phase 7 consolidates lessons once the PR actually merges.

## Skills

| Skill | Purpose |
|-------|---------|
| `/spec` | WHAT to build — functional spec with Given/When/Then |
| `/plan` | HOW to build — architecture decisions grounded in codebase |
| `/tasks` | DIVIDE — small, ordered tasks as GitHub issues |
| `/implement` | BUILD — TDD per task (Red → Green → Refactor) |
| `/review` | CHECK — code review before shipping |
| `/ship` | DELIVER — conventional commits + PR via `gh`; optional wiki preliminary ingest |
| `/sdd:wiki-ingest` | ARCHIVE — write SDD artifacts to `.wiki/` (preliminary or final) |
| `/sdd:wiki-close-loop` | CLOSE-LOOP — post-merge: archive review findings and lessons to `.wiki/` |
| `/sdd:run` | Full pipeline orchestrator (phases 1-6) |
| `/migrate` | Batch pattern migration |
| `/review-migration` | Validate completed migrations |
| `/sync-config` | Sync CLAUDE.md across projects |
| `/team-review` | Parallel multi-perspective code review via agent teams |
| `/team-implement` | Parallel task implementation via agent teams |
| `/team-debug` | Competing-hypothesis debugging via agent teams |

## Key conventions

- Skills live in `skills/{name}/SKILL.md` with YAML frontmatter. See `.claude/rules/skill-conventions.md`.
- Git: conventional commits, `feat/{issue}-{description}` branches. See `.claude/rules/git-conventions.md`.
- Agents: `spec-reviewer`, `plan-reviewer` for quality gates.
- Agent teams: enabled via `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS`. See `.claude/rules/agent-teams.md`.
- Wiki: per-repo `.wiki/` knowledge base, opt-in ingestion, grep-based matching. See `.claude/rules/wiki-conventions.md`.

## Session management

- Use `/compact` at ~50% context — don't wait for auto-compact.
- Use `Esc Esc` or `/rewind` to undo when the agent goes off-track.
- Use `/rename` for important sessions, `/resume` to continue later.
- Use subagents to offload review and keep main context clean.
- Use agent teams (`/team-*`) for parallel work that benefits from inter-agent collaboration.
- Break tasks small enough to complete in under 50% context usage.
- Use `/sandbox` to reduce permission prompts during development.

## Testing changes locally

```bash
claude --plugin-dir .          # test plugin locally
claude plugin validate .       # validate plugin manifest
bash tests/validate-skills.sh  # validate skill structure
```
