#!/bin/bash
# Copy a source file out of a possibly TCC-restricted location (on macOS, this is
# usually ~/Documents or ~/Downloads, where direct shell/Read access can be denied)
# into a working dir. Tries a plain copy first; only macOS needs the Finder fallback.
# Usage: fetch-source.sh <absolute/source/path> <dest-dir>
set -euo pipefail
SRC="${1:?usage: fetch-source.sh <src> <destdir>}"
DEST="${2:?}"
mkdir -p "$DEST"
if cp "$SRC" "$DEST/" 2>/dev/null; then
  echo "copied directly: $DEST/$(basename "$SRC")"; exit 0
fi
if ! command -v osascript >/dev/null 2>&1; then
  echo "error: direct copy failed and osascript is unavailable (non-macOS). Check permissions on $SRC." >&2
  exit 1
fi
osascript \
 -e "set s to POSIX file \"$SRC\"" \
 -e "set d to POSIX file \"$DEST\"" \
 -e 'tell application "Finder" to duplicate (s as alias) to (d as alias) with replacing' >/dev/null
echo "copied via Finder: $DEST/$(basename "$SRC")"
