# Wiki Conventions

The repo-scoped wiki lives in `.wiki/` at the repo root. It accumulates high-value SDD artifacts — specs, plans, tasks summaries, review findings, and post-merge lessons — so future sessions can consult prior work instead of rediscovering context.

## Ownership

- **Skills write.** Only `/sdd:wiki-ingest` and `/sdd:wiki-close-loop` create or modify wiki pages.
- **Users curate.** Users may edit pages by hand when needed. Agents must not.
- **Ingestion is opt-in.** Every write requires explicit user confirmation. `/ship` and `/wiki:close-loop` prompt before touching the wiki.

## Directory layout

```
.wiki/
├── index.md           # catalog of all pages, grouped by H2 sections
├── log.md             # chronological append-only activity log
├── CLAUDE.md          # seed conventions (mirrors this file, shorter)
├── spec-*.md
├── plan-*.md
├── tasks-summary-*.md
├── review-findings-*.md
└── lessons-*.md
```

Flat structure — the filename prefix encodes the type. No subdirectories.

## Page naming

```
{type}-{YYYY-MM-DD}-{slug}.md
```

- **type:** `spec`, `plan`, `tasks-summary`, `review-findings`, `lessons`
- **date:** ISO date (UTC) when the page was first written
- **slug:** kebab-case, ≤40 chars, derived from the page title
- **collisions:** suffix `-2`, `-3`, … when a filename already exists

## Frontmatter (required)

Every page begins with YAML frontmatter:

```yaml
---
type: spec | plan | tasks-summary | review-findings | lessons
title: <human-readable title>
slug: <kebab-case slug>
date: YYYY-MM-DD
pr_number: <N | null>
branch: <feat/N-name | null>
related: [<filename>, <filename>]   # cross-refs to other wiki pages
keywords: [<kw1>, <kw2>, ...]       # explicit keywords for matching
source_session: <short descriptor, optional>
stage: preliminary | final
---
```

`keywords` is what the matching algorithm uses most heavily — pick 3-8 terms that future sessions would grep for.

## `index.md` format

Grouped by type, each entry on one line:

```markdown
## Specs
- [Title](spec-YYYY-MM-DD-slug.md) — one-line summary (YYYY-MM-DD, PR #N)
```

Sections: `## Specs`, `## Plans`, `## Tasks Summaries`, `## Review Findings`, `## Lessons`. New entries go at the end of their section (chronological).

## `log.md` format

Append-only. Each entry:

```markdown
## [YYYY-MM-DD] {stage} | {title}
- Ingested: <filename1>, <filename2>
- PR: #N
- Branch: <branch-name>
- <optional note>
```

`{stage}` is `preliminary` or `final`. The consistent `## [YYYY-MM-DD] …` prefix lets the log be parsed with plain grep (e.g. `grep "^## \[" log.md | tail -5`).

## Matching algorithm (`wiki-query.sh`)

Consulted by `/spec`, `/plan`, and `/wiki:close-loop`:

1. Tokenize input: lowercase, split on non-alphanumeric.
2. Drop tokens `<4` chars.
3. Drop a small stopword list (`the`, `and`, `for`, `with`, `from`, `this`, `that`, `into`, `when`, `what`, `have`, `been`, `will`, `shall`).
4. For each entry line in `index.md` (lines starting with `- [`), count how many remaining tokens appear (case-insensitive substring match).
5. Keep lines with score ≥1. Rank by score descending.

Exit codes: `0` = ≥1 match, `1` = no match, `2` = no wiki.

Deterministic, single-pass, O(entries × tokens). No indexing, no fuzzy search.

## Lifecycle

- **Preliminary** page is written post-`/ship` (pre-merge). Content may still change based on review.
- **Final** page is written post-merge via `/wiki:close-loop`. It cross-links to the preliminary via `related:`.
- Preliminary pages are never deleted automatically. If a PR is closed without merging, `/wiki:close-loop` offers to remove the preliminary.

## Language

All wiki content is in English, consistent with `.claude/rules/git-conventions.md`. User prompts in other languages are translated before ingestion.

## Out of scope (for v1)

- Automatic ingestion without user confirmation.
- Global cross-repo wiki.
- Semantic search, embeddings, or external search engines (qmd/MCP).
- Image or binary asset handling.
- Automated lint / health-check passes.
- Contradiction detection between pages.
