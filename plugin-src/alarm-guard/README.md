# bhm-alarm-guard

Keeps a bank's vault alarm silent when you cut it with the mod. The game raises the vault alarm itself with
`SCRIPT::_TRIGGER_ROBBERY_SITE_ALARM` (handler RVA `0x0446A810`, GTA VI 1.0.2.1; found with a native call trace).
This VISE plugin hooks that one handler with VISE's `register_hook` (ABI 1.6) and drops the call while the mod
says so.

- The mod (bhm.luau v1.8+) writes `"alarm_guard": <counter>` to `scripts\.data\bhm.json` every 2 s while you
  are inside a bank whose alarm you cut, and `0` when you leave. The plugin treats the guard as on only while
  that file is younger than 6 s, so a stopped mod can never keep alarms off.
- Everything else (other robberies, banks you did not cut) runs untouched. If VISE cannot hook the function,
  the plugin logs why and does nothing.
- Log: `bhm_alarm_guard.log` next to `vise.log`. Install: copy `bhm-alarm-guard.asi` to the runner's `bin\plugins\`.

Build (MSVC): `cmake -S tools/alarm-guard -B <folder outside the repo> -A x64`, then
`cmake --build <that folder> --config Release`. `include/vise.h` and `include/VISE-LICENSE.txt` are from VISE 0.6.0 (MIT).
