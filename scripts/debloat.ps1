# Windows version of debloat.sh: disable (or re-enable) the packages in a list over adb.
#
#   .\scripts\debloat.ps1 -List config\debloat.txt
#   .\scripts\debloat.ps1 -List config\debloat.txt -DryRun
#   .\scripts\debloat.ps1 -List config\debloat.txt -Restore
param(
    [Parameter(Mandatory = $true)][string]$List,
    [switch]$DryRun,
    [switch]$Restore,
    [string]$Adb = 'adb'
)

$ErrorActionPreference = 'Stop'
if (-not (Test-Path -LiteralPath $List)) { throw "no such list: $List" }

$pkgs = Get-Content -LiteralPath $List |
    ForEach-Object { ($_ -replace '^\uFEFF', '').Trim() } |
    Where-Object { $_ -and -not $_.StartsWith('#') } |
    ForEach-Object { ($_ -split '\s+#')[0].Trim() }

$bad = $pkgs | Where-Object { $_ -notmatch '^[A-Za-z_][A-Za-z0-9_]*(\.[A-Za-z0-9_]+)+$' }
if ($bad) {
    Write-Host 'refusing to run: these lines are not package names:' -ForegroundColor Red
    $bad | ForEach-Object { Write-Host "  $_" }
    exit 2
}
if (-not $pkgs) { throw "list is empty: $List" }

$mode = if ($Restore) { 'enable' } else { 'disable-user' }
Write-Host "mode: $mode   list: $List   packages: $($pkgs.Count)"

if ($DryRun) {
    $pkgs | ForEach-Object { Write-Host "would $mode $_" }
    exit 0
}

$fail = 0
foreach ($p in $pkgs) {
    $out = & $Adb shell pm $mode --user 0 $p 2>&1 | Out-String
    if ($out -match 'new state|enabled|disabled') {
        Write-Host "  ok   $p"
    } else {
        Write-Host "  FAIL $p  $($out.Trim())" -ForegroundColor Yellow
        $fail++
    }
}

Write-Host "done, $fail failure(s)"
if ($fail -gt 0) { exit 1 }
