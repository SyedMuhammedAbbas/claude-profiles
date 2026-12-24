#!/usr/bin/env bash
set -eu
B="$(cd "$(dirname "$0")" && pwd)"
case "${1:-}" in
  Personal|Work) ;;
  *) echo "usage: arm.sh Personal|Work" >&2; exit 1 ;;
esac
printf '%s\n' "$1" > "$B/target.txt"
[ "${CLAUDE_PROFILES_NO_REGISTER:-}" = 1 ] || "$B/register.sh"
echo "Next Claude sign-in goes to: $1"
