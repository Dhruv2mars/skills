#!/usr/bin/env bash
# Installs pre-push.sh in this clone (its worktrees share it). Entire owns hooks/pre-push and each of its hooks runs the
# one it replaced, so this goes in the first free slot at the end of that chain. Rerun it after pre-push.sh changes.
# skills-checks/ beside it holds the checks for commits that predate run-checks.sh.
set -euo pipefail
cd "$(dirname "$0")"
hooks=$(git rev-parse --path-format=absolute --git-common-dir)/hooks
if git config core.hooksPath >/dev/null; then
  echo "install-pre-push: core.hooksPath is set, so git may not run $hooks; not installed" >&2; exit 1
fi
slot=$hooks/pre-push
# shellcheck disable=SC2016 # literal text of the hooks
while [ -e "$slot" ] && ! grep -q '^# skills pre-push checks' "$slot"; do
  if grep -qF '"$0.pre-entire-brain"' "$slot"; then next=$slot.pre-entire-brain
  elif grep -qF '"$_entire_hook_dir/pre-push.pre-entire" "$@"' "$slot"; then next=$hooks/pre-push.pre-entire
  else next=$slot; fi
  [ "$next" != "$slot" ] || { echo "install-pre-push: $slot does not run a chained hook; not installed" >&2; exit 1; }
  slot=$next
done
mkdir -p "$hooks/skills-checks"
install -m 755 run-checks.sh check-frontmatter.sh check-report-template.sh "$hooks/skills-checks/"
install -m 755 pre-push.sh "$slot"
echo "installed: $slot"
