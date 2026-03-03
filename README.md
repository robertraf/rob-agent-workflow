# rob-agent-workflow

> AI-guided development workflow skills for Claude Code — from product requirement to merged PR.

My personal set of Claude Code skills for a consistent, AI-guided development process — from product requirement to merged PR.

---

## Workflow Overview

```
HU/PRD → TDD → Concise Plan → GitHub Issue → Branch → [/clear + auto-accept] → TDD Implementation → Push → PR
```

| Phase | Skill | What it does |
|-------|-------|--------------|
| 1 | `/plan-feature` | Reads HU/PRD → asks clarifying questions → produces TDD + numbered implementation plan |
| 2 | `/create-issue` | Creates GitHub issue in English → creates feature branch → reminds you to `/clear` |
| 3 | `/implement-feature` | Follows strict TDD cycle (red → green → refactor) until all tests pass |
| 4 | `/ship-feature` | Conventional commits → push → PR with issue link |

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
rm ~/.claude/skills/plan-feature
rm ~/.claude/skills/create-issue
rm ~/.claude/skills/implement-feature
rm ~/.claude/skills/ship-feature
```

---

## Usage

### Phase 1 — Plan the feature

```
/plan-feature

<paste your HU or PRD here>
```

Claude will ask clarifying questions if needed, then produce:
- A **Technical Design Document (TDD)**
- A **numbered, concise implementation plan**

### Phase 2 — Create issue and branch

```
/create-issue
```

Claude will:
- Create a GitHub issue (English, imperative title, acceptance criteria)
- Create the branch `feat/{issue-number}-{short-name}`
- Remind you to run `/clear` and enable auto-accept before implementing

### Phase 3 — Implement (start a fresh session)

> **Important:** Run `/clear` and enable auto-accept mode before this step.

```
/implement-feature
```

Paste the plan from Phase 1 if it's not in context. Claude follows strict TDD:
write a failing test → make it pass → refactor → repeat.

### Phase 4 — Ship

```
/ship-feature
```

Claude stages, commits (conventional format), pushes, and opens a PR linking the issue.

---

## Recommended Settings

Copy `settings.json` to your project's `.claude/settings.json` or merge into your global `~/.claude/settings.json` to pre-approve the Git and GitHub CLI commands these skills need.

---

## Contributing

1. Fork this repo and create a branch: `feat/{issue}-{description}`
2. Add or update a skill under `skills/{skill-name}/SKILL.md`
3. Test locally with `./install.sh --dry-run`
4. Submit a PR — title in imperative form, body in English

Skill files follow the [Claude Code skills format](https://docs.anthropic.com/en/docs/claude-code/skills).

---

## References

- [mattpocock/skills](https://github.com/mattpocock/skills) — skills pattern inspiration
- [brianlovin/agent-config](https://github.com/brianlovin/agent-config) — install.sh pattern
- [Claude Code Skills docs](https://docs.anthropic.com/en/docs/claude-code/skills)
- [Conventional Commits](https://www.conventionalcommits.org/)
