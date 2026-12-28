# Third-party notices

## VISE (MIT)

`bhm-alarm-guard.asi` and `bhm-heist.asi` are built against VISE's plugin headers (`vise.h`, `vise.hpp`).

    MIT License

    Copyright (c) 2026 letilav0

    Permission is hereby granted, free of charge, to any person obtaining a copy
    of this software and associated documentation files (the "Software"), to deal
    in the Software without restriction, including without limitation the rights
    to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
    copies of the Software, and to permit persons to whom the Software is
    furnished to do so, subject to the following conditions:

    The above copyright notice and this permission notice shall be included in all
    copies or substantial portions of the Software.

    THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
    IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
    FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
    AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
    LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
    OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
    SOFTWARE.


The script uses VISE's UI kit (`scripts\lib\ui_kit.luau`), which comes with VISE and is not included here.

## modsdk (MIT)

Some native hashes and the plugin's game function addresses (build 1.0.2.1) were looked up in modsdk's
native table (`game/gta6/natives.tsv`). No modsdk code is included.

    MIT License

    Copyright (c) 2026 The modsdk authors

    Permission is hereby granted, free of charge, to any person obtaining a copy
    of this software and associated documentation files (the "Software"), to deal
    in the Software without restriction, including without limitation the rights
    to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
    copies of the Software, and to permit persons to whom the Software is
    furnished to do so, subject to the following conditions:

    The above copyright notice and this permission notice shall be included in all
    copies or substantial portions of the Software.

    THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
    IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
    FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
    AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
    LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
    OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
    SOFTWARE.

## Perfect Heist (MIT)

Perfect Heist by Raptor Legend is a fork of this mod. The locker loot, the robbery-site closing, the criminal
profile reward, the card payment, the mission pause and typing at the PC follow its code and findings
(game model and native hashes). Its licence:

    MIT License

    Copyright (c) 2026 the Bank Heist Mod authors
    Copyright (c) 2026 Raptor Legend (modifications, Perfect Heist)

    Permission is hereby granted, free of charge, to any person obtaining a copy
    of this software and associated documentation files (the "Software"), to deal
    in the Software without restriction, including without limitation the rights
    to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
    copies of the Software, and to permit persons to whom the Software is
    furnished to do so, subject to the following conditions:

    The above copyright notice and this permission notice shall be included in all
    copies or substantial portions of the Software.

    THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
    IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
    FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
    AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
    LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
    OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
    SOFTWARE.

## vicerpf 0.7.0

`tools\cards\vicerpf.exe` by Ethan Aldrich (https://github.com/0x000NULL/vicerpf), MIT License, unchanged. The installer uses
it to read two files out of your own game for the key cards. Its license and notices are next to it. The cards' design
is ours; the files were put together with the prop builder of VISE (MIT).

## SideMissionMarkers and IncreasedStashBagSize

`plugins\bhm-heist.asi` is ours. Its map card follows SideMissionMarkers (https://github.com/ALei2310/SideMissionMarkers), its
bigger bag follows IncreasedStashBagSize (https://github.com/Peron4TheWin/IncreasedStashBagSize) and its VISE port. Both:
MIT License, Copyright (c) 2026 Peron4TheWin. The license text is the same MIT text as above.

## Drill sound recordings (CC0)

`bhm_sounds\real_drill_run.wav`, `real_drill_strain.wav` and `real_drill_start.wav` are edited and downsampled
from "Pneumatic Drill Through Metal" by ldezem (https://sfxfree.com/sound/fs-386248-pneumatic-drill-through-metal).
`bhm_sounds\real_drill_jam.wav` is edited and downsampled from "Cordless Power Drill Motors" by misjoc
(https://sfxfree.com/sound/fs-401968-cordless-power-drill-motors). Both recordings are CC0 1.0 (public domain);
the credit is included as a courtesy, not because the license requires it.

## Everything else

The classic sounds (`bhm_sounds\drill_*.wav`: the drill) were synthesized for this mod. No game files, game audio,
models or text are included. The mod uses the game's own animations, props and messages at runtime only.

GTA VI and its content belong to their owners. This is an unofficial fan mod.
