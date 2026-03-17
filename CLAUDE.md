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

## Repository structure

```
rob-agent-workflow/
├── README.md
├── install.sh
├── settings.json
├── .mcp.json
├── CLAUDE.md
├── .claude/rules/                              # Modular context rules
│   ├── skill-conventions.md                    # Rules for SKILL.md files
│   ├── sdd-workflow.md                         # SDD phase gate rules
│   └── git-conventions.md                      # Branch/commit/PR rules
├── skills/
│   ├── spec/SKILL.md                           # Phase 1: Functional spec
│   ├── plan/SKILL.md                           # Phase 2: Technical plan
│   ├── tasks/SKILL.md                          # Phase 3: Task breakdown + gh issue
│   ├── implement/SKILL.md                      # Phase 4: TDD implementation
│   ├── ship/SKILL.md                           # Phase 5: Commit + push + gh pr
│   ├── sdd/
│   │   ├── SKILL.md                            # Full pipeline orchestrator
│   │   └── references/sdd-methodology.md
│   ├── migrate/
│   │   ├── SKILL.md
│   │   └── scripts/{scan-pattern,validate-migration}.sh
│   ├── review-migration/
│   │   ├── SKILL.md
│   │   └── scripts/check-residual-patterns.sh
│   └── sync-config/SKILL.md
└── agents/
    ├── spec-reviewer.md                        # Reviews specs for quality gates
    └── plan-reviewer.md                        # Reviews plans against codebase
```

## Testing changes locally

```bash
./install.sh --dry-run   # verify symlinks without changes
./install.sh --force     # reinstall all skills
```

## Workflow best practices

- Start with plan mode (`/plan`) for complex tasks — align on approach before coding.
- Use manual `/compact` at ~50% context to preserve working memory.
- Use `Esc Esc` or `/rewind` to undo when the agent goes off-track.
- Use subagents (`spec-reviewer`, `plan-reviewer`) to offload review and keep main context clean.
- Break tasks small enough to complete in under 50% context usage.

## Debugging tips

- Use `/doctor` for diagnostics when Claude Code behaves unexpectedly.
- Share screenshots when stuck with visual issues.
- Run long-running commands as background tasks for better log visibility.
