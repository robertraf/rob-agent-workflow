# React Frontend — CLAUDE.md Template

Standard sections for CLAUDE.md in React frontend projects. Project-specific sections should be added after these standard sections.

---

## Template

```markdown
# {project-name} — Claude Context

## What this project is

{Brief description of the project, its purpose, and target users.}

## Tech stack

- React 18 with TypeScript
- Vite 6 for build and dev server
- TanStack Router for routing
- TanStack Query for server state
- TanStack Form for form management
- shadcn/ui + Tailwind CSS for UI
- Bun as package manager and test runner

## Project structure

{Key directories and their purpose — e.g., src/components, src/features, src/hooks, src/api}

## Development commands

| Command | Purpose |
|---------|---------|
| `bun install` | Install dependencies |
| `bun run dev` | Start dev server |
| `bun run build` | Production build |
| `bun test` | Run tests |
| `bun run lint` | Run ESLint |
| `bun run typecheck` | TypeScript type check |

## Code conventions

- **Components**: PascalCase, one component per file, co-locate tests
- **Hooks**: `use` prefix, extract when reused across 2+ components
- **API calls**: Via TanStack Query hooks in `src/api/` or feature-level hooks
- **Forms**: TanStack Form with Zod validation schemas
- **Styling**: Tailwind utility classes, `cn()` for conditional classes
- **Imports**: Use `@/` alias for `src/` directory
- **Types**: Prefer interfaces for object shapes, types for unions/intersections

## Testing

- Test runner: Bun test (vitest-compatible)
- Co-locate test files: `Component.test.tsx` next to `Component.tsx`
- Test behavior, not implementation
- Use Testing Library for component tests
- Mock API calls at the network level (MSW)

## Git conventions

- Branch: `feat/{issue-number}-{short-name}`
- Commits: Conventional Commits format
- PR: Imperative title, link to issue with `Closes #N`

## Important patterns

{Project-specific patterns, state management, auth flow, etc.}
```

---

## Notes

- Sections above "Important patterns" are standard and should be synced
- "Important patterns" and anything below are project-specific — do not overwrite
- Adjust commands if the project uses npm/yarn instead of bun
