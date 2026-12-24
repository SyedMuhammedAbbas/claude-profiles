#!/usr/bin/env bash
set -u
B="$(cd "$(dirname "$0")" && pwd)"
url="${1:-}"
[ -n "$url" ] || exit 1
t="$(head -1 "$B/target.txt" 2>/dev/null || echo Personal)"
case "$t" in Personal|Work) ;; *) t=Personal ;; esac
printf '%s  %s <- %s\n' "$(date '+%F %T')" "$t" "${url%%\?*}" >> "$B/route.log"
printf 'Personal\n' > "$B/target.txt"
exec "$B/launch.sh" "$t" "$url"
