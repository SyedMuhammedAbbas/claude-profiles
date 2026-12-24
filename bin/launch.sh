#!/usr/bin/env bash
set -eu
APP="${CLAUDE_APP:-/Applications/Claude.app}"
SUPPORT="$HOME/Library/Application Support"
case "${1:-}" in
  Personal) DATA="$SUPPORT/Claude";      CFG="$HOME/.claude-personal"; ARGS=() ;;
  Work)     DATA="$SUPPORT/Claude-Work"; CFG="$HOME/.claude-work";     ARGS=("--user-data-dir=$DATA") ;;
  *) echo "usage: launch.sh Personal|Work [url]" >&2; exit 1 ;;
esac
find_running() { # profile data-dir -> prints the main process pid, if any
  local BINP="$APP/Contents/MacOS/Claude" p args rest
  while read -r p args; do
    case "$args" in "$BINP"|"$BINP "*) ;; *) continue ;; esac
    rest="${args#"$BINP"}"
    case "$rest" in *--type=*) continue ;; esac
    if [ "$1" = Work ]; then
      case "$rest" in *"--user-data-dir=$2"*) echo "$p"; return ;; esac
    else
      case "$rest" in *--user-data-dir=*) ;; *) echo "$p"; return ;; esac
    fi
  done < <(ps -axo pid=,args=)
}
pid="$(find_running "$1" "$DATA")"
if [ -n "$pid" ] && [ -n "${2:-}" ]; then
  if URL="$2" PID="$pid" osascript -l JavaScript -e "ObjC.import('AppKit'); ObjC.import('stdlib');
    const pid = Number($.getenv('PID')), url = $.getenv('URL');
    const t = $.NSAppleEventDescriptor.descriptorWithProcessIdentifier(pid);
    const e = $.NSAppleEventDescriptor.appleEventWithEventClassEventIDTargetDescriptorReturnIDTransactionID(0x4755524c, 0x4755524c, t, -1, 0);
    e.setParamDescriptorForKeyword($.NSAppleEventDescriptor.descriptorWithString(url), 0x2d2d2d2d);
    const err = Ref(); const r = e.sendEventWithOptionsTimeoutError(0x10000, 10, err);
    if (r.isNil()) { throw new Error('send failed'); }
    $.NSRunningApplication.runningApplicationWithProcessIdentifier(pid).activateWithOptions($.NSApplicationActivateAllWindows);" >/dev/null 2>&1; then
    echo "already running (pid $pid): link delivered"
    exit 0
  fi
fi
if [ -z "${2:-}" ]; then
  if [ -n "$pid" ]; then
    osascript -l JavaScript -e "ObjC.import('AppKit'); \$.NSRunningApplication.runningApplicationWithProcessIdentifier($pid).activateWithOptions(\$.NSApplicationActivateAllWindows)" >/dev/null 2>&1 || true
    echo "already running (pid $pid): brought to front"
    exit 0
  fi
fi
[ -n "${2:-}" ] && ARGS+=("$2")
mkdir -p "$DATA"
export CLAUDE_CONFIG_DIR="$CFG"
nohup "$APP/Contents/MacOS/Claude" ${ARGS[@]+"${ARGS[@]}"} >/dev/null 2>&1 &
