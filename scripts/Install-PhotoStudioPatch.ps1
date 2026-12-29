#requires -Version 5.1
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string] $InstallPath,

    [Parameter(Mandatory = $true)]
    [string] $ArtifactPath
)

$ErrorActionPreference = 'Stop'

function Assert-NoLarpProcesses {
    $names = @('GTA6', 'larp', 'larp-launcher')
    $running = @(Get-Process -Name $names -ErrorAction SilentlyContinue)
    if ($running.Count -gt 0) {
        $found = ($running | Select-Object -ExpandProperty ProcessName -Unique) -join ', '
        throw "Zárd be a GTA 6-ot és a LARP launchert/runtime-ot, majd futtasd újra. Futó folyamat(ok): $found"
    }
}

$InstallPath = (Resolve-Path -LiteralPath $InstallPath).Path
$ArtifactPath = (Resolve-Path -LiteralPath $ArtifactPath).Path
$manifestPath = Join-Path $InstallPath 'release-manifest.json'
$runtimePath = Join-Path $InstallPath 'tools/larp_runtime.dll'
$newRuntimePath = Join-Path $ArtifactPath 'larp_runtime.dll'
$buildInfoPath = Join-Path $ArtifactPath 'build-info.txt'

foreach ($required in @($manifestPath, $runtimePath, $newRuntimePath, $buildInfoPath)) {
    if (-not (Test-Path -LiteralPath $required -PathType Leaf)) {
        throw "Hiányzó szükséges fájl: $required"
    }
}

$manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
if ([string]$manifest.version -ne '0.9.1') {
    throw "Ez a javítás LARP More Better 0.9.1-hez készült; a telepítés verziója: $($manifest.version)"
}

$entryProperty = $manifest.files.PSObject.Properties['tools/larp_runtime.dll']
if ($null -eq $entryProperty -or $null -eq $entryProperty.Value) {
    throw "A release-manifest.json nem tartalmazza a tools/larp_runtime.dll bejegyzést."
}
$runtimeEntry = $entryProperty.Value

$buildInfo = Get-Content -LiteralPath $buildInfoPath -Raw
if ($buildInfo -notmatch '(?m)^Source tag: v0\.9\.1\s*$' -or
    $buildInfo -notmatch '(?m)^Target: x86_64-pc-windows-msvc\s*$' -or
    $buildInfo -notmatch '(?m)^Profile: dist \(x86-64-v3\)\s*$') {
    throw "A build-info.txt nem LMB 0.9.1 x86-64-v3 Windows runtime-ot jelöl."
}
if ($buildInfo -notmatch '(?m)^SHA-256: ([0-9a-f]{64})\s*$') {
    throw "A build-info.txt nem tartalmaz érvényes SHA-256 értéket."
}
$expectedNewHash = $Matches[1].ToLowerInvariant()
if ($buildInfo -notmatch '(?m)^Size: ([0-9]+) bytes\s*$') {
    throw "A build-info.txt nem tartalmaz érvényes fájlméretet."
}
$expectedNewSize = [int64]$Matches[1]

$newHash = (Get-FileHash -LiteralPath $newRuntimePath -Algorithm SHA256).Hash.ToLowerInvariant()
$newSize = (Get-Item -LiteralPath $newRuntimePath).Length
if ($newHash -ne $expectedNewHash -or $newSize -ne $expectedNewSize) {
    throw "Az artifact DLL nem egyezik a build-info.txt SHA-256/fájlméret értékeivel."
}

$currentHash = (Get-FileHash -LiteralPath $runtimePath -Algorithm SHA256).Hash.ToLowerInvariant()
$manifestHash = ([string]$runtimeEntry.sha256).ToLowerInvariant()
if ($currentHash -ne $manifestHash) {
    throw "A jelenlegi runtime hash-e nem egyezik a release-manifest.json értékével. Biztonsági okból nem írom felül."
}

Assert-NoLarpProcesses

$tag = Get-Date -Format 'yyyyMMdd-HHmmss'
$toolsPath = Join-Path $InstallPath 'tools'
$runtimeBackup = Join-Path $toolsPath "larp_runtime.dll.photostudio-$tag.bak"
$manifestBackup = Join-Path $InstallPath "release-manifest.json.photostudio-$tag.bak"
$runtimeTemp = Join-Path $toolsPath "larp_runtime.dll.photostudio-$tag.tmp"
$manifestTemp = Join-Path $InstallPath "release-manifest.json.photostudio-$tag.tmp"

Copy-Item -LiteralPath $runtimePath -Destination $runtimeBackup
Copy-Item -LiteralPath $manifestPath -Destination $manifestBackup

try {
    Copy-Item -LiteralPath $newRuntimePath -Destination $runtimeTemp -Force
    Move-Item -LiteralPath $runtimeTemp -Destination $runtimePath -Force

    $runtimeEntry.sha256 = $newHash
    $runtimeEntry.size = $newSize
    $json = $manifest | ConvertTo-Json -Depth 100
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($manifestTemp, $json + [Environment]::NewLine, $utf8NoBom)
    Move-Item -LiteralPath $manifestTemp -Destination $manifestPath -Force
}
catch {
    Copy-Item -LiteralPath $runtimeBackup -Destination $runtimePath -Force
    Copy-Item -LiteralPath $manifestBackup -Destination $manifestPath -Force
    Remove-Item -LiteralPath $runtimeTemp, $manifestTemp -Force -ErrorAction SilentlyContinue
    throw "A telepítés hibázott; az eredeti runtime és manifest visszaállítva. Részlet: $_"
}

Write-Host ''
Write-Host 'A Photo Studio runtime telepítése kész.' -ForegroundColor Green
Write-Host "Új DLL SHA-256: $newHash"
Write-Host "Új DLL méret: $newSize byte"
Write-Host "Eredeti DLL mentése: $runtimeBackup"
Write-Host "Eredeti manifest mentése: $manifestBackup"
Write-Host 'A játékbeli Photo Studio működését még külön tesztelni kell.'
