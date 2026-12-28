![Bank Heist Mod - rob 8 banks and the big Sinfrontera vault](images/banner.png)

# Bank Heist Mod 1.1.0

Rob the 8 bank vaults of Leonida yourself, as Lucia. Get a vault kit from Yasmani, cut the bank's alarm,
wipe the cloud CCTV, drill the vault door in a minigame modelled on the story's heist drill, take the cash
and get away clean.

**New in 1.1.0: the Sinfrontera National Bank.** The city's main bank is a heist of its own: key cards, guards, an alarm
on the roof, a server room and a vault in the basement full of marked bills. See
[The Sinfrontera heist](#the-sinfrontera-heist).

![Drilling the vault door, then the vault opens](images/drill_vault.gif)

### [Download the mod (Releases)](https://github.com/SIEMIPIER/Bank-Heist-Mod/releases)

> **Requires VISE 0.9 or newer.** Works on any runner that VISE runs on;
> the installer finds the usual setups, including VODKA, by itself.
> This mod does nothing without VISE: install it first and check that its own scripts run.
>
> **Lucia only (for now).** Only Lucia can drill a vault. As Jason you can still cut the alarm and wipe the
> CCTV, but the drill won't start (an untested setting lets him try, see Settings).

Offline single player only. A VISE Luau script plus two small VISE plugins. Contains **no game files**.
All banks and Yasmani's store are built in: there is nothing to set up or map.

## Requirements

- GTA VI **1.0.2.1**.
- **VISE 0.9 or newer**, installed and working (VISE's own example scripts run). The installer checks for it
  and stops on older versions (the mod draws everything with VISE 0.9's UI kit and prompts).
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
4. The installer then does two more things:
   - **Key cards:** it builds the mod's own key card design for the Sinfrontera heist out of files of your own game.
     Nothing in your game files is changed. If that does not work the mod uses cards the game already has.
   - **Music:** it asks if you want a song of your own in the big vault. Say yes and choose the file (.mp3, .wav, .opus,
     .m4a, .flac or .wma), or say no and there is no music. The mod brings none. To add, change or remove the song
     later, run Install.bat again.
5. Start the game as usual. `vise.log` next to the runner (usually `bin\vise.log`) should show
   `Bank Heist Mod v1.1.0 loaded` and `bhm-alarm-guard: vault alarm hook active`.

Manual install: copy the CONTENTS of the zip's `bin` folder into the folder where VISE sits (usually the game's
`bin` folder; VODKA: the folder with `vodka.exe`). It only adds `scripts\bhm.luau`, two files `scripts\lib\bhm_*.luau`, `scripts\bhm_sounds\`,
`scripts\bhm_images\`, `plugins\bhm-alarm-guard.asi` and `plugins\bhm-heist.asi`. For music put your song there as
`scripts\bhm_sounds\vault_song.wav` (16-bit PCM, up to 32 MB) or `vault_song.opus` and turn it on in VISE's menu.

Updating: run the new Install.bat. Your progress is kept; the old files go to `bhm-backup-<date>\` next to them.

## How to play

The first time you play, a short guide pops up once the game is quiet. To read it again: VISE's menu, **Bank Heist Mod >
How this mod works**.

1. **Yasmani has something for you.** Once you have finished the story mission **VCIA Takedown**, Yasmani
   lets Lucia know he has something to pick up. Go to his store: the drill lies on his counter. Use the game's prompt
   **Take the Vault Kit** on it and Lucia picks it up and looks it over (comes with 2 drill charges). More
   charges: the prompt **Buy Drill Charges** at the same counter opens his list (each vault uses one).
   **Already past VCIA Takedown or finished the story, and no text from Yasmani?** Open VISE's menu,
   go to **Extensions & Custom Menus > Bank Heist Mod** and turn on **Skip the mission check**, or pick
   **Give me the vault kit now**.

![Lucia picks up the vault kit at Yasmani's counter](images/pickup.gif)

2. **Inside the bank** two red badges at the top right show what is still open: the bell (alarm armed) and the
   camera (cloud CCTV recording). The drill badge shows your charges.
3. **Cut the alarm.** At the bank's security PC press the game's prompt **Disable the vault alarm** and stay at
   the desk while the hack runs. With the alarm cut, nobody in the bank can raise it, and the vault stays
   silent. The bell goes away.
4. **Wipe the cloud CCTV.** Shoot the server rack (one bank has no rack: shoot its security PC). The camera
   badge goes away.

![Cutting the alarm at the security PC, then shooting the server rack](images/alarm_cctv.gif)

5. **Drill the vault (Lucia only - Jason can't drill yet).** At the vault door use the game's prompt
   **Drill the vault** (or press **F**, controller **Y**). Lucia puts her gun away and starts drilling. Keep both
   rings' fill in their pink zones: **Q** and **E** (or your own keys, see Settings), or **LT** and **RT**. Outside the zones the drill between
   the rings heats up (white, orange, glowing red) and jams. **X** / **B** stops. When the door swings, step back.

6. **Take the cash** with the game's own prompt and leave. With the CCTV wiped it is a clean getaway;
   with the alarm still armed you get 3 stars when the vault opens.

## The Sinfrontera heist

The Sinfrontera National Bank is marked on the map. You can look around by day, but the staff send you out of the rooms
behind the counter, and guards who see a gun or a body call it in. Someone who calls needs a few seconds: stop them in
time and nothing happens. A silencer or a stun gun is only heard close by.

1. **Get a breaching charge from Yasmani.** He gets in touch once you got away with a vault you drilled. The first charge
   is free, after that they are $20,000 each at his counter.
2. **Find the security card** in the bank. Hold it to the readers next to the locked doors. It lies in a different place
   each time.
3. **Cut the alarm** at the box on the roof (cut each wire while it is green).
4. **Find a blank card** and write it into a **server card** at the PC. It opens the server room.
5. **Wipe the recordings** in the server room (mirror puzzle).
6. **Open the vault in the basement** with the breaching charge, take the marked bills and get away. One press takes a whole
   stack, and at this bank a bag holds more than usual.

Skipping the alarm or the cameras is possible, but you will have the police after you. After a robbery the bank is closed
for 3 game days (a clock on the map shows it), then the money is back.

**Don't want it?** Turn off **Sinfrontera bank heist** in VISE's menu and restart the game.

## Settings

**In game:** VISE's menu, **Extensions & Custom Menus > Bank Heist Mod**:

- **Skip the mission check (VCIA Takedown done):** Yasmani texts you without waiting for VCIA Takedown. For
  saves past it or with the story finished; the mod also finds this by itself after about 30 seconds of free roam.
- **Give me the vault kit now:** skips Yasmani; you get the drill and 2 charges at once.
- **Drill sound:** select it to step through 100, 75, 50, 35, 25, 10 % and off (default 50 %).
- **Easier vault drilling** (off by default): faster drilling with wider target zones, slower drift, less heat and shorter jams.
- **Realistic drill sounds** (off by default): field-recorded drill audio instead of the classic synthesized sounds.
- **Minigame: vault alarm** (off by default): at the security PC you find a four-part code instead of waiting for the
  hack. Three lost rounds set off the alarm and lock the PC until you have left the bank.
- **Minigame: camera recordings** (off by default): you wipe the recordings at the server rack with a mirror puzzle.
  While it is on, shooting the rack does nothing. Three lost rounds lock it until you have left the bank.
- **Sinfrontera bank heist** (on by default): off removes the whole big heist, the breaching charge at Yasmani's too.
  Restart the game after changing it.
- **Bigger bag at the Sinfrontera bank** (on by default): a bag holds up to $140,000 of marked bills from that vault.
- **Music in the big vault:** plays your own song when you walk into the vault. On when you gave the installer a song,
  otherwise off.
- **Jason can drill too** (off by default): the animations were made for Lucia, so it can look off.
- **Language:** automatic follows the game (English, German, French, Spanish; anything else shows English). Select it to
  set one yourself.
- **Start drilling / Left ring / Right ring / Stop drilling / Interact:** your keyboard key and controller button
  for each. Interact is Yasmani's counter, cutting the alarm and holding the drill when the minigame is off.
  Select one, close the menu, then hold the new key or controller button for 1 second (you have 10 seconds).
  W, A, S, D and the keys that work the menu can't be used. **Reset keys and buttons** goes back to the defaults.

- **Reset all settings:** everything on this page back to default, keys and language too. Your drill, charges and robbed banks stay.
- **How this mod works:** shows the guide from the first start again.

All of it is kept between sessions.

**Controller:** by default Y starts the drill, LT / RT press the drill rings (by how far you press them),
B stops and Y is the interact button (security PC, Yasmani). All of them can be changed. The mod reads the
controller through VISE; the hints switch to controller buttons when VISE sees one, with PlayStation names on a
PlayStation pad. VISE reads a PS5 / PS4 pad through the runner's SDL3 (or as a standard XInput pad through Steam Input or
DS4Windows). If the controller does nothing, look for the line `controller: connected=...` in `vise.log` (next
to the runner's exe) and add it to your report.

**Everything else** is in the file: open `scripts\bhm.luau` in a text editor (in the folder where VISE sits: usually `bin`, on VODKA the folder
with `vodka.exe`); the settings are in the `CFG = {` block at the top
(drill time, charge prices, minigame difficulty, sound volume ...). Save and reload scripts / restart the game.

- **Keys (keyboard):** `key_ring_left = "Q"`, `key_ring_right = "E"`, `key_stop = "X"`, `key_drill = "F"` and
  `key_interact = "E"`. Put any key there: a letter, or a name like `"SPACE"`, `"SHIFT"` or `"NUMPAD4"`. The
  on-screen hints show your keys. Controller: `pad_drill`, `pad_ring_left`, `pad_ring_right`, `pad_stop`,
  `pad_interact`. A key you change in the file wins over what VISE's menu had for it.
- `drill_minigame = false`: no minigame, hold the interact key to drill.
- `mg_easy_mode = true`: the same easier drilling balance as the menu switch. The classic values in `mg_seconds`,
  `mg_zone`, `mg_drift`, `mg_rise`, `mg_fall`, `mg_heat_up`, `mg_heat_down`, `mg_jam_seconds` and `mg_jam_penalty`
  stay configurable and the easier mode scales them.
- `drill_sound_realistic = true`: the same realistic drill sounds as the menu switch.
- `kit_after_story = false`: Yasmani gets in touch about 20 seconds after you load in, without waiting for
  VCIA Takedown.
- `kit_required = false`: no Yasmani at all; you can drill from the start, with unlimited uses.
- `jason_can_drill = true` lets Jason drill the vault too. **Untested**: the drill animations were made for
  Lucia, so it may look wrong or not work at all.
- **Lockers:** `locker_fill = 0.5` (chance of loot in an empty small locker you shoot open after the vault,
  0 = never), `locker_max = 10`, `locker_gems = 0.8` (share of gems, the rest marked bills).
- `close_robbed_bank = false`: the game does not count the bank as robbed after a clean getaway.
- `pro_points = 3`: criminal profile points toward Professional for a clean getaway (0 = off).
- **Sinfrontera:** `big_heist = false` (no big heist), `big_closed_days = 3` (days it stays closed), `breach_price = 20000`,
  `big_bag_max = 140000`, `pro_points_big = 10`, `vault_music_volume = 0.6`.
- `pay_card = false`: Yasmani takes cash only.
- `pause_in_missions = false`: the mod stays on during game missions.
- `pc_typing = false`: Lucia does not type at the security PC.
- **Badge position:** `badge_dx` moves the badge row left (+) or right (-), `badge_dy` down (+) or up (-),
  in screen units (the screen is 1080 high).

## Uninstall

Double-click **Uninstall.bat**. It removes the mod's files (key cards and the copy of your song too) and asks whether to delete your progress.

## Known issues

- The badges sit under the game's weapon display; when the game shows other icons there, move them with
  `badge_dx` / `badge_dy` (see Settings).
- Inside a bank whose alarm you cut, the game's wanted level is held at 0 unless a witness calls the police
  (setting `hold_wanted`). If you ever see the vault alarm sound in a cut bank, please open an issue with
  `bin\bhm_alarm_guard.log`.
- Some card readers in the Sinfrontera bank do not sit flush on the wall yet. They work.
- **IncreasedStashBagSize** changes the same part of the game as our bigger bag. Use only one of the two: turn off
  **Bigger bag at the Sinfrontera bank**, or take the other plugin out.
- Made and tested on GTA VI 1.0.2.1 with VISE 0.9. The two plugins hook game functions by address
  and switch themselves off if VISE cannot hook them (see `bin\bhm_alarm_guard.log` and the `bhm-heist:` lines in `vise.log`).

## License

Free to use, change and share, **with public credit**: if you publish this mod, a changed version, or a mod with parts of
it, write **"Bank Heist Mod by SIEMIPIER"** with a link to this page in the public text of your page or post, where people see
it before they download. A credit only inside the download (a README or a license file) is not enough, unless the page shows
that file, like GitHub does. The full text is in LICENSE.txt. It counts from version 1.1.0 on; 1.0.6 and older stay MIT.

Third-party notes: THIRD-PARTY-NOTICES.md. Some features are adapted from Perfect Heist by Raptor Legend (MIT), thank you.
