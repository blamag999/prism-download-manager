# Run manually on Windows with Rust >=1.88, Node 24, npm and VS Build Tools installed.
[CmdletBinding()]
param([switch]$InstallDependencies, [switch]$IncludeExtensionE2E)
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
  if ($IncludeExtensionE2E) { Run 'Extension E2E' 'npm' @('run','e2e','--prefix','extension') }
  Write-Host 'PASS: selected local baseline gates. Release build and real-device benchmarks remain separate.'
}
finally { Pop-Location }
