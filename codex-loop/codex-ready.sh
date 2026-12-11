#!/usr/bin/env bash
# Says whether Codex can take a delegate now, without spending quota. Agents started Codex review delegates after its
# usage limit was hit; each failed in seconds, and they then asked Dhruv how to review or started duplicate reviews.
#   codex-ready.sh            prints "codex: ready" (exit 0) or "codex: out until <time>" (exit 1)
#   codex-ready.sh --record   reads text with a Codex usage-limit notice on stdin (a failed delegate's error, or a
#                             whole thread read), stores the last notice's reset time, then prints the same status
# It parses both notice forms: "try again at Dec 15th, 2026 12:54 PM." and "try again at 9:12 AM." (the next such
# clock time nearest to when it is recorded). State: $CODEX_READY_STATE, default ~/.local/state/codex-ready/until.
# $CODEX_READY_NOW (epoch seconds) stands in for the clock in tests. Exit 2: bad usage or no notice found.
set -euo pipefail
state=${CODEX_READY_STATE:-${XDG_STATE_HOME:-$HOME/.local/state}/codex-ready/until}
now=${CODEX_READY_NOW:-$(date +%s)}

# Local "YYYY-MM-DD HH:MM" to epoch seconds, with GNU or BSD date.
epoch() { date -d "$1:00" +%s 2>/dev/null || date -j -f '%Y-%m-%d %H:%M:%S' "$1:00" +%s; }
day_of() { date -d "@$1" +%F 2>/dev/null || date -r "$1" +%F; }
show() { date -d "@$1" '+%b %-d %Y %-I:%M %p %Z' 2>/dev/null || date -r "$1" '+%b %-d %Y %-I:%M %p %Z'; }
hour24() { local h=$((10#$1 % 12)); [ "$2" = PM ] && h=$((h + 12)); printf '%02d' "$h"; }

status() {
  local until=0
  [ -r "$state" ] && read -r until _ <"$state" || true
  [[ $until =~ ^[0-9]+$ ]] || until=0
  if [ "$until" -gt "$now" ]; then echo "codex: out until $(show "$until")"; exit 1; fi
  echo "codex: ready"; exit 0
}

case ${1:-} in
  '') status ;;
  --record)
    [ $# -eq 1 ] || { echo "usage: codex-ready.sh [--record]" >&2; exit 2; }
    notice=$(tr '\n' ' ' | grep -oE "hit your usage limit[^\"]{0,200}try again at [^.\"]*[AP]M" | tail -1 || true)
    [ -n "$notice" ] || { echo "codex-ready.sh: no Codex usage-limit notice with a reset time on stdin" >&2; exit 2; }
    at=${notice##*try again at }
    months=(Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec)
    if [[ $at =~ ^([A-Z][a-z]{2})[a-z]*\ ([0-9]{1,2})(st|nd|rd|th)?,\ ([0-9]{4})\ ([0-9]{1,2}):([0-9]{2})\ ([AP]M)$ ]]; then
      m=0; for i in "${!months[@]}"; do [ "${months[$i]}" = "${BASH_REMATCH[1]}" ] && m=$((i + 1)); done
      [ "$m" -gt 0 ] || { echo "codex-ready.sh: unknown month in: $at" >&2; exit 2; }
      until=$(epoch "$(printf '%s-%02d-%02d %s:%s' "${BASH_REMATCH[4]}" "$m" "$((10#${BASH_REMATCH[2]}))" \
        "$(hour24 "${BASH_REMATCH[5]}" "${BASH_REMATCH[7]}")" "${BASH_REMATCH[6]}")")
    elif [[ $at =~ ^([0-9]{1,2}):([0-9]{2})\ ([AP]M)$ ]]; then
      hm="$(hour24 "${BASH_REMATCH[1]}" "${BASH_REMATCH[3]}"):${BASH_REMATCH[2]}"
      until=$(epoch "$(day_of "$now") $hm")
      # The nearest such time: a notice read a few hours late has already reset, not reset tomorrow.
      [ $((now - until)) -le 43200 ] || until=$(epoch "$(day_of $((now + 86400))) $hm")
    else
      echo "codex-ready.sh: cannot read the reset time in: $at" >&2; exit 2
    fi
    mkdir -p "$(dirname "$state")"
    printf '%s %s\n' "$until" "$notice" >"$state"
    status ;;
esac
echo "usage: codex-ready.sh [--record]" >&2; exit 2
