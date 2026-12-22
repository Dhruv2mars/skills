#!/usr/bin/env bash
# skills pre-push checks (install-pre-push.sh finds its own copy by this line)
# Refuses a push whose commit fails the checks CI runs: agents pushed 437046d and d268f2e to main with a failing check
# and reported both as verified. Checks a clean export of each pushed commit, not the working tree.
set -euo pipefail
zero=$(git hash-object --stdin </dev/null | tr '0-9a-f' '0')
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
fail=0
while read -r _ sha ref _; do
  [ "$sha" != "$zero" ] || continue # a deletion
  case $ref in
    refs/heads/archive/* | refs/heads/entire/*) continue ;; # never reach CI
    refs/heads/*) ;;
    *) continue ;;
  esac
  dir=$tmp/$sha
  [ ! -d "$dir" ] || continue
  mkdir "$dir"
  git archive "$sha" | tar -x -C "$dir"
  if ! (
    # shellcheck disable=SC2046 # one variable name per word
    unset $(git rev-parse --local-env-vars)
    cd "$dir"
    if [ -f .github/run-checks.sh ]; then exec .github/run-checks.sh; fi
    # A commit from before run-checks.sh: run the check scripts it has
    rc=0
    for c in .github/check-*.sh .github/test-*.sh; do
      [ ! -f "$c" ] || out=$("$c" 2>&1) || { printf '%s\n' "$out"; rc=1; }
    done
    exit $rc
  ) >"$dir.log" 2>&1 </dev/null; then
    cat "$dir.log" >&2
    echo "pre-push: $sha fails the checks CI runs, so $ref was not pushed. Fix it, commit, and push again." >&2
    fail=1
  fi
done
exit $fail
