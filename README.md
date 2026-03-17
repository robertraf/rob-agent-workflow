# rob-agent-workflow

> Spec Driven Development skills for Claude Code — from ambiguous requirement to merged PR.

A set of Claude Code skills implementing **Spec Driven Development (SDD)** — a methodology that eliminates ambiguity before code gets written. Language and framework agnostic.

---

## Why SDD?

AI coding agents don't fail because the model is weak. They fail because the instructions are ambiguous.

When you tell an agent "add a feature to manage items from the backoffice," it has to guess: which backoffice, which API contract, which authorization model, which error handling strategy. Each guess is a silent decision. Some are right. Some are wrong.

SDD fixes this by separating **what** to build from **how** to build it, then breaking work into self-contained tasks:

```
Specify → Plan → Tasks → Implement → Ship
```

By the time the agent writes code, it has everything it needs. No guessing.

---

## Skills Overview

### Core SDD Pipeline

| Phase | Skill | What it does |
|-------|-------|--------------|
| 1 | `/spec` | Functional specification — WHAT to build. Given/When/Then acceptance criteria. Technology-agnostic. |
| 2 | `/plan` | Technical plan — HOW to build it. Reads the codebase. Architecture decisions, testing strategy. |
| 3 | `/tasks` | Task breakdown — DIVIDE. Small, ordered, self-contained tasks. Creates GitHub issue + branch via `gh`. |
| 4 | `/implement` | TDD implementation — BUILD. Red → Green → Refactor, one task at a time. |
| 5 | `/review` | Code review — CHECK. Bugs, security, performance, conventions before shipping. |
| 6 | `/ship` | Commit + push + PR — DELIVER. Conventional commits. PR via `gh pr create`. |

Use `/sdd` to orchestrate all 6 phases in a single pipeline with quality gates.

```
┌──────────────────────────────────────────────────────────────────────────────────┐
│                           SPEC DRIVEN DEVELOPMENT                                │
│                                                                                  │
│  ┌────────┐  ┌────────┐  ┌────────┐  ┌───────────┐  ┌────────┐  ┌───────┐     │
│  │ /spec  │─▶│ /plan  │─▶│ /tasks │─▶│/implement │─▶│/review │─▶│ /ship │     │
│  │        │  │        │  │        │  │           │  │        │  │       │     │
│  │ WHAT   │  │ HOW    │  │ DIVIDE │  │  BUILD    │  │ CHECK  │  │DELIVER│     │
│  │        │  │        │  │ + gh   │  │  (TDD)    │  │        │  │ + gh  │     │
│  └────────┘  └────────┘  └────────┘  └───────────┘  └────────┘  └───────┘     │
│      │            │            │                                                 │
│   [approve]   [approve]   [approve]                                             │
│                                                                                  │
│  /sdd = orchestrates all 6 phases with quality gates                            │
└──────────────────────────────────────────────────────────────────────────────────┘
```

### Migration Workflow

| Skill | What it does |
|-------|--------------|
| `/migrate` | Scan → analyze → migrate files from one pattern to another |
| `/review-migration` | Validate completed migrations: residual check, tests, build, quality report |

### Utility

| Skill | What it does |
|-------|--------------|
| `/sync-config` | Detect project type → compare CLAUDE.md against templates → sync across projects |

---

## Installation

### Prerequisites

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) installed
- `gh` CLI authenticated (`gh auth login`)

### Install

```bash
git clone https://github.com/robertraf/rob-agent-workflow.git
cd rob-agent-workflow
./install.sh
```

This symlinks each skill directory into `~/.claude/skills/`.

### Options

```bash
./install.sh --dry-run   # Preview symlinks without changes
./install.sh --force     # Overwrite existing skills
```

### Uninstall

```bash
for skill in ~/.claude/skills/{spec,plan,tasks,implement,ship,sdd,migrate,review-migration,sync-config}; do
  rm -f "$skill"
done
```

---

## Usage

### Full SDD Pipeline

```
/sdd

As a user, I want to authenticate with my Google or GitHub account
so that I can access the platform without creating a separate password.
```

The agent runs all 6 phases with quality gates. User approval required after spec, plan, and tasks.

### Individual Phases

Use individual skills when you don't need the full pipeline:

```bash
/spec <paste PRD or user story>    # Just write the spec
/plan                              # Just create the technical plan
/tasks                             # Just break into tasks + create issue
/implement                         # Just implement with TDD
/review                            # Just review code before shipping
/ship                              # Just commit + push + PR
```

### When to use what

| Situation | Use |
|-----------|-----|
| New feature from scratch | `/sdd` |
| Complex multi-file change | `/sdd` |
| Already have a spec from PM | Start at `/plan` |
| Already have a plan | Start at `/tasks` |
| Quick bug fix | `/implement` → `/review` |
| Config change | `/ship` directly |
| Pre-ship sanity check | `/review` directly |
| Batch migration | `/migrate` → `/review-migration` |

### Migration

```
/migrate convert all deprecated_api calls to new_api in src/
```

Then validate:

```
/review-migration deprecated_api src/
```

---

## Skill Structure

Each skill follows the Claude Code skills format with YAML frontmatter:

```
skills/{skill-name}/
├── SKILL.md                 # Main skill with frontmatter + instructions
├── scripts/                 # Helper shell scripts (optional)
└── references/              # Reference documents (optional)
```

Frontmatter enables auto-triggering:

```yaml
---
name: skill-name
description: >
  What it does. Trigger phrases. Negative triggers.
metadata:
  author: roberto-ramirez
  version: 1.0.0
  category: sdd
  tags: [relevant, tags]
---
```

---

## Contributing

1. Fork and create a branch: `feat/{issue}-{description}`
2. Add or update a skill under `skills/{skill-name}/SKILL.md`
3. Include YAML frontmatter with name, description (trigger + negative triggers), and metadata
4. Keep skills **language and framework agnostic**
5. Test with `./install.sh --dry-run`
6. Submit a PR

---

## References

- [The Spec Is the New Code — SDD methodology](https://www.linkedin.com/pulse/spec-new-code-guide-spec-driven-development) — core methodology
- [GitHub Spec Kit](https://github.com/github/spec-kit) — spec-plan-task-implement cycle
- [Claude Code Skills docs](https://docs.anthropic.com/en/docs/claude-code/skills)
- [Conventional Commits](https://www.conventionalcommits.org/)
