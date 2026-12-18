# Install.ps1 - installs Bank Heist Mod 1.0.0 into a VISE 0.7.1 game folder.
# Double-click Install.bat, or:  powershell -ExecutionPolicy Bypass -File Install.ps1 -GameDir "<your game folder>"
#
# It copies 10 files (listed in bhm-install.txt afterwards). It never touches the game's own files,
# VISE's files, other mods, or your progress (bin\scripts\.data\bhm.json). Old Bank Heist Mod files
# are backed up to bin\bhm-backup-<date>\ first.

[CmdletBinding()]
param([string]$GameDir)
$ErrorActionPreference = 'Stop'

$Version = '1.0.0'
$Here = $PSScriptRoot
$Files = @(
    'scripts\bhm.luau',
    'scripts\bhm_sounds\drill_run.wav',
    'scripts\bhm_sounds\drill_strain.wav',
    'scripts\bhm_sounds\drill_jam.wav',
    'scripts\bhm_sounds\drill_start.wav',
    'scripts\bhm_images\ring_fill.png',
    'scripts\bhm_images\ring_zone.png',
    'scripts\bhm_images\drill.png',
    'scripts\bhm_images\badges.png',
    'plugins\bhm-alarm-guard.asi'
)

function Fail([string]$msg) {
    Write-Host ""
    Write-Host "NOT INSTALLED: $msg" -ForegroundColor Red
    exit 1
}

Write-Host "Bank Heist Mod $Version - installer" -ForegroundColor Cyan
Write-Host ""

foreach ($f in $Files) {
    if (-not (Test-Path (Join-Path $Here "bin\$f"))) { Fail "the download is incomplete: bin\$f is missing. Unzip the whole folder first." }
}

if (-not $GameDir) {
    Write-Host "Paste the path of your game folder (the one that contains the 'bin' folder with vise_core.dll),"
    Write-Host "or the bin folder itself, then press Enter:"
    $GameDir = Read-Host "Game folder"
}
$GameDir = $GameDir.Trim().Trim('"')
if (-not $GameDir -or -not (Test-Path -LiteralPath $GameDir -PathType Container)) { Fail "folder not found: '$GameDir'" }

# find the VISE bin folder
$Bin = $null
foreach ($c in @((Join-Path $GameDir 'bin'), $GameDir)) {
    if (Test-Path -LiteralPath (Join-Path $c 'vise_core.dll')) { $Bin = (Resolve-Path -LiteralPath $c).Path; break }
}
if (-not $Bin) { Fail "no VISE found in '$GameDir' (looked for bin\vise_core.dll). Install VISE 0.7.1 first." }

# VISE version + the parts the mod needs
$bundle = Join-Path $Bin 'vise-bundle.json'
if (Test-Path -LiteralPath $bundle) {
    try { $vv = (Get-Content -LiteralPath $bundle -Raw | ConvertFrom-Json).version } catch { $vv = $null }
    if ($vv -and $vv -like '0.8.*') {
        Write-Host "Warning: this folder has VISE $vv. On VISE 0.8 the mod cannot place the drill (Yasmani's counter, the vault door). Use VISE 0.7.1." -ForegroundColor Yellow
    } elseif ($vv -and $vv -notlike '0.7.*') {
        Write-Host "Warning: this mod is made for VISE 0.7.1, this folder has VISE $vv." -ForegroundColor Yellow
    }
} else {
    Write-Host "Warning: could not read the VISE version (no vise-bundle.json)." -ForegroundColor Yellow
}
if (-not (Test-Path -LiteralPath (Join-Path $Bin 'scripts\lib\ui_kit.luau'))) { Fail "VISE's UI kit (bin\scripts\lib\ui_kit.luau) is missing. Reinstall VISE 0.7.1." }
if (-not (Test-Path -LiteralPath (Join-Path $Bin 'plugins\vise-luau.asi'))) { Fail "VISE's Luau runtime (bin\plugins\vise-luau.asi) is missing. Reinstall VISE 0.7.1." }

# the game holds VISE's files open while it runs: then the plugin cannot be replaced
function Test-InUse([string]$p) {
    if (-not (Test-Path -LiteralPath $p)) { return $false }
    try { $fs = [IO.File]::Open($p, 'Open', 'ReadWrite', 'None'); $fs.Close(); return $false } catch { return $true }
}
if ((Test-InUse (Join-Path $Bin 'vise_core.dll')) -or (Test-InUse (Join-Path $Bin 'plugins\bhm-alarm-guard.asi'))) {
    Fail "the game is running (its files are in use). Close it and run the installer again."
}

Write-Host "Installing into $Bin"

# back up old mod files
$old = $Files | Where-Object { Test-Path -LiteralPath (Join-Path $Bin $_) }
if ($old) {
    $bk = Join-Path $Bin ("bhm-backup-" + (Get-Date -Format 'yyyy-MM-dd_HHmmss'))
    foreach ($f in $old) {
        $d = Join-Path $bk $f
        New-Item -ItemType Directory -Force -Path (Split-Path $d) | Out-Null
        Copy-Item -LiteralPath (Join-Path $Bin $f) -Destination $d -Force
    }
    Write-Host "   old files backed up to $bk"
}

foreach ($f in $Files) {
    $d = Join-Path $Bin $f
    New-Item -ItemType Directory -Force -Path (Split-Path $d) | Out-Null
    Copy-Item -LiteralPath (Join-Path $Here "bin\$f") -Destination $d -Force
    Unblock-File -LiteralPath $d -ErrorAction SilentlyContinue   # files from a downloaded zip are marked "blocked"
    Write-Host "   + bin\$f"
}

$manifest = @("Bank Heist Mod $Version installed $(Get-Date -Format s)") + $Files
Set-Content -LiteralPath (Join-Path $Bin 'bhm-install.txt') -Value $manifest -Encoding ASCII

Write-Host ""
Write-Host "Done. Start the game through your launcher as usual." -ForegroundColor Green
Write-Host "In vise.log you should see 'Bank Heist Mod v$Version loaded' and 'bhm-alarm-guard: vault alarm hook active'."
exit 0
