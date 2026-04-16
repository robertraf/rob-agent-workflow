# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-04-15

### Added

- Plugin manifest (`.claude-plugin/plugin.json`) for Claude Code plugin distribution
- Self-hosted marketplace (`marketplace.json`) for `plugin marketplace add`
- Automatic PreToolUse hook (`hooks/hooks.json`) blocking dangerous git operations
- `CHANGELOG.md` for version tracking

### Changed

- Orchestrator skill renamed from `/sdd` to `/run` (invoked as `/sdd:run` in plugin namespace)
- Script paths in `/migrate` and `/review-migration` now use `${CLAUDE_SKILL_DIR}` for plugin cache compatibility
- `settings.json` stripped to plugin-supported keys only (permissions moved to README as recommended config)

### Removed

- `install.sh` — replaced by plugin-only distribution model
