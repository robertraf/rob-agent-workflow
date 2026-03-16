# Documentation Site — CLAUDE.md Template

Standard sections for CLAUDE.md in documentation site projects (Fumadocs or Docusaurus).

---

## Template

```markdown
# {project-name} — Claude Context

## What this project is

{Brief description — what is being documented, who are the readers.}

## Tech stack

- {Fumadocs / Docusaurus} for documentation framework
- MDX for content pages
- React components for interactive examples
- {Deployment target — Vercel, GitHub Pages, etc.}

## Project structure

| Directory | Purpose |
|-----------|---------|
| `content/docs/` or `docs/` | MDX documentation pages |
| `src/components/` | Custom React components used in docs |
| `public/` | Static assets (images, diagrams) |
| `{config file}` | Framework configuration |

## Development commands

| Command | Purpose |
|---------|---------|
| `bun install` | Install dependencies |
| `bun run dev` | Start dev server with hot reload |
| `bun run build` | Production build (validates all pages) |
| `bun run start` | Serve production build locally |

## Content conventions

- **File naming**: kebab-case MDX files (e.g., `user-preferences.mdx`)
- **Frontmatter**: Always include `title` and `description`
- **Headings**: Start at H1 (`#`), use H2 (`##`) for sections
- **Code blocks**: Always specify language for syntax highlighting
- **Links**: Use relative paths between doc pages
- **Images**: Store in `public/images/` with descriptive names
- **Callouts/Admonitions**: Use framework-specific syntax for tips, warnings, notes

## Writing style

- **Audience**: Developers integrating with the API / using the platform
- **Tone**: Direct, concise, technically precise
- **Structure**: Lead with what the reader needs to do, then explain why
- **Examples**: Include working code examples for every API endpoint or feature
- **Updates**: Keep docs in sync with API changes — run /generate-api-docs after API changes

## Git conventions

- Branch: `docs/{issue-number}-{short-name}` or `feat/{issue-number}-{short-name}`
- Commits: Conventional Commits format (use `docs:` type)
- PR: Imperative title, link to issue with `Closes #N`

## Important patterns

{Project-specific patterns — custom components, API reference structure, versioning strategy, etc.}
```

---

## Notes

- Sections above "Important patterns" are standard and should be synced
- "Important patterns" and anything below are project-specific — do not overwrite
- Adjust framework-specific references (Fumadocs vs Docusaurus)
