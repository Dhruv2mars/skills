#!/usr/bin/env bash
# Marks this clone's trail ready, but only when its repo has an enabled approval gate: Entire tracks readiness
# nowhere else, and `entire trail ready` there only answers "did not mark the trail ready". Run it from the clone;
# arguments go to `entire trail ready`. The last line is the trail's state: report it as is.
set -euo pipefail
gated=$(entire api --to cell '/api/v1/repos/{repo_id}/trails/gates' 2>/dev/null |
  jq -r '.gatesEnabled == true and any(.gates[]; .gateType == "approvals" and .enabled == true)') || {
  echo "trail-ready: could not read this repo's trail gates; the trail was not marked ready" >&2
  exit 2
}
if [ "$gated" != true ]; then
  echo "trail: open, no approval gate (not marked ready)"
  exit 0
fi
out=$(entire trail ready "$@" 2>&1)
printf '%s\n' "$out"
if grep -qi 'did not mark' <<<"$out"; then
  echo "trail: open, not ready (entire did not mark it)"
  exit 1
fi
echo "trail: ready"
