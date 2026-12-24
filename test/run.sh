#!/usr/bin/env bash
set -u
R="$(cd "$(dirname "$0")/.." && pwd)"
T="$(mktemp -d)"
export HOME="$T/home dir" CLAUDE_APP="$T/Claude.app" CLAUDE_PROFILES_NO_REGISTER=1
mkdir -p "$HOME" "$CLAUDE_APP/Contents/MacOS"
printf '#!/bin/bash\n{ echo "cfg=$CLAUDE_CONFIG_DIR"; echo "args=$*"; } > "%s/out.tmp"; mv "%s/out.tmp" "%s/out"\n' "$T" "$T" "$T" > "$CLAUDE_APP/Contents/MacOS/Claude"
chmod +x "$CLAUDE_APP/Contents/MacOS/Claude"
pass=0; fail=0
ok() { if eval "$2"; then pass=$((pass+1)); echo "ok   $1"; else fail=$((fail+1)); echo "FAIL $1"; fi; }
got() { O=""; for _ in $(seq 50); do [ -f "$T/out" ] && break; sleep 0.1; done; [ -f "$T/out" ] && mv "$T/out" "$T/last" && O="$(cat "$T/last")"; }
B="$HOME/ClaudeProfiles/bin"
bash "$R/setup.sh" >/dev/null; ok "setup runs" "[ $? = 0 ]"
bash "$R/setup.sh" >/dev/null; ok "setup runs twice" "[ $? = 0 ]"
ok "second run keeps the old apps" 'ls -d "$HOME"/ClaudeProfiles/backup-*/"Claude Work.app" >/dev/null 2>&1'
ok "signatures valid" 'codesign --verify "$HOME/Applications/Claude Work.app" && codesign --verify "$HOME/ClaudeProfiles/ClaudeRouter.app"'
ok "skills shared by both profiles" '[ "$(readlink "$HOME/.claude-work/skills")" = "$HOME/.claude/skills" ] && [ "$(readlink "$HOME/.claude-personal/skills")" = "$HOME/.claude/skills" ]'
ok "router handles claude links" 'plutil -extract CFBundleURLTypes json -o - "$HOME/ClaudeProfiles/ClaudeRouter.app/Contents/Info.plist" | grep -q "\"claude\""'
"$HOME/Applications/Claude Work.app/Contents/MacOS/applet"; got
ok "Work app opens the Work profile" '[[ "$O" == *"cfg=$HOME/.claude-work"* && "$O" == *"--user-data-dir=$HOME/Library/Application Support/Claude-Work"* ]]'
"$HOME/Applications/Claude Personal.app/Contents/MacOS/applet"; got
ok "Personal app opens the Personal profile" '[[ "$O" == *"cfg=$HOME/.claude-personal"* && "$O" != *user-data-dir* ]]'
"$B/arm.sh" Work >/dev/null; "$B/route.sh" "claude://login?code=SECRET"; got
ok "armed sign-in goes to Work" '[[ "$O" == *".claude-work"* && "$O" == *"claude://login?code=SECRET"* ]]'
"$B/route.sh" "claude://login?code=SECRET"; got
ok "next sign-in goes back to Personal" '[[ "$O" == *".claude-personal"* ]]'
ok "login code is never logged" '! grep -q SECRET "$B/route.log"'
echo "pass $pass, fail $fail"
[ "$fail" = 0 ]
