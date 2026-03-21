#!/usr/bin/env bash
# validate-skills.sh — Validates all skills against Anthropic's official guide.
# Reference: "The Complete Guide to Building Skills for Claude" (Ch.1-5)
# Usage: ./tests/validate-skills.sh [skills-dir]
# Exit 0 = all pass, Exit 1 = failures found.

set -euo pipefail

SKILLS_DIR="${1:-skills}"
OK=0
WARN=0
FAIL=0
SKILLS_TESTED=0

# --- Output helpers (match project conventions) ---
pass()  { echo "  ✓ $*"; OK=$((OK + 1)); }
warn()  { echo "  ⚠ $*"; WARN=$((WARN + 1)); }
fail()  { echo "  ✗ $*"; FAIL=$((FAIL + 1)); }

# --- Extract YAML frontmatter field ---
# Extracts a multi-line YAML field value (handles > folded scalars)
extract_frontmatter() {
  local file="$1"
  local field="$2"
  # Get content between first two --- delimiters only
  local frontmatter first_delim second_delim
  first_delim=$(grep -n '^---$' "$file" | sed -n '1p' | cut -d: -f1)
  second_delim=$(grep -n '^---$' "$file" | sed -n '2p' | cut -d: -f1)
  frontmatter=$(sed -n "$((first_delim + 1)),$((second_delim - 1))p" "$file")

  # Extract field value - handle both single-line and multi-line (folded >) values
  local value=""
  local in_field=false
  while IFS= read -r line; do
    if [[ "$line" =~ ^${field}:\ *\>?\ *(.*)$ ]]; then
      in_field=true
      value="${BASH_REMATCH[1]}"
      continue
    fi
    if $in_field; then
      # Stop if we hit another top-level field (not indented)
      if [[ "$line" =~ ^[a-zA-Z] ]]; then
        break
      fi
      # Append indented continuation lines
      if [[ "$line" =~ ^[[:space:]]+(.*) ]]; then
        value="$value ${BASH_REMATCH[1]}"
      else
        break
      fi
    fi
  done <<< "$frontmatter"

  echo "$value" | sed 's/^[[:space:]]*//' | sed 's/[[:space:]]*$//'
}

# --- Extract raw frontmatter block (between first two --- only) ---
extract_raw_frontmatter() {
  local file="$1"
  local first second
  first=$(grep -n '^---$' "$file" | sed -n '1p' | cut -d: -f1)
  second=$(grep -n '^---$' "$file" | sed -n '2p' | cut -d: -f1)
  if [[ -n "$first" && -n "$second" ]]; then
    sed -n "$((first + 1)),$((second - 1))p" "$file"
  fi
}

# --- Extract SKILL.md body (after second ---) ---
extract_body() {
  local file="$1"
  # Find the line number of the second --- and print everything after it
  local second_delim
  second_delim=$(grep -n '^---$' "$file" | sed -n '2p' | cut -d: -f1)
  if [[ -n "$second_delim" ]]; then
    tail -n +"$((second_delim + 1))" "$file"
  fi
}

echo "=== Skill Validation Suite ==="
echo "Reference: The Complete Guide to Building Skills for Claude"
echo ""

for skill_dir in "$SKILLS_DIR"/*/; do
  skill_name=$(basename "$skill_dir")
  skill_file="$skill_dir/SKILL.md"
  SKILLS_TESTED=$((SKILLS_TESTED + 1))

  echo "Testing: $skill_name"

  # --- Check 1: SKILL.md exists (exact case) [Ch.1 p.10] ---
  if [[ -f "$skill_file" ]]; then
    pass "SKILL.md exists"
  else
    fail "SKILL.md not found (must be exactly SKILL.md, case-sensitive)"
    echo ""
    continue
  fi

  # --- Check 2: Folder name is kebab-case [Ch.1 p.10] ---
  if [[ "$skill_name" =~ ^[a-z][a-z0-9]*(-[a-z0-9]+)*$ ]]; then
    pass "Folder name is kebab-case"
  else
    fail "Folder name '$skill_name' is not kebab-case (no spaces, underscores, or capitals)"
  fi

  # --- Check 3: No README.md inside skill folder [Ch.1 p.10] ---
  if [[ -f "$skill_dir/README.md" ]]; then
    fail "README.md found inside skill folder (put docs in SKILL.md or references/)"
  else
    pass "No README.md in skill folder"
  fi

  # --- Check 4: name field present and kebab-case [Ch.1 p.10] ---
  name_value=$(extract_frontmatter "$skill_file" "name")
  if [[ -z "$name_value" ]]; then
    fail "name field missing in frontmatter"
  elif [[ "$name_value" =~ ^[a-z][a-z0-9]*(-[a-z0-9]+)*$ ]]; then
    pass "name field is kebab-case: '$name_value'"
  else
    fail "name field '$name_value' is not kebab-case"
  fi

  # --- Check 5: name matches folder name [Ch.1 p.10] ---
  if [[ "$name_value" == "$skill_name" ]]; then
    pass "name matches folder name"
  else
    fail "name '$name_value' does not match folder '$skill_name'"
  fi

  # --- Check 6: No "claude" or "anthropic" in name [Ch.1 p.11] ---
  name_lower=$(echo "$name_value" | tr '[:upper:]' '[:lower:]')
  if [[ "$name_lower" == *"claude"* || "$name_lower" == *"anthropic"* ]]; then
    fail "name contains forbidden word ('claude' or 'anthropic')"
  else
    pass "No forbidden words in name"
  fi

  # --- Check 7: description field present [Ch.1 p.10] ---
  desc_value=$(extract_frontmatter "$skill_file" "description")
  if [[ -z "$desc_value" ]]; then
    fail "description field missing in frontmatter"
  else
    pass "description field present"
  fi

  # --- Check 8: Description under 1024 chars [Ch.1 p.10] ---
  desc_len=${#desc_value}
  if [[ $desc_len -le 1024 ]]; then
    pass "Description length: ${desc_len}/1024 chars"
  else
    fail "Description too long: ${desc_len}/1024 chars"
  fi

  # --- Check 9: No XML angle brackets in frontmatter [Ch.1 p.11] ---
  # Match actual XML-like tags (e.g., <div>, </span>) but not YAML syntax (>, ->)
  raw_fm=$(extract_raw_frontmatter "$skill_file")
  if echo "$raw_fm" | grep -qE '</?[a-zA-Z][a-zA-Z0-9]*[^>]*>'; then
    fail "XML angle brackets found in frontmatter"
  else
    pass "No XML angle brackets in frontmatter"
  fi

  # --- Check 10: Description has trigger phrases [Ch.2 p.11] ---
  if echo "$desc_value" | grep -qiE '(Use when|when user says|when user|Use for)'; then
    pass "Description includes trigger phrases"
  else
    warn "Description missing trigger phrases ('Use when...', 'when user says...')"
  fi

  # --- Check 11: Description has negative triggers [Ch.5 p.25] ---
  if echo "$desc_value" | grep -qiE '(Do NOT|Do not use|NOT use for)'; then
    pass "Description includes negative triggers"
  else
    warn "Description missing negative triggers ('Do NOT use for...')"
  fi

  # --- Check 12: SKILL.md body under 5000 words [Ch.5 p.27] ---
  body=$(extract_body "$skill_file")
  word_count=$(echo "$body" | wc -w | tr -d ' ')
  if [[ $word_count -le 5000 ]]; then
    pass "Body word count: ${word_count}/5000"
  else
    fail "Body too long: ${word_count}/5000 words"
  fi

  # --- Check 13: Gotchas/error handling section [Ch.2 p.13] ---
  if echo "$body" | grep -qiE '(## Gotchas|## Common Issues|## Error Handling|## Troubleshooting)'; then
    pass "Error handling / Gotchas section found"
  else
    warn "No Gotchas or error handling section found"
  fi

  # --- Check 14: Bundled files referenced from body [Ch.2 p.13] ---
  has_scripts=false
  has_references=false
  unreferenced=""

  if [[ -d "$skill_dir/scripts" ]] && [[ $(ls -A "$skill_dir/scripts" 2>/dev/null) ]]; then
    has_scripts=true
  fi
  if [[ -d "$skill_dir/references" ]] && [[ $(ls -A "$skill_dir/references" 2>/dev/null) ]]; then
    has_references=true
  fi

  if $has_scripts; then
    if echo "$body" | grep -q 'scripts/'; then
      pass "Bundled scripts/ referenced in body"
    else
      fail "scripts/ directory exists but is not referenced in SKILL.md body"
      unreferenced="scripts"
    fi
  fi

  if $has_references; then
    if echo "$body" | grep -q 'references/'; then
      pass "Bundled references/ referenced in body"
    else
      fail "references/ directory exists but is not referenced in SKILL.md body"
      unreferenced="references"
    fi
  fi

  if ! $has_scripts && ! $has_references; then
    pass "No bundled files to reference (skill is self-contained)"
  fi

  echo ""
done

# --- Summary ---
TOTAL=$((OK + WARN + FAIL))
echo "═══════════════════════════════════════"
echo "  $SKILLS_TESTED skills tested"
echo "  OK: $OK   WARN: $WARN   FAIL: $FAIL"
echo "═══════════════════════════════════════"

if [[ $FAIL -gt 0 ]]; then
  echo "  RESULT: FAIL"
  exit 1
else
  echo "  RESULT: PASS"
  exit 0
fi
