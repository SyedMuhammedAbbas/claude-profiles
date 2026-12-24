#!/usr/bin/env bash
set -eu
SRC="$(cd "$(dirname "$0")" && pwd)"
APP="${CLAUDE_APP:-/Applications/Claude.app}"
DEST="$HOME/ClaudeProfiles"
APPS="$HOME/Applications"
[ "$(uname)" = Darwin ] || { echo "This setup is for macOS only." >&2; exit 1; }
[ -d "$APP" ] || { echo "Install the Claude desktop app first: https://claude.ai/download" >&2; exit 1; }

BACKUP="$DEST/backup-$(date +%Y%m%d%H%M%S)-$$"
set_aside() {
  [ -e "$1" ] || return 0
  mkdir -p "$BACKUP"
  mv "$1" "$BACKUP/$2"
}

mkdir -p "$DEST/bin" "$APPS" "$HOME/.claude/agents" "$HOME/.claude/skills"
for f in launch arm route register; do
  set_aside "$DEST/bin/$f.sh" "$f.sh"
  cp "$SRC/bin/$f.sh" "$DEST/bin/$f.sh"
  chmod +x "$DEST/bin/$f.sh"
done
printf 'Personal\n' > "$DEST/bin/target.txt"

for p in personal work; do
  mkdir -p "$HOME/.claude-$p"
  for d in agents skills; do
    [ -e "$HOME/.claude-$p/$d" ] || [ -L "$HOME/.claude-$p/$d" ] || ln -s "$HOME/.claude/$d" "$HOME/.claude-$p/$d"
  done
done

finish_app() {
  local plist="$1/Contents/Info.plist"
  cp "$2" "$1/Contents/Resources/applet.icns"
  set_aside "$1/Contents/Resources/Assets.car" "$3.default-icon.car"
  plutil -remove CFBundleIconName "$plist" >/dev/null 2>&1 || true
  plutil -replace CFBundleIdentifier -string "$3" "$plist"
  plutil -replace CFBundleName -string "$4" "$plist"
  plutil -replace CFBundleDisplayName -string "$4" "$plist"
}

for P in Personal Work; do
  low="$(printf '%s' "$P" | tr '[:upper:]' '[:lower:]')"
  a="$APPS/Claude $P.app"
  set_aside "$a" "Claude $P.app"
  osacompile -o "$a" -e "do shell script \"'$DEST/bin/launch.sh' $P\""
  finish_app "$a" "$SRC/icons/$low.icns" "local.claude-profiles.$low" "Claude $P"
  codesign --force -s - "$a" 2>/dev/null
done

r="$DEST/ClaudeRouter.app"
set_aside "$r" "ClaudeRouter.app"
osacompile -o "$r" -e 'on open location u' -e "do shell script \"'$DEST/bin/route.sh' \" & quoted form of u & \" >/dev/null 2>&1 &\"" -e 'end open location'
finish_app "$r" "$SRC/icons/personal.icns" "local.claude-profiles.router" "Claude Router"
plutil -replace LSUIElement -bool true "$r/Contents/Info.plist"
plutil -replace CFBundleURLTypes -json '[{"CFBundleURLName":"Claude sign-in router","CFBundleURLSchemes":["claude"]}]' "$r/Contents/Info.plist"
codesign --force -s - "$r" 2>/dev/null

echo "Done. Claude Personal and Claude Work are in $APPS"
echo "Sign in to Personal first, then follow 'Sign in to Work' in the README."
