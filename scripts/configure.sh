#!/bin/bash
# Interactive setup wizard: fills in your studio/company name and team roster
# across the skill's reference files. Safe to re-run any time your team changes.
# Usage: configure.sh [path-to-installed-skill]   (defaults to its own install dir)
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET="${1:-$HERE}"

STYLE="$TARGET/reference/house-style.html"
SECTIONS="$TARGET/reference/sections-client.md"

if [ ! -f "$STYLE" ] || [ ! -f "$SECTIONS" ]; then
  echo "error: $TARGET doesn't look like an installed prd skill (missing reference files)." >&2
  exit 1
fi

ask() {
  # $1 prompt, $2 default. Reads from /dev/tty so this still works when the
  # calling installer itself was piped in via curl | bash. Stderr is
  # redirected before the /dev/tty open is attempted, so a non-interactive
  # run (no tty at all) fails silently instead of printing a device error.
  local prompt="$1" default="$2" ans=""
  read -r -p "$prompt" ans 2>/dev/null </dev/tty || ans=""
  printf '%s' "${ans:-$default}"
}

trim() {
  printf '%s' "$1" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//'
}

# Splits "Name, Role" on the first comma. Falls back to the given defaults
# for whichever half is missing.
split_name_role() {
  local input="$1" default_name="$2" default_role="$3"
  if [ -z "$input" ]; then NAME="$default_name"; ROLE="$default_role"; return 0; fi
  if [[ "$input" == *,* ]]; then
    NAME="$(trim "${input%%,*}")"
    ROLE="$(trim "${input#*,}")"
    if [ -z "$ROLE" ]; then ROLE="$default_role"; fi
  else
    NAME="$(trim "$input")"
    ROLE="$default_role"
  fi
  return 0
}

replace_token() {
  # Pure bash string substitution, no sed -i, so this behaves identically
  # on macOS, Linux and Git Bash on Windows.
  local file="$1" token="$2" value="$3" content
  content="$(cat "$file")"
  content="${content//$token/$value}"
  printf '%s\n' "$content" > "$file"
}

echo ""
echo "prd skill setup, fills in your studio name and team roster."
echo "Press enter to skip any question and fill it in later, by hand or by re-running this script."
echo ""

STUDIO="$(ask "Studio or company name, shown on every PRD cover and footer [Your Studio]: " "Your Studio")"
POC_INPUT="$(ask "Point of contact, as 'Name, Role' (e.g. Jane Doe, Head of Business): " "")"
ARCH_INPUT="$(ask "System architect, as 'Name, Role': " "")"
DEV_INPUT="$(ask "Developer(s), as 'Name(s), Role' (e.g. Alex Kim and Sam Lee, Full-stack Developers): " "")"

# POC gets a job title (optional) plus a fixed "point of contact" function
# label, so an empty title must not repeat that label twice.
split_name_role "$POC_INPUT" "[point of contact]" ""
POC_NAME="$NAME"
if [ -n "$ROLE" ]; then POC_PHRASE="$ROLE, point of contact"; else POC_PHRASE="point of contact"; fi

split_name_role "$ARCH_INPUT" "[system architect]" "System Architect"
ARCH_NAME="$NAME"; ARCH_ROLE="$ROLE"
split_name_role "$DEV_INPUT" "[developer]" "Full-stack Developer"
DEV_NAME="$NAME"; DEV_ROLE="$ROLE"

replace_token "$STYLE" "YOUR STUDIO" "$STUDIO"

replace_token "$SECTIONS" "{{POC_NAME}}" "$POC_NAME"
replace_token "$SECTIONS" "{{POC_PHRASE}}" "$POC_PHRASE"
replace_token "$SECTIONS" "{{ARCHITECT_NAME}}" "$ARCH_NAME"
replace_token "$SECTIONS" "{{ARCHITECT_ROLE}}" "$ARCH_ROLE"
replace_token "$SECTIONS" "{{DEV_NAMES}}" "$DEV_NAME"
replace_token "$SECTIONS" "{{DEV_ROLE}}" "$DEV_ROLE"

echo ""
echo "Done. Studio name set to '$STUDIO' in reference/house-style.html."
echo "Team roster set in reference/sections-client.md. Edit either file by hand any time."
