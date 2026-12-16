# Changelog

## Unreleased

- Jason can drill a vault too. New setting `lucia_only` (default `false`); `true` brings back the Lucia-only
  rule.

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
