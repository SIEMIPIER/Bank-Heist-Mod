# Uninstall.ps1 - removes Bank Heist Mod from a VISE game folder.
# Double-click Uninstall.bat, or:  powershell -ExecutionPolicy Bypass -File Uninstall.ps1 -GameDir "<your game folder>"
# Removes only the mod's own files. Your progress (bin\scripts\.data\bhm.json) stays unless you say so.

[CmdletBinding()]
param([string]$GameDir)
$ErrorActionPreference = 'Stop'

$Files = @(
    'scripts\bhm.luau',
    'scripts\lib\bhm_words.luau',
    'scripts\lib\bhm_heist.luau',
    'scripts\lib\bhm_badge_art.luau',
    'scripts\bhm_sounds\drill_run.wav',
    'scripts\bhm_sounds\drill_strain.wav',
    'scripts\bhm_sounds\drill_jam.wav',
    'scripts\bhm_sounds\drill_start.wav',
    'scripts\bhm_sounds\real_drill_run.wav',
    'scripts\bhm_sounds\real_drill_strain.wav',
    'scripts\bhm_sounds\real_drill_jam.wav',
    'scripts\bhm_sounds\real_drill_start.wav',
    'scripts\bhm_images\ring_fill.png',
    'scripts\bhm_images\ring_zone.png',
    'scripts\bhm_images\drill.png',
    'scripts\bhm_images\badges.png',
    'plugins\bhm-alarm-guard.asi',
    'plugins\bhm-heist.asi',
    'scripts\bhm_sounds\vault_song.wav', 'scripts\bhm_sounds\vault_song.opus',   # the installer's copy of your music; your own file stays
    'mods\stream\addon\bhm_card_security.zdr', 'mods\stream\addon\bhm_card_security.ztyp',
    'mods\stream\addon\bhm_card_blank.zdr', 'mods\stream\addon\bhm_card_blank.ztyp',
    'mods\stream\addon\bhm_card_server.zdr', 'mods\stream\addon\bhm_card_server.ztyp',
    'bhm-install.txt'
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

function Fail([string]$msg) { Write-Host ""; Write-Host "NOT REMOVED: $msg" -ForegroundColor Red; exit 1 }

$Bin = Select-ViseBin $GameDir 'Remove it'
if (-not $Bin) { Fail "no VISE game folder found." }

function Test-InUse([string]$p) {
    if (-not (Test-Path -LiteralPath $p)) { return $false }
    try { $fs = [IO.File]::Open($p, 'Open', 'ReadWrite', 'None'); $fs.Close(); return $false } catch { return $true }
}
if ((Test-InUse (Join-Path $Bin 'vise_core.dll')) -or (Test-InUse (Join-Path $Bin 'plugins\bhm-alarm-guard.asi')) -or (Test-InUse (Join-Path $Bin 'plugins\bhm-heist.asi'))) {
    Fail "the game is running (its files are in use). Close it first."
}

foreach ($f in $Files) {
    $p = Join-Path $Bin $f
    if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -Force; Write-Host "   - $f" }
}
foreach ($dir in 'scripts\bhm_sounds', 'scripts\bhm_images') {
    $p = Join-Path $Bin $dir
    if ((Test-Path -LiteralPath $p) -and -not (Get-ChildItem -LiteralPath $p -Force)) { Remove-Item -LiteralPath $p -Force }
}

$data = Join-Path $Bin 'scripts\.data\bhm.json'
if (Test-Path -LiteralPath $data) {
    $a = Read-Host "Also delete your Bank Heist Mod progress (kit, charges, robbed banks)? (y/N)"
    if ($a -match '^[yY]') { Remove-Item -LiteralPath $data -Force; Write-Host "   - bin\scripts\.data\bhm.json" }
}

Write-Host ""
Write-Host "Bank Heist Mod removed." -ForegroundColor Green
Write-Host "Note: if an older version put Yasmani's text into Lucia's phone, it stays there - the game keeps it in your save."
Write-Host "Backups from earlier installs (bin\bhm-backup-*) were left in place; delete them if you like."
exit 0
