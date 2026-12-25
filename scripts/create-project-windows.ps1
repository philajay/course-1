#Requires -Version 5.1
$ErrorActionPreference = 'Stop'

try {
    Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force -ErrorAction SilentlyContinue
} catch {
}

function Write-Step($Message) {
    Write-Host "==> $Message" -ForegroundColor Cyan
}

function Fail($Message) {
    Write-Host "ERROR: $Message" -ForegroundColor Red
    throw $Message
}

$nodeCmd = (Get-Command node.exe -ErrorAction SilentlyContinue)
if (-not $nodeCmd) {
    $nodeCmd = (Get-Command node -ErrorAction SilentlyContinue)
}
if (-not $nodeCmd) {
    Fail "Node.js was not found. Run scripts\install-windows.ps1 first, then re-run this script."
}

$repoRoot = $null
$tmpRoot = $null
$scriptDir = $null
if ($PSScriptRoot) {
    $scriptDir = $PSScriptRoot
}

if ($scriptDir -and
    (Test-Path (Join-Path $scriptDir 'create-project.mjs')) -and
    (Test-Path (Join-Path $scriptDir '..\templates\project-base'))) {
    $repoRoot = Split-Path -Parent $scriptDir
} else {
    Write-Step "Fetching course templates from GitHub"
    $tmpRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("course-1-" + [guid]::NewGuid().ToString("N"))
    & git clone --depth 1 https://github.com/philajay/course-1.git (Join-Path $tmpRoot 'course-1') | Out-Null
    if ($LASTEXITCODE -ne 0) {
        Fail "Could not clone https://github.com/philajay/course-1.git"
    }
    $repoRoot = Join-Path $tmpRoot 'course-1'
}

try {
    $scriptPath = Join-Path $repoRoot 'scripts\create-project.mjs'
    & $nodeCmd.Source $scriptPath @args
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }
} finally {
    if ($tmpRoot -and (Test-Path $tmpRoot)) {
        Remove-Item -Recurse -Force $tmpRoot -ErrorAction SilentlyContinue
    }
}
