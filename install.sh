#!/usr/bin/env bash
# install.sh — Symlink agent-workflow skills and agents into ~/.claude/
# Based on the pattern from brianlovin/agent-config

set -euo pipefail

# ── Configuration ────────────────────────────────────────────────────────────

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_SOURCE_DIR="$REPO_DIR/skills"
AGENTS_SOURCE_DIR="$REPO_DIR/agents"
RULES_SOURCE_DIR="$REPO_DIR/.claude/rules"
MCP_SOURCE="$REPO_DIR/.mcp.json"
CLAUDE_SKILLS_DIR="${HOME}/.claude/skills"
CLAUDE_AGENTS_DIR="${HOME}/.claude/agents"
BACKUP_SUFFIX=".backup.$(date +%Y%m%d_%H%M%S)"

# ── Flags ────────────────────────────────────────────────────────────────────

DRY_RUN=false
FORCE=false

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=true ;;
    --force)   FORCE=true ;;
    --help|-h)
      echo "Usage: ./install.sh [--dry-run] [--force]"
      echo ""
      echo "  --dry-run   Preview symlinks without making changes"
      echo "  --force     Overwrite existing skills/agents without prompting"
      exit 0
      ;;
    *)
      echo "Unknown flag: $arg (use --help for usage)"
      exit 1
      ;;
  esac
done

# ── Helpers ───────────────────────────────────────────────────────────────────

log()     { echo "  $*"; }
success() { echo "  ✓ $*"; }
warn()    { echo "  ⚠ $*"; }
info()    { echo "  → $*"; }

# Handles linking or copying a single item
# Usage: install_item <source> <target> <label>
install_item() {
  local source="$1"
  local target="$2"
  local label="$3"

  info "$label"
  log "  source : $source"
  log "  target : $target"

  if [[ "$DRY_RUN" == true ]]; then
    if [[ -e "$target" || -L "$target" ]]; then
      log "  status : would replace existing"
    else
      log "  status : would create new"
    fi
    echo ""
    return 0
  fi

  # Handle existing target
  if [[ -e "$target" || -L "$target" ]]; then
    if [[ "$FORCE" == true ]]; then
      log "  status : replacing (--force)"
      rm -rf "$target"
    else
      echo ""
      read -rp "  '$target' already exists. [k]eep / [r]eplace? " choice
      case "$choice" in
        r|R|replace)
          backup_path="${target}${BACKUP_SUFFIX}"
          log "  backup : $backup_path"
          mv "$target" "$backup_path"
          ;;
        *)
          log "  status : kept existing"
          echo ""
          return 0
          ;;
      esac
    fi
  fi

  # Create symlink for directories, copy for files
  if [[ -d "$source" ]]; then
    ln -s "$source" "$target"
  else
    cp "$source" "$target"
  fi
  success "Installed $label"
  echo ""
  return 0
}

# ── Preflight ─────────────────────────────────────────────────────────────────

echo ""
echo "agent-workflow installer"
echo "══════════════════════════════"
echo ""

if [[ "$DRY_RUN" == true ]]; then
  warn "DRY RUN — no changes will be made"
  echo ""
fi

# Ensure skills source directory exists
if [[ ! -d "$SKILLS_SOURCE_DIR" ]]; then
  echo "Error: skills/ directory not found at $SKILLS_SOURCE_DIR"
  exit 1
fi

# Create target directories if needed
if [[ "$DRY_RUN" == false ]]; then
  mkdir -p "$CLAUDE_SKILLS_DIR"
  mkdir -p "$CLAUDE_AGENTS_DIR"
fi

# ── Install skills ─────────────────────────────────────────────────────────────

echo "Skills to install:"
echo ""

skill_count=0
installed_count=0

for skill_dir in "$SKILLS_SOURCE_DIR"/*/; do
  [[ -d "$skill_dir" ]] || continue

  skill_name="$(basename "$skill_dir")"
  skill_file="$skill_dir/SKILL.md"
  target_link="$CLAUDE_SKILLS_DIR/$skill_name"

  skill_count=$((skill_count + 1))

  # Validate SKILL.md exists
  if [[ ! -f "$skill_file" ]]; then
    warn "Skipping $skill_name — SKILL.md not found"
    continue
  fi

  if install_item "$skill_dir" "$target_link" "$skill_name"; then
    [[ "$DRY_RUN" == false ]] && installed_count=$((installed_count + 1))
  fi
done

# ── Install agents ─────────────────────────────────────────────────────────────

echo ""
echo "Agents to install:"
echo ""

agent_count=0
agent_installed_count=0

if [[ -d "$AGENTS_SOURCE_DIR" ]]; then
  for agent_file in "$AGENTS_SOURCE_DIR"/*.md; do
    [[ -f "$agent_file" ]] || continue

    agent_name="$(basename "$agent_file")"
    target_path="$CLAUDE_AGENTS_DIR/$agent_name"

    agent_count=$((agent_count + 1))

    if install_item "$agent_file" "$target_path" "$agent_name"; then
      [[ "$DRY_RUN" == false ]] && agent_installed_count=$((agent_installed_count + 1))
    fi
  done
else
  log "No agents/ directory found — skipping"
  echo ""
fi

# ── Install rules (project-level copy) ────────────────────────────────────────

echo ""
echo "Rules available (loaded from .claude/rules/ when matching files are touched):"
echo ""

if [[ -d "$RULES_SOURCE_DIR" ]]; then
  for rule_file in "$RULES_SOURCE_DIR"/*.md; do
    [[ -f "$rule_file" ]] || continue
    rule_name="$(basename "$rule_file")"
    info "$rule_name"
  done
  echo ""
else
  log "No .claude/rules/ directory found — skipping"
  echo ""
fi

# ── Install .mcp.json ─────────────────────────────────────────────────────────

echo ""
echo "MCP configuration:"
echo ""

if [[ -f "$MCP_SOURCE" ]]; then
  info ".mcp.json (Context7 MCP server)"
  echo ""
else
  log "No .mcp.json found — skipping"
  echo ""
fi

# ── Summary ────────────────────────────────────────────────────────────────────

echo "══════════════════════════════"
if [[ "$DRY_RUN" == true ]]; then
  echo "  Dry run complete — $skill_count skill(s) and $agent_count agent(s) previewed, no changes made."
else
  echo "  Done — $installed_count skill(s) and $agent_installed_count agent(s) installed."
  echo ""
  echo "  Skills available in Claude Code:"
  for skill_dir in "$SKILLS_SOURCE_DIR"/*/; do
    [[ -d "$skill_dir" ]] || continue
    skill_name="$(basename "$skill_dir")"
    echo "    /$skill_name"
  done
  echo ""
  echo "  Agents available:"
  if [[ -d "$AGENTS_SOURCE_DIR" ]]; then
    for agent_file in "$AGENTS_SOURCE_DIR"/*.md; do
      [[ -f "$agent_file" ]] || continue
      echo "    $(basename "$agent_file" .md)"
    done
  fi
fi
echo ""
