#!/usr/bin/env bash
# Runs every check CI requires except actionlint, which needs docker. CI calls this and so does the pre-push hook
# (pre-push.sh), so the two cannot drift: a new .github/check-*.sh or test-*.sh is picked up by both.
set -euo pipefail
cd "$(dirname "$0")/.."
fail=0
for c in .github/check-*.sh .github/test-*.sh; do
  if out=$("$c" 2>&1); then echo "ok: $c"; else printf '%s\n' "$out" "::error::$c failed"; fail=1; fi
done
exit $fail
