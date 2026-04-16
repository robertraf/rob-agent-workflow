# rob-agent-workflow

> Spec Driven Development skills for Claude Code — from ambiguous requirement to merged PR.

A set of Claude Code skills implementing **Spec Driven Development (SDD)** — a methodology that eliminates ambiguity before code gets written. Language and framework agnostic.

---

## Why SDD?

AI coding agents don't fail because the model is weak. They fail because the instructions are ambiguous.

When you tell an agent "add a feature to manage items from the backoffice," it has to guess: which backoffice, which API contract, which authorization model, which error handling strategy. Each guess is a silent decision. Some are right. Some are wrong.

SDD fixes this by separating **what** to build from **how** to build it, then breaking work into self-contained tasks:

```
Specify → Plan → Tasks → Implement → Review → Ship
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

```mermaid
sequenceDiagram
    actor User
    participant Spec as /spec
    participant SR as spec-reviewer
    participant Plan as /plan
    participant PR as plan-reviewer
    participant Tasks as /tasks
    participant Impl as /implement
    participant Review as /review
    participant Ship as /ship

    User->>Spec: User story or PRD
    Spec->>User: Functional specification
    User-->>SR: Review spec (optional)
    SR-->>User: Issues / Ready
    rect rgb(255, 245, 230)
        Note over User,Spec: Gate: User approval
    end

    User->>Plan: Approved spec
    Plan->>User: Technical plan
    User-->>PR: Review plan (optional)
    PR-->>User: Issues / Ready
    rect rgb(255, 245, 230)
        Note over User,Plan: Gate: User approval
    end

    User->>Tasks: Approved plan
    Tasks->>User: Task list + GitHub issue + branch
    rect rgb(255, 245, 230)
        Note over User,Tasks: Gate: User approval
    end

    User->>Impl: Task list
    loop Each task
        Impl->>Impl: Red → Green → Refactor
    end
    Impl->>User: All tests passing

    User->>Review: Review changes
    Review->>User: Verdict + issues

    User->>Ship: Ship it
    Ship->>User: Committed + PR created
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

### Agent Teams

Requires `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS` to be enabled.

| Skill | What it does |
|-------|--------------|
| `/team-review` | Parallel multi-perspective code review. Spawns specialized reviewers (security, performance, tests, conventions) that challenge each other's findings. |
| `/team-implement` | Parallel task implementation. Each teammate owns independent tasks and follows strict TDD. No two teammates edit the same file. |
| `/team-debug` | Competing-hypothesis debugging. Multiple investigators test different theories simultaneously and debate to converge on the root cause. |

### Quality Gate Agents

Subagents that provide adversarial review at pipeline gates. They run on Sonnet for fast, focused feedback.

| Agent | Model | Purpose | Used after |
|-------|-------|---------|------------|
| `spec-reviewer` | Sonnet | Reviews specs for completeness, ambiguity, missing edge cases | `/spec` |
| `plan-reviewer` | Sonnet | Reviews plans against the codebase for feasibility and correctness | `/plan` |

---

## Installation

### Prerequisites

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) installed
- `gh` CLI authenticated (`gh auth login`)

### As a plugin (recommended)

Add this repo as a marketplace, then install:

```
/plugin marketplace add h4b-dev/rob-agent-workflow
/plugin install sdd@rob-agent-workflow
```

Or test locally during development:

```bash
claude --plugin-dir /path/to/rob-agent-workflow
```

Skills will be namespaced: `/sdd:spec`, `/sdd:plan`, `/sdd:implement`, etc.

### Manual install (legacy)

```bash
git clone https://github.com/h4b-dev/rob-agent-workflow.git
cd rob-agent-workflow
./install.sh
```

This symlinks each skill directory into `~/.claude/skills/`. Skills are available as `/spec`, `/plan`, etc. (without namespace).

```bash
./install.sh --dry-run   # Preview symlinks without changes
./install.sh --force     # Overwrite existing skills
```

### Recommended permissions

If you want to pre-approve common operations, add these to your project or user `settings.json`:

```json
{
  "permissions": {
    "allow": [
      "Bash(gh issue:*)",
      "Bash(gh pr:*)",
      "Bash(git checkout:*)",
      "Bash(git add:*)",
      "Bash(git commit:*)",
      "Bash(git push:*)"
    ]
  }
}
```

### Uninstall

**Plugin:**
```
/plugin uninstall sdd@rob-agent-workflow
```

**Manual:**
```bash
for skill in ~/.claude/skills/{spec,plan,tasks,implement,review,ship,sdd,migrate,review-migration,sync-config,team-review,team-implement,team-debug}; do
  rm -f "$skill"
done
rm -rf ~/.claude/agents/{spec-reviewer,plan-reviewer}.md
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

```mermaid
flowchart TD
    Start(["/sdd + user story"]) --> Spec["/spec — Write specification"]
    Spec --> SpecReview{"spec-reviewer\n(optional)"}
    SpecReview --> SpecGate{User approves spec?}
    SpecGate -- No --> Spec
    SpecGate -- Yes --> Plan["/plan — Technical plan"]
    Plan --> PlanReview{"plan-reviewer\n(optional)"}
    PlanReview --> PlanGate{User approves plan?}
    PlanGate -- No --> Plan
    PlanGate -- Yes --> Tasks["/tasks — Break into tasks + GitHub issue"]
    Tasks --> TaskGate{User approves tasks?}
    TaskGate -- No --> Tasks
    TaskGate -- Yes --> TeamChoice{Use agent team?}
    TeamChoice -- Yes --> TeamImpl["/team-implement — Parallel TDD"]
    TeamChoice -- No --> Impl["/implement — Sequential TDD"]
    TeamImpl --> Review["/review — Code review"]
    Impl --> Review
    Review --> ReviewGate{Issues found?}
    ReviewGate -- Yes --> Impl
    ReviewGate -- No --> Ship["/ship — Commit + PR"]
    Ship --> Done([PR created])
```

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
| Large or critical PR | `/team-review` |
| 3+ independent parallel tasks | `/team-implement` |
| Bug with multiple possible causes | `/team-debug` |

### Migration

```
/migrate convert all deprecated_api calls to new_api in src/
```

Then validate:

```
/review-migration deprecated_api src/
```

```mermaid
sequenceDiagram
    actor User
    participant Migrate as /migrate
    participant ReviewMig as /review-migration

    User->>Migrate: Pattern + scope
    Migrate->>Migrate: Scan for matches
    Migrate->>User: Migration plan (files, transforms)
    User->>Migrate: Approve

    loop Each batch of files
        Migrate->>Migrate: Apply transforms
        Migrate->>Migrate: Run tests
    end
    Migrate->>User: Migration complete

    User->>ReviewMig: Validate migration
    ReviewMig->>ReviewMig: Check for residual old pattern
    ReviewMig->>ReviewMig: Run full test suite + build
    ReviewMig->>User: Quality report
```

### Agent Teams Workflow

Agent teams coordinate multiple Claude Code instances working in parallel. Each team has a **lead** that spawns **teammates**, monitors progress, synthesizes results, and cleans up.

```mermaid
flowchart TD
    subgraph team-review["/team-review"]
        TR_Lead[Lead: Gather scope] --> TR_Spawn[Spawn reviewers]
        TR_Spawn --> TR_Sec[Security reviewer]
        TR_Spawn --> TR_Perf[Correctness & performance]
        TR_Spawn --> TR_Test[Tests & conventions]
        TR_Sec --> TR_Synth[Lead: Synthesize report]
        TR_Perf --> TR_Synth
        TR_Test --> TR_Synth
    end

    subgraph team-implement["/team-implement"]
        TI_Lead[Lead: Analyze dependencies] --> TI_Spawn[Spawn implementers]
        TI_Spawn --> TI_A[Teammate A: Tasks 1-3]
        TI_Spawn --> TI_B[Teammate B: Tasks 4-6]
        TI_Spawn --> TI_C[Teammate C: Tasks 7-9]
        TI_A --> TI_Verify[Lead: Full test suite]
        TI_B --> TI_Verify
        TI_C --> TI_Verify
    end

    subgraph team-debug["/team-debug"]
        TD_Lead[Lead: Form hypotheses] --> TD_Spawn[Spawn investigators]
        TD_Spawn --> TD_H1[Investigator: Hypothesis A]
        TD_Spawn --> TD_H2[Investigator: Hypothesis B]
        TD_Spawn --> TD_H3[Investigator: Hypothesis C]
        TD_H1 <-.->|Challenge findings| TD_H2
        TD_H2 <-.->|Challenge findings| TD_H3
        TD_H1 --> TD_Report[Lead: Root cause report]
        TD_H2 --> TD_Report
        TD_H3 --> TD_Report
    end
```

### TDD Cycle

Every `/implement` and `/team-implement` task follows strict TDD:

```mermaid
flowchart TD
    Start([Pick next behavior]) --> Red[RED: Write failing test]
    Red --> Green[GREEN: Minimal code to pass]
    Green --> Refactor[REFACTOR: Clean up]
    Refactor --> More{More behaviors?}
    More -- Yes --> Start
    More -- No --> Done([All tests green])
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

Quality gate agents live in a separate directory:

```
agents/{agent-name}.md       # Agent definition with frontmatter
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
5. For agent team skills, follow conventions in `.claude/rules/agent-teams.md` (file ownership, team sizing, cleanup)
6. Test with `./install.sh --dry-run`
7. Submit a PR

---

## References

- [The Spec Is the New Code — SDD methodology](https://www.linkedin.com/pulse/spec-new-code-guide-spec-driven-development) — core methodology
- [GitHub Spec Kit](https://github.com/github/spec-kit) — spec-plan-task-implement cycle
- [Claude Code Skills docs](https://docs.anthropic.com/en/docs/claude-code/skills)
- [Conventional Commits](https://www.conventionalcommits.org/)
