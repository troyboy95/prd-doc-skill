# Installs the "prd" skill into %USERPROFILE%\.claude\skills\prd for Claude Code,
# then runs the setup wizard to fill in your studio name and team roster.
# Native PowerShell, no WSL or Git Bash required (git is only needed for the
# one-liner install, to clone the repo).
#
# Run from a local checkout:
#   .\install.ps1
#
# Or as a one-liner against the published repo:
#   irm https://raw.githubusercontent.com/troyboy95/prd-skill/main/install.ps1 | iex
#
# Pass -NoSetup to skip the wizard (tokens stay as literal placeholders,
# run scripts\configure.ps1 later to fill them in).
param(
  [switch]$NoSetup
)
$ErrorActionPreference = "Stop"

$RepoUrl = "https://github.com/troyboy95/prd-skill.git"
$Target = Join-Path $env:USERPROFILE ".claude\skills\prd"

$SrcDir = $null
try {
  if ($PSCommandPath) { $SrcDir = Split-Path -Parent $PSCommandPath }
} catch {}

New-Item -ItemType Directory -Force -Path (Join-Path $env:USERPROFILE ".claude\skills") | Out-Null

if (Test-Path $Target) {
  $Backup = "$Target.bak"
  if (Test-Path $Backup) { Remove-Item -Recurse -Force $Backup }
  Write-Host "Existing skill found at $Target, backing up to $Backup"
  Move-Item -Path $Target -Destination $Backup -Force
}

if ($SrcDir -and (Test-Path (Join-Path $SrcDir "SKILL.md"))) {
  Write-Host "Installing from local checkout: $SrcDir"
  Copy-Item -Path $SrcDir -Destination $Target -Recurse -Force
  $GitDir = Join-Path $Target ".git"
  if (Test-Path $GitDir) { Remove-Item -Recurse -Force $GitDir }
} else {
  if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Error "error: git is required to install from the remote repo. Install Git for Windows, or download the repo as a zip and run install.ps1 from inside it."
    exit 1
  }
  Write-Host "Cloning $RepoUrl"
  git clone --depth 1 $RepoUrl $Target
  $GitDir = Join-Path $Target ".git"
  if (Test-Path $GitDir) { Remove-Item -Recurse -Force $GitDir }
}

Write-Host ""
Write-Host "Installed the prd skill to $Target"

if ($NoSetup) {
  Write-Host "Skipped the setup wizard (-NoSetup). Run $Target\scripts\configure.ps1 any time."
} else {
  & (Join-Path $Target "scripts\configure.ps1") $Target
}

Write-Host ""
Write-Host "Restart Claude Code (or start a new session), then type /prd to use it."
Write-Host "Note: Claude Code's shell tool runs the skill's .sh scripts through WSL or Git Bash on Windows; make sure one of those is installed for normal use of the skill itself."
