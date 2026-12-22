#Requires -Version 5.1
$ErrorActionPreference = 'Stop'

function Write-Step($Message) {
    Write-Host "==> $Message" -ForegroundColor Cyan
}

function Fail($Message) {
    Write-Host "ERROR: $Message" -ForegroundColor Red
    exit 1
}

if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Fail "winget was not found. Install 'App Installer' from the Microsoft Store, then re-run this script."
}

function Install-WingetPackage($Id, $Name) {
    Write-Step "Installing $Name"
    winget install --id $Id --exact --source winget --accept-package-agreements --accept-source-agreements
    if ($LASTEXITCODE -ne 0) {
        Write-Host "winget returned exit code $LASTEXITCODE for $Name (it may already be installed). Continuing..." -ForegroundColor Yellow
    }
}

Install-WingetPackage 'Git.Git' 'Git'
Install-WingetPackage 'OpenJS.NodeJS.LTS' 'Node.js LTS'

function Refresh-Path {
    $machinePath = [Environment]::GetEnvironmentVariable('Path', 'Machine')
    $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
    $env:Path = "$machinePath;$userPath"
}

Refresh-Path

if (-not (Get-Command npm -ErrorAction SilentlyContinue)) {
    Fail "npm was not found after installing Node.js. Close this terminal, open a new PowerShell window, and re-run this script."
}

Write-Step "Installing Firebase CLI"
npm install -g firebase-tools
if ($LASTEXITCODE -ne 0) {
    Fail "npm failed to install firebase-tools."
}

Refresh-Path
$npmPrefix = (npm config get prefix).Trim()
if ($npmPrefix -and ($env:Path -notlike "*$npmPrefix*")) {
    $env:Path = "$npmPrefix;$env:Path"
}

if (-not (Get-Command firebase -ErrorAction SilentlyContinue)) {
    Fail "firebase was not found on PATH. Close this terminal, open a new PowerShell window, and re-run this script."
}

Write-Step "Installed versions"
Write-Host "node     $(node --version)"
Write-Host "npm      $(npm --version)"
Write-Host "git      $(git --version)"
Write-Host "firebase $(firebase --version)"

Write-Host ""
Write-Host "Done. Next: install OpenCode and buy a subscription — see docs/instructor-notes.md" -ForegroundColor Green
