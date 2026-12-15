# Read-only upstream inspection. Never merges, pushes, opens PRs, or publishes.
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
Push-Location $root
try {
  $origin = (& git remote get-url origin 2>$null)
  if ($LASTEXITCODE -ne 0 -or $origin -notmatch 'blamag999/prism-download-manager') {
    throw 'Expected origin to be blamag999/prism-download-manager; aborting.'
  }
  $upstream = (& git remote get-url upstream 2>$null)
  if ($LASTEXITCODE -ne 0) {
    Write-Host 'Adding local upstream remote (does not change GitHub)...'
    & git remote add upstream https://github.com/FortoGraphy/prism-download-manager.git
    if ($LASTEXITCODE -ne 0) { throw 'Cannot add upstream remote.' }
  } elseif ($upstream -notmatch 'FortoGraphy/prism-download-manager') {
    throw "Unexpected upstream remote: $upstream"
  }
  & git fetch upstream main --prune
  if ($LASTEXITCODE -ne 0) { throw 'Failed to fetch upstream.' }
  foreach ($branch in @('main', 'lite')) {
    & git show-ref --verify --quiet "refs/heads/$branch"
    if ($LASTEXITCODE -ne 0) {
      Write-Host "Local $branch branch is absent; skip its comparison."
      continue
    }
    Write-Host "--- $branch vs upstream/main ---"
    & git rev-list --left-right --count "$branch...upstream/main"
    & git log --oneline --max-count=30 "$branch..upstream/main"
    & git diff --stat "$branch...upstream/main"
    if ($LASTEXITCODE -ne 0) { throw "Comparison failed for $branch." }
  }
  Write-Host 'Inspection complete. No local branches were merged and nothing was pushed.'
}
finally { Pop-Location }
