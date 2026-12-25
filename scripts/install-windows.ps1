#Requires -Version 5.1
$ErrorActionPreference = 'Stop'

try {
    Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force -ErrorAction SilentlyContinue
    Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned -Force -ErrorAction SilentlyContinue
} catch {
}

try {
    if ($PSCommandPath -and (Test-Path -LiteralPath $PSCommandPath)) {
        Unblock-File -LiteralPath $PSCommandPath -ErrorAction SilentlyContinue
    }
} catch {
}

function Write-Step($Message) {
    Write-Host "==> $Message" -ForegroundColor Cyan
}

function Fail($Message) {
    Write-Host "ERROR: $Message" -ForegroundColor Red
    throw $Message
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

# Use npm.cmd and firebase.cmd directly so Windows PowerShell execution policy
# blocking the .ps1 shims cannot break the script.
$npmCmd = (Get-Command npm.cmd -ErrorAction SilentlyContinue).Source
if (-not $npmCmd) {
    Fail "npm was not found after installing Node.js. Close this terminal, open a new PowerShell window, and re-run this script."
}

Write-Step "Installing Firebase CLI"
& $npmCmd install -g firebase-tools
if ($LASTEXITCODE -ne 0) {
    Fail "npm failed to install firebase-tools."
}

Refresh-Path
$npmPrefix = ((& $npmCmd config get prefix) | Select-Object -Last 1)
if ($npmPrefix) {
    $npmPrefix = $npmPrefix.Trim()
    if ($npmPrefix -and ($env:Path -notlike "*$npmPrefix*")) {
        $env:Path = "$npmPrefix;$env:Path"
    }
}

$firebaseCmd = (Get-Command firebase.cmd -ErrorAction SilentlyContinue).Source
if (-not $firebaseCmd) {
    Fail "firebase was not found on PATH. Close this terminal, open a new PowerShell window, and re-run this script."
}

Write-Step "Installed versions"
Write-Host "node     $(& node --version)"
Write-Host "npm      $(& $npmCmd --version)"
Write-Host "git      $(& git --version)"
Write-Host "firebase $(& $firebaseCmd --version)"

Write-Host ""
Write-Host "Done. Next: download OpenCode Desktop and set up a subscription — see docs/instructor-notes.md" -ForegroundColor Green
