// bhm-alarm-guard.asi - part of Bank Heist Mod. MIT License.
//
// When you cut a vault bank's alarm with the mod, the game still raises the vault alarm on its own: its robbery
// script calls SCRIPT::_TRIGGER_ROBBERY_SITE_ALARM (0x458EBEB961382E0A, handler RVA 0x0446A810 in build 1.0.2.1,
// found with a native call trace). This plugin hooks that one handler through VISE's own hook API
// (register_hook, ABI 1.6) and drops the call while the mod says "guard on".
//
// The mod (bhm.luau) writes  "alarm_guard": <counter>  into its storage file scripts\.data\bhm.json every
// ~2 s while you are inside a bank whose alarm is cut. The guard counts only while that file was written in the
// last 6 s, so if the mod stops, crashes or you leave, every alarm works normally again within seconds.
// Nothing else is changed: any other call of this native, and every call outside a cut bank, runs as before.
// Log: bhm_alarm_guard.log next to vise.log.
//
// 0.2.0 (logging only): the game still sounds the alarm in a cut bank through another route. This build also
// watches the robbery-site natives _SET_ROBBERY_SITE_STATE (0x4BE4B4294A8DD724, handler RVA 0x0446A470) and
// _TRIGGER_ROBBERY_SITE_PED_REACTION (0x8540D7475BA32A23, RVA 0x0446A870) and logs every call (site, values,
// guard on/off) - it changes nothing yet. Handler RVAs from modsdk's game/gta6/natives.tsv (MIT, (c) jack),
// build 1.0.2.1.

#include <windows.h>

#include <atomic>
#include <cstdarg>
#include <cstdint>
#include <cstdio>
#include <cstddef>
#include <cstring>
#include <string>

#include "vise.h" // VISE 0.6.0 sdk/include/vise.h (MIT, (c) letilav0), see include/VISE-LICENSE.txt

namespace {

constexpr uint64_t kTriggerAlarmRva = 0x0446A810; // SCRIPT::_TRIGGER_ROBBERY_SITE_ALARM handler, build 1.0.2.1
constexpr uint64_t kSetSiteStateRva = 0x0446A470; // SCRIPT::_SET_ROBBERY_SITE_STATE handler (log only)
constexpr uint64_t kPedReactionRva = 0x0446A870;  // SCRIPT::_TRIGGER_ROBBERY_SITE_PED_REACTION handler (log only)
constexpr uint32_t kMaxWatchLines = 600;          // log cap for the two watched natives per game session
constexpr ULONGLONG kFreshMs = 6000;              // guard counts while bhm.json was written in the last 6 s

// A GTA VI native handler: void(ctx*), ctx -> 32-byte-aligned arg/result qword arrays (VISE core/object_spawn.hpp)
struct NativeCall {
    uint64_t* args;
    uint64_t* result;
    int32_t arg_count;
    int32_t reserved;
};
using Handler = void (*)(NativeCall*);

Handler g_original = nullptr;
Handler g_orig_state = nullptr;
Handler g_orig_react = nullptr;
std::atomic<uint32_t> g_watch_lines{0};
std::atomic<bool> g_guard{false};
std::atomic<uint32_t> g_dropped{0};
std::string g_dir;   // runner bin folder (where vise.log is)
FILE* g_log = nullptr;
CRITICAL_SECTION g_log_lock;

void note(const char* fmt, ...)
{
    if (!g_log) return;
    EnterCriticalSection(&g_log_lock);
    SYSTEMTIME t;
    GetLocalTime(&t);
    fprintf(g_log, "%02d:%02d:%02d ", t.wHour, t.wMinute, t.wSecond);
    va_list ap;
    va_start(ap, fmt);
    vfprintf(g_log, fmt, ap);
    va_end(ap);
    fputc('\n', g_log);
    fflush(g_log);
    LeaveCriticalSection(&g_log_lock);
}

// Called by the game instead of the real handler.
void detour(NativeCall* call)
{
    if (g_guard.load(std::memory_order_relaxed)) {
        const uint32_t site = (call && call->args) ? static_cast<uint32_t>(call->args[0]) : 0;
        g_dropped.fetch_add(1, std::memory_order_relaxed);
        note("dropped _TRIGGER_ROBBERY_SITE_ALARM for site 0x%08X (alarm cut)", site);
        return;
    }
    g_original(call);
}

uint32_t lo32(NativeCall* call, int i)
{
    return (call && call->args && i < call->arg_count) ? static_cast<uint32_t>(call->args[i]) : 0;
}

bool watch_line()
{
    return g_watch_lines.fetch_add(1, std::memory_order_relaxed) < kMaxWatchLines;
}

// 0.2.0: log only - which robbery-site state does the game set when the alarm goes off?
void detour_state(NativeCall* call)
{
    if (watch_line()) {
        note("SET_ROBBERY_SITE_STATE site 0x%08X state %d (guard %s, %d args)", lo32(call, 0),
             static_cast<int32_t>(lo32(call, 1)), g_guard.load() ? "ON" : "off", call ? call->arg_count : -1);
    }
    g_orig_state(call);
}

void detour_react(NativeCall* call)
{
    if (watch_line()) {
        note("PED_REACTION site 0x%08X args %d: %08X %08X %08X %08X %08X %08X %08X (guard %s)", lo32(call, 0),
             call ? call->arg_count : -1, lo32(call, 1), lo32(call, 2), lo32(call, 3), lo32(call, 4),
             lo32(call, 5), lo32(call, 6), lo32(call, 7), g_guard.load() ? "ON" : "off");
    }
    g_orig_react(call);
}

// Reads bhm.json every 250 ms: guard on while it holds "alarm_guard" with a number > 0 and is fresh.
DWORD WINAPI watcher(LPVOID)
{
    const std::string path = g_dir + "scripts\\.data\\bhm.json";
    bool last = false;
    for (;;) {
        bool on = false;
        WIN32_FILE_ATTRIBUTE_DATA a{};
        if (GetFileAttributesExA(path.c_str(), GetFileExInfoStandard, &a)) {
            FILETIME now_ft;
            GetSystemTimeAsFileTime(&now_ft);
            ULARGE_INTEGER now{}, mod{};
            now.LowPart = now_ft.dwLowDateTime; now.HighPart = now_ft.dwHighDateTime;
            mod.LowPart = a.ftLastWriteTime.dwLowDateTime; mod.HighPart = a.ftLastWriteTime.dwHighDateTime;
            const ULONGLONG age_ms = now.QuadPart > mod.QuadPart ? (now.QuadPart - mod.QuadPart) / 10000 : 0;
            if (age_ms <= kFreshMs) {
                FILE* f = nullptr;
                if (fopen_s(&f, path.c_str(), "rb") == 0 && f) {
                    char buf[70000];
                    const size_t n = fread(buf, 1, sizeof buf - 1, f);
                    fclose(f);
                    buf[n] = 0;
                    if (const char* k = strstr(buf, "\"alarm_guard\"")) {
                        k += 13;
                        while (*k == ' ' || *k == ':' || *k == '\t') ++k;
                        on = (*k >= '1' && *k <= '9');
                    }
                }
            }
        }
        g_guard.store(on, std::memory_order_relaxed);
        if (on != last) {
            note(on ? "guard ON (bank with a cut alarm)" : "guard off");
            last = on;
        }
        Sleep(250);
    }
}

vise_str_view_t sv(const char* s) { return vise_str_view_t{s, strlen(s)}; }

} // namespace

extern "C" __declspec(dllexport) vise_status_t VISE_CALL vise_plugin_init(const vise_host_api_v1* host,
                                                                           vise_plugin_info_v1* info)
{
    if (!host || !info || host->abi_major != VISE_ABI_MAJOR || host->abi_minor < 6 ||
        host->size < offsetof(vise_host_api_v1, unregister_hook) + sizeof(void*))
        return VISE_ERR_ABI_MISMATCH;
    info->size = sizeof(*info);
    info->abi_major = VISE_ABI_MAJOR;
    info->abi_minor = 6;
    info->name = sv("bhm-alarm-guard");
    info->version = sv("0.2.0");
    info->author = sv("bank-heist-mod");

    InitializeCriticalSection(&g_log_lock);
    if (HMODULE core = GetModuleHandleW(L"vise_core.dll")) {
        char p[MAX_PATH] = {};
        if (GetModuleFileNameA(core, p, MAX_PATH)) {
            g_dir = p;
            g_dir = g_dir.substr(0, g_dir.find_last_of("\\/") + 1);
        }
    }
    if (!g_dir.empty()) fopen_s(&g_log, (g_dir + "bhm_alarm_guard.log").c_str(), "ab");

    int32_t has_hooks = 0;
    host->query_capability(host->ctx, sv("hooks"), &has_hooks);
    if (!has_hooks) {
        host->log(host->ctx, VISE_LOG_WARN, sv("bhm-alarm-guard: this VISE has no hooks capability - not active"));
        note("no hooks capability - not active");
        return VISE_OK;
    }
    vise_hook_desc_v1 d{};
    d.size = sizeof d;
    d.target_rva = kTriggerAlarmRva;
    d.detour = reinterpret_cast<void*>(&detour);
    d.original = reinterpret_cast<void**>(&g_original);
    vise_handle_t h{};
    const vise_status_t st = host->register_hook(host->ctx, &d, &h);
    if (st != VISE_OK || !g_original) {
        char msg[160];
        snprintf(msg, sizeof msg, "bhm-alarm-guard: could not hook the vault alarm (status %d) - not active", st);
        host->log(host->ctx, VISE_LOG_WARN, sv(msg));
        note("%s", msg);
        return VISE_OK; // stay loaded but harmless
    }
    // 0.2.0: the two watched natives (log only); either may fail without touching the alarm hook above
    struct Extra { uint64_t rva; void* detour; Handler* orig; const char* name; };
    const Extra extras[] = {
        { kSetSiteStateRva, reinterpret_cast<void*>(&detour_state), &g_orig_state, "_SET_ROBBERY_SITE_STATE" },
        { kPedReactionRva, reinterpret_cast<void*>(&detour_react), &g_orig_react, "_TRIGGER_ROBBERY_SITE_PED_REACTION" },
    };
    for (const Extra& e : extras) {
        vise_hook_desc_v1 x{};
        x.size = sizeof x;
        x.target_rva = e.rva;
        x.detour = e.detour;
        x.original = reinterpret_cast<void**>(e.orig);
        vise_handle_t xh{};
        const vise_status_t xs = host->register_hook(host->ctx, &x, &xh);
        if (xs == VISE_OK && *e.orig) note("watching %s (RVA 0x%llX, log only)", e.name, static_cast<unsigned long long>(e.rva));
        else note("could not watch %s (status %d)", e.name, xs);
    }
    if (HANDLE t = CreateThread(nullptr, 0, watcher, nullptr, 0, nullptr)) CloseHandle(t);
    host->log(host->ctx, VISE_LOG_INFO, sv("bhm-alarm-guard: vault alarm hook active"));
    note("hook active on RVA 0x%llX", static_cast<unsigned long long>(kTriggerAlarmRva));
    return VISE_OK;
}
