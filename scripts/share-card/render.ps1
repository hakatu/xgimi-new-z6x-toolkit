param(
    [string]$Out = (Join-Path (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path "screenshots\performance-after-cleaning.png")
)

$browsers = @(
    "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
    "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
    "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe",
    "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
)
$browser = $browsers | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $browser) { throw "Chrome or Edge not found. Point a Chromium browser at scripts/share-card/card.html (1920x1080) manually." }

$html = (Resolve-Path (Join-Path $PSScriptRoot "card.html")).Path
$uri = ([Uri]$html).AbsoluteUri
$profile = Join-Path $env:TEMP "xgimi-share-card-browser"

& $browser --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=1 `
    --window-size=1920,1080 --user-data-dir="$profile" --screenshot="$Out" $uri 2>$null | Out-Null

if (-not (Test-Path $Out)) { throw "Render failed: $Out was not written." }
"saved $Out"
