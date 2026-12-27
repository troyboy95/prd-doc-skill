#!/bin/bash
# Prints the path to a headless-capable Chrome, Chromium or Edge binary, or exits 1.
# Override detection entirely by exporting PRD_CHROME_BIN.
# Sourced by export-pdf.sh and probe-heights.sh; safe to run standalone too.
set -euo pipefail

if [ -n "${PRD_CHROME_BIN:-}" ]; then
  echo "$PRD_CHROME_BIN"
  exit 0
fi

CANDIDATES=(
  # macOS
  "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
  "/Applications/Chromium.app/Contents/MacOS/Chromium"
  "/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge"
  # Linux / generic PATH
  "google-chrome"
  "google-chrome-stable"
  "chromium"
  "chromium-browser"
  "microsoft-edge"
  "microsoft-edge-stable"
  "/usr/bin/google-chrome"
  "/usr/bin/google-chrome-stable"
  "/usr/bin/chromium"
  "/usr/bin/chromium-browser"
  # Windows, from Git Bash (/c/...) or WSL (/mnt/c/...)
  "/c/Program Files/Google/Chrome/Application/chrome.exe"
  "/c/Program Files (x86)/Google/Chrome/Application/chrome.exe"
  "/c/Program Files/Microsoft/Edge/Application/msedge.exe"
  "/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe"
  "/mnt/c/Program Files/Google/Chrome/Application/chrome.exe"
  "/mnt/c/Program Files (x86)/Google/Chrome/Application/chrome.exe"
  "/mnt/c/Program Files/Microsoft/Edge/Application/msedge.exe"
  "/mnt/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe"
  "chrome.exe"
  "msedge.exe"
)

# Windows ships Edge by default; check the current user's LOCALAPPDATA too.
if [ -n "${LOCALAPPDATA:-}" ]; then
  CANDIDATES+=(
    "$LOCALAPPDATA/Google/Chrome/Application/chrome.exe"
    "$(echo "$LOCALAPPDATA" | sed -E 's#^([A-Za-z]):#/\L\1#; s#\\#/#g')/Google/Chrome/Application/chrome.exe"
  )
fi

for c in "${CANDIDATES[@]}"; do
  if [ -x "$c" ]; then echo "$c"; exit 0; fi
  if command -v "$c" >/dev/null 2>&1; then command -v "$c"; exit 0; fi
done

echo "error: no Chrome, Chromium or Edge binary found. Install one, or set PRD_CHROME_BIN to its path." >&2
exit 1
