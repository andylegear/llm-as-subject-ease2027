#Requires -Version 5.1
<#
.SYNOPSIS
    Sync main with GitHub (origin) and Overleaf (overleaf).
.DESCRIPTION
    Adapted from the ICSA 2027 paper's scripts/sync-overleaf.ps1.
    GitHub (origin) receives the whole repository. Overleaf receives only the LaTeX sources
    listed in $OverleafPaths: each push is a commit whose tree is main filtered to those paths,
    on top of overleaf/main. Edits made on Overleaf are brought into main as a patch
    (overleaf-sync/last..overleaf/main), never by merging Overleaf's history, which would
    delete the files Overleaf does not carry. refs/overleaf-sync/last records the last
    Overleaf commit already reflected in main.

    Refuses to run on a dirty working tree or with conflicts. Never stores or prints
    credentials; git's credential manager handles authentication.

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

# Everything Overleaf needs to compile; all other files stay on GitHub only.
$OverleafPaths = @('main.tex', 'numbers.tex', 'references.bib', 'sections', 'tables', 'figures')
$LastRef = 'refs/overleaf-sync/last'

function Fail([string]$msg) { Write-Error $msg; exit 1 }

function Get-OverleafTree([string]$commit) {
    $idx = Join-Path ([IO.Path]::GetTempPath()) ("overleaf-index-" + [guid]::NewGuid())
    $env:GIT_INDEX_FILE = $idx
    try {
        git read-tree --empty
        foreach ($line in (git ls-tree -r $commit -- @OverleafPaths)) {
            $meta, $path = $line -split "`t", 2
            $mode, $null, $sha = $meta -split ' '
            git update-index --add --cacheinfo "$mode,$sha,$path"
            if ($LASTEXITCODE -ne 0) { Fail "ERROR: Could not stage '$path' for Overleaf." }
        }
        (git write-tree).Trim()
    } finally {
        Remove-Item Env:GIT_INDEX_FILE
        Remove-Item $idx -ErrorAction SilentlyContinue
    }
}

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

    Write-Host "Fetching Overleaf..."
    git fetch overleaf main
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "Overleaf fetch failed (authentication or connectivity?). Pushing to GitHub only."
        git push -u origin main
        exit 0
    }
    $olHead = (git rev-parse overleaf/main).Trim()

    $last = git rev-parse -q --verify $LastRef
    if (-not $last) {
        git merge-base --is-ancestor $olHead HEAD
        if ($LASTEXITCODE -ne 0) {
            Fail "ERROR: No $LastRef and overleaf/main is not in main's history. Bring Overleaf's edits into main by hand, then run: git update-ref $LastRef overleaf/main"
        }
        git update-ref $LastRef $olHead
        $last = $olHead
        Write-Host "Initialised $LastRef at overleaf/main."
    }
    $last = $last.Trim()

    if ($olHead -ne $last) {
        Write-Host "Applying Overleaf edits ($last..$olHead) to main..."
        $patch = Join-Path ([IO.Path]::GetTempPath()) ("overleaf-" + [guid]::NewGuid() + ".patch")
        git diff --binary --output=$patch $last $olHead
        if ((Get-Item $patch).Length -gt 0) {
            git apply --3way --index $patch
            $applied = $LASTEXITCODE
            Remove-Item $patch -ErrorAction SilentlyContinue
            if ($applied -ne 0) { Fail "ERROR: Overleaf edits did not apply cleanly. Resolve the conflicts, commit, then run: git update-ref $LastRef $olHead" }
            git commit -q -m "Overleaf edits up to $($olHead.Substring(0, 7))"
            if ($LASTEXITCODE -ne 0) { Fail "ERROR: Could not commit the Overleaf edits." }
        } else {
            Remove-Item $patch -ErrorAction SilentlyContinue
        }
        git update-ref $LastRef $olHead
    }

    $ok = $true
    git push -u origin main
    if ($LASTEXITCODE -ne 0) { $ok = $false; Write-Warning "Push to origin failed." } else { Write-Host "Pushed main to origin." }

    $tree = Get-OverleafTree 'HEAD'
    if ($tree -eq (git rev-parse "$olHead^{tree}").Trim()) {
        Write-Host "Overleaf already matches main's LaTeX sources."
    } else {
        $short = (git rev-parse --short HEAD).Trim()
        $commit = (git commit-tree $tree -p $olHead -m "LaTeX sources from main $short").Trim()
        git push overleaf "${commit}:refs/heads/main"
        if ($LASTEXITCODE -ne 0) { $ok = $false; Write-Warning "Push to overleaf failed." }
        else { git update-ref $LastRef $commit; Write-Host "Pushed LaTeX sources of $short to overleaf." }
    }
    if (-not $ok) { exit 1 }
}

switch ($Command) { 'run' { Invoke-Run } }
