# Install.ps1 - installs Bank Heist Mod 1.1.5 into a VISE game folder (VODKA and other runners).
# Double-click Install.bat, or:  powershell -ExecutionPolicy Bypass -File Install.ps1 -GameDir "<your game folder>"
# Without -GameDir it looks for VODKA's / AmericasLauncher's runner first, then asks.
#
# It copies 17 files (listed in bhm-install.txt afterwards). It never touches the game's own files,
# VISE's files, other mods, or your progress (bin\scripts\.data\bhm.json). Old Bank Heist Mod files
# are backed up to bin\bhm-backup-<date>\ first.
#
# The bank's key cards are built on your PC: our own card design (tools\cards\bhm-cards.bin) is put together with two
# files that are read out of your own game. It finds the game by itself or asks for its folder (-GameFiles gives it
# directly). No cards built? The mod uses key cards of the game instead. -CardsOnly does only this step.
#
# Music in the big vault: the mod brings none. The installer asks for a music file of your own (-Music gives it directly,
# -NoMusic skips the question), makes a copy that VISE can play and puts it in place. Your file is not changed.

[CmdletBinding()]
param([string]$GameDir, [string]$GameFiles, [switch]$CardsOnly, [string]$Music, [switch]$NoMusic)
$ErrorActionPreference = 'Stop'

$Version = '1.1.5'
$Here = $PSScriptRoot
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
    'plugins\bhm-heist.asi'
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

# ---- the key cards --------------------------------------------------------------------------------------------
$CardNames = 'bhm_card_security', 'bhm_card_blank', 'bhm_card_server'
$CardSources = @(
    'levels/americas/props/electronics/am_electronics.rpf/prop_am_camera_action_01a.zdr',
    'levels/americas/props/electronics/am_electronics_metadata.rpf/am_electronics.ztyp'
)
function Get-Sha([byte[]]$bytes) {
    $h = [Security.Cryptography.SHA256]::Create()
    try { return [BitConverter]::ToString($h.ComputeHash($bytes)).Replace('-', '').ToLower() } finally { $h.Dispose() }
}
# the folder with levels.rpf: the one given, the one above it or one of its folders; '' when there is none
function Find-GameFiles([string]$dir) {
    if (-not $dir) { return '' }
    $dir = $dir.Trim().Trim('"').Trim()
    if (-not $dir) { return '' }
    try {
        if (Test-Path -LiteralPath $dir -PathType Leaf) { $dir = Split-Path -Parent $dir }
        if (-not (Test-Path -LiteralPath $dir -PathType Container)) { return '' }
        $tries = @($dir)
        $up = Split-Path -Parent $dir
        if ($up) { $tries += $up }
        $tries += @(Get-ChildItem -LiteralPath $dir -Directory -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName })
        foreach ($t in $tries) { if (Test-Path -LiteralPath (Join-Path $t 'levels.rpf') -PathType Leaf) { return $t } }
    } catch { }
    return ''
}
# places that know where the game is: next to the runner, its game-dir.txt, the launchers' settings
function Find-GameFilesAuto([string]$bin) {
    $places = @($bin, (Split-Path -Parent $bin))
    foreach ($d in $places) {
        $t = Join-Path $d 'game-dir.txt'
        if (Test-Path -LiteralPath $t) { $places += @(Get-Content -LiteralPath $t -Encoding UTF8 | Where-Object { $_.Trim() }) }
    }
    foreach ($cfg in (Join-Path $env:APPDATA 'app.skuza.vodka\launcher-config.json'), (Join-Path $env:LOCALAPPDATA 'AmericasLauncher\config.json')) {
        if (-not (Test-Path -LiteralPath $cfg)) { continue }
        foreach ($m in [regex]::Matches((Get-Content -LiteralPath $cfg -Raw), '"([A-Za-z]:(?:\\\\|/)[^"]+)"')) {
            $places += $m.Groups[1].Value.Replace('\\', '\')
        }
    }
    foreach ($d in $places) {
        $g = Find-GameFiles $d
        if ($g) { return $g }
    }
    return ''
}
# reads one file out of the game's archive -> its bytes, or $null
function Read-GameFile([string]$tool, [string]$game, [string]$inside) {
    $ErrorActionPreference = 'Continue'                          # the tool writes notes to the error stream
    $tmp = Join-Path ([IO.Path]::GetTempPath()) ('bhm-' + [Guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Force -Path $tmp | Out-Null
    try {
        $script:ToolSays = (& $tool extract ((Join-Path $game 'levels.rpf') + '/' + $inside) -o $tmp 2>&1 | Out-String).Trim()
        $f = @(Get-ChildItem -LiteralPath $tmp -Recurse -File)   # one file; its name can be a number, so any name is fine
        if ($f.Count -ne 1) { return $null }
        return ,[IO.File]::ReadAllBytes($f[0].FullName)
    } catch {
        $script:ToolSays = "$_"
        return $null
    } finally {
        Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
}
# puts the cards together: every step copies a piece of the game's file or adds a piece of our own
function Build-Cards([string]$recipe, $sources, [string]$outDir) {
    $r = New-Object IO.BinaryReader (New-Object IO.MemoryStream (,[IO.File]::ReadAllBytes($recipe)))
    if ([Text.Encoding]::ASCII.GetString($r.ReadBytes(5)) -ne 'BHMC1') { throw 'bhm-cards.bin is damaged' }
    [void]$r.ReadByte()
    foreach ($src in $sources) {
        $len = $r.ReadUInt32()
        $sha = [BitConverter]::ToString($r.ReadBytes(32)).Replace('-', '').ToLower()
        if ($src.Length -ne $len -or (Get-Sha $src) -ne $sha) { throw 'the two files in your game are not the ones the cards were made for' }
    }
    $done = @{}
    $count = $r.ReadUInt32()
    for ($i = 0; $i -lt $count; $i++) {
        $name = [Text.Encoding]::ASCII.GetString($r.ReadBytes($r.ReadByte()))
        $sha = [BitConverter]::ToString($r.ReadBytes(32)).Replace('-', '').ToLower()
        $src = [byte[]]$sources[$r.ReadUInt32()]
        $out = New-Object byte[] ($r.ReadUInt32())
        $steps = $r.ReadUInt32()
        $at = 0
        for ($k = 0; $k -lt $steps; $k++) {
            $from = $r.ReadInt32()
            $n = [int]$r.ReadUInt32()
            if ($from -ge 0) { [Array]::Copy($src, $from, $out, $at, $n) } else { [Array]::Copy($r.ReadBytes($n), 0, $out, $at, $n) }
            $at += $n
        }
        if ((Get-Sha $out) -ne $sha) { throw "$name did not come out right" }
        $done[$name] = $out
    }
    New-Item -ItemType Directory -Force -Path $outDir | Out-Null
    foreach ($name in $done.Keys) { [IO.File]::WriteAllBytes((Join-Path $outDir $name), $done[$name]) }  # only when all are right
    return $done.Count
}
# never stops the install: without cards the mod uses key cards of the game. Returns $true when they are in place.
function Install-Cards([string]$bin, [string]$given) {
    $dir = Join-Path $Here 'tools\cards'
    $tool = Join-Path $dir 'vicerpf.exe'
    $recipe = Join-Path $dir 'bhm-cards.bin'
    if (-not (Test-Path -LiteralPath $recipe) -or -not (Test-Path -LiteralPath $tool)) { return $false }
    Unblock-File -LiteralPath $tool -ErrorAction SilentlyContinue
    Write-Host ""
    Write-Host "Building the bank's key cards from your game..."
    $game = ''
    if ($given) { $game = Find-GameFiles $given } else { $game = Find-GameFilesAuto $bin }
    if ($given -and -not $game) { Write-Host "No game files found in '$given'." -ForegroundColor Yellow }
    while ($true) {
        while (-not $game) {
            Write-Host ""
            Write-Host "Where is your game? Paste the folder that has these files in it, then press Enter:"
            Write-Host "     levels.rpf    common.rpf    game_scarlett_master.exe"
            Write-Host "Just press Enter to go on without our cards (the mod then uses key cards of the game)."
            $a = Read-Host "Game folder"
            if (-not $a -or -not $a.Trim()) { Write-Host "   key cards skipped"; return $false }
            $game = Find-GameFiles $a
            if (-not $game) { Write-Host "No game files found in this folder. Please choose again." -ForegroundColor Yellow }
        }
        Write-Host "   game files: $game"
        $why = ''
        try {
            $src = @()
            foreach ($s in $CardSources) {
                $b = Read-GameFile $tool $game $s
                if (-not $b) { throw "could not read the game's archive ($script:ToolSays)" }
                $src += , $b
            }
            $n = Build-Cards $recipe $src (Join-Path $bin 'mods\stream\addon')
            Write-Host "   + 3 key cards ($n files in mods\stream\addon)"
            return $true
        } catch { $why = "$($_.Exception.Message)" }
        Write-Host "The cards could not be built from this folder: $why" -ForegroundColor Yellow
        $game = ''
    }
}
# ---------------------------------------------------------------------------------------------------------------

# ---- the music in the big vault -------------------------------------------------------------------------------
$SongNames = 'vault_song.wav', 'vault_song.opus'
$SongMax = 32MB                                                  # VISE plays sound files up to this size
# '' = VISE can play it; otherwise what is wrong with it
function Test-Song([string]$file) {
    $len = (Get-Item -LiteralPath $file).Length
    if ($len -lt 100) { return 'the file is empty' }
    if ($len -gt $SongMax) { return 'it is larger than 32 MB' }
    $fs = [IO.File]::OpenRead($file)
    try {
        $b = New-Object byte[] ([Math]::Min($len, 4096))
        [void]$fs.Read($b, 0, $b.Length)
    } finally { $fs.Dispose() }
    $txt = [Text.Encoding]::ASCII
    if ($txt.GetString($b, 0, 4) -eq 'OggS') {
        if ($txt.GetString($b).Contains('OpusHead')) { return '' }
        return 'it is an Ogg file, but not Opus'
    }
    if ($txt.GetString($b, 0, 4) -ne 'RIFF' -or $txt.GetString($b, 8, 4) -ne 'WAVE') { return 'it is not a WAV file' }
    $at = 12
    while ($at + 24 -le $b.Length) {
        $n = [BitConverter]::ToUInt32($b, $at + 4)
        if ($txt.GetString($b, $at, 4) -eq 'fmt ') {
            $tag = [BitConverter]::ToUInt16($b, $at + 8)
            $ch = [BitConverter]::ToUInt16($b, $at + 10)
            $bits = [BitConverter]::ToUInt16($b, $at + 22)
            if ($tag -eq 1 -and ($bits -eq 8 -or $bits -eq 16) -and ($ch -eq 1 -or $ch -eq 2)) { return '' }
            return "its WAV format is a different one (type $tag, $bits bit, $ch channels)"
        }
        $at += 8 + $n + ($n % 2)
    }
    return 'its WAV format could not be read'
}
# Windows' own converter: mp3, m4a, wma, flac, other wav -> mono 16-bit wav (the song comes from one place in the vault)
function Convert-Song([string]$from, [string]$toDir, [string]$toName, [int]$rate) {
    Add-Type -AssemblyName System.Runtime.WindowsRuntime
    [void][Windows.Storage.StorageFile, Windows.Storage, ContentType = WindowsRuntime]
    [void][Windows.Storage.StorageFolder, Windows.Storage, ContentType = WindowsRuntime]
    [void][Windows.Media.Transcoding.MediaTranscoder, Windows.Media, ContentType = WindowsRuntime]
    [void][Windows.Media.Transcoding.PrepareTranscodeResult, Windows.Media, ContentType = WindowsRuntime]
    [void][Windows.Media.MediaProperties.MediaEncodingProfile, Windows.Media, ContentType = WindowsRuntime]
    [void][Windows.Media.MediaProperties.AudioEncodingProperties, Windows.Media, ContentType = WindowsRuntime]
    $asTask = [System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 }
    $forResult = @($asTask | Where-Object { $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' })[0]
    $forProgress = @($asTask | Where-Object { $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncActionWithProgress`1' })[0]
    function Wait-For($op, [Type]$type) {
        $t = $forResult.MakeGenericMethod($type).Invoke($null, @($op))
        [void]$t.Wait(-1)
        return $t.Result
    }
    $src = Wait-For ([Windows.Storage.StorageFile]::GetFileFromPathAsync($from)) ([Windows.Storage.StorageFile])
    $dir = Wait-For ([Windows.Storage.StorageFolder]::GetFolderFromPathAsync($toDir)) ([Windows.Storage.StorageFolder])
    $dst = Wait-For ($dir.CreateFileAsync($toName, [Windows.Storage.CreationCollisionOption]::ReplaceExisting)) ([Windows.Storage.StorageFile])
    $kind = [Windows.Media.MediaProperties.MediaEncodingProfile]::CreateWav([Windows.Media.MediaProperties.AudioEncodingQuality]::High)
    $kind.Audio = [Windows.Media.MediaProperties.AudioEncodingProperties]::CreatePcm($rate, 1, 16)
    $ready = Wait-For ((New-Object Windows.Media.Transcoding.MediaTranscoder).PrepareFileTranscodeAsync($src, $dst, $kind)) ([Windows.Media.Transcoding.PrepareTranscodeResult])
    if (-not $ready.CanTranscode) { throw "Windows cannot read this file ($($ready.FailureReason))" }
    $t = $forProgress.MakeGenericMethod([double]).Invoke($null, @($ready.TranscodeAsync()))
    [void]$t.Wait(-1)
}
# a window to pick the file; '' when it was closed or cannot be shown
function Select-SongFile {
    try {
        Add-Type -AssemblyName System.Windows.Forms
        $w = New-Object System.Windows.Forms.OpenFileDialog
        $w.Title = 'Bank Heist Mod: music for the big vault'
        $w.Filter = 'Music (*.wav;*.mp3;*.opus;*.m4a;*.aac;*.flac;*.wma)|*.wav;*.mp3;*.opus;*.m4a;*.aac;*.flac;*.wma|All files (*.*)|*.*'
        $top = New-Object System.Windows.Forms.Form -Property @{ TopMost = $true }
        $ok = $w.ShowDialog($top) -eq [System.Windows.Forms.DialogResult]::OK
        $top.Dispose()
        if ($ok) { return $w.FileName }
    } catch { }
    return ''
}
# puts one file in place -> its name in bhm_sounds, or '' with a reason on the screen. The old song goes only when the new one is good.
function Set-Song([string]$bin, [string]$file) {
    $file = $file.Trim().Trim('"').Trim("'").Trim()
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) { Write-Host "This file does not exist: $file" -ForegroundColor Yellow; return '' }
    $file = (Resolve-Path -LiteralPath $file).ProviderPath
    $dir = Join-Path $bin 'scripts\bhm_sounds'
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    $new = Join-Path $dir 'vault_song_new.wav'
    try {
        $why = Test-Song $file
        $name = 'vault_song.wav'
        if ($why -eq '') {
            Copy-Item -LiteralPath $file -Destination $new -Force
            $fs = [IO.File]::OpenRead($file)
            try { $b = New-Object byte[] 4; [void]$fs.Read($b, 0, 4) } finally { $fs.Dispose() }
            if ([Text.Encoding]::ASCII.GetString($b) -eq 'OggS') { $name = 'vault_song.opus' }
        } else {
            Write-Host "   converting the file for VISE, this takes a few seconds..."
            foreach ($rate in 44100, 22050) {                    # a very long song gets a smaller file
                Convert-Song $file $dir 'vault_song_new.wav' $rate
                $why = Test-Song $new
                if ($why -eq '') { break }
            }
            if ($why -ne '') { throw "the converted file cannot be used: $why" }
        }
        foreach ($s in $SongNames) { $o = Join-Path $dir $s; if (Test-Path -LiteralPath $o) { Remove-Item -LiteralPath $o -Force } }
        Move-Item -LiteralPath $new -Destination (Join-Path $dir $name) -Force
        Unblock-File -LiteralPath (Join-Path $dir $name) -ErrorAction SilentlyContinue
        return $name
    } catch {
        $e = $_.Exception
        while ($e.InnerException) { $e = $e.InnerException }
        Write-Host "This file did not work: $($e.Message)" -ForegroundColor Yellow
        Write-Host "A normal .mp3 or .wav file is the safest choice."
        Remove-Item -LiteralPath $new -Force -ErrorAction SilentlyContinue
        return ''
    }
}
# asks for the music -> the song's file name, or '' for no music. Never stops the install.
function Install-Song([string]$bin, [string]$given, [bool]$skip) {
    $have = ''
    foreach ($s in $SongNames) { if (Test-Path -LiteralPath (Join-Path $bin "scripts\bhm_sounds\$s")) { $have = $s } }
    if ($skip) { return $have }
    if ($given) {
        $r = Set-Song $bin $given
        if ($r) { return $r }
        return $have
    }
    Write-Host ""
    Write-Host "Music in the big vault" -ForegroundColor Cyan
    Write-Host "When you walk into the vault of the Sinfrontera bank, a song of your own can play. The mod brings no music."
    if ($have) {
        $a = Read-Host "There is a song from last time. Keep it? (Y = keep, n = no music, c = choose another one)"
        if ($a -match '^[nN]') {
            foreach ($s in $SongNames) { Remove-Item -LiteralPath (Join-Path $bin "scripts\bhm_sounds\$s") -Force -ErrorAction SilentlyContinue }
            Write-Host "   the song was removed"
            return ''
        }
        if ($a -notmatch '^[cC]') { return $have }
    } else {
        $a = Read-Host "Add a song? (y/N)"
        if ($a -notmatch '^[yYjJ]') { return '' }
    }
    while ($true) {
        Write-Host ""
        Write-Host "Press Enter and a file window opens where you pick your song. Or paste the path of the file here. Type n for no music."
        $a = Read-Host "Music file (.mp3, .wav, .opus, .m4a, .flac, .wma)"
        if ($a -match '^\s*[nN]\s*$') { return $have }
        if (-not $a -or -not $a.Trim()) { $a = Select-SongFile }
        if (-not $a) { Write-Host "No file chosen." -ForegroundColor Yellow; continue }
        $r = Set-Song $bin $a
        if ($r) { Write-Host "   + scripts\bhm_sounds\$r"; return $r }
    }
}
# the switch in VISE's menu starts on with a song and off without one
function Set-SongSwitch([string]$bin, [bool]$on) {
    $f = Join-Path $bin 'scripts\bhm.luau'
    $u = New-Object Text.UTF8Encoding $false
    $t = [IO.File]::ReadAllText($f, $u)
    $re = New-Object Text.RegularExpressions.Regex '(?m)^(\s*vault_music = )(true|false)(,)'
    if ($re.IsMatch($t)) {
        $v = 'false'
        if ($on) { $v = 'true' }
        [IO.File]::WriteAllText($f, $re.Replace($t, ('${1}' + $v + '${3}'), 1), $u)
    }
}
# ---------------------------------------------------------------------------------------------------------------

function Fail([string]$msg) {
    Write-Host ""
    Write-Host "NOT INSTALLED: $msg" -ForegroundColor Red
    exit 1
}

Write-Host "Bank Heist Mod $Version - installer" -ForegroundColor Cyan
Write-Host ""

if (-not $CardsOnly) { foreach ($f in $Files) {
    if (-not (Test-Path (Join-Path $Here "bin\$f"))) { Fail "the download is incomplete: bin\$f is missing. Unzip the whole folder first." }
} }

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
if ((Test-InUse (Join-Path $Bin 'vise_core.dll')) -or (Test-InUse (Join-Path $Bin 'plugins\bhm-alarm-guard.asi')) -or (Test-InUse (Join-Path $Bin 'plugins\bhm-heist.asi'))) {
    Fail "the game is running (its files are in use). Close it and run the installer again."
}

if ($CardsOnly) {
    if (Install-Cards $Bin $GameFiles) { Write-Host "Done. Start the game again to see the cards." -ForegroundColor Green; exit 0 }
    exit 1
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

$cards = @()
if (Install-Cards $Bin $GameFiles) { foreach ($c in $CardNames) { $cards += "mods\stream\addon\$c.zdr", "mods\stream\addon\$c.ztyp" } }

$song = @()
$songName = Install-Song $Bin $Music ([bool]$NoMusic)
Set-SongSwitch $Bin ([bool]$songName)
if ($songName) { $song += "scripts\bhm_sounds\$songName" }

$manifest = @("Bank Heist Mod $Version installed $(Get-Date -Format s)") + $Files + $cards + $song
Set-Content -LiteralPath (Join-Path $Bin 'bhm-install.txt') -Value $manifest -Encoding ASCII

Write-Host ""
Write-Host "Done. Start the game through your launcher as usual." -ForegroundColor Green
Write-Host "VODKA: VISE must be on in Mods -> VISE (the 'Native mods' switch is a different loader and does not run this mod)."
if ($songName) { Write-Host "Music in the big vault: on." } else { Write-Host "Music in the big vault: off. Run the installer again if you want to add a song later." }
Write-Host "All switches (music, the Sinfrontera heist, minigames) are in VISE's menu: F4 > Extensions & Custom Menus > Bank Heist Mod."
Write-Host "In vise.log you should see 'Bank Heist Mod v$Version loaded' and 'bhm-alarm-guard: vault alarm hook active'."
exit 0
