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

# Native commands (git, firebase, npm) often write warnings/progress to stderr.
# Windows PowerShell 5.1 can turn stderr output into a terminating
# NativeCommandError when $ErrorActionPreference is Stop, so temporarily relax
# it around native invocations and capture stdout separately when needed.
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

$Target = ""
$ProjectId = if ($env:FIREBASE_PROJECT_ID) { $env:FIREBASE_PROJECT_ID } else { "" }
$NoFirebase = $false
$Force = $false

for ($i = 0; $i -lt $args.Count; $i++) {
    $arg = [string]$args[$i]
    switch -Regex ($arg) {
        '^--project$' {
            if ($i + 1 -ge $args.Count) { Fail "--project requires a PROJECT_ID" }
            $i++
            $ProjectId = [string]$args[$i]
        }
        '^--project=(.+)$' {
            $ProjectId = $Matches[1]
        }
        '^--no-firebase$' {
            $NoFirebase = $true
        }
        '^--force$' {
            $Force = $true
        }
        '^(-h|--help)$' {
            Write-Host "Usage: create-project-windows.ps1 [target-folder] [--project <PROJECT_ID>] [--no-firebase] [--force]"
            exit 0
        }
        '^-' {
            Fail "Unknown option: $arg"
        }
        default {
            if ($Target) { Fail "Unexpected argument: $arg" }
            $Target = $arg
        }
    }
}
if (-not $Target) { $Target = "course-project" }

$tmpRoot = $null
$scriptDir = $null
if ($PSScriptRoot) { $scriptDir = $PSScriptRoot }

if ($scriptDir -and (Test-Path (Join-Path $scriptDir '..\templates\project-base'))) {
    $templateDir = (Resolve-Path (Join-Path $scriptDir '..\templates\project-base')).Path
} else {
    Write-Step "Fetching course templates from GitHub"
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
        Fail "git was not found. Run scripts\install-windows.ps1 first."
    }
    $tmpRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("course-1-" + [guid]::NewGuid().ToString("N"))
    $clone = Invoke-Native -FilePath "git" -Arguments @("clone", "--depth", "1", "https://github.com/philajay/course-1.git", (Join-Path $tmpRoot "course-1")) -CaptureOutput -SuppressStdErr
    if ($clone.ExitCode -ne 0) { Fail "Could not clone https://github.com/philajay/course-1.git" }
    $templateDir = Join-Path $tmpRoot 'course-1\templates\project-base'
}

function Copy-Missing($srcRoot, $dstRoot) {
    if (-not (Test-Path $dstRoot)) {
        New-Item -ItemType Directory -Force -Path $dstRoot | Out-Null
    }
    $count = 0
    Get-ChildItem -LiteralPath $srcRoot -Force | ForEach-Object {
        $src = $_.FullName
        $dst = Join-Path $dstRoot $_.Name
        if ($_.PSIsContainer) {
            $count += Copy-Missing $src $dst
        } elseif (-not (Test-Path $dst)) {
            Copy-Item -LiteralPath $src -Destination $dst -Force
            $count += 1
        }
    }
    return $count
}

try {
    if (Test-Path $Target) {
        if (-not (Test-Path $Target -PathType Container)) {
            Fail "Target exists and is not a directory: $Target"
        }
        $existing = Get-ChildItem -LiteralPath $Target -Force
        if ($existing.Count -gt 0) {
            $mode = "adopt"
            if (-not $Force) {
                if ((Test-Path (Join-Path $Target 'next.config.js')) -or
                    (Test-Path (Join-Path $Target 'next.config.mjs')) -or
                    (Test-Path (Join-Path $Target 'next.config.ts'))) {
                    Fail "Existing project uses Next.js; migrate it to Vite + React before copying stack files (or pass --force)."
                }
                $pkgPath = Join-Path $Target 'package.json'
                if ((Test-Path $pkgPath) -and ((Get-Content -Raw $pkgPath) -match '"next"\s*:')) {
                    Fail "Existing package.json includes Next.js; migrate it to Vite + React before copying stack files (or pass --force)."
                }
            }
        } else {
            $mode = "new"
        }
    } else {
        $mode = "new"
    }

    if ($mode -eq "new") {
        New-Item -ItemType Directory -Force -Path $Target | Out-Null
        Copy-Missing $templateDir $Target | Out-Null
        Write-Host "Created project: $Target"
        Write-Host "Copied stack files (AGENTS.md, STACK.md, stack.json, opencode.json, .opencode, scripts)."
    } else {
        $copied = Copy-Missing $templateDir $Target
        Write-Host "Adopted existing project: $Target"
        Write-Host "Copied $copied missing file(s); existing files were not overwritten."
    }

    if ($NoFirebase) {
        Write-Host "Skipped Firebase init (--no-firebase)."
    } else {
        $firebaseCmd = Get-Command firebase.cmd -ErrorAction SilentlyContinue
        if (-not $firebaseCmd) { $firebaseCmd = Get-Command firebase -ErrorAction SilentlyContinue }
        if (-not $firebaseCmd) {
            Fail "Firebase CLI not found. Run scripts\install-windows.ps1 first."
        }
        $firebase = $firebaseCmd.Source

        if (-not $ProjectId) {
            $ProjectId = Read-Host "Firebase project ID"
        }
        if (-not $ProjectId) { Fail "No project ID provided" }

        $list = Invoke-Native -FilePath $firebase -Arguments @("projects:list", "--json") -CaptureOutput -SuppressStdErr
        if ($list.ExitCode -ne 0 -or -not $list.Output) {
            Write-Step "Firebase login required"
            $login = Invoke-Native -FilePath $firebase -Arguments @("login")
            if ($login.ExitCode -ne 0) { Fail "Firebase login failed." }
            $list = Invoke-Native -FilePath $firebase -Arguments @("projects:list", "--json") -CaptureOutput -SuppressStdErr
        }
        $projectsJson = $list.Output
        $jsonStart = $projectsJson.IndexOf("{")
        if ($jsonStart -gt 0) { $projectsJson = $projectsJson.Substring($jsonStart) }
        if (-not $projectsJson) { Fail "Could not list Firebase projects. Run firebase login and retry." }

        try {
            $parsed = $projectsJson | ConvertFrom-Json
            $ids = @($parsed.result | ForEach-Object { $_.projectId })
        } catch {
            Fail "Could not parse Firebase project list."
        }
        if ($ids -notcontains $ProjectId) {
            Fail "Firebase project `"$ProjectId`" is not accessible for this account."
        }

        $firebaserc = Join-Path $Target '.firebaserc'
        $writeRc = $true
        if ((Test-Path $firebaserc) -and (-not $Force)) {
            try {
                $currentId = (Get-Content -Raw $firebaserc | ConvertFrom-Json).projects.default
                if ($currentId -and $currentId -ne $ProjectId) {
                    Write-Host "WARN: existing .firebaserc stays bound to `"$currentId`" (pass --force to replace)" -ForegroundColor Yellow
                    $writeRc = $false
                }
            } catch {
            }
        }
        if ($writeRc) {
            $json = @{ projects = @{ default = $ProjectId } } | ConvertTo-Json -Depth 5
            Set-Content -LiteralPath $firebaserc -Value $json -Encoding UTF8
            Write-Host "Firebase project bound: $ProjectId"
        }
    }

    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor Green
    Write-Host "  cd $Target"
    Write-Host "  npm run stack:check"
    Write-Host '  open the project in OpenCode, then say: "Start day 02"'
    Write-Host "  (or run: node scripts/load-day.mjs 02 to download that day guide)"
} finally {
    if ($tmpRoot -and (Test-Path $tmpRoot)) {
        Remove-Item -Recurse -Force $tmpRoot -ErrorAction SilentlyContinue
    }
}
