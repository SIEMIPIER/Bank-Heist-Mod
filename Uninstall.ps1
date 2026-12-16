# Uninstall.ps1 - removes Bank Heist Mod from a VISE game folder.
# Double-click Uninstall.bat, or:  powershell -ExecutionPolicy Bypass -File Uninstall.ps1 -GameDir "<your game folder>"
# Removes only the mod's own files. Your progress (bin\scripts\.data\bhm.json) stays unless you say so.

[CmdletBinding()]
param([string]$GameDir)
$ErrorActionPreference = 'Stop'

$Files = @(
    'scripts\bhm.luau',
    'scripts\bhm_sounds\drill_run.wav',
    'scripts\bhm_sounds\drill_strain.wav',
    'scripts\bhm_sounds\drill_jam.wav',
    'plugins\bhm-alarm-guard.asi',
    'bhm-install.txt'
)

function Fail([string]$msg) { Write-Host ""; Write-Host "NOT REMOVED: $msg" -ForegroundColor Red; exit 1 }

if (-not $GameDir) {
    Write-Host "Paste the path of your game folder (or its bin folder), then press Enter:"
    $GameDir = Read-Host "Game folder"
}
$GameDir = $GameDir.Trim().Trim('"')
$Bin = $null
foreach ($c in @((Join-Path $GameDir 'bin'), $GameDir)) {
    if ($GameDir -and (Test-Path -LiteralPath (Join-Path $c 'vise_core.dll'))) { $Bin = (Resolve-Path -LiteralPath $c).Path; break }
}
if (-not $Bin) { Fail "no VISE game folder at '$GameDir'." }

function Test-InUse([string]$p) {
    if (-not (Test-Path -LiteralPath $p)) { return $false }
    try { $fs = [IO.File]::Open($p, 'Open', 'ReadWrite', 'None'); $fs.Close(); return $false } catch { return $true }
}
if ((Test-InUse (Join-Path $Bin 'vise_core.dll')) -or (Test-InUse (Join-Path $Bin 'plugins\bhm-alarm-guard.asi'))) {
    Fail "the game is running (its files are in use). Close it first."
}

foreach ($f in $Files) {
    $p = Join-Path $Bin $f
    if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -Force; Write-Host "   - bin\$f" }
}
$snd = Join-Path $Bin 'scripts\bhm_sounds'
if ((Test-Path -LiteralPath $snd) -and -not (Get-ChildItem -LiteralPath $snd -Force)) { Remove-Item -LiteralPath $snd -Force }

$data = Join-Path $Bin 'scripts\.data\bhm.json'
if (Test-Path -LiteralPath $data) {
    $a = Read-Host "Also delete your Bank Heist Mod progress (kit, charges, robbed banks)? (y/N)"
    if ($a -match '^[yY]') { Remove-Item -LiteralPath $data -Force; Write-Host "   - bin\scripts\.data\bhm.json" }
}

Write-Host ""
Write-Host "Bank Heist Mod removed." -ForegroundColor Green
Write-Host "Note: Yasmani's text stays in Lucia's phone - the game keeps it in your save."
Write-Host "Backups from earlier installs (bin\bhm-backup-*) were left in place; delete them if you like."
exit 0
