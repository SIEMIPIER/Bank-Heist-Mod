# Bank Heist Mod 0.9.1 (beta)

Rob the 8 bank vaults of Leonida yourself, as Lucia or Jason. Get a vault kit from Yasmani, cut the bank's alarm,
wipe the cloud CCTV, drill the vault door in a minigame modelled on the story's heist drill, take the cash
and get away clean.

![Lucia drilling a vault door, with the drill minigame and the BANK JOB panel](images/showcase.gif)

### [Download the mod (Releases)](https://github.com/SIEMIPIER/Bank-Heist-Mod/releases)

> **Requires VISE 0.6.0.** This mod does nothing without it: install VISE first and check that its own
> scripts run.
>
> **Lucia or Jason.** Either of them can drill a vault. The drill animation and the drill's position were
> made for Lucia and are less tested on Jason; `lucia_only = true` (see Settings) brings back the Lucia-only rule.

Offline single player only. A VISE Luau script plus a small VISE plugin. Contains **no game files**.

## Requirements

- GTA VI **1.0.2.1**.
- **VISE 0.6.0**, installed and working (VISE's own example scripts run). The installer checks for it.
- Windows 10/11.

## Install

1. Close the game.
2. Unzip this folder anywhere.
3. Double-click **Install.bat** and paste your game folder (the folder with `bin\vise_core.dll` in it,
   or that `bin` folder itself).
4. Start the game as usual. `bin\vise.log` should show `Bank Heist Mod v0.9.1 loaded` and
   `bhm-alarm-guard: vault alarm hook active`.

Manual install: copy the `bin` folder from this zip over your game's `bin` folder (it only adds
`scripts\bhm.luau`, `scripts\bhm_sounds\` and `plugins\bhm-alarm-guard.asi`).

Updating: run the new Install.bat. Your progress is kept; the old files go to `bin\bhm-backup-<date>\`.

## How to play

1. **Yasmani's text.** A little while after you load in, Yasmani texts Lucia that he has something special.
   Go to his store and hold **E** (controller **Y**) at the counter: **Take the Vault Kit** (comes with 2 drill
   charges). More charges: **Buy Drill Charges** at the same counter (each vault uses one).
2. **Cut the alarm.** Inside the bank, cut the silent alarm at the alarm box (**E** / **Y**) or at the
   security PC (hold **E** / **Y**). The BANK JOB panel shows *Alarm: Cut*. With the alarm cut, nobody in the
   bank can raise it, and the vault stays silent.
3. **Wipe the cloud CCTV.** Shoot the server rack (one bank has no rack: shoot its security PC).
   The panel shows *Cloud CCTV: Wiped*.
4. **Drill the vault.** Stand at the vault door and press **Y** / hold **E**. Keep both needles in
   their pink zones: **Q** and **E**, or **LT** and **RT**. Outside the zones the drill heats up and jams.
   **B** stops. When the door swings, step back.
![The drill on the vault door: both gauges, the heat bar and the BANK JOB panel (alarm cut, CCTV wiped)](images/drilling.jpg)

5. **Take the cash** with the game's own prompt and leave. With the CCTV wiped it is a clean getaway;
   with the alarm still armed you get 3 stars when the vault opens.

## Settings

Open `bin\scripts\bhm.luau` in a text editor; the settings are in the `CFG = {` block at the top
(drill time, charge prices, minigame difficulty, sound volume ...). Save and reload scripts / restart the game.

- `lucia_only = true` lets only Lucia drill, as up to 0.9.1 (the default lets Jason drill too).
- `mapping_menu = true` turns on the **F9** mapping menu (controller: hold View + D-pad down), for fixing a
  vault spot yourself. Spots you save are kept in `bin\scripts\.data\bhm.json`.

## Uninstall

Double-click **Uninstall.bat**. It removes the mod's files and asks whether to delete your progress.

## Known issues

- Yasmani's text is added to Lucia's phone through the game's own messages and stays in your save after
  uninstalling (it is harmless).
- Right after the vault opens the game can flash a wanted level for a moment even with the alarm cut;
  the mod clears it straight away.
- Made and tested on GTA VI 1.0.2.1 with VISE 0.6.0 only. The alarm plugin hooks one game function by address
  and switches itself off (logged in `bin\bhm_alarm_guard.log`) if VISE cannot hook it.

## License

MIT, see LICENSE.txt. Third-party notes: THIRD-PARTY-NOTICES.md.
