#!/usr/bin/env bash
# install.sh — Symlink agent-workflow skills into ~/.claude/skills/
# Based on the pattern from brianlovin/agent-config

set -euo pipefail

# ── Configuration ────────────────────────────────────────────────────────────

SKILLS_SOURCE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/skills" && pwd)"
CLAUDE_SKILLS_DIR="${HOME}/.claude/skills"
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
      echo "  --force     Overwrite existing skills without prompting"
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

# ── Preflight ─────────────────────────────────────────────────────────────────

echo ""
echo "agent-workflow skill installer"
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

# Create target directory if needed
if [[ "$DRY_RUN" == false && ! -d "$CLAUDE_SKILLS_DIR" ]]; then
  log "Creating $CLAUDE_SKILLS_DIR"
  mkdir -p "$CLAUDE_SKILLS_DIR"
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

  info "$skill_name"
  log "  source : $skill_dir"
  log "  target : $target_link"

  if [[ "$DRY_RUN" == true ]]; then
    if [[ -e "$target_link" || -L "$target_link" ]]; then
      log "  status : would replace existing link/directory"
    else
      log "  status : would create new symlink"
    fi
    echo ""
    continue
  fi

  # Handle existing target
  if [[ -e "$target_link" || -L "$target_link" ]]; then
    if [[ "$FORCE" == true ]]; then
      log "  status : replacing (--force)"
      rm -rf "$target_link"
    else
      # Interactive prompt
      echo ""
      read -rp "  '~/.claude/skills/$skill_name' already exists. [k]eep / [r]eplace / [d]iff? " choice
      case "$choice" in
        r|R|replace)
          backup_path="${target_link}${BACKUP_SUFFIX}"
          log "  backup : $backup_path"
          mv "$target_link" "$backup_path"
          ;;
        d|D|diff)
          if [[ -L "$target_link" ]]; then
            diff -u "$(readlink "$target_link")/SKILL.md" "$skill_file" || true
          else
            diff -u "$target_link/SKILL.md" "$skill_file" || true
          fi
          read -rp "  Replace? [y/N] " confirm
          if [[ "$confirm" =~ ^[yY]$ ]]; then
            backup_path="${target_link}${BACKUP_SUFFIX}"
            log "  backup : $backup_path"
            mv "$target_link" "$backup_path"
          else
            log "  status : kept existing"
            echo ""
            continue
          fi
          ;;
        *)
          log "  status : kept existing"
          echo ""
          continue
          ;;
      esac
    fi
  fi

  # Create symlink
  ln -s "$skill_dir" "$target_link"
  success "Installed $skill_name → $target_link"
  installed_count=$((installed_count + 1))
  echo ""
done

# ── Summary ────────────────────────────────────────────────────────────────────

echo "══════════════════════════════"
if [[ "$DRY_RUN" == true ]]; then
  echo "  Dry run complete — $skill_count skill(s) previewed, no changes made."
else
  echo "  Done — $installed_count of $skill_count skill(s) installed."
  echo ""
  echo "  Skills are available in Claude Code as:"
  for skill_dir in "$SKILLS_SOURCE_DIR"/*/; do
    [[ -d "$skill_dir" ]] || continue
    skill_name="$(basename "$skill_dir")"
    echo "    /$skill_name"
  done
fi
echo ""
