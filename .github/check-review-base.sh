#!/usr/bin/env bash
# Fails when a skill builds a review brief's base without codex-loop/base.sh: agents copied display text (the RTK hook's
# "ok fetched <sha>" for `git fetch`) into `Base:`, and reviewers got a bad ref. Checks each paragraph of the given
# files (default: every */SKILL.md): one with a `Base:` line or `git merge-base` must name base.sh, and "ok fetched"
# never belongs in a skill.
set -euo pipefail
[ $# -gt 0 ] || set -- */SKILL.md
fail=0
for f in "$@"; do
  [ -r "$f" ] || { echo "::error file=$f::cannot read"; fail=1; continue; }
  while IFS= read -r p; do
    echo "::error file=$f::take a review base only from codex-loop/base.sh output: $p"
    fail=1
  done < <(sed 's/^[[:space:]]*$//' "$f" | awk -v RS= '{ gsub(/[[:space:]]+/, " ") }
    tolower($0) ~ /ok fetched/ || (($0 ~ /Base:/ || $0 ~ /git merge-base/) && $0 !~ /base\.sh/)')
done
exit $fail
