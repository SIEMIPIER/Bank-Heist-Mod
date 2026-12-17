# Changelog

## 0.99.0 (beta) - the UI overhaul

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
