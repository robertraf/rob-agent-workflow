---
globs: skills/team-*/SKILL.md
---

# Agent Teams Conventions

Agent teams coordinate multiple Claude Code instances working in parallel. Use them when parallel exploration adds real value. Do NOT use them for sequential or same-file work.

## When to use agent teams vs subagents

| Use agent teams when | Use subagents when |
|----------------------|--------------------|
| Teammates need to share findings and challenge each other | Only the result matters, not inter-agent discussion |
| Complex work requiring discussion and collaboration | Focused tasks that report back to the caller |
| Parallel implementation of independent modules | Quick research or verification within a session |
| Debugging with competing hypotheses | Single-perspective analysis |

## Team sizing

- Start with 3-5 teammates for most workflows.
- Aim for 5-6 tasks per teammate.
- Three focused teammates outperform five scattered ones.
- Token costs scale linearly — each teammate has its own context window.

## Avoiding conflicts

- **Never assign two teammates to the same file.** Break work so each teammate owns a different set of files.
- Use task dependencies to sequence work that must happen in order.
- Use plan approval mode for risky or complex changes.

## Task sizing

- **Too small:** coordination overhead exceeds the benefit.
- **Too large:** teammates work too long without check-ins.
- **Right size:** self-contained units that produce a clear deliverable (a function, a test file, a module).

## Communication patterns

- Use **message** for targeted communication to one teammate.
- Use **broadcast** sparingly — costs scale with team size.
- The lead synthesizes findings; teammates focus on their domain.

## Quality gates with hooks

- `TeammateIdle` hook: runs when a teammate is about to go idle. Exit code 2 sends feedback and keeps the teammate working.
- `TaskCompleted` hook: runs when a task is marked complete. Exit code 2 prevents completion and sends feedback.

## Permissions

- Teammates inherit the lead's permission settings at spawn.
- Pre-approve common operations before spawning to reduce interruptions.

## Cleanup

- Always use the lead to clean up the team.
- Shut down all teammates before running cleanup.
- Teammates must NOT run cleanup — only the lead manages team lifecycle.
