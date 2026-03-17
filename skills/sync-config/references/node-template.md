# Node.js / TypeScript Template

Additional CLAUDE.md sections for Node.js and TypeScript projects. Applied when `/sync-config` detects `package.json` or `tsconfig.json`.

---

## Detection signals

- `package.json` exists
- `tsconfig.json` exists (TypeScript)
- `bun.lockb`, `pnpm-lock.yaml`, `yarn.lock`, or `package-lock.json` exists

## Additional sections

### [REQUIRED] Package manager

```markdown
## Package manager

- Manager: [npm | yarn | pnpm | bun]
- Install: `[install command]`
- Do NOT switch package managers. Use [manager] for all operations.
```

### [RECOMMENDED] Framework specifics

```markdown
## Framework

- Framework: [Next.js | Express | Fastify | Remix | SvelteKit | etc.]
- Dev server: `[dev command]`
- Key config: `[config file path]`
```

### [RECOMMENDED] TypeScript rules

```markdown
## TypeScript

- Strict mode: [yes/no]
- Prefer: [interfaces vs types, enums vs const objects, etc.]
- Import style: [named imports, barrel files, path aliases]
```
