#!/usr/bin/env bash
# Fails when a skill's SKILL.md lacks frontmatter that names its folder and has a description.
set -euo pipefail
fail=0
for f in */SKILL.md; do
  dir=${f%/SKILL.md}
  head -1 "$f" | grep -qx -- '---' || { echo "::error file=$f::must start with --- frontmatter"; fail=1; continue; }
  fm=$(awk 'NR == 1 { next } /^---$/ { exit } { print }' "$f")
  grep -qx "name: $dir" <<<"$fm" || { echo "::error file=$f::frontmatter needs 'name: $dir'"; fail=1; }
  grep -q '^description: .\{20,\}' <<<"$fm" || { echo "::error file=$f::frontmatter needs a description"; fail=1; }
done
exit $fail
