#!/usr/bin/env bash
# Proves codex-loop/codex-ready.sh and .github/check-codex-ready.sh on the real failure: the Codex usage-limit notices
# from failed review delegates (fixtures/codex-ready), and the skill text that started Codex without a preflight.
set -euo pipefail
cd "$(dirname "$0")/.."
fx=.github/fixtures/codex-ready
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
export TZ=UTC CODEX_READY_STATE=$tmp/until
fail=0
at() { date -u -d "$1" +%s 2>/dev/null || date -u -j -f '%Y-%m-%d %H:%M' "$1" +%s; }
expect() { # <want exit> <want output substring> <cmd...>
  local want=$1 text=$2 got=0 out; shift 2
  out=$("$@" 2>&1) || got=$?
  if [ "$got" -ne "$want" ] || [[ $out != *"$text"* ]]; then
    echo "FAIL: $* -> exit $got, '$out' (want exit $want, '$text')"; fail=1
  else echo "ok: $out"; fi
}
ready=codex-loop/codex-ready.sh
# shellcheck disable=SC2329 # called through expect
record() { CODEX_READY_NOW=$1 "$ready" --record <"$2"; }

CODEX_READY_NOW=$(at '2026-12-12 05:00') expect 0 "codex: ready" "$ready"
expect 1 "codex: out until Dec 15 2026 12:54 PM" record "$(at '2026-12-12 05:00')" "$fx/dated.txt"
CODEX_READY_NOW=$(at '2026-12-15 12:53') expect 1 "out until Dec 15 2026 12:54 PM" "$ready"
CODEX_READY_NOW=$(at '2026-12-15 12:54') expect 0 "codex: ready" "$ready"
expect 1 "codex: out until Dec 11 2026 9:12 AM" record "$(at '2026-12-11 05:00')" "$fx/time-only.txt"
expect 1 "codex: out until Dec 12 2026 9:12 AM" record "$(at '2026-12-11 23:00')" "$fx/time-only.txt"
CODEX_READY_NOW=$(at '2026-12-12 09:12') expect 0 "codex: ready" "$ready"
expect 0 "codex: ready" record "$(at '2026-12-12 10:00')" "$fx/time-only.txt"
expect 2 "no Codex usage-limit notice" record "$(at '2026-12-12 05:00')" "$fx/skill-before.md"

expect 1 "run codex-loop/codex-ready.sh before starting Codex" .github/check-codex-ready.sh "$fx/skill-before.md"
n=$(.github/check-codex-ready.sh "$fx/skill-before.md" 2>&1 | grep -c '::error' || true)
if [ "$n" -eq 5 ]; then echo "ok: all 5 pre-fix paragraphs flagged"; else echo "FAIL: flagged $n of 5 pre-fix paragraphs"; fail=1; fi
expect 0 "" .github/check-codex-ready.sh
exit $fail
