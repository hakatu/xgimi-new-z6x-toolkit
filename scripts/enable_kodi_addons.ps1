# Enable Kodi add-ons over JSON-RPC and print their state.
#
#   .\scripts\enable_kodi_addons.ps1 -TvHost 192.168.1.50
#   .\scripts\enable_kodi_addons.ps1 -TvHost 192.168.1.50 -Addons plugin.video.nasa,plugin.video.redbull.tv
#
# Kodi's web server needs 30-60 s after launch; this waits for it (default 90 s).
param(
    [Parameter(Mandatory = $true)][string]$TvHost,
    [int]$Port = 8080,
    [string]$User = 'kodi',
    [string]$Pass = 'kodi',
    [string[]]$Addons = @(
        'script.module.requests', 'script.module.certifi', 'script.module.chardet',
        'script.module.idna', 'script.module.urllib3', 'script.module.six',
        'script.module.pyxbmct', 'script.module.infotagger', 'script.module.xbmcswift2',
        'script.module.dateutil', 'script.module.routing', 'script.module.libarte',
        'script.module.libmediathek4', 'script.module.pysocks', 'script.module.inputstreamhelper',
        'inputstream.adaptive',
        'plugin.video.youtube', 'plugin.video.composite_for_plex', 'plugin.video.nasa',
        'plugin.video.redbull.tv', 'plugin.video.artemediathek'
    ),
    [int]$WaitSeconds = 90
)

$ErrorActionPreference = 'Stop'
$base = "http://${TvHost}:$Port/jsonrpc"
$pair = "${User}:${Pass}"
$headers = @{
    Authorization = 'Basic ' + [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes($pair))
    'Content-Type' = 'application/json'
}

function Rpc([string]$method, $params) {
    $obj = @{ jsonrpc = '2.0'; id = 1; method = $method }
    if ($null -ne $params) { $obj.params = $params }
    $body = $obj | ConvertTo-Json -Depth 8 -Compress
    Invoke-RestMethod -Uri $base -Method Post -Headers $headers -Body $body -TimeoutSec 30
}

$pong = $null
Write-Host "waiting for Kodi JSON-RPC at $base (up to $WaitSeconds s)"
$deadline = (Get-Date).AddSeconds($WaitSeconds)
do {
    try {
        $pong = Rpc 'JSONRPC.Ping' $null
        if ($pong.result -eq 'pong') { break }
    } catch { Start-Sleep -Seconds 3 }
} while ((Get-Date) -lt $deadline)

if ($null -eq $pong -or $pong.result -ne 'pong') { throw "Kodi did not answer on $base" }

$fail = 0
foreach ($a in $Addons) {
    try {
        $r = Rpc 'Addons.SetAddonEnabled' @{ addonid = $a; enabled = $true }
        if ($r.result -eq 'OK') { Write-Host "  ok   $a" }
        else { Write-Host "  FAIL $a  $($r | ConvertTo-Json -Compress -Depth 5)" -ForegroundColor Yellow; $fail++ }
    } catch {
        Write-Host "  FAIL $a  $($_.Exception.Message)" -ForegroundColor Yellow
        $fail++
    }
}

Write-Host ''
Write-Host 'state:'
$all = Rpc 'Addons.GetAddons' @{ properties = @('enabled', 'version', 'name', 'broken') }
$byId = @{}
foreach ($x in $all.result.addons) { $byId[$x.addonid] = $x }
foreach ($a in $Addons) {
    $x = $byId[$a]
    if (-not $x) { Write-Host ("  {0,-40} MISSING" -f $a); continue }
    Write-Host ("  {0,-40} v{1,-12} enabled={2,-5} broken={3}" -f $a, $x.version, $x.enabled, $x.broken)
}

Write-Host ''
Write-Host "done, $fail enable failure(s)"
if ($fail -gt 0) { exit 1 }
