#Requires -Version 5.1
<#
.SYNOPSIS
    Sync main with GitHub (origin) and Overleaf (overleaf).
.DESCRIPTION
    Adapted from the ICSA 2027 paper's scripts/sync-overleaf.ps1.
    Pulls from both remotes with merge, then pushes to both. Refuses to run on a dirty
    working tree or with unresolved conflicts. Never stores or prints credentials;
    git's credential manager handles authentication.

    Usage: scripts/sync-overleaf.ps1 run
#>

param(
    [Parameter(Position = 0)]
    [ValidateSet('run')]
    [string]$Command = 'run'
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location (Split-Path -Parent $scriptDir)

function Fail([string]$msg) { Write-Error $msg; exit 1 }

function Invoke-Run {
    git rev-parse --is-inside-work-tree *> $null
    if ($LASTEXITCODE -ne 0) { Fail "ERROR: Not inside a Git repository." }

    $branch = (git rev-parse --abbrev-ref HEAD).Trim()
    if ($branch -ne 'main') { Fail "ERROR: Current branch is '$branch', but 'main' is required." }

    $originUrl = (git remote get-url origin).Trim()
    if ($originUrl -notmatch '(?i)(^|[/:@])andylegear(/|$)') {
        Fail "ERROR: Refusing to push. 'origin' ($originUrl) is not the andylegear GitHub account."
    }

    if ((git status --porcelain)) { Fail "ERROR: Working tree is not clean. Commit or stash changes before syncing." }

    # An empty GitHub repository has no main branch yet; skip the pull in that case.
    if (git ls-remote --heads origin main) {
        Write-Host "Pulling from GitHub (origin/main) with merge..."
        git pull --no-rebase origin main
        if ($LASTEXITCODE -ne 0) { Fail "ERROR: Pull from origin failed or conflicted. Resolve manually, then re-run." }
    }

    Write-Host "Pulling from Overleaf (overleaf/main) with merge..."
    git pull --no-rebase overleaf main
    if ($LASTEXITCODE -ne 0) {
        if (git status --porcelain=v2 2>$null | Select-String '^u ') {
            Fail "ERROR: Overleaf pull produced conflicts. Resolve manually; nothing was pushed."
        }
        Write-Warning "Overleaf pull failed (authentication or connectivity?). Pushing to GitHub only."
        git push -u origin main
        exit 0
    }

    $ok = $true
    git push -u origin main
    if ($LASTEXITCODE -ne 0) { $ok = $false; Write-Warning "Push to origin failed." } else { Write-Host "Pushed main to origin." }
    git push overleaf main:main
    if ($LASTEXITCODE -ne 0) { $ok = $false; Write-Warning "Push to overleaf failed." } else { Write-Host "Pushed main to overleaf." }
    if (-not $ok) { exit 1 }
}

switch ($Command) { 'run' { Invoke-Run } }
