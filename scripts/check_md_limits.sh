#!/usr/bin/env bash
# Validate Markdown documentation limits: <4000 words and <4000 lines per file.
# Usage: ./scripts/check_md_limits.sh [root-dir]
set -euo pipefail

root="${1:-.}"
limit=4000
fail=0
count=0

while IFS= read -r -d '' file; do
  count=$((count + 1))
  words=$(wc -w < "$file")
  lines=$(wc -l < "$file")
  status="OK"
  if (( words >= limit || lines >= limit )); then
    status="FAIL"
    fail=1
  fi
  printf '%-4s %6d words %6d lines  %s\n' "$status" "$words" "$lines" "${file#"$root"/}"
done < <(find "$root" -type d \( -name .git -o -name node_modules -o -name vendor \) -prune -o -type f -name '*.md' -print0 | sort -z)

if (( count == 0 )); then
  echo "No Markdown files found under: $root" >&2
  exit 2
fi

if (( fail )); then
  echo "FAILED: at least one Markdown file reached the $limit limit." >&2
  exit 1
fi

echo "PASSED: $count Markdown file(s) under $limit words and $limit lines."
