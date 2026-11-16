<#
.SYNOPSIS
  One-time local setup (run once per machine, and again to update Node):
  installs a portable Node.js, then the repository dependencies.

.DESCRIPTION
  - Downloads the latest Node.js <NodeMajor>.x from nodejs.org (official zip),
    checks its SHA-256 checksum and installs it into %LOCALAPPDATA%\slides-toolchain\node.
    Nothing is installed system-wide, no admin rights are needed, and any Node.js
    already installed (nvm, installer) is left untouched.
  - Runs "npm ci" in the repository (parent folder of tools\).

  This Node.js is NOT added to the PATH by default. It is used:
  - in VSCodium, through .vscode\settings.json and .vscode\tasks.json (terminal and tasks);
  - in any other terminal, after ". .\tools\env.ps1" (PowerShell) or "tools\env.cmd" (cmd).

.PARAMETER NodeMajor
  Node.js major version (default 22, LTS).
.PARAMETER Force
  Reinstall Node.js even if the right major version is already there (picks up the latest patch).
.PARAMETER SkipInstall
  Do not run "npm ci".
.PARAMETER AddToUserPath
  Also add this Node.js to the user PATH. Note: a Node.js found in the system PATH
  (nvm, installer) still takes precedence over the user PATH.

.EXAMPLE
  .\setup.cmd
.EXAMPLE
  powershell -ExecutionPolicy Bypass -File tools\setup.ps1 -Force
#>
[CmdletBinding()]
param(
  [int]$NodeMajor = 22,
  [switch]$Force,
  [switch]$SkipInstall,
  [switch]$AddToUserPath
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'   # Invoke-WebRequest is very slow with the progress bar
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$InstallRoot = Join-Path $env:LOCALAPPDATA 'slides-toolchain'
$NodeDir = Join-Path $InstallRoot 'node'
$NodeExe = Join-Path $NodeDir 'node.exe'
$RepoDir = Split-Path -Parent $PSScriptRoot

function Get-NodeMajor([string]$exe) {
  if (-not (Test-Path $exe)) { return $null }
  $version = (& $exe --version) -replace '^v', ''
  return [int]($version.Split('.')[0])
}

# --- 1. Portable Node.js -------------------------------------------------------
$current = Get-NodeMajor $NodeExe
if ($current -eq $NodeMajor -and -not $Force) {
  Write-Host "Node.js $(& $NodeExe --version) already installed in $NodeDir"
} else {
  $arch = if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'win-arm64' } else { 'win-x64' }
  $base = "https://nodejs.org/dist/latest-v$NodeMajor.x"
  Write-Host "Looking up the latest Node.js $NodeMajor.x ($arch)..."
  $sums = (Invoke-WebRequest -UseBasicParsing "$base/SHASUMS256.txt").Content -split "`n"
  $line = $sums | Where-Object { $_ -match "\s(node-v[\d.]+-$arch\.zip)\s*$" } | Select-Object -First 1
  if (-not $line) { throw "No $arch archive listed in $base/SHASUMS256.txt" }
  $expected, $zipName = ($line.Trim() -split '\s+')

  $temp = Join-Path ([IO.Path]::GetTempPath()) "slides-node-$([guid]::NewGuid())"
  New-Item -ItemType Directory -Path $temp | Out-Null
  try {
    $zip = Join-Path $temp $zipName
    Write-Host "Downloading $zipName..."
    Invoke-WebRequest -UseBasicParsing "$base/$zipName" -OutFile $zip
    $actual = (Get-FileHash -Algorithm SHA256 $zip).Hash.ToLower()
    if ($actual -ne $expected.ToLower()) { throw "SHA-256 mismatch for $zipName (expected $expected, got $actual)" }
    Write-Host 'SHA-256 checksum OK, extracting...'
    Expand-Archive -Path $zip -DestinationPath $temp
    $extracted = Join-Path $temp ($zipName -replace '\.zip$', '')
    New-Item -ItemType Directory -Force -Path $InstallRoot | Out-Null
    if (Test-Path $NodeDir) { Remove-Item -Recurse -Force $NodeDir }
    Move-Item $extracted $NodeDir
  } finally {
    Remove-Item -Recurse -Force $temp -ErrorAction SilentlyContinue
  }
  Write-Host "Node.js $(& $NodeExe --version) installed in $NodeDir"
}

# use this Node.js for the rest of the script
$env:Path = "$NodeDir;$env:Path"

if ($AddToUserPath) {
  $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
  if (($userPath -split ';') -notcontains $NodeDir) {
    [Environment]::SetEnvironmentVariable('Path', "$NodeDir;$userPath", 'User')
    Write-Host "Added to the user PATH (new terminals only): $NodeDir"
  }
}

# --- 2. Repository dependencies ------------------------------------------------
if (-not $SkipInstall -and (Test-Path (Join-Path $RepoDir 'package.json'))) {
  Push-Location $RepoDir
  try {
    if (Test-Path 'package-lock.json') { Write-Host 'npm ci...'; & npm ci --no-audit --no-fund }
    else { Write-Host 'npm install...'; & npm install --no-audit --no-fund }
    if ($LASTEXITCODE -ne 0) { throw "npm failed (exit code $LASTEXITCODE)" }
  } finally {
    Pop-Location
  }
}

Write-Host ''
Write-Host 'Ready.'
Write-Host '  VSCodium   : Terminal > Run Task... > "Slides: live preview"'
Write-Host '  PowerShell : . .\tools\env.ps1   then   npm run dev'
Write-Host '  cmd        : tools\env.cmd       then   npm run dev'
