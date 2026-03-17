---
globs: skills/**/SKILL.md
---

# Skill Conventions

When editing SKILL.md files, follow these rules strictly:

- **Language:** All skill content must be in English.
- **Tone:** Direct and imperative. No fluff.
- **Framework agnostic:** Skills must NOT reference specific languages or frameworks. They adapt to whatever project they run in.
- **TDD first:** `/implement` must enforce test-before-code strictly.
- **Conventional commits:** `/ship` must use the conventional commit format.
- **GitHub CLI:** Use `gh` for all GitHub operations (issues, PRs).

## Frontmatter format

Every SKILL.md must have YAML frontmatter with:
- `name`: kebab-case skill name
- `description`: Multi-line description including trigger phrases and negative triggers
- `metadata`: author, version, category, tags
- `allowed-tools` (optional): Comma-separated list of tools the skill can use without permission prompts
- `argument-hint` (optional): Autocomplete hint shown to user (e.g., `[feature description]`)
- `context` (optional): Set to `fork` for isolated execution
- `model` (optional): Model override for the skill
