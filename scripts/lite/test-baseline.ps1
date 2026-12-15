# Run manually on Windows with Rust >=1.88, Node 24, npm and VS Build Tools installed.
[CmdletBinding()]
param([switch]$InstallDependencies, [switch]$IncludeExtensionE2E, [switch]$BuildWindows)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
function Run([string]$Label, [string]$Program, [string[]]$Arguments) {
  Write-Host "==> $Label"
  & $Program @Arguments
  if ($LASTEXITCODE -ne 0) { throw "$Label FAILED (exit code $LASTEXITCODE)" }
}
Push-Location $root
try {
  Run 'Rust toolchain' 'cargo' @('--version')
  Run 'Node' 'node' @('--version')
  Run 'npm' 'npm' @('--version')
  if ($InstallDependencies) {
    Run 'Install UI packages' 'npm' @('ci','--prefix','app')
    Run 'Install extension packages' 'npm' @('ci','--prefix','extension')
  }
  Run 'Build UI' 'npm' @('run','build','--prefix','app')
  Run 'Build extension' 'npm' @('run','build','--prefix','extension')
  Run 'Rust tests' 'cargo' @('test','--workspace','--exclude','prism-app')
  Run 'Build debug native-host sidecar' 'node' @('scripts/build-sidecar.mjs','--debug')
  Run 'Rust clippy' 'cargo' @('clippy','--workspace','--all-targets','--','-D','warnings')
  Run 'UI typecheck' 'npm' @('run','typecheck','--prefix','app')
  Run 'UI tests' 'npm' @('test','--prefix','app')
  Run 'Extension typecheck' 'npm' @('run','typecheck','--prefix','extension')
  Run 'Extension tests' 'npm' @('test','--prefix','extension')
  if ($IncludeExtensionE2E) {
    Run 'Build release native host' 'cargo' @('build','-p','prism-native-host','--release')
    Run 'Extension E2E' 'npm' @('run','e2e','--prefix','extension')
  } else { Write-Host 'SKIPPED: Extension E2E (opt-in; use isolated Windows account).' }
  if ($BuildWindows) {
    Run 'Windows installer build' 'npm' @('run','tauri:build','--prefix','app','--','--bundles','nsis')
    & (Join-Path $root 'scripts/make-portable.ps1')
    if (-not $?) { throw 'Portable packaging failed.' }
  } else { Write-Host 'SKIPPED: Windows installer and portable build.' }
  Write-Host 'PASS: selected local baseline gates. Review skipped gates; real-device benchmarks remain separate.'
}
finally { Pop-Location }
