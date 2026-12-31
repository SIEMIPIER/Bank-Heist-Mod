# Changelog

## Unreleased

- **New, off by default: the bank badges in the game's own icon row** under the wanted stars (`badge_row = "game"`). Each
  badge borrows a place of that row the game is not using and the HUD draws it itself, in its own layer, size and spacing;
  the game gets the place back the moment it needs it, and nothing of the wanted or heat logic changes. The game shows
  those places only while you have heat (stars); until then the script draws the badges on the same line, left of the
  game's icons, so they move with the stars instead of covering the ammo. Needs `bhm-heist.asi` 0.8.0; without it, or if
  its checks fail, the script draws them there too. With `badge_row = "old"` (the default) nothing changes and the plugin
  takes its row hooks out. The pictures come from `badges.png` (`scripts\lib\bhm_badge_art.luau`, made by
  `tools\badge-art\make_badge_art.py`).

## 1.1.5

New: **nine more banks.** Two Fleecas, three Lombanks, two ShoreFronts, Gibson Brothers in Capri and Druthers in Belleville.

- The game has no money in these vaults, so the mod puts it there once the vault is open: $100,000 to $225,000, less than in
  the big one. After 3 game days it is back (setting `vault_closed_days`).
- Their cards on the map show the vault, a check mark while it is empty, and the money in the take value.

**Fixed: a crash (#14).** The mod looked for its people, key cards, readers, money and tools by model and place, so it could take one
that belongs to the game and delete it later. Now it keeps a list of what it made itself and deletes only that. Thanks to
**sawcko** for the report.

More fixes from player reports:

- **Yasmani's list** buys the row that is highlighted, with every controller and keyboard (#10).
- **The breaching charge:** without one the vault door says so, with one there is a clear prompt to place it. Only the first
  charge is picked up from the counter, later ones are yours right away. It sits better in her hand.
- **Guards calm down** when you died or left and come back (#8), and a message tells you when a second one has noticed you.
- **The Sinfrontera heist opens after VCIA Takedown.** Before that the bank can be wrecked and pitch-black, and the game crashed
  there (#8). "Skip the mission check" opens it anyway and shows a warning.
- **Yasmani's first text** no longer comes too early in chapters 1 to 3 (#5).
- **A guard who is down but not dead** no longer calls the alarm (#15).
- **Loading a save** puts the banks back to the start, so the guards don't shoot on sight and staff and cards are there again (#16).
  With VISE 0.9.10 the game itself crashed on such a load, with 1.2.2 it does not: please update VISE.
- **White boxes and wrong fonts** after a slow start of the game are gone.
- **The bigger bag** works only at the Sinfrontera bank, no longer at the small bank next to it (#17).
  Thanks to **La2yShe3p** for these three reports.
- **Once the alarm is cut**, police already on their way turn round, unless a witness is calling them right then.
- **The drill sound** plays with the minigame off too, and stops when you let go (#9).
- **Your song** starts only inside the open big vault, and the game's robbery music goes quiet for it, from 5 seconds before the
  blast until the song is over or you leave (#12).
- The vault money is no longer built during the card minigame (#7).

New options in VISE's menu, all off by default:

- **Easier vault drilling** and **Realistic drill sounds**, by **felipecipher** (#6).
- **Jason can drill too** works properly now: he kneels in the right place, and you can switch between the two during a robbery.
  Adapted from **Perfect Heist** by Raptor Legend (MIT).

**Simplified Chinese**, by **weihu2** (#13).

## 1.1.0

New: **the Sinfrontera National Bank**, a heist of its own.

- Key cards, guards and staff who react, an alarm box on the roof, a server room, and a vault in the basement that needs a
  **breaching charge** from Yasmani (the first one is free, he gets in touch once you got away with a vault you drilled).
- The bank is marked on the map with its own info card. After a robbery it closes for 3 game days.
- One press takes a whole stack of the vault money, and a bag holds more at this bank (new plugin `bhm-heist.asi`).
- A clean getaway gives 10 points toward Professional.
- **The installer** builds the key cards from your own game files, and asks if you want a song of your own in the vault.
- **A short guide** pops up the first time you play. VISE's menu > Bank Heist Mod > How this mod works shows it again.
- **Reset all settings** in VISE's menu.
- **Switches in VISE's menu:** the whole Sinfrontera heist (restart the game after changing it), the bigger bag, the music.

**New license:** still free to use, change and share, but whoever publishes this mod or parts of it has to give credit in the
public text of their page, not only in a README inside the download. See LICENSE.txt. 1.0.6 and older stay under MIT.

New, adapted from **Perfect Heist** by Raptor Legend (a fork of this mod, MIT). No minigames from it.

- **Loot in the small lockers.** After the vault, shoot open the small lockers: an empty one has a chance of real
  game loot inside (gems or marked bills), up to 10 per robbery. Lockers the game already filled are left alone.
  Settings `locker_fill`, `locker_max`, `locker_gems`.
- **After a clean getaway the game counts the bank as robbed too**, like after its own heists (setting
  `close_robbed_bank`).
- **Criminal profile:** a clean getaway adds points toward **Professional** in the game's criminal profile
  (setting `pro_points`, 0 = off).
- **Yasmani takes cards:** charges are paid from your bank account first (with VISE 0.9.7 or newer as a real BuckMe payment), cash when the account is short
  (setting `pay_card`).
- **Missions first:** during a game mission the mod steps aside (no prompts, no wanted cap). A robbery already
  started goes on (setting `pause_in_missions`).
- **Lucia types at the security PC** while she cuts the alarm (setting `pc_typing`).

New, our own:

- **Languages:** the mod follows the game's language: English, German, French and Spanish; every other language shows
  English. VISE's menu > Bank Heist Mod > Language sets it by hand.
- **Two optional minigames for the 8 banks, off by default** (VISE's menu > Bank Heist Mod): find a code at the security
  PC to cut the alarm, and turn mirrors at the server rack to wipe the recordings. With the second one on, shooting
  the rack does nothing (settings `minigame_alarm`, `minigame_cctv`). Three lost rounds lock that system until you
  have left the bank and its alarm and cameras are back to normal.

Fixed:

- **Switches in VISE's menu** no longer lose a click when you change two quickly.
- **The vault door closes again.** After a robbery it stayed open for the rest of the session, so the same bank could not
  be drilled a second time (player report). Once you have left the bank, the door closes and locks again.
- **PlayStation controllers:** the drill rings show L2 / R2 (or L1 / R1) instead of LT / RT.

## 1.0.6

Fixes from player reports on 1.0.5.

- **Yasmani's kit after VCIA Takedown, for finished saves too.** The story check counted every chapter 1-4 entry
  (contact, character and task jobs) as "before VCIA Takedown", so one of them left open kept the kit away.
  Now only the main story counts. If it still waits, `vise.log` names the mission after 5 minutes; VISE's menu
  can skip the check.
- **A clean getaway is clean now, and you can save after it.** With the alarm cut and the recordings wiped,
  the game still kept the robbery on file: when you left the bank the crimes came back as a wanted level with
  your full description (outfit, face, car), or a police call-out with your description stayed open, and saving
  was greyed out. Now, if nobody is calling the police, the mod clears the witnesses, the crimes, pending police
  reports and the call-out before the police are let back in, and checks again for 30 seconds after the getaway.
- **No drill prompt at a vault that is already open** (for example after an armoured van job).

## 1.0.5

Fixes from player reports on 1.0.4.

- **Keys changed in `bhm.luau` work again.** 1.0.4 saved every key to `bhm.json` (also by itself, when the
  story check ran), and the saved keys always won over the file. Now only keys you change in VISE's menu are
  saved, and a key you change in the file wins over what the menu had for it.
- **The interact key can be changed.** Yasmani's counter, cutting the alarm and holding the drill without the
  minigame used a fixed **E** / **Y**, and E can open the game's character switch. New setting
  `key_interact` / `pad_interact`, also in VISE's menu as **Interact**.
- **Drilling without the minigame** (`drill_minigame = false`) shows its progress as the centred bar, like the
  minigame. It was a line at the top right that the game's wanted icons (outfit, car, appearance) covered.
- **PlayStation controllers:** the hints and the menu show Cross / Circle / Square / Triangle / L1 / R1 / L2 / R2,
  and PlayStation names (`"L2"`, `"CROSS"` ...) work in the settings.

## 1.0.4 - 2026-12-22

Fixes from player reports.

- **Yasmani now also gets in touch on saves past VCIA Takedown or with the story finished.** 1.0.3 only
  noticed this while a later story mission was open, so players who had finished the story had to change a
  setting in the file. The mod now also counts it as done once no mission up to VCIA Takedown is open any
  more (checked for 30 seconds of free roam).
- **Settings in VISE's menu, no file editing:** Extensions & Custom Menus > Bank Heist Mod has
  - **Skip the mission check** (Yasmani texts without waiting for VCIA Takedown),
  - **Give me the vault kit now** (the drill and 2 charges, skipping Yasmani),
  - the **drill sound** volume (100 / 75 / 50 / 25 / 10 % / off),
  - **remapping** of the drill keys and controller buttons (start, left ring, right ring, stop), plus reset.

  Kept between sessions.
- **Controller buttons for the drill can be changed** (also in the file: `pad_drill`, `pad_ring_left`,
  `pad_ring_right`, `pad_stop`). They were fixed to Y / LT / RT / B before.
- **The drill is quieter:** the sound now starts at 50 % (was 100 %).
- **Controller reports:** the mod writes what VISE sees of the controller to `vise.log`
  (`controller: connected=... backend=... type=... name=...`), and the README lists the controller buttons.

## 1.0.3 - 2026-12-20

Slimmed down: the mod now only does what a heist needs.

- **Needs VISE 0.9 or newer.** Everything is drawn with VISE 0.9's UI kit and the game's own prompts; the old
  overlay drawing for older VISE versions is gone. The installer stops on older VISE versions, and the mod
  writes a line to `vise.log` and does not start if VISE's UI kit is missing.
- **No more searching the world.** All 8 banks (vault door, security PC, server rack, floor outline) and
  Yasmani's store are built in, so the self-setup is gone: the automatic bank finder (it searched for vault
  doors every 2 s near a bank), the store-sign search, the cash scan and the backup sweep for the vault door.
  The vault door is found at its mapped spot.
- **No alarm box any more.** The alarm is cut at the bank's security PC only.
- **The F9 mapping menu and the set-up keys are out of the public build**, along with spots saved with them
  by older versions: the built-in banks are always used. The badge row is moved with the `badge_dx` /
  `badge_dy` settings instead.
- **Smoother during a heist:** the HUD (badges, drilling gauges, drill text) no longer makes new tables every
  frame, and the "you left the bank" checks run 4 times a second.
- **Idle sooner:** the mod goes to sleep 75 m from a bank or Yasmani's store (was 250 m).

## 1.0.2 - 2026-12-20

- Fixed the small stutters in free roam (thanks for the detailed report on GitHub). Far from every bank and
  from Yasmani's store, with nothing going on, the mod now only keeps its timers running and does no other
  work. Close to a bank or the store everything runs as before.
- The game's native functions are looked up once when the mod loads instead of by name every frame.
- Less memory churn per frame (no new tables in the HUD every frame).

## 1.0.1 - 2026-12-20

- The drill's keyboard keys can be changed in the settings: `key_ring_left`, `key_ring_right`, `key_stop`
  and `key_drill` (asked for by a player). The on-screen hints show the keys you picked.
- Works with VISE 0.9 as well as 0.7.1 (VISE 0.8 still cannot place the drill).
- The installer looks for VISE by itself (your launcher's runner folders) and asks you to confirm, or lists what it
  found so you can pick. New: VODKA support, including a VODKA built from source (`target\release`). The uninstaller
  finds the folder the same way. Pasting a folder still works as before.

## 1.0.0 - 2026-12-18

Requires VISE 0.7.1 (it fixes the laggy pause map). VISE 0.8 is not supported yet: it refuses to place the drill.

- Yasmani's vault kit: Yasmani gets in touch once you have finished the story mission VCIA Takedown
  (setting `kit_after_story`; off = about 20 seconds after loading in, as before).
- The drill lies on his counter: use the game's prompt **Take the Vault Kit** on it and Lucia picks it up,
  looks it over (the drill revs once) and puts it away, then VAULT KIT ACQUIRED.
- Buying charges: the game's prompt **Buy Drill Charges** on his counter opens the game's own list of packs.
- Alarm box: cut it with the game's prompt **Cut the vault alarm**, like the security PC.
- Drilling: a progress bar above the gauges in the game's minigame look (DRILLING / DRILL JAMMED) and the stop
  button as the game's own button hint. The BANK JOB box is gone.
- Every message (vault open, recordings destroyed, clean getaway, purchases ...) now shows as a short
  game-style caption in the middle of the screen instead of a text box.
- With the alarm cut, no wanted stars flash inside the bank any more (unless a witness calls the police);
  setting `hold_wanted`.
- The vault kit pickup loads all its animations first, so it plays fully in a freshly started game.
- Alarm plugin 0.2.0: also logs the game's other robbery-site calls (for bug reports).
- New setting `jason_can_drill` (off): lets Jason drill the vault too. Untested.
- `kit_required = false` (no Yasmani, unlimited drill uses from the start) is now explained in the README.

## 0.9.9 (beta) - the UI overhaul

Everything on screen now looks and works like the game's own UI.

- Drill minigame: two smooth rings in the game's minigame style (grey band, pink fill, pink target zone,
  the game's soft glow while you are in the zone) with the real LT / RT buttons, or Q / E key caps after
  keyboard or mouse input.
- Heat: a drill icon between the rings heats up from white to orange to glowing red and pulses faster before
  it jams (replaces the orange bar).
- Bank status: round red badges at the top right, in the game's status-icon style: alarm bell and cloud CCTV
  camera go away when cut / wiped, the drill badge shows your charges. Replaces the BANK JOB panel.
- Badges show only inside the bank: every bank has a mapped floor outline now.
- Vault door: the game's own world prompt "Drill the vault" on the door. F starts drilling on the keyboard
  (E stays a gauge key); Lucia puts her gun away first.
- Security PC: the game's world prompt "Disable the vault alarm" starts a hack in the same ring style
  (connecting, bypassing the sensor loop, disabling the alarm) that ends with ALARM DISABLED.
- Yasmani speaks in the game's own subtitles; his first message just says he has something to pick up.
- Taking the vault kit: an "item acquired" moment (VAULT KIT ACQUIRED) instead of a text line.
- Buying charges tries the game's own list menu first.
- F9 menu: MOVE THE BADGES (arrow keys) to place the badges yourself.
- Yasmani's message is no longer put into the phone's Messages app (the phone gave no popup for it).
- Requires VISE 0.7.0.

## 0.9.1 (beta)

- Fixed: Yasmani's "Buy Drill Charges" list did not open on some runner builds ("list did not open").
  There it now opens as a choice screen instead: the three packs on A / X / Y, B leaves.

## 0.9.0 (beta) - first public release

- All 8 bank vaults of Leonida set up and ready, no mapping needed.
- Yasmani texts Lucia (in the phone's Messages app) and hands over the vault kit at his store; drill charges
  for sale at his counter. Where VISE cannot put the mod's words on the phone message (some runner builds),
  his text comes as an on-screen card instead.
- Cut a bank's silent alarm at the alarm box or the security PC; with the alarm cut the vault stays silent
  (bhm-alarm-guard plugin) and nobody in the bank can raise it.
- Wipe the bank's cloud CCTV by shooting the server rack; clean getaway when the recordings are gone.
- Vault drill: the heist drilling animation on Lucia, the drill on the door, a two-gauge minigame
  (Q/E or LT/RT), drill sounds, jams on overheating, the vault door swings open.
- Full controller support (Y interact, LT/RT gauges, B stop).
- BANK JOB panel inside the 8 banks: alarm, cloud CCTV and drill charges.
- Optional F9 mapping menu (off by default, `mapping_menu = true` in bhm.luau).
- Installer and uninstaller; your progress is kept between updates.
