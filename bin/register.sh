#!/usr/bin/env bash
set -eu
ROUTER="$(cd "$(dirname "$0")/.." && pwd)/ClaudeRouter.app"
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$ROUTER"
osascript -l JavaScript -e "ObjC.import('CoreServices'); \$.LSSetDefaultHandlerForURLScheme(\$('claude'), \$('local.claude-profiles.router'))" >/dev/null
now="$(osascript -l JavaScript -e "ObjC.import('AppKit'); ObjC.unwrap(\$.NSWorkspace.sharedWorkspace.URLForApplicationToOpenURL(\$.NSURL.URLWithString('claude://x')).path)")"
case "$now" in
  */ClaudeRouter.app) ;;
  *) echo "Sign-in links still open with $now, not the router. See 'If a sign-in lands in the wrong profile' in the README." >&2; exit 1 ;;
esac
