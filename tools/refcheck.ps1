# Runs the reference checker on the entries actually cited in main.aux; writes tools/refcheck.json.
# DataCite DOIs (arXiv, Zenodo, LIPIcs) are not in CrossRef and must be checked by hand.
Set-Location (Split-Path -Parent $PSScriptRoot)
$skill = Join-Path $env:USERPROFILE '.agents\skills\reference-checker'
$py = Join-Path $skill '.venv\Scripts\python.exe'

$cited = Select-String -Path main.aux -Pattern '\\citation\{([^}]*)\}' -AllMatches |
    ForEach-Object { $_.Matches } | ForEach-Object { $_.Groups[1].Value -split ',' } | Sort-Object -Unique
$text = Get-Content references.bib -Raw
$entries = [regex]::Split($text, '(?m)^(?=@)') | Where-Object { $_ -match '^@\w+\{([^,]+),' -and $cited -contains $Matches[1].Trim() }
$subset = Join-Path $env:TEMP 'ease_cited.bib'
Set-Content -Path $subset -Value ($entries -join "`n") -Encoding utf8NoBOM
Write-Output ("cited={0} entries={1}" -f $cited.Count, $entries.Count)

& $py (Join-Path $skill 'scripts\check_references.py') --file $subset --format json > tools\refcheck.json
Write-Output "exit=$LASTEXITCODE"
