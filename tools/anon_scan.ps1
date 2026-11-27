# Scans the paper sources and the built PDF (text and metadata) for identifying strings.
Set-Location (Split-Path -Parent $PSScriptRoot)

$patterns = @(
    'Lero', 'Limerick', 'Legear', 'andylegear', 'Buckley', 'Research Ireland', '13/RC/2094',
    'OpenOrderbook', 'Abbey', 'talketh', 'osf\.io', 'zenodo\.24572636', 'overleaf\.com', 'github\.com/andy'
)
$regex = ($patterns -join '|')
$hits = 0

# acmart's \anon[submitted]{camera-ready}: the camera-ready argument may identify the authors.
$sources = Get-ChildItem -Recurse -Include *.tex, *.bib | Where-Object { $_.FullName -notmatch '\\tools\\' }
foreach ($f in $sources) {
    $lines = Get-Content $f.FullName
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -match $regex -and $lines[$i] -notmatch '\\anon\{' -and $lines[$i] -notmatch '^\s*%') {
            Write-Output ("{0}:{1}: {2}" -f $f.Name, ($i + 1), $lines[$i].Trim()); $hits++
        }
    }
}

if (Test-Path main.pdf) {
    $pdfText = pdftotext -enc UTF-8 main.pdf - | Out-String
    foreach ($m in [regex]::Matches($pdfText, "(?im)^.*($regex).*$")) { Write-Output "PDF text: $($m.Value.Trim())"; $hits++ }
    $meta = pdfinfo main.pdf | Select-String '^(Author|Title|Subject|Keywords|Creator):'
    foreach ($line in $meta) {
        if ($line.Line -match $regex) { Write-Output "PDF metadata: $($line.Line)"; $hits++ }
    }
    Write-Output ($meta | ForEach-Object { "  " + $_.Line })
}
Write-Output "identifying hits=$hits"
if ((Get-Content main.tex) -notcontains '\def\classopts{sigconf,review,anonymous}') {
    Write-Output "WARNING: the 'anonymous' class option is off (space preview); switch it on before submission."
}
