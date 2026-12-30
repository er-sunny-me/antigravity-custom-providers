# One-command installer for Antigravity Custom Providers (Windows PowerShell)
# Usage:
#   irm https://raw.githubusercontent.com/er-sunny-me/antigravity-custom-providers/main/install.ps1 | iex
#   (Private repo: use `gh repo clone er-sunny-me/antigravity-custom-providers` then `.\install.ps1`)
# Close Antigravity completely before running. This script never kills or launches Antigravity.

param(
  [string]$RepoUrl = 'https://github.com/er-sunny-me/antigravity-custom-providers.git',
  [string]$InstallDir = (Join-Path $env:LOCALAPPDATA 'antigravity-custom-providers'),
  [string]$Branch = 'main',
  [switch]$SkipPlugin,
  [switch]$SkipDeploy
)

$ErrorActionPreference = 'Stop'

function Assert-Tool([string]$Name, [string]$Hint) {
  if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
    throw "$Name is required. $Hint"
  }
}

Assert-Tool 'git' 'Install Git from https://git-scm.com/download/win'
Assert-Tool 'node' 'Install Node.js 22.12+ from https://nodejs.org/'
Assert-Tool 'npm' 'npm ships with Node.js 22.12+.'

$nodeVersion = (& node -p 'process.versions.node').Trim()
$parts = $nodeVersion.Split('.')
$major = [int]$parts[0]
$minor = [int]$parts[1]
if ($major -lt 22 -or ($major -eq 22 -and $minor -lt 12)) {
  throw "Node.js 22.12+ is required (found $nodeVersion)."
}

# If run from inside an existing checkout of this repo, use it directly.
$targetDir = $InstallDir
if ($PSScriptRoot -and (Test-Path (Join-Path $PSScriptRoot 'scripts\deploy.mjs'))) {
  $targetDir = $PSScriptRoot
  Write-Host "Using local repository: $targetDir"
} elseif (Test-Path (Join-Path $targetDir '.git')) {
  Write-Host "Updating existing repository: $targetDir"
  & git -C $targetDir fetch origin $Branch
  if ($LASTEXITCODE -ne 0) { throw 'git fetch failed.' }
  & git -C $targetDir checkout $Branch
  if ($LASTEXITCODE -ne 0) { throw 'git checkout failed.' }
  & git -C $targetDir pull --ff-only origin $Branch
  if ($LASTEXITCODE -ne 0) { throw 'git pull failed.' }
} else {
  Write-Host "Cloning $RepoUrl -> $targetDir"
  & git clone --branch $Branch --depth 1 $RepoUrl $targetDir
  if ($LASTEXITCODE -ne 0) {
    throw "git clone failed. If the repo is private, run 'gh auth login' first or clone with 'gh repo clone er-sunny-me/antigravity-custom-providers'."
  }
}

Push-Location $targetDir
try {
  Write-Host 'Installing dependencies...'
  & npm ci --ignore-scripts
  if ($LASTEXITCODE -ne 0) { throw 'npm ci failed.' }

  Write-Host 'Building addon...'
  & npm run build
  if ($LASTEXITCODE -ne 0) { throw 'npm run build failed.' }

  if (-not $SkipPlugin) {
    $pluginSrc = Join-Path $targetDir 'plugin\custom-providers'
    $pluginDst = Join-Path $env:USERPROFILE '.gemini\config\plugins\custom-providers'
    if (Test-Path $pluginSrc) {
      Write-Host "Installing companion plugin -> $pluginDst"
      New-Item -ItemType Directory -Force -Path $pluginDst | Out-Null
      Copy-Item -Path (Join-Path $pluginSrc '*') -Destination $pluginDst -Recurse -Force
    }
  }

  if (-not $SkipDeploy) {
    Write-Host 'Close Antigravity before deploying. Installing patch...'
    & node (Join-Path $targetDir 'scripts\deploy.mjs')
    if ($LASTEXITCODE -ne 0) { throw 'Patch deployment failed.' }
  }
} finally {
  Pop-Location
}

Write-Host ''
Write-Host 'Done! Reopen Antigravity and check:' -ForegroundColor Green
Write-Host '  - Settings -> Models (Provider & Model Manager / Quick Add Provider)'
Write-Host '  - Plugins -> Installed (Custom Providers companion plugin)'
