#!/usr/bin/env bash
# Fails when a skill tells the agent to mark a PR or trail ready without trail-ready.sh: `entire trail ready` on a
# repo with no approval gate marks nothing, and agents then report the trail as ready (see full-send/trail-ready.sh).
# `entire trail ready --undo` returns a trail to draft, so it does not count.
# Checks each paragraph of the given files (default: every */SKILL.md), so a phrase split across lines still counts.
set -euo pipefail
[ $# -gt 0 ] || set -- */SKILL.md
fail=0
for f in "$@"; do
  [ -r "$f" ] || { echo "::error file=$f::cannot read"; fail=1; continue; }
  while IFS= read -r p; do
    echo "::error file=$f::mark a PR or trail ready only through full-send/trail-ready.sh: $p"
    fail=1
  done < <(awk -v RS= '{ gsub(/[[:space:]]+/, " "); s = tolower($0); gsub(/trail ready --undo/, "", s) }
    s ~ /trail ready|gh pr ready|marks? (it|(a|the|your) (draft|pr|pull request|trail))( as)? ready/ &&
    $0 !~ /trail-ready\.sh/' "$f")
done
exit $fail
