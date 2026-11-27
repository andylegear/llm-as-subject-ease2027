# Builds main.pdf and reports the page count and the page on which the references start.
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

function Invoke-Step([string]$exe, [string[]]$argList) {
    & $exe @argList > "build_$exe.txt" 2>&1
    if ($LASTEXITCODE -ne 0) {
        Get-Content "build_$exe.txt" | Select-String -Pattern '^!|Error|error:' | Select-Object -First 15 | ForEach-Object { Write-Output $_.Line }
        throw "$exe failed (see build_$exe.txt)"
    }
}

$tex = @('-interaction=nonstopmode', '-halt-on-error', 'main.tex')
Invoke-Step 'pdflatex' $tex
Invoke-Step 'bibtex' @('main')
Invoke-Step 'pdflatex' $tex
Invoke-Step 'pdflatex' $tex

$log = Get-Content main.log -Raw
foreach ($pattern in 'Citation .* undefined', 'Reference .* undefined', 'Overfull \\hbox') {
    $hits = [regex]::Matches($log, "(?m)^.*$pattern.*$")
    if ($hits.Count) { Write-Output ("{0} x {1}" -f $hits.Count, $pattern) }
}

$pages = [int]((pdfinfo main.pdf | Select-String '^Pages:').Line -replace '\D', '')
$text = (pdftotext -enc UTF-8 main.pdf - | Out-String) -split "`f"
$refPage = 0
for ($i = 0; $i -lt $text.Count; $i++) {
    if ($text[$i] -cmatch '(?m)^\s*(REFERENCES|References)\s*$') { $refPage = $i + 1; break }
}
Write-Output "pages=$pages references_start_page=$refPage"
