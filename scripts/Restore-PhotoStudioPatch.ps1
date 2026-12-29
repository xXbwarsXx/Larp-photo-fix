#requires -Version 5.1
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string] $InstallPath
)

$ErrorActionPreference = 'Stop'
$InstallPath = (Resolve-Path -LiteralPath $InstallPath).Path
$toolsPath = Join-Path $InstallPath 'tools'
$runtimePath = Join-Path $toolsPath 'larp_runtime.dll'
$manifestPath = Join-Path $InstallPath 'release-manifest.json'

$running = @(Get-Process -Name @('GTA6', 'larp', 'larp-launcher') -ErrorAction SilentlyContinue)
if ($running.Count -gt 0) {
    throw 'Zárd be a GTA 6-ot és a LARP launchert/runtime-ot, majd futtasd újra.'
}

$backup = Get-ChildItem -LiteralPath $toolsPath -Filter 'larp_runtime.dll.photostudio-*.bak' -File |
    Sort-Object LastWriteTimeUtc -Descending |
    Select-Object -First 1
if ($null -eq $backup) {
    throw 'Nem található visszaállítható larp_runtime.dll mentés a tools mappában.'
}
if ($backup.Name -notmatch '^larp_runtime\.dll\.photostudio-(.+)\.bak$') {
    throw 'A DLL mentés fájlneve nem a várt formátumú.'
}
$tag = $Matches[1]
$manifestBackup = Join-Path $InstallPath "release-manifest.json.photostudio-$tag.bak"
if (-not (Test-Path -LiteralPath $manifestBackup)) {
    throw "A DLL mentéshez tartozó manifest-mentés nem található: $manifestBackup"
}

Copy-Item -LiteralPath $backup.FullName -Destination $runtimePath -Force
Copy-Item -LiteralPath $manifestBackup -Destination $manifestPath -Force
Write-Host 'Az eredeti LARP More Better runtime és manifest visszaállítva.' -ForegroundColor Green
