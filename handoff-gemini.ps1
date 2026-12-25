# Uebergibt HANDOFF.md an Gemini (agy -p) und speichert die Antwort in HANDOFF_RESULT.md.
# Aufruf: .\handoff-gemini.ps1 [-Ja]   (-Ja ueberspringt die Rueckfrage)
param([switch]$Ja)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

if (-not (Get-Command agy -ErrorAction SilentlyContinue)) { Write-Host "agy fehlt. Einrichtung: https://antigravity.google/docs"; exit 1 }
$handoff = Join-Path $PSScriptRoot 'HANDOFF.md'
if (-not (Test-Path $handoff) -or (Get-Item $handoff).Length -eq 0) { Write-Host "HANDOFF.md fehlt oder ist leer."; exit 1 }

if (-not $Ja) {
    Write-Host "----- Das geht an Google -----"
    Get-Content $handoff -Encoding UTF8
    Write-Host "------------------------------"
    if ((Read-Host "Senden? (ja/nein)") -ne 'ja') { Write-Host "Abgebrochen."; exit 1 }
}

# Leerer Arbeitsordner: Gemini sieht nur die Kopie, nicht das Projekt.
$tmp = Join-Path ([System.IO.Path]::GetTempPath()) ([System.Guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path $tmp | Out-Null
$auftrag = "Lies HANDOFF.md und bearbeite den naechsten Schritt. Aendere keine Dateien und fuehre keine Befehle aus, liefere nur Vorschlaege als Text."
try {
    Copy-Item $handoff $tmp
    Push-Location $tmp
    try { $antwort = & agy --sandbox -p $auftrag; $code = $LASTEXITCODE } finally { Pop-Location }
    if ($code -ne 0 -or -not ($antwort -join '').Trim()) {
        Write-Host "Keine Antwort von agy. Angemeldet? Einmal 'agy' starten. HANDOFF_RESULT.md bleibt unveraendert."
        exit 1
    }
    Set-Content -Path (Join-Path $PSScriptRoot 'HANDOFF_RESULT.md') -Value $antwort -Encoding UTF8
    Write-Host "Antwort gespeichert in HANDOFF_RESULT.md"
} finally {
    Remove-Item -Recurse -Force $tmp
}
