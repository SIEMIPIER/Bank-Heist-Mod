![Bank Heist Mod - rob the 8 vaults of Leonida as Lucia](images/banner.png)

# Bank Heist Mod 1.0.1

Rob the 8 bank vaults of Leonida yourself, as Lucia. Get a vault kit from Yasmani, cut the bank's alarm,
wipe the cloud CCTV, drill the vault door in a minigame modelled on the story's heist drill, take the cash
and get away clean.

![Drilling the vault door, then the vault opens](images/drill_vault.gif)

### [Download the mod (Releases)](https://github.com/SIEMIPIER/Bank-Heist-Mod/releases)

> **Requires VISE 0.7.1 or 0.9.** (Not VISE 0.8: it cannot place the drill.) Works on any runner that VISE runs on;
> the installer finds the usual setups, including VODKA, by itself.
> This mod does nothing without VISE: install it first and check that its own scripts run.
>
> **Lucia only (for now).** Only Lucia can drill a vault. As Jason you can still cut the alarm and wipe the
> CCTV, but the drill won't start (an untested setting lets him try, see Settings).

Offline single player only. A VISE Luau script plus a small VISE plugin. Contains **no game files**.

## Requirements

- GTA VI **1.0.2.1**.
- **VISE 0.7.1 or 0.9**, installed and working (VISE's own example scripts run). The installer checks for it.
  On VODKA: install VISE in VODKA's **Mods -> VISE** tab (the **Native mods** switch is a different loader and
  does not run VISE scripts).
- Windows 10/11.
- Play as **Lucia** for the vault drill.

## Install

1. Close the game.
2. Unzip this folder anywhere.
3. Double-click **Install.bat**. It looks for VISE itself (in your launcher's runner folders, VODKA included) and
   asks you to confirm, or lists what it found so you can pick. If it finds nothing, paste the folder where VISE
   sits: your game folder (the one with `bin\vise_core.dll`) or that `bin` folder; on VODKA the folder with
   `vodka.exe`.
4. Start the game as usual. `vise.log` next to the runner (usually `bin\vise.log`) should show
   `Bank Heist Mod v1.0.1 loaded` and `bhm-alarm-guard: vault alarm hook active`.

Manual install: copy the CONTENTS of the zip's `bin` folder into the folder where VISE sits (usually the game's
`bin` folder; VODKA: the folder with `vodka.exe`). It only adds `scripts\bhm.luau`, `scripts\bhm_sounds\`,
`scripts\bhm_images\` and `plugins\bhm-alarm-guard.asi`.

Updating: run the new Install.bat. Your progress is kept; the old files go to `bhm-backup-<date>\` next to them.

## How to play

1. **Yasmani has something for you.** Once you have finished the story mission **VCIA Takedown**, Yasmani
   lets Lucia know he has something to pick up. Go to his store: the drill lies on his counter. Use the game's prompt
   **Take the Vault Kit** on it and Lucia picks it up and looks it over (comes with 2 drill charges). More
   charges: the prompt **Buy Drill Charges** at the same counter opens his list (each vault uses one).

![Lucia picks up the vault kit at Yasmani's counter](images/pickup.gif)

2. **Inside the bank** two red badges at the top right show what is still open: the bell (alarm armed) and the
   camera (cloud CCTV recording). The drill badge shows your charges.
3. **Cut the alarm.** At the bank's security PC press the game's prompt **Disable the vault alarm** and stay at
   the desk while the hack runs; or use the prompt **Cut the vault alarm** at the alarm box. With the alarm cut, nobody in the bank
   can raise it, and the vault stays silent. The bell goes away.
4. **Wipe the cloud CCTV.** Shoot the server rack (one bank has no rack: shoot its security PC). The camera
   badge goes away.

![Cutting the alarm at the security PC, then shooting the server rack](images/alarm_cctv.gif)

5. **Drill the vault (Lucia only - Jason can't drill yet).** At the vault door use the game's prompt
   **Drill the vault** (or press **F**, controller **Y**). Lucia puts her gun away and starts drilling. Keep both
   rings' fill in their pink zones: **Q** and **E** (or your own keys, see Settings), or **LT** and **RT**. Outside the zones the drill between
   the rings heats up (white, orange, glowing red) and jams. **B** stops. When the door swings, step back.

6. **Take the cash** with the game's own prompt and leave. With the CCTV wiped it is a clean getaway;
   with the alarm still armed you get 3 stars when the vault opens.

## Settings

Open `scripts\bhm.luau` in a text editor (in the folder where VISE sits: usually `bin`, on VODKA the folder
with `vodka.exe`); the settings are in the `CFG = {` block at the top
(drill time, charge prices, minigame difficulty, sound volume ...). Save and reload scripts / restart the game.

- **Drill keys (keyboard):** `key_ring_left = "Q"`, `key_ring_right = "E"`, `key_stop = "X"` and
  `key_drill = "F"`. Put any key there: a letter, or a name like `"SPACE"`, `"SHIFT"` or `"NUMPAD4"`. The
  on-screen hints show your keys. Controller buttons don't change.
- `kit_after_story = false`: Yasmani gets in touch about 20 seconds after you load in, without waiting for
  VCIA Takedown.
- `kit_required = false`: no Yasmani at all; you can drill from the start, with unlimited uses.
- `jason_can_drill = true` lets Jason drill the vault too. **Untested**: the drill animations were made for
  Lucia, so it may look wrong or not work at all.
- `mapping_menu = true` turns on the **F9** mapping menu (controller: hold View + D-pad down), for fixing a
  vault spot yourself, and for **moving the badges** (MOVE THE BADGES: Enter, then the arrow keys).
  What you save is kept in `scripts\.data\bhm.json`.

## Uninstall

Double-click **Uninstall.bat**. It removes the mod's files and asks whether to delete your progress.

## Known issues

- The badges sit under the game's weapon display; when the game shows other icons there, move them in the
  F9 menu (see Settings).
- Inside a bank whose alarm you cut, the game's wanted level is held at 0 unless a witness calls the police
  (setting `hold_wanted`). If you ever see the vault alarm sound in a cut bank, please open an issue with
  `bin\bhm_alarm_guard.log`.
- Made and tested on GTA VI 1.0.2.1 with VISE 0.7.1 and 0.9. On VISE 0.8 the drill is not placed (on the counter or the door). The alarm plugin hooks game functions by address
  and switches itself off (logged in `bin\bhm_alarm_guard.log`) if VISE cannot hook it.

## License

MIT, see LICENSE.txt. Third-party notes: THIRD-PARTY-NOTICES.md.
