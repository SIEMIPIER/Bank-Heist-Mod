# bhm-heist

Five helpers for the Sinfrontera National Bank that the script cannot do (GTA VI 1.0.2.1, VISE with hooks, ABI 1.6+):

- **Map card:** our own marker shows the game's info card with our name and text, and the building is lit up.
- **Bigger bag:** at this bank loot takes less room in the bag. Switch in VISE's menu.
- **Closed message:** the game's "currently closed due to a robbery" is turned down at this bank, no other message.
- **Vaults on other banks' cards:** a bank whose vault the mod filled shows a vault row, a check mark once robbed, and the money
  in its take value. Only on the map; a robbery sees the plain game.
- **Whole stacks:** one press takes a whole stack of the vault money, as with the game's own.

And one for the bank badges:

- **Badges in the game's icon row:** the bank badges go into the row of icons under the wanted stars. A place the
  game is not using is lit through the UI data the game's scripts write (`wantedInfo.has<X>Heat`, read by nothing but
  the HUD) and its picture is swapped for the badge's (`UIImage` `TiledTextureId`); the game gets the place back as
  soon as it wants it. Checked byte for byte before anything is hooked; if a check fails the script draws its badges
  itself. Only with `badge_row = "game"` in the script: with `"old"` the row's hooks are taken out again as soon as
  the script says so (once, at its start). Log lines start with `bhm-heist: icon row:`.

`bhm.luau` talks to it with the event `bhm_heist` once a second, and `bhm_heist_places` when a vault changes. Without the script it does nothing; with another game
version it hooks nothing. It writes no files and nothing into the save. Its log lines are in `vise.log` (`bhm-heist:`).

Test without the game: `g++ -std=c++20 -Iinclude test.cpp -o t && ./t` (MSVC: `cl /std:c++20 /EHsc /Iinclude test.cpp`)

Credits: the map card follows SideMissionMarkers, the bag follows IncreasedStashBagSize, both Copyright (c) 2026
Peron4TheWin, MIT License. `include/` is from VISE (MIT, letilav0), see `include/VISE-LICENSE.txt`.
