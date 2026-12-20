# Resolve a Kodi add-on and all of its dependencies from Kodi's official mirror, and download the zips.
#
#   .\scripts\resolve_kodi_addons.ps1 -Roots plugin.video.redbull.tv,plugin.video.nasa -OutDir .\kodi-zips
#
# The index is https://mirrors.kodi.tv/addons/omega/addons.xml. Binary add-ons (inputstream.adaptive)
# have platform-specific paths in that index (for example "+android-aarch64"), which this follows automatically.
param(
    [string[]]$Roots = @(
        'plugin.video.youtube',
        'plugin.video.composite_for_plex',
        'plugin.video.nasa',
        'plugin.video.redbull.tv',
        'plugin.video.artemediathek'
    ),
    [string]$OutDir = (Join-Path $PSScriptRoot '..\kodi-zips'),
    [string]$IndexUrl = 'https://mirrors.kodi.tv/addons/omega/addons.xml',
    [string]$IndexFile
)

$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

if (-not $IndexFile) {
    $IndexFile = Join-Path $env:TEMP 'kodi-addons-omega.xml'
}
if (-not (Test-Path -LiteralPath $IndexFile)) {
    Write-Host "downloading $IndexUrl"
    Invoke-WebRequest -Uri $IndexUrl -OutFile $IndexFile -UseBasicParsing -TimeoutSec 120
}

[xml]$doc = Get-Content -LiteralPath $IndexFile -Raw
$index = @{}
foreach ($a in $doc.addons.addon) {
    $p = $null
    foreach ($ext in $a.extension) {
        if ($ext.path) { $p = [string]$ext.path }
    }
    if (-not $p) { continue }
    $index[[string]$a.id] = [pscustomobject]@{
        Id = [string]$a.id; Version = [string]$a.version; Path = $p; Node = $a
    }
}

# Virtual/provided add-ons: they are part of Kodi itself, not downloadable.
$skip = @('xbmc.python', 'xbmc.metadata', 'xbmc.gui', 'kodi.resource', 'xbmc.addon')

$need = New-Object System.Collections.Generic.List[string]
$queue = New-Object System.Collections.Generic.Queue[string]
$seen = @{}
foreach ($r in $Roots) { $queue.Enqueue($r) }

while ($queue.Count -gt 0) {
    $id = $queue.Dequeue()
    if ($seen.ContainsKey($id)) { continue }
    $seen[$id] = $true
    if ($skip -contains $id) { continue }
    if (-not $index.ContainsKey($id)) { Write-Host "MISSING $id"; continue }
    $need.Add($id)
    foreach ($imp in $index[$id].Node.requires.import) {
        $dep = [string]$imp.addon
        if ($dep -and -not $seen.ContainsKey($dep)) { $queue.Enqueue($dep) }
    }
}

$fail = 0
foreach ($id in $need) {
    $e = $index[$id]
    $url = 'https://mirrors.kodi.tv/addons/omega/' + $e.Path
    $file = Join-Path $OutDir ($e.Path.Split('/')[-1])
    if (-not (Test-Path -LiteralPath $file)) {
        try {
            Invoke-WebRequest -Uri $url -OutFile $file -UseBasicParsing -TimeoutSec 120
        } catch {
            Write-Host "FAILED $id $url :: $($_.Exception.Message)" -ForegroundColor Yellow
            $fail++
            continue
        }
    }
    Write-Host ("ok   {0,-40} v{1,-12} {2}" -f $id, $e.Version, (Get-Item -LiteralPath $file).Length)
}

Write-Host ''
Write-Host "$($need.Count) add-ons, $fail failure(s), zips in $OutDir"
if ($fail -gt 0) { exit 1 }
