# Run in a disposable account. Native messaging registration affects the current user.
[CmdletBinding()]
param([switch]$InstallDependencies, [switch]$IncludeExtensionE2E, [switch]$BuildWindows)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$root = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$failed = [Collections.Generic.List[string]]::new()
$windows = $env:OS -eq 'Windows_NT'
$npm = if ($windows) { 'npm.cmd' } else { 'npm' }

function Run([string]$Label, [string]$Program, [string[]]$Arguments) {
  Write-Host "==> $Label : $Program $Arguments"
  try {
    & $Program @Arguments
    if ($LASTEXITCODE -ne 0) { throw "exit code $LASTEXITCODE" }
    Write-Host "PASS: $Label"
  } catch {
    $failed.Add($Label)
    Write-Host "FAIL: $Label - $_"
  }
}

Push-Location $root
$oldHost = $env:PRISM_HOST_EXE
try {
  Run 'Source' git @('rev-parse','HEAD')
  Run 'Rust' rustc @('-vV')
  Run 'Cargo' cargo @('--version')
  Run 'Node' node @('--version')
  Run 'npm' $npm @('--version')
  foreach ($project in 'app','extension') {
    if ($InstallDependencies) {
      Run "$project install" $npm @('ci','--prefix',$project)
      if ($failed.Contains("$project install")) { continue }
    }
    Run "$project build" $npm @('run','build','--prefix',$project)
    Run "$project typecheck" $npm @('run','typecheck','--prefix',$project)
    Run "$project tests" $npm @('test','--prefix',$project)
  }
  $extensionReady = !$failed.Contains('extension install') -and !$failed.Contains('extension build')
  if ($IncludeExtensionE2E -and $extensionReady) {
    if ($InstallDependencies -and !$env:PRISM_E2E_CHROME_PATH) {
      Run 'Chromium' $npm @('exec','--prefix','extension','--offline','--','playwright','install','chromium')
    }
    Run 'Video overlay E2E' $npm @('run','e2e:video-overlay','--prefix','extension')
  }
  Run 'Rust tests' cargo @('test','--locked','--workspace','--exclude','prism-app','--no-fail-fast')
  Run 'Debug host' cargo @('build','--locked','-p','prism-native-host')
  if (!$failed.Contains('Debug host')) {
    # Reuse the native build for Tauri and E2E, avoiding a second target tree.
    $triple = ((rustc -vV | Select-String '^host: ').Line -split ' ')[1]
    $suffix = if ($windows) { '.exe' } else { '' }
    $env:PRISM_HOST_EXE = Join-Path $root "target/debug/prism-native-host$suffix"
    New-Item -ItemType Directory -Force app/src-tauri/binaries | Out-Null
    Copy-Item $env:PRISM_HOST_EXE "app/src-tauri/binaries/prism-native-host-$triple$suffix"
    Run 'Desktop tests' cargo @('test','--locked','-p','prism-app','--no-fail-fast')
    if ($IncludeExtensionE2E -and $extensionReady) {
      if ($windows) {
        # Test the release host that tauri:build will reuse for the x64 bundle.
        Run 'Release host' cargo @('build','--locked','-p','prism-native-host','--release','--target','x86_64-pc-windows-msvc')
        $env:PRISM_HOST_EXE = Join-Path $root 'target/x86_64-pc-windows-msvc/release/prism-native-host.exe'
      }
      if (!$failed.Contains('Release host')) {
        Run 'Native host E2E' $npm @('run','e2e','--prefix','extension')
      }
    }
  }
  if (!$IncludeExtensionE2E) { Write-Host 'SKIPPED: browser E2E (opt-in)' }
  Run 'Clippy' cargo @('clippy','--locked','--workspace','--all-targets','--','-D','warnings')

  if (!$BuildWindows) { Write-Host 'SKIPPED: Windows packaging (opt-in)' }
  elseif (!$windows) { $failed.Add('Windows packaging requires Windows') }
  elseif ($extensionReady -and !$failed.Contains('app install') -and !$failed.Contains('app build')) {
    Run 'NSIS' $npm @('run','tauri:build','--prefix','app','--','--target','x86_64-pc-windows-msvc','--bundles','nsis')
    if (!$failed.Contains('NSIS')) {
      & (Join-Path $root 'scripts/make-portable.ps1')
      $version = (Get-Content app/src-tauri/tauri.conf.json -Raw | ConvertFrom-Json).version
      $release = 'target/x86_64-pc-windows-msvc/release'
      Get-Item "$release/prism.exe","$release/bundle/nsis/Prism_${version}_x64-setup.exe",
        "packaging/out/Prism-$version-windows-x64-portable.zip" | Select-Object FullName,Length
    }
  }
  if ($failed.Count) { throw "Failed checks: $($failed -join ', ')" }
  Write-Host 'Selected checks complete. Windows measurements require separate validation.'
} finally {
  $env:PRISM_HOST_EXE = $oldHost
  Pop-Location
}
