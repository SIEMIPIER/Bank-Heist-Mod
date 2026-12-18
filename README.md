![Bank Heist Mod - rob the 8 vaults of Leonida as Lucia](images/banner.png)

# Bank Heist Mod 1.0.0

Rob the 8 bank vaults of Leonida yourself, as Lucia. Get a vault kit from Yasmani, cut the bank's alarm,
wipe the cloud CCTV, drill the vault door in a minigame modelled on the story's heist drill, take the cash
and get away clean.

![Lucia drilling a vault door, with the drill minigame](images/showcase.gif)

### [Download the mod (Releases)](https://github.com/SIEMIPIER/Bank-Heist-Mod/releases)

> **Requires VISE 0.7.1.** (VISE 0.8 is not supported yet: it cannot place the drill.) This mod does nothing
> without VISE: install it first and check that its own
> scripts run.
>
> **Lucia only (for now).** Only Lucia can drill a vault. As Jason you can still cut the alarm and wipe the
> CCTV, but the drill won't start (an untested setting lets him try, see Settings).

Offline single player only. A VISE Luau script plus a small VISE plugin. Contains **no game files**.

## Requirements

- GTA VI **1.0.2.1**.
- **VISE 0.7.1**, installed and working (VISE's own example scripts run). The installer checks for it.
- Windows 10/11.
- Play as **Lucia** for the vault drill.

## Install

1. Close the game.
2. Unzip this folder anywhere.
3. Double-click **Install.bat** and paste your game folder (the folder with `bin\vise_core.dll` in it,
   or that `bin` folder itself).
4. Start the game as usual. `bin\vise.log` should show `Bank Heist Mod v1.0.0 loaded` and
   `bhm-alarm-guard: vault alarm hook active`.

Manual install: copy the `bin` folder from this zip over your game's `bin` folder (it only adds
`scripts\bhm.luau`, `scripts\bhm_sounds\`, `scripts\bhm_images\` and `plugins\bhm-alarm-guard.asi`).

Updating: run the new Install.bat. Your progress is kept; the old files go to `bin\bhm-backup-<date>\`.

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
   rings' fill in their pink zones: **Q** and **E**, or **LT** and **RT**. Outside the zones the drill between
   the rings heats up (white, orange, glowing red) and jams. **B** stops. When the door swings, step back.

![Drilling the vault door, then the vault opens](images/drill_vault.gif)

6. **Take the cash** with the game's own prompt and leave. With the CCTV wiped it is a clean getaway;
   with the alarm still armed you get 3 stars when the vault opens.

## Settings

Open `bin\scripts\bhm.luau` in a text editor; the settings are in the `CFG = {` block at the top
(drill time, charge prices, minigame difficulty, sound volume ...). Save and reload scripts / restart the game.

- `kit_after_story = false`: Yasmani gets in touch about 20 seconds after you load in, without waiting for
  VCIA Takedown.
- `kit_required = false`: no Yasmani at all; you can drill from the start, with unlimited uses.
- `jason_can_drill = true` lets Jason drill the vault too. **Untested**: the drill animations were made for
  Lucia, so it may look wrong or not work at all.
- `mapping_menu = true` turns on the **F9** mapping menu (controller: hold View + D-pad down), for fixing a
  vault spot yourself, and for **moving the badges** (MOVE THE BADGES: Enter, then the arrow keys).
  What you save is kept in `bin\scripts\.data\bhm.json`.

## Uninstall

Double-click **Uninstall.bat**. It removes the mod's files and asks whether to delete your progress.

## Known issues

- The badges sit under the game's weapon display; when the game shows other icons there, move them in the
  F9 menu (see Settings).
- Inside a bank whose alarm you cut, the game's wanted level is held at 0 unless a witness calls the police
  (setting `hold_wanted`). If you ever see the vault alarm sound in a cut bank, please open an issue with
  `bin\bhm_alarm_guard.log`.
- Made and tested on GTA VI 1.0.2.1 with VISE 0.7.1 only. On VISE 0.8 the drill is not placed (on the counter or the door) - stay on 0.7.1 for now. The alarm plugin hooks game functions by address
  and switches itself off (logged in `bin\bhm_alarm_guard.log`) if VISE cannot hook it.

## License

MIT, see LICENSE.txt. Third-party notes: THIRD-PARTY-NOTICES.md.
