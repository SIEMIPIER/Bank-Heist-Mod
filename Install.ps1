# Install.ps1 - installs Bank Heist Mod 1.0.6 into a VISE game folder (VODKA and other runners).
# Double-click Install.bat, or:  powershell -ExecutionPolicy Bypass -File Install.ps1 -GameDir "<your game folder>"
# Without -GameDir it looks for VODKA's / AmericasLauncher's runner first, then asks.
#
# It copies 10 files (listed in bhm-install.txt afterwards). It never touches the game's own files,
# VISE's files, other mods, or your progress (bin\scripts\.data\bhm.json). Old Bank Heist Mod files
# are backed up to bin\bhm-backup-<date>\ first.

[CmdletBinding()]
param([string]$GameDir)
$ErrorActionPreference = 'Stop'

$Version = '1.0.6'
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

# ---- find the VISE folder (shared with Uninstall.ps1) --------------------------------------------------------
# VISE sits next to the runner exe: a game folder runner -> <game>\bin, VODKA -> the runner folder VODKA starts
# (its launcher-config.json paths.larpExe), VIctory -> next to victory.exe. We look in the folder you give,
# its bin\, engine\ and target\release\ (VODKA built from source), one folder level deeper, and a
# launcher's sources\<runner>\target\release.
function Get-ViseBins([string]$dir) {
    $found = New-Object System.Collections.Generic.List[string]
    if (-not $dir -or -not (Test-Path -LiteralPath $dir -PathType Container)) { return ,$found }
    $tries = @($dir, (Join-Path $dir 'bin'), (Join-Path $dir 'engine'), (Join-Path $dir 'target\release'), (Join-Path $dir 'target\diag'))
    foreach ($sub in (Get-ChildItem -LiteralPath $dir -Directory -ErrorAction SilentlyContinue)) {
        $tries += $sub.FullName
        $tries += (Join-Path $sub.FullName 'bin')
        $tries += (Join-Path $sub.FullName 'target\release')
        # launchers that build runners from source keep them in sources\<runner>\target\release (VODKA)
        if ($sub.Name -eq 'sources') {
            foreach ($src in (Get-ChildItem -LiteralPath $sub.FullName -Directory -ErrorAction SilentlyContinue)) {
                $tries += (Join-Path $src.FullName 'target\release')
                $tries += (Join-Path $src.FullName 'bin')
            }
        }
    }
    foreach ($t in $tries) {
        if ((Test-Path -LiteralPath (Join-Path $t 'vise_core.dll')) -and (Test-Path -LiteralPath (Join-Path $t 'plugins') -PathType Container)) {
            $r = (Resolve-Path -LiteralPath $t).Path
            if (-not $found.Contains($r)) { $found.Add($r) }
        }
    }
    return ,$found
}
# launchers that remember where their runner is
function Get-LauncherDirs {
    $dirs = @()
    $vodka = Join-Path $env:APPDATA 'app.skuza.vodka\launcher-config.json'
    if (Test-Path -LiteralPath $vodka) {
        try {
            $exe = (Get-Content -LiteralPath $vodka -Raw | ConvertFrom-Json).paths.larpExe
            if ($exe) { $dirs += [pscustomobject]@{ Name = 'VODKA'; Dir = (Split-Path -Parent $exe) } }
        } catch { }
    }
    $al = Join-Path $env:LOCALAPPDATA 'AmericasLauncher\config.json'
    if (Test-Path -LiteralPath $al) {
        try {
            $d = (Get-Content -LiteralPath $al -Raw | ConvertFrom-Json).CustomRunnersDir
            if ($d) { $dirs += [pscustomobject]@{ Name = 'AmericasLauncher'; Dir = $d } }
        } catch { }
    }
    return $dirs
}
# "  (vodka.exe)" etc.: which runner sits in that folder, so the list is easy to pick from
function Get-RunnerName([string]$bin) {
    $skip = 'unins|setup|update|crash|install|vise'
    $exe = Get-ChildItem -LiteralPath $bin -Filter *.exe -File -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -notmatch $skip } | Select-Object -First 1
    if ($exe) { return "   ($($exe.Name))" }
    return ''
}
# -> the bin folder to use, or $null. Asks only when it has to.
function Select-ViseBin([string]$GameDir, [string]$Verb) {
    if ($GameDir) {
        $GameDir = $GameDir.Trim().Trim('"')
        $b = Get-ViseBins $GameDir
        if ($b.Count -eq 1) { return $b[0] }
        if ($b.Count -gt 1) { Write-Host "Several VISE folders inside '$GameDir':"; $pick = $b }
        else { return $null }
    } else {
        $pick = New-Object System.Collections.Generic.List[string]
        $names = @{}
        foreach ($l in (Get-LauncherDirs)) {
            foreach ($b in (Get-ViseBins $l.Dir)) { if (-not $pick.Contains($b)) { $pick.Add($b); $names[$b] = $l.Name } }
        }
        if ($pick.Count -eq 1) {
            Write-Host "Found VISE in your $($names[$pick[0]]) runner: $($pick[0])$(Get-RunnerName $pick[0])"
            $a = Read-Host "$Verb there? (Y/n)"
            if ($a -notmatch '^[nN]') { return $pick[0] }
            $pick.Clear()
        } elseif ($pick.Count -gt 1) {
            Write-Host "Found VISE in several places:"
        }
        if ($pick.Count -eq 0) {
            Write-Host "Paste the path of your game or runner folder (a game folder with bin\vise_core.dll: that folder or its bin folder;"
            Write-Host "VODKA: the folder with the runner VODKA starts, or the VODKA folder itself), then press Enter:"
            $GameDir = (Read-Host "Folder").Trim().Trim('"')
            return (Select-ViseBin $GameDir $Verb)
        }
    }
    for ($i = 0; $i -lt $pick.Count; $i++) { Write-Host ("  {0}. {1}{2}" -f ($i + 1), $pick[$i], (Get-RunnerName $pick[$i])) }
    $n = Read-Host "Number"
    $k = 0
    if ([int]::TryParse($n, [ref]$k) -and $k -ge 1 -and $k -le $pick.Count) { return $pick[$k - 1] }
    return $null
}
# ---------------------------------------------------------------------------------------------------------------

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

$Bin = Select-ViseBin $GameDir 'Install'
if (-not $Bin) { Fail "no VISE found there (looked for vise_core.dll + a plugins folder next to the runner). Install VISE first (VODKA: Mods -> VISE)." }

# VISE version + the parts the mod needs
$bundle = Join-Path $Bin 'vise-bundle.json'
if (Test-Path -LiteralPath $bundle) {
    try { $vv = (Get-Content -LiteralPath $bundle -Raw | ConvertFrom-Json).version } catch { $vv = $null }
    Write-Host "VISE $vv found."
    $new = $false
    if ($vv -match '^v?(\d+)\.(\d+)') { $new = ([int]$Matches[1] -gt 0) -or ([int]$Matches[2] -ge 9) }
    if ($vv -and -not $new) {
        Fail "this folder has VISE $vv. Bank Heist Mod $Version needs VISE 0.9 or newer: update VISE first (VODKA: Mods -> VISE)."
    }
} else {
    Write-Host "Warning: could not read the VISE version (no vise-bundle.json)." -ForegroundColor Yellow
}
if (-not (Test-Path -LiteralPath (Join-Path $Bin 'scripts\lib\ui_kit.luau'))) { Fail "VISE's UI kit (bin\scripts\lib\ui_kit.luau) is missing. Reinstall VISE." }
if (-not (Test-Path -LiteralPath (Join-Path $Bin 'scripts\lib\prompt_helpers.luau'))) { Fail "VISE's prompt helpers (bin\scripts\lib\prompt_helpers.luau) are missing. Update VISE to 0.9 or newer." }
if (-not (Test-Path -LiteralPath (Join-Path $Bin 'plugins\vise-luau.asi'))) { Fail "VISE's Luau runtime (bin\plugins\vise-luau.asi) is missing. Reinstall VISE." }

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
    Write-Host "   + $f"
}

$manifest = @("Bank Heist Mod $Version installed $(Get-Date -Format s)") + $Files
Set-Content -LiteralPath (Join-Path $Bin 'bhm-install.txt') -Value $manifest -Encoding ASCII

Write-Host ""
Write-Host "Done. Start the game through your launcher as usual." -ForegroundColor Green
Write-Host "VODKA: VISE must be on in Mods -> VISE (the 'Native mods' switch is a different loader and does not run this mod)."
Write-Host "In vise.log you should see 'Bank Heist Mod v$Version loaded' and 'bhm-alarm-guard: vault alarm hook active'."
exit 0
