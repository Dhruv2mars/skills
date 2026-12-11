#!/usr/bin/env bash
# Prints the review base for codex-loop's brief: the merge base of HEAD and <ref>, as exactly one 40-hex SHA, or exits
# non-zero. The brief's `Base:` takes only this output: the RTK hook rewrites `git fetch` output to "ok fetched", and
# briefs copied from it carried "Base: ok fetched <sha>". Run it from the change's clone. An origin/<branch> ref is
# fetched first, quietly.
set -euo pipefail
[ $# -eq 1 ] || { echo "usage: base.sh <ref> (origin/<branch>, a commit, or HEAD)" >&2; exit 2; }
if [[ $1 == origin/* ]]; then
  git fetch --quiet origin >&2 || { echo "base.sh: git fetch origin failed" >&2; exit 1; }
fi
commit=$(git rev-parse --quiet --verify "$1^{commit}") || { echo "base.sh: not a commit: $1" >&2; exit 1; }
base=$(git merge-base HEAD "$commit") || { echo "base.sh: no merge base of HEAD and $1" >&2; exit 1; }
[[ $base =~ ^[0-9a-f]{40}$ ]] || { echo "base.sh: unexpected merge-base output: $base" >&2; exit 1; }
printf '%s\n' "$base"
