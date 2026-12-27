#!/bin/bash
# Files a finished PRD pair into ~/Documents/PRDs/<ClientFolder>/.
# Tries a plain copy first; falls back to Finder only if macOS TCC denies the
# direct write (a plain `cp` is enough on Linux and on an unrestricted Mac).
# Usage: install.sh <ClientFolder> <doc.html> <doc.pdf>
set -euo pipefail
CLIENT="${1:?usage: install.sh <ClientFolder> <html> <pdf>}"
H="${2:?}"; P="${3:?}"
DEST="$HOME/Documents/PRDs/$CLIENT"

if mkdir -p "$DEST" 2>/dev/null && cp "$H" "$DEST/" 2>/dev/null && cp "$P" "$DEST/" 2>/dev/null; then
  echo "copied directly into $DEST"
  ls "$DEST"
  exit 0
fi

if ! command -v osascript >/dev/null 2>&1; then
  echo "error: direct copy failed and osascript is unavailable (non-macOS). Check permissions on $HOME/Documents." >&2
  exit 1
fi

osascript -e "tell application \"Finder\"
  set prds to folder \"PRDs\" of folder \"Documents\" of home
  if not (exists folder \"$CLIENT\" of prds) then make new folder at prds with properties {name:\"$CLIENT\"}
end tell" >/dev/null
osascript \
 -e "set f1 to POSIX file \"$H\"" \
 -e "set f2 to POSIX file \"$P\"" \
 -e "tell application \"Finder\" to set dest to folder \"$CLIENT\" of folder \"PRDs\" of folder \"Documents\" of home" \
 -e 'tell application "Finder" to duplicate f1 to dest with replacing' \
 -e 'tell application "Finder" to duplicate f2 to dest with replacing' >/dev/null
osascript -e "tell application \"Finder\" to get name of every item of folder \"$CLIENT\" of folder \"PRDs\" of folder \"Documents\" of home"
