#!/bin/bash
# Timelines installer and updater (Hallwood).
#   Install: curl -fsSL https://raw.githubusercontent.com/plantrock1/timelines-app/main/install.sh | bash -s -- <invite code>
#   Update:  timelines update   (or Settings > Update in the app)
# Downloads the newest ready-built Timelines.app into ~/Applications. Your
# saved timelines and settings live in ~/Library/Application Support/Timelines
# and are never touched (an invite code only fills in what isn't set yet).
set -euo pipefail

REPO="plantrock1/timelines-app"
APP_DIR="$HOME/Applications"
APP="$APP_DIR/Timelines.app"
SUPPORT="$HOME/Library/Application Support/Timelines"
BIN="$HOME/.local/bin"
ARG="${1:-}"

say() { printf '%s\n' "$*"; }

if [ "$(uname -s)" != "Darwin" ]; then say "Timelines is a Mac app."; exit 1; fi

say "Getting the newest Timelines..."
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
curl -fsSL "https://github.com/$REPO/releases/latest/download/Timelines.zip" -o "$tmp/Timelines.zip"
ditto -x -k "$tmp/Timelines.zip" "$tmp/x"
[ -d "$tmp/x/Timelines.app" ] || { say "The download didn't contain Timelines.app."; exit 1; }

# An invite code (from someone's Settings > Invite a teammate): the Airtable
# token, for the artist list. The app takes it in when it opens.
if [ -n "$ARG" ] && [ "$ARG" != "--update" ]; then
  mkdir -p "$SUPPORT"
  if printf '%s' "$ARG" | base64 -D 2>/dev/null | gunzip > "$tmp/invite.json" 2>/dev/null && [ -s "$tmp/invite.json" ]; then
    install -m 600 "$tmp/invite.json" "$SUPPORT/invite.json"
    say "Invite found: the artist list will be there when Timelines opens."
  else
    say "That invite code didn't read right; installing without it. Ask for a fresh one."
  fi
fi

# Quit the running copy, swap the app, keep everything in Application Support.
if pgrep -x Timelines >/dev/null; then
  pkill -x Timelines || true
  for _ in $(seq 1 50); do pgrep -x Timelines >/dev/null || break; sleep 0.2; done
fi
mkdir -p "$APP_DIR"
rm -rf "$APP"
mv "$tmp/x/Timelines.app" "$APP"
xattr -dr com.apple.quarantine "$APP" 2>/dev/null || true

# The `timelines` command (start, stop, update, ...). Optional for most people.
mkdir -p "$BIN"
curl -fsSL "https://raw.githubusercontent.com/$REPO/main/bin/timelines" -o "$BIN/timelines" && chmod +x "$BIN/timelines" || true

open "$APP"
version="$(defaults read "$APP/Contents/Info" CFBundleShortVersionString 2>/dev/null || echo '?')"
if [ "$ARG" = "--update" ]; then
  say "Timelines updated to $version."
else
  say ""
  say "Timelines $version is installed. Look for the timeline icon in your menu bar."
  say "Tip: right-click the icon and choose Open at login."
fi
case ":$PATH:" in *":$BIN:"*) ;; *) say "(The 'timelines' command is in $BIN, which isn't on your PATH. You don't need it; the app updates itself.)";; esac
