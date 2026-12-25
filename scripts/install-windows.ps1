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

# Native commands (winget, npm, git) can write warnings/progress to stderr.
# Windows PowerShell 5.1 may turn stderr into a terminating NativeCommandError
# when $ErrorActionPreference is Stop, so relax it around native invocations.
function Invoke-Native {
    param(
        [Parameter(Mandatory = $true)][string]$FilePath,
        [string[]]$Arguments = @(),
        [switch]$CaptureOutput,
        [switch]$SuppressStdErr
    )
    $previous = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        if ($CaptureOutput) {
            if ($SuppressStdErr) {
                $output = & $FilePath @Arguments 2>$null
            } else {
                $output = & $FilePath @Arguments 2>&1
            }
            $code = $LASTEXITCODE
            $text = (($output | ForEach-Object { "$_" }) -join "`n").Trim()
            return [pscustomobject]@{ ExitCode = $code; Output = $text }
        }
        & $FilePath @Arguments 2>&1 | ForEach-Object { Write-Host "$_" }
        return [pscustomobject]@{ ExitCode = $LASTEXITCODE; Output = "" }
    } finally {
        $ErrorActionPreference = $previous
    }
}

if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Fail "winget was not found. Install 'App Installer' from the Microsoft Store, then re-run this script."
}

function Install-WingetPackage($Id, $Name) {
    Write-Step "Installing $Name"
    $result = Invoke-Native -FilePath "winget" -Arguments @("install", "--id", $Id, "--exact", "--source", "winget", "--accept-package-agreements", "--accept-source-agreements")
    if ($result.ExitCode -ne 0) {
        Write-Host "winget returned exit code $($result.ExitCode) for $Name (it may already be installed). Continuing..." -ForegroundColor Yellow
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
$npmInstall = Invoke-Native -FilePath $npmCmd -Arguments @("install", "-g", "firebase-tools")
if ($npmInstall.ExitCode -ne 0) {
    Fail "npm failed to install firebase-tools."
}

Refresh-Path
$prefixResult = Invoke-Native -FilePath $npmCmd -Arguments @("config", "get", "prefix") -CaptureOutput -SuppressStdErr
$npmPrefix = (($prefixResult.Output -split "`n") | Where-Object { $_ -and $_.Trim() } | Select-Object -Last 1)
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
$nodeVersion = Invoke-Native -FilePath "node" -Arguments @("--version") -CaptureOutput -SuppressStdErr
$npmVersion = Invoke-Native -FilePath $npmCmd -Arguments @("--version") -CaptureOutput -SuppressStdErr
$gitVersion = Invoke-Native -FilePath "git" -Arguments @("--version") -CaptureOutput -SuppressStdErr
$firebaseVersion = Invoke-Native -FilePath $firebaseCmd -Arguments @("--version") -CaptureOutput -SuppressStdErr
Write-Host "node     $($nodeVersion.Output)"
Write-Host "npm      $($npmVersion.Output)"
Write-Host "git      $($gitVersion.Output)"
Write-Host "firebase $($firebaseVersion.Output)"

Write-Host ""
Write-Host "Done. Next: download OpenCode Desktop and set up a subscription — see docs/instructor-notes.md" -ForegroundColor Green
