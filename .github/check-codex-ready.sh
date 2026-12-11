#!/usr/bin/env bash
# Fails when a skill starts a review delegate or the Codex CLI without the codex-loop/codex-ready.sh preflight: agents
# started Codex reviews after its usage limit was hit, each failed in seconds, and they asked Dhruv or launched
# duplicates. Checks each paragraph of the given files (default: every */SKILL.md): one that names delegate_task,
# codex exec, or the Codex CLI must name codex-ready.sh. Tool-loading lines (mcp__t3-code__delegate_task) do not count.
set -euo pipefail
[ $# -gt 0 ] || set -- */SKILL.md
fail=0
for f in "$@"; do
  [ -r "$f" ] || { echo "::error file=$f::cannot read"; fail=1; continue; }
  while IFS= read -r p; do
    echo "::error file=$f::run codex-loop/codex-ready.sh before starting Codex: $p"
    fail=1
  done < <(sed 's/^[[:space:]]*$//' "$f" | awk -v RS= '{ gsub(/[[:space:]]+/, " "); s = $0; gsub(/__delegate_task/, "", s) }
    (s ~ /delegate_task/ || tolower(s) ~ /codex exec|codex cli/) && $0 !~ /codex-ready\.sh/')
done
exit $fail
