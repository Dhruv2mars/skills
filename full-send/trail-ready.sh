#!/usr/bin/env bash
# Marks the current branch's trail ready, but only when this clone's repo has an enabled approval gate: Entire tracks
# readiness nowhere else, and `entire trail ready` there only answers "did not mark the trail ready". Run it from the
# task's clone, with no arguments. The last line is the trail's state: report it as is.
set -euo pipefail
[ $# -eq 0 ] || { echo "usage: trail-ready.sh (no arguments; run it from the task's clone)" >&2; exit 2; }
gated=$(entire api --to cell '/api/v1/repos/{repo_id}/trails/gates' 2>/dev/null |
  jq -r '.gatesEnabled == true and any(.gates[]; .gateType == "approvals" and .enabled == true)') || {
  echo "trail-ready: could not read this repo's trail gates; the trail was not marked ready" >&2
  exit 2
}
if [ "$gated" != true ]; then
  echo "trail: open, no approval gate (not marked ready)"
  exit 0
fi
rc=0
out=$(entire trail ready 2>&1) || rc=$?
printf '%s\n' "$out"
if [ "$rc" -ne 0 ] || grep -qi 'did not mark' <<<"$out"; then
  echo "trail: open, not ready (entire did not mark it)"
  exit 1
fi
echo "trail: ready"
