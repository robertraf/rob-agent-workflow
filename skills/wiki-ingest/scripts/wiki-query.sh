#!/usr/bin/env bash
# wiki-query.sh — Keyword-based search over .wiki/index.md.
# Usage: wiki-query.sh <keyword1> [keyword2 ...]
# Tokenizes args (lowercase, drops stopwords and tokens <4 chars),
# greps lines in .wiki/index.md matching any token, ranks by match count.
# Exit 0 = matches found, 1 = no matches, 2 = no wiki.

set -uo pipefail

WIKI_INDEX=".wiki/index.md"

# Exit 2 if the wiki does not exist yet
if [[ ! -f "$WIKI_INDEX" ]]; then
  exit 2
fi

# Basic English stopwords — enough to avoid noise, small on purpose
STOPWORDS=" the and for with from this that into when what have been will shall "

# Collect valid tokens: lowercase, length ≥4, not a stopword
TOKENS=()
for arg in "$@"; do
  # split arg on non-word chars so "user,auth" → user auth
  for word in $(echo "$arg" | tr '[:upper:]' '[:lower:]' | tr -c 'a-z0-9' ' '); do
    [[ -z "$word" ]] && continue
    [[ ${#word} -lt 4 ]] && continue
    case "$STOPWORDS" in
      *" $word "*) continue ;;
    esac
    TOKENS+=("$word")
  done
done

# If no valid tokens remain, there's nothing to match
if [[ ${#TOKENS[@]} -eq 0 ]]; then
  exit 1
fi

# Score each line of the index: count how many tokens appear (case-insensitive)
# Only consider lines that look like entries (start with "- [")
MATCHES=$(
  grep -n '^- \[' "$WIKI_INDEX" 2>/dev/null | while IFS= read -r line; do
    # line format: "LINENO:- [Title](file.md) — summary"
    score=0
    lc_line=$(echo "$line" | tr '[:upper:]' '[:lower:]')
    for t in "${TOKENS[@]}"; do
      if [[ "$lc_line" == *"$t"* ]]; then
        score=$((score + 1))
      fi
    done
    if [[ $score -gt 0 ]]; then
      # content part after "LINENO:"
      content="${line#*:}"
      printf "%d\t%s\n" "$score" "$content"
    fi
  done
)

if [[ -z "$MATCHES" ]]; then
  exit 1
fi

# Sort by score desc, strip the score column for output
echo "$MATCHES" | sort -t $'\t' -k1,1nr | cut -f2-
exit 0
