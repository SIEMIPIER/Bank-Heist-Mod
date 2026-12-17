![Bank Heist Mod - rob the 8 vaults of Leonida as Lucia](images/banner.png)

# Bank Heist Mod 0.99.0 (beta)

Rob the 8 bank vaults of Leonida yourself, as Lucia. Get a vault kit from Yasmani, cut the bank's alarm,
wipe the cloud CCTV, drill the vault door in a minigame modelled on the story's heist drill, take the cash
and get away clean.

![Lucia drilling a vault door, with the drill minigame](images/showcase.gif)

### [Download the mod (Releases)](https://github.com/SIEMIPIER/Bank-Heist-Mod/releases)

> **Requires VISE 0.7.0.** This mod does nothing without it: install VISE first and check that its own
> scripts run.
>
> **Lucia only (for now).** Only Lucia can drill a vault. As Jason you can still cut the alarm and wipe the
> CCTV, but the drill won't start.

Offline single player only. A VISE Luau script plus a small VISE plugin. Contains **no game files**.

## Requirements

- GTA VI **1.0.2.1**.
- **VISE 0.7.0**, installed and working (VISE's own example scripts run). The installer checks for it.
- Windows 10/11.
- Play as **Lucia** for the vault drill.

## Install

1. Close the game.
2. Unzip this folder anywhere.
3. Double-click **Install.bat** and paste your game folder (the folder with `bin\vise_core.dll` in it,
   or that `bin` folder itself).
4. Start the game as usual. `bin\vise.log` should show `Bank Heist Mod v0.99.0 loaded` and
   `bhm-alarm-guard: vault alarm hook active`.

Manual install: copy the `bin` folder from this zip over your game's `bin` folder (it only adds
`scripts\bhm.luau`, `scripts\bhm_sounds\`, `scripts\bhm_images\` and `plugins\bhm-alarm-guard.asi`).

Updating: run the new Install.bat. Your progress is kept; the old files go to `bin\bhm-backup-<date>\`.

## How to play

1. **Yasmani has something for you.** A little while after you load in, Yasmani lets Lucia know he has
   something to pick up. Go to his store and hold **E** (controller **Y**) at the counter: **Take the Vault Kit**
   (comes with 2 drill charges). More charges: **Buy Drill Charges** at the same counter (each vault uses one).
2. **Inside the bank** two red badges at the top right show what is still open: the bell (alarm armed) and the
   camera (cloud CCTV recording). The drill badge shows your charges.
3. **Cut the alarm.** At the bank's security PC press the game's prompt **Disable the vault alarm** and stay at
   the desk while the hack runs; or press **E** / **Y** at the alarm box. With the alarm cut, nobody in the bank
   can raise it, and the vault stays silent. The bell goes away.
4. **Wipe the cloud CCTV.** Shoot the server rack (one bank has no rack: shoot its security PC). The camera
   badge goes away.
5. **Drill the vault (Lucia only - Jason can't drill yet).** At the vault door use the game's prompt
   **Drill the vault** (or press **F**, controller **Y**). Lucia puts her gun away and starts drilling. Keep both
   rings' fill in their pink zones: **Q** and **E**, or **LT** and **RT**. Outside the zones the drill between
   the rings heats up (white, orange, glowing red) and jams. **B** stops. When the door swings, step back.

![The drill on the vault door: both gauges and the heat](images/drilling.jpg)

6. **Take the cash** with the game's own prompt and leave. With the CCTV wiped it is a clean getaway;
   with the alarm still armed you get 3 stars when the vault opens.

## Settings

Open `bin\scripts\bhm.luau` in a text editor; the settings are in the `CFG = {` block at the top
(drill time, charge prices, minigame difficulty, sound volume ...). Save and reload scripts / restart the game.

- `mapping_menu = true` turns on the **F9** mapping menu (controller: hold View + D-pad down), for fixing a
  vault spot yourself, and for **moving the badges** (MOVE THE BADGES: Enter, then the arrow keys).
  What you save is kept in `bin\scripts\.data\bhm.json`.

## Uninstall

Double-click **Uninstall.bat**. It removes the mod's files and asks whether to delete your progress.

## Known issues

- The badges sit under the game's weapon display; when the game shows other icons there, move them in the
  F9 menu (see Settings).
- Right after the vault opens the game can flash a wanted level for a moment even with the alarm cut;
  the mod clears it straight away.
- Made and tested on GTA VI 1.0.2.1 with VISE 0.7.0 only. The alarm plugin hooks one game function by address
  and switches itself off (logged in `bin\bhm_alarm_guard.log`) if VISE cannot hook it.

## License

MIT, see LICENSE.txt. Third-party notes: THIRD-PARTY-NOTICES.md.
