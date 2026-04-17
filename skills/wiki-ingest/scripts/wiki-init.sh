#!/usr/bin/env bash
# wiki-init.sh — Idempotently initialize the repo-scoped .wiki/ directory.
# Usage: wiki-init.sh
# Creates .wiki/ with index.md, log.md, CLAUDE.md if missing.
# Preserves any existing content. Safe to run multiple times.
# Exit 0 always on success.

set -euo pipefail

WIKI_DIR=".wiki"

mkdir -p "$WIKI_DIR"

if [[ ! -f "$WIKI_DIR/index.md" ]]; then
  cat > "$WIKI_DIR/index.md" <<'EOF'
# Wiki Index

Repo-scoped knowledge base maintained by the SDD workflow. Entries are grouped by page type. Consult this file first; drill into specific pages as needed.

## Specs

## Plans

## Tasks Summaries

## Review Findings

## Lessons
EOF
fi

if [[ ! -f "$WIKI_DIR/log.md" ]]; then
  cat > "$WIKI_DIR/log.md" <<'EOF'
# Wiki Log

Chronological, append-only record of wiki activity. Each entry starts with `## [YYYY-MM-DD] {stage} | {title}` so entries are grep-parseable (e.g. `grep "^## \[" log.md | tail -5`).
EOF
fi

if [[ ! -f "$WIKI_DIR/CLAUDE.md" ]]; then
  cat > "$WIKI_DIR/CLAUDE.md" <<'EOF'
# Wiki Conventions

This directory is a repo-scoped knowledge base maintained by the SDD workflow skills. All content must be in English. Never edit wiki pages by hand as an agent — always go through `/sdd:wiki-ingest`.

## How to consult

- Read `index.md` first; it lists every page grouped by type with a one-line summary.
- Use `grep -i <keyword> index.md` to find related pages, or run `skills/wiki-ingest/scripts/wiki-query.sh <keywords>` for ranked matches.

## How to write (via skills only)

- Ingestion happens only with explicit user confirmation.
- Pages are created by `/sdd:wiki-ingest` in two stages:
  - `--preliminary`: written post-`/ship`, before merge. Contains spec, plan, tasks summary.
  - `--final`: written post-merge via `/sdd:wiki-close-loop`. Contains review findings and lessons.

## Page types

- `spec-*`: functional specs produced by `/spec`.
- `plan-*`: technical plans produced by `/plan`.
- `tasks-summary-*`: task breakdowns produced by `/tasks`.
- `review-findings-*`: notable findings from `/review`.
- `lessons-*`: post-merge retrospectives.

## Naming

Pages follow `{type}-{YYYY-MM-DD}-{slug}.md` with slug in kebab-case, ≤40 chars. Collisions get suffixed `-2`, `-3`, etc.

## Frontmatter

Every page includes YAML frontmatter: type, title, slug, date, pr_number, branch, related, keywords, source_session, stage.
EOF
fi

exit 0
