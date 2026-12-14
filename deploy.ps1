# Publishes one game's web build (or both) to this GitHub Pages repository, each game in its own folder, so updating one
# game never touches the other.
#
#   pwsh -NoProfile -File deploy.ps1 -Game painter      copy painter_io/Build/Web into painter-io/, commit, push
#   pwsh -NoProfile -File deploy.ps1 -Game oos          copy out_of_sight/Build/Web into out-of-sight/, commit, push
#   pwsh -NoProfile -File deploy.ps1 -Game both
#   add -NoPush to commit locally only.
#
# Build the web player first (painter_io: Build_WEB.cmd; out_of_sight: tools/build_web.ps1). The site serves each game at
# https://<owner>.github.io/<repository>/painter-io/ and .../out-of-sight/; GitHub Pages republishes within a few minutes.
param(
    [Parameter(Mandatory = $true)][ValidateSet("painter", "oos", "both")][string]$Game,
    [switch]$NoPush
)

$ErrorActionPreference = "Stop"
$repo = $PSScriptRoot
$games = @{
    painter = @{ Source = "C:\Dev\squad-ai\Brainstorming\games\painter_io\Build\Web"; Folder = "painter-io"; Name = "Painter.io" }
    oos     = @{ Source = "C:\Dev\squad-ai\Brainstorming\games\out_of_sight\Build\Web"; Folder = "out-of-sight"; Name = "Out of Sight" }
}
$chosen = if ($Game -eq "both") { @("painter", "oos") } else { @($Game) }

Set-Location $repo
$names = @()
foreach ($key in $chosen) {
    $g = $games[$key]
    if (-not (Test-Path -LiteralPath (Join-Path $g.Source "index.html"))) { throw "$($g.Name): no web build in $($g.Source)" }
    $target = Join-Path $repo $g.Folder
    robocopy $g.Source $target /MIR /NFL /NDL /NJH /NJS /NP | Out-Null
    if ($LASTEXITCODE -ge 8) { throw "$($g.Name): copy failed (robocopy $LASTEXITCODE)" }
    $big = Get-ChildItem -LiteralPath $target -Recurse -File | Where-Object { $_.Length -gt 95MB }
    if ($big) { throw "$($g.Name): a file is over GitHub's 100 MB limit: $($big[0].FullName)" }
    git add -A -- $g.Folder
    $names += $g.Name
}

git diff --cached --quiet
if ($LASTEXITCODE -eq 0) { Write-Host "Nothing changed: the published build is already up to date."; exit 0 }
git commit -m ("Update the web build of " + ($names -join " and ")) | Out-Null
Write-Host ("Committed: " + ($names -join ", "))
if (-not $NoPush) {
    git push origin HEAD
    if ($LASTEXITCODE -ne 0) { throw "git push failed" }
    Write-Host "Pushed. GitHub Pages republishes the site within a few minutes."
}
