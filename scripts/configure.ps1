# Interactive setup wizard: fills in your studio/company name and team roster
# across the skill's reference files. Safe to re-run any time your team changes.
# Usage: .\configure.ps1 [path-to-installed-skill]   (defaults to its own install dir)
param(
  [string]$Target
)
$ErrorActionPreference = "Stop"

if (-not $Target) {
  $Target = Split-Path -Parent (Split-Path -Parent $PSCommandPath)
}

$Style = Join-Path $Target "reference\house-style.html"
$Sections = Join-Path $Target "reference\sections-client.md"

if (-not (Test-Path $Style) -or -not (Test-Path $Sections)) {
  Write-Error "error: $Target doesn't look like an installed prd skill (missing reference files)."
  exit 1
}

function Ask($Prompt, $Default) {
  $ans = Read-Host $Prompt
  if ([string]::IsNullOrWhiteSpace($ans)) { return $Default }
  return $ans
}

function Split-NameRole($Input, $DefaultName, $DefaultRole) {
  if ([string]::IsNullOrWhiteSpace($Input)) {
    return [PSCustomObject]@{ Name = $DefaultName; Role = $DefaultRole }
  }
  if ($Input.Contains(",")) {
    $parts = $Input.Split(",", 2)
    $role = $parts[1].Trim()
    if ([string]::IsNullOrWhiteSpace($role)) { $role = $DefaultRole }
    return [PSCustomObject]@{ Name = $parts[0].Trim(); Role = $role }
  }
  return [PSCustomObject]@{ Name = $Input.Trim(); Role = $DefaultRole }
}

function Replace-Token($Path, $Token, $Value) {
  # Plain string replace, not regex, so no escaping is needed for either side.
  $content = Get-Content -Raw -LiteralPath $Path
  $content = $content.Replace($Token, $Value)
  Set-Content -LiteralPath $Path -Value $content -NoNewline
}

Write-Host ""
Write-Host "prd skill setup, fills in your studio name and team roster."
Write-Host "Press enter to skip any question and fill it in later, by hand or by re-running this script."
Write-Host ""

$Studio = Ask "Studio or company name, shown on every PRD cover and footer [Your Studio]" "Your Studio"
$PocInput = Ask "Point of contact, as 'Name, Role' (e.g. Jane Doe, Head of Business)" ""
$ArchInput = Ask "System architect, as 'Name, Role'" ""
$DevInput = Ask "Developer(s), as 'Name(s), Role' (e.g. Alex Kim and Sam Lee, Full-stack Developers)" ""

# POC gets a job title (optional) plus a fixed "point of contact" function
# label, so an empty title must not repeat that label twice.
$Poc = Split-NameRole $PocInput "[point of contact]" ""
if ([string]::IsNullOrWhiteSpace($Poc.Role)) {
  $PocPhrase = "point of contact"
} else {
  $PocPhrase = "$($Poc.Role), point of contact"
}
$Arch = Split-NameRole $ArchInput "[system architect]" "System Architect"
$Dev = Split-NameRole $DevInput "[developer]" "Full-stack Developer"

Replace-Token $Style "YOUR STUDIO" $Studio

Replace-Token $Sections "{{POC_NAME}}" $Poc.Name
Replace-Token $Sections "{{POC_PHRASE}}" $PocPhrase
Replace-Token $Sections "{{ARCHITECT_NAME}}" $Arch.Name
Replace-Token $Sections "{{ARCHITECT_ROLE}}" $Arch.Role
Replace-Token $Sections "{{DEV_NAMES}}" $Dev.Name
Replace-Token $Sections "{{DEV_ROLE}}" $Dev.Role

Write-Host ""
Write-Host "Done. Studio name set to '$Studio' in reference\house-style.html."
Write-Host "Team roster set in reference\sections-client.md. Edit either file any time."
