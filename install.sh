#!/bin/bash
# Installs the "prd" skill into ~/.claude/skills/prd so Claude Code picks it up,
# then runs the setup wizard to fill in your studio name and team roster.
#
# Run from a local checkout:
#   ./install.sh
#
# Or as a one-liner against the published repo:
#   curl -fsSL https://raw.githubusercontent.com/troyboy95/prd-skill/main/install.sh | bash
#
# On Windows, run this through Git Bash or WSL. From plain PowerShell, use
# install.ps1 instead.
#
# Pass --no-setup to skip the wizard (tokens stay as literal placeholders,
# run scripts/configure.sh later to fill them in).
set -euo pipefail

SKIP_SETUP=0
for arg in "$@"; do
  case "$arg" in
    --no-setup) SKIP_SETUP=1 ;;
  esac
done

REPO_URL="https://github.com/troyboy95/prd-skill.git"
TARGET="$HOME/.claude/skills/prd"
SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

mkdir -p "$HOME/.claude/skills"

if [ -d "$TARGET" ]; then
  echo "Existing skill found at $TARGET, backing up to ${TARGET}.bak"
  rm -rf "${TARGET}.bak"
  mv "$TARGET" "${TARGET}.bak"
fi

if [ -f "$SRC_DIR/SKILL.md" ]; then
  echo "Installing from local checkout: $SRC_DIR"
  cp -R "$SRC_DIR" "$TARGET"
  rm -rf "$TARGET/.git"
else
  if ! command -v git >/dev/null 2>&1; then
    echo "error: git is required to install from the remote repo." >&2
    exit 1
  fi
  echo "Cloning $REPO_URL"
  git clone --depth 1 "$REPO_URL" "$TARGET"
  rm -rf "$TARGET/.git"
fi

chmod +x "$TARGET"/scripts/*.sh 2>/dev/null || true

echo
echo "Installed the prd skill to $TARGET"

if [ "$SKIP_SETUP" = "1" ]; then
  echo "Skipped the setup wizard (--no-setup). Run $TARGET/scripts/configure.sh any time."
else
  "$TARGET/scripts/configure.sh" "$TARGET"
fi

echo
echo "Restart Claude Code (or start a new session), then type /prd to use it."
