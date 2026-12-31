// bhm-heist.asi - part of Bank Heist Mod: helpers for the Sinfrontera National Bank that a script cannot do.
//
// 1. Map card. The pause map asks "which place is this marker on?" (_FIND_BLIP_LOCATION..), lights that place up
//    (_SET_HIGHLIGHTED_LOCATION) and reads the card from it (_TRY_GET_LOCATION_DISPLAY_INFO). Our bank has no such place, so for
//    our own marker, and only for it, this answers with a real bank's place, then swaps the two text labels and the place
//    that is lit up. The "take value" comes from _GET_NAMED_ROBBERY_SITE_LOCATION; right after the map asked for our marker its two
//    numbers are changed too (a real robbery asks the same function, so never at any other time). Banks of the game that got a
//    vault from us show it on their own card in the same way: vault row, check mark, take value. The way was found by SideMissionMarkers (Copyright (c) 2026 Peron4TheWin, MIT).
// 2. Bigger bag. The bag's room comes from the size group of what is in it. While the script says so (inside our heist), marked
//    loot counts as a smaller group. From IncreasedStashBagSize (Copyright (c) 2026 Peron4TheWin, MIT) and its VISE port;
//    changed here: the size is the script's choice, and it counts only for a few seconds after the script last asked for it.
//
// 3. The message "<bank> is currently closed due to a robbery or nearby disturbance" at that bank: only this one message is
//    turned down, and only while the script says she is there. It also notes which cooldown the game asks for there (log only).
//
// 4. Whole stacks: one press takes a whole stack of the script's money into the bag, as it does with the game's own.
//
// 5. Badges in the game's own icon row under the wanted stars (setting badge_row = "game"). The row is part of the game's
//    HUD and has fixed places; five of them light up through the UI data ScriptDatastoreRoot.wantedInfo.has<X>Heat, which
//    the game's scripts write with _DATABINDING_WRITE_DATA_BOOL and nothing reads back (no script reads them, no game code
//    knows their names). For each badge the script shows, a place the game does not use is lit and its picture (the
//    UIImage's TiledTextureId, a 64-bit picture key) is swapped for the badge's picture, so the HUD draws it itself, in its
//    own layer, size and spacing. When the game wants that place it gets it back at once. Nothing of the game's wanted or
//    heat logic is touched. If any check fails, the script draws its badges as before.
//
// The script talks to it with the event "bhm_heist" about once a second. Without the script everything runs as in the plain
// game. Nothing is written to files or to the save. Log lines go to vise.log.

#include <vise.hpp>

#ifdef _WIN32
#define WIN32_LEAN_AND_MEAN
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#endif

#include <algorithm>
#include <atomic>
#include <chrono>
#include <cstdarg>
#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <mutex>
#include <string_view>
#include <vector>

namespace {

bool field(std::string_view json, std::string_view key, uint32_t& out) noexcept;
constexpr const char* kName = "bhm-heist";
constexpr const char* kVersion = "0.8.0";
constexpr uint32_t kGameBuildTimestamp = 1794606036u; // GTA VI 1.0.2.1
constexpr uint32_t kClosedLabel = 0x5D143BBFu;        // "~1~ is currently closed due to a robbery or nearby disturbance."
// while she is at the bank the script gives that label these words: not to be seen, but to be known again in any language
constexpr char kClosedMark[] = "\xC2\xA0\xC2\xA0 \xC2\xA0\xC2\xA0";
constexpr int32_t kLootCategoryCount = 0x13;          // the query the bag's room is worked out with
constexpr int64_t kBagFreshMs = 20000;

// A native's handler takes one pointer: +0 the arguments, +8 the results, both 8-byte cells
struct Call {
    uint64_t* args;
    uint64_t* result;
};
using Handler = void(void*);

enum HookId { kFind, kFindIndex, kLight, kInfo, kAttrInt, kAttrHash, kTag, kTip, kCool, kWorth, kState, kStateBit, kModAdd, kModDrop, kStyleAdd, kStyleSet, kBank, kUse,
              kAddBox, kAddBool, kAddInt, kRemove, kPutBool, kPutInt, kImage, kHooks };
constexpr int kRowFirstHook = kAddBox; // the hooks of the icon row (5.), all or none
struct HookSpec {
    const char* what;
    uint64_t rva;
    Handler* original;
    bool on;
};
void on_find(void*);
void on_find_index(void*);
void on_light(void*);
void on_info(void*);
void on_attr_int(void*);
void on_attr_hash(void*);
void on_tag(void*);
void on_tip(void*);
void on_cool(void*);
void on_worth(void*);
void on_state(void*);
void on_state_bit(void*);
void on_mod_add(void*);
void on_mod_drop(void*);
void on_style_add(void*);
void on_style_set(void*);
void on_bank(void*);
void on_use(void*);
void on_add_box(void*);
void on_add_bool(void*);
void on_add_int(void*);
void on_remove(void*);
void on_put_bool(void*);
void on_put_int(void*);
uint64_t on_image(void* image, void* list, void* flags);
HookSpec g_hook[kHooks] = {
    {"marker to place", 0x03CD0560u, nullptr, false},       // MISC::_FIND_BLIP_LOCATION
    {"marker to place + index", 0x03CD0510u, nullptr, false}, // MISC::_FIND_BLIP_LOCATION_AND_INDEX
    {"light a place up", 0x03E907E0u, nullptr, false},      // _SET_HIGHLIGHTED_LOCATION
    {"card words", 0x04509C50u, nullptr, false},            // MISC::_TRY_GET_LOCATION_DISPLAY_INFO
    {"card numbers", 0x03CD18A0u, nullptr, false},          // _GET_DISCOVERABLE_LOCATION_ATTRIBUTE_AS_INT
    {"card names", 0x03CD1900u, nullptr, false},            // _GET_DISCOVERABLE_LOCATION_ATTRIBUTE_HASH
    {"bag size", 0x03E8CA20u, nullptr, false},              // _ITEMDATABASE_DOES_ITEM_HAVE_ANY_TAG
    {"closed message", 0x044C1970u, nullptr, false},        // HUD::_PLAY_HUD_MESSAGE_04
    {"cooldown", 0x04A96770u, nullptr, false},              // MISC::_TRY_GET_COOLDOWN_EXPIRY_TIME (only watched)
    {"take value", 0x04469150u, nullptr, false},            // SCRIPT::_GET_NAMED_ROBBERY_SITE_LOCATION
    {"check marks", 0x03CD33E0u, nullptr, false},           // MISC::_GET_STATE_FLAGS_OF_CONTENT_LOCATION
    {"check marks, one", 0x03CD4AC0u, nullptr, false},      // MISC::_IS_STATE_FLAG_OF_CONTENT_LOCATION_SET
    {"icon extra on", 0x044BC2F0u, nullptr, false},         // BLIP_ADD_MODIFIER (only watched: which one is the clock?)
    {"icon extra off", 0x044BC550u, nullptr, false},        // BLIP_REMOVE_MODIFIER (only watched)
    {"icon style on", 0x044BC350u, nullptr, false},         // _BLIP_ADD_STYLE (only watched)
    {"icon style", 0x044BC630u, nullptr, false},            // _BLIP_SET_STYLE (only watched)
    {"whole stacks", 0x03E89A60u, nullptr, false},          // adds one change request to an item collection
    {"new item", 0x03E89B20u, nullptr, false},              // _INVENTORY_CONSUME_ITEM_REQUEST (only watched: a new bag)
    {"icon row: new data group", 0x044BBE70u, nullptr, false}, // _DATABINDING_ADD_DATA_CONTAINER_FROM_PATH_BY_HASH (only watched)
    {"icon row: new switch", 0x044BBD50u, nullptr, false},  // _DATABINDING_ADD_DATA_BOOL_BY_HASH (only watched)
    {"icon row: new number", 0x044BBF30u, nullptr, false},  // _DATABINDING_ADD_DATA_INT_BY_HASH (only watched)
    {"icon row: data gone", 0x044CD300u, nullptr, false},   // _DATABINDING_REMOVE_DATA_ENTRY (only watched)
    {"icon row: switch", 0x044CE600u, nullptr, false},      // _DATABINDING_WRITE_DATA_BOOL
    {"icon row: number", 0x044CE6A0u, nullptr, false},      // _DATABINDING_WRITE_DATA_INT
    {"icon row: picture", 0x022CAA20u, nullptr, false},     // UIImage update (its class table +0xF8)
};
Handler* const kDetour[kHooks] = {on_find, on_find_index, on_light, on_info, on_attr_int, on_attr_hash, on_tag, on_tip, on_cool, on_worth, on_state, on_state_bit, on_mod_add, on_mod_drop, on_style_add, on_style_set, on_bank, on_use,
                                  on_add_box, on_add_bool, on_add_int, on_remove, on_put_bool, on_put_int, reinterpret_cast<Handler*>(&on_image)};
// the first bytes of the row's functions in 1.0.2.1: VISE hooks them only if they match
constexpr uint8_t kBoxStart[] = {0x56, 0x57, 0x48, 0x83, 0xEC, 0x28, 0x83, 0x79, 0x10, 0x00, 0x48, 0x89, 0xCE, 0x78, 0x34};
constexpr uint8_t kBoolStart[] = {0x56, 0x57, 0x48, 0x83, 0xEC, 0x28, 0x83, 0x79, 0x10, 0x00, 0x48, 0x89, 0xCE, 0x78, 0x3B};
constexpr uint8_t kIntStart[] = {0x56, 0x57, 0x48, 0x83, 0xEC, 0x28, 0x83, 0x79, 0x10, 0x00, 0x48, 0x89, 0xCE, 0x78, 0x37};
constexpr uint8_t kRemoveStart[] = {0x56, 0x57, 0x48, 0x83, 0xEC, 0x28, 0x83, 0x79, 0x10, 0x00, 0x48, 0x89, 0xCE, 0x78, 0x27};
constexpr uint8_t kPutBoolStart[] = {0x56, 0x57, 0x48, 0x83, 0xEC, 0x28, 0x83, 0x79, 0x10, 0x00, 0x48, 0x89, 0xCE, 0x78, 0x2E};
constexpr uint8_t kPutIntStart[] = {0x56, 0x57, 0x48, 0x83, 0xEC, 0x28, 0x83, 0x79, 0x10, 0x00, 0x48, 0x89, 0xCE, 0x78, 0x2A};
constexpr uint8_t kImageStart[] = {0x41, 0x57, 0x41, 0x56, 0x41, 0x54, 0x56, 0x57, 0x53, 0x48, 0x83, 0xEC, 0x58, 0x4C, 0x89, 0xC3, 0x48, 0x89, 0xD7, 0x48, 0x89, 0xCE};

vise::Host g_host{nullptr};
vise_handle_t g_sub{}, g_sub_stacks{}, g_sub_places{};

// from the script
std::atomic<uint32_t> g_blip{0}, g_place{0}, g_name{0}, g_desc{0}, g_lit{0};
std::atomic<bool> g_bag{false}, g_here{false};
std::atomic<uint32_t> g_group{0};
std::atomic<int64_t> g_bag_until{0};
// how often the game asked for the room something takes in the bag, what it got, and how often the script's word was too old
std::atomic<uint32_t> g_tag_notes{0};
std::atomic<uint32_t> g_looks{0}, g_small{0}, g_stale{0}, g_most{0};
uint64_t g_base = 0;
// the take value: which question, where its two numbers are in the answer (cell + 1, 0 = not known), what they become
std::atomic<uint32_t> g_worth_id{0}, g_lo_at{0}, g_hi_at{0}, g_lo{0}, g_hi{0};
// the map's last question was about our marker, and when
std::atomic<bool> g_ours{false};
std::atomic<int64_t> g_ours_at{0};
constexpr int64_t kCardMs = 1500;
// the place's state flags on our card: these bits are taken away, those put in (which part of the bank is robbed)
std::atomic<uint32_t> g_state_off{0}, g_state_on{0};
constexpr uint32_t kWorthCells = 64;

// Real banks whose vault is ours. The one the map asked for last is kept as numbers, the hooks look only at those
struct Place {
    uint32_t place = 0, id = 0, robbed = 0, add = 0;
};
constexpr uint32_t kHas = 0xC24C3F65u, kHasVault = 4u; // what the bank has: drawer 1, safe 2, vault 4
constexpr uint32_t kVaultType = 0xE23067E6u;
constexpr uint32_t kVaultBit = 1u << 11;
std::mutex g_places_lock;
std::vector<Place> g_places;
std::atomic<uint32_t> g_real{0}, g_real_id{0}, g_real_robbed{0}, g_real_add{0}, g_vault_type{0};
std::atomic<int64_t> g_real_at{0};
std::atomic<bool> g_worth_float{false};

int64_t now_ms() noexcept
{
    return std::chrono::duration_cast<std::chrono::milliseconds>(std::chrono::steady_clock::now().time_since_epoch()).count();
}

// What happened inside the hooks is kept here and logged later from the script tick: a hook must not log
struct Note {
    std::atomic<uint32_t> ready{0};
    char kind;
    uint32_t a, b, c;
};
constexpr uint32_t kNotes = 512;
Note g_note[kNotes];
std::atomic<uint32_t> g_notes{0};
uint32_t g_told = 0;

bool note(char kind, uint32_t a, uint32_t b, uint32_t c) noexcept
{
    const uint32_t have = g_notes.load(std::memory_order_acquire);
    for (uint32_t i = 0; i < have && i < kNotes; ++i) { // each thing once
        const Note& n = g_note[i];
        if (n.ready.load(std::memory_order_acquire) && n.kind == kind && n.a == a && n.b == b && (kind != 'Q' || n.c == c)) return false;
    }
    const uint32_t i = g_notes.fetch_add(1, std::memory_order_acq_rel);
    if (i >= kNotes) {
        g_notes.store(kNotes, std::memory_order_release);
        return false;
    }
    g_note[i].kind = kind;
    g_note[i].a = a;
    g_note[i].b = b;
    g_note[i].c = c;
    g_note[i].ready.store(1, std::memory_order_release);
    return true;
}

// The same for things whose order counts: every one, not each once
struct Step {
    char kind;
    uint32_t a, b, c;
};
std::mutex g_step_lock;
std::vector<Step> g_step;
void step(char kind, uint32_t a, uint32_t b, uint32_t c) noexcept
{
    std::lock_guard<std::mutex> lk(g_step_lock);
    if (g_step.size() < 512) g_step.push_back({kind, a, b, c});
}

void logf(vise_log_level_t level, const char* fmt, ...)
{
    char line[320];
    const int head = std::snprintf(line, sizeof line, "%s: ", kName);
    va_list ap;
    va_start(ap, fmt);
    std::vsnprintf(line + head, sizeof line - static_cast<size_t>(head), fmt, ap);
    va_end(ap);
    g_host.log(level, line);
}

bool is_pointer(uint64_t v) noexcept { return v >= 0x10000u && v < 0x0000800000000000u; }

// Copies memory that may not be there: false instead of a crash
bool peek(uint64_t from, void* to, size_t count) noexcept
{
    if (!is_pointer(from)) return false;
#ifdef _WIN32
    SIZE_T got = 0;
    return ReadProcessMemory(GetCurrentProcess(), reinterpret_cast<const void*>(static_cast<uintptr_t>(from)), to, count, &got) && got == count;
#else
    std::memcpy(to, reinterpret_cast<const void*>(static_cast<uintptr_t>(from)), count); // test build
    return true;
#endif
}

// ---------------------------------------------------------------- the map
bool answer_find(Call* call) noexcept
{
    const uint32_t ours = g_blip.load(std::memory_order_relaxed), place = g_place.load(std::memory_order_relaxed);
    const bool hit = ours != 0 && place != 0 && call && call->args && call->result &&
                     static_cast<uint32_t>(call->args[0]) == ours;
    g_ours.store(hit, std::memory_order_relaxed);
    if (!hit) return false;
    call->result[0] = place; // index 0
    g_ours_at.store(now_ms(), std::memory_order_relaxed);
    note('F', ours, place, 0);
    return true;
}
void real_find(HookId hook, void* c)
{
    const Call* const call = static_cast<const Call*>(c);
    g_hook[hook].original(c);
    const uint32_t place = call && call->result ? static_cast<uint32_t>(call->result[0]) : 0;
    Place hit;
    if (place != 0) {
        std::lock_guard<std::mutex> lk(g_places_lock);
        for (const Place& p : g_places) if (p.place == place) hit = p;
    }
    g_real_id.store(hit.id, std::memory_order_relaxed);
    g_real_robbed.store(hit.robbed, std::memory_order_relaxed);
    g_real_add.store(hit.add, std::memory_order_relaxed);
    g_real_at.store(now_ms(), std::memory_order_relaxed);
    g_real.store(hit.place, std::memory_order_relaxed);
}
void on_find(void* c)
{
    if (!answer_find(static_cast<Call*>(c))) real_find(kFind, c);
    else g_real.store(0, std::memory_order_relaxed);
}
void on_find_index(void* c)
{
    if (!answer_find(static_cast<Call*>(c))) real_find(kFindIndex, c);
    else g_real.store(0, std::memory_order_relaxed);
}
bool real_fresh() noexcept { return g_real.load(std::memory_order_relaxed) != 0 && now_ms() - g_real_at.load(std::memory_order_relaxed) < kCardMs; }
bool real_now(const Call* call) noexcept
{
    return real_fresh() && call && call->args && static_cast<uint32_t>(call->args[0]) == g_real.load(std::memory_order_relaxed);
}
bool ours_now(const Call* call) noexcept
{
    return g_ours.load(std::memory_order_relaxed) && call && call->args &&
           static_cast<uint32_t>(call->args[0]) == g_place.load(std::memory_order_relaxed);
}
void on_light(void* c)
{
    Call* const call = static_cast<Call*>(c);
    if (!ours_now(call)) {
        g_hook[kLight].original(c);
        return;
    }
    const uint64_t was = call->args[0];
    const uint32_t lit = g_lit.load(std::memory_order_relaxed);
    note('L', static_cast<uint32_t>(was), lit, 0);
    call->args[0] = lit;
    g_hook[kLight].original(c);
    call->args[0] = was;
}
void on_info(void* c)
{
    Call* const call = static_cast<Call*>(c);
    const bool ours = ours_now(call);
    const uint64_t out = ours ? call->args[2] : 0;
    g_hook[kInfo].original(c);
    if (!ours || !call->result || (call->result[0] & 0xFFu) == 0 || !is_pointer(out)) return;
    uint32_t w[8];
    std::memcpy(w, reinterpret_cast<const void*>(static_cast<uintptr_t>(out)), sizeof w);
    note('I', w[2], w[3], static_cast<uint32_t>(call->args[1]));
    // cell 2 = the place's name, cell 3 = the text under it (seen in game, 2026-12-27)
    if (const uint32_t v = g_name.load(std::memory_order_relaxed)) w[2] = v;
    if (const uint32_t v = g_desc.load(std::memory_order_relaxed)) w[3] = v;
    std::memcpy(reinterpret_cast<void*>(static_cast<uintptr_t>(out)), w, sizeof w);
}
void watch(void* c, HookId id, char kind)
{
    Call* const call = static_cast<Call*>(c);
    const bool ours = ours_now(call);
    const uint32_t attr = ours ? static_cast<uint32_t>(call->args[1]) : 0;
    g_hook[id].original(c);
    if (ours && call->result) note(kind, attr, 0, static_cast<uint32_t>(call->result[0]));
}
void on_attr_int(void* c)
{
    Call* const call = static_cast<Call*>(c);
    const uint32_t place = call && call->args && static_cast<uint32_t>(call->args[1]) == kHas ? static_cast<uint32_t>(call->args[0]) : 0;
    const bool real = place != 0 && real_now(call);
    watch(c, kAttrInt, 'N');
    if (place == 0 || !call->result) return;
    const uint32_t was = static_cast<uint32_t>(call->result[0]);
    if (real) call->result[0] = (call->result[0] & ~0xFFFFFFFFull) | (was | kHasVault);
    note('P', place, was | (real ? 0x100u : 0u), 0);
}
void on_attr_hash(void* c)
{
    Call* const call = static_cast<Call*>(c);
    const bool real = real_now(call) && static_cast<uint32_t>(call->args[1]) == kVaultType;
    watch(c, kAttrHash, 'H');
    const uint32_t type = g_vault_type.load(std::memory_order_relaxed);
    if (real && type != 0 && call->result && static_cast<uint32_t>(call->result[0]) == 0) call->result[0] = type;
}

// one number of the take value, more by what lies in our vault
void add_worth(uint8_t* cell, uint32_t add) noexcept
{
    if (g_worth_float.load(std::memory_order_relaxed)) {
        float f;
        std::memcpy(&f, cell, 4);
        f += static_cast<float>(add);
        std::memcpy(cell, &f, 4);
    } else {
        uint32_t v;
        std::memcpy(&v, cell, 4);
        v += add;
        std::memcpy(cell, &v, 4);
    }
}
bool real_worth(Call* call)
{
    const uint32_t lo_at = g_lo_at.load(std::memory_order_relaxed), hi_at = g_hi_at.load(std::memory_order_relaxed);
    const uint32_t id = g_real_id.load(std::memory_order_relaxed), add = g_real_add.load(std::memory_order_relaxed);
    if (!real_fresh() || !call || !call->args || id == 0 || static_cast<uint32_t>(call->args[0]) != id) return false;
    const uint64_t vault = call->args[2], out = call->args[4];
    if (static_cast<uint32_t>(vault) == g_vault_type.load(std::memory_order_relaxed)) call->args[2] = 0; // the game knows no vault here
    g_hook[kWorth].original(call);
    call->args[2] = vault;
    if (lo_at == 0 || hi_at == 0 || lo_at > kWorthCells || hi_at > kWorthCells || !call->result || (call->result[0] & 0xFFu) == 0 || !is_pointer(out)) return true;
    auto* const cell = reinterpret_cast<uint8_t*>(static_cast<uintptr_t>(out));
    uint32_t was[2];
    std::memcpy(&was[0], cell + (lo_at - 1) * 4, 4);
    std::memcpy(&was[1], cell + (hi_at - 1) * 4, 4);
    note('w', was[0], was[1], static_cast<uint32_t>(vault));
    add_worth(cell + (lo_at - 1) * 4, add);
    add_worth(cell + (hi_at - 1) * 4, add);
    note('W', g_real.load(std::memory_order_relaxed), add, 0);
    return true;
}

void on_worth(void* c)
{
    Call* const call = static_cast<Call*>(c);
    if (real_worth(call)) return;
    const uint32_t id = g_worth_id.load(std::memory_order_relaxed);
    const uint32_t lo_at = g_lo_at.load(std::memory_order_relaxed), hi_at = g_hi_at.load(std::memory_order_relaxed);
    const bool ours = id != 0 && lo_at != 0 && hi_at != 0 && lo_at <= kWorthCells && hi_at <= kWorthCells && call && call->args &&
                      g_ours.load(std::memory_order_relaxed) && static_cast<uint32_t>(call->args[0]) == id &&
                      now_ms() - g_ours_at.load(std::memory_order_relaxed) < kCardMs;
    const uint64_t out = ours ? call->args[4] : 0;
    g_hook[kWorth].original(c);
    if (!ours || !call->result || (call->result[0] & 0xFFu) == 0 || !is_pointer(out)) return;
    auto* const cell = reinterpret_cast<uint8_t*>(static_cast<uintptr_t>(out));
    uint32_t was[2];
    std::memcpy(&was[0], cell + (lo_at - 1) * 4, 4);
    std::memcpy(&was[1], cell + (hi_at - 1) * 4, 4);
    const uint32_t lo = g_lo.load(std::memory_order_relaxed), hi = g_hi.load(std::memory_order_relaxed);
    std::memcpy(cell + (lo_at - 1) * 4, &lo, 4);
    std::memcpy(cell + (hi_at - 1) * 4, &hi, 4);
    note('V', was[0], was[1], hi);
}

// Only right after the map asked for our marker: the real bank whose rows we borrow keeps its state
bool ours_fresh(const Call* call) noexcept
{
    return ours_now(call) && now_ms() - g_ours_at.load(std::memory_order_relaxed) < kCardMs;
}
void on_state(void* c)
{
    Call* const call = static_cast<Call*>(c);
    const bool ours = ours_fresh(call), real = real_now(call);
    g_hook[kState].original(c);
    if (real && call->result) {
        if (g_real_robbed.load(std::memory_order_relaxed)) call->result[0] |= kVaultBit;
        else call->result[0] &= ~static_cast<uint64_t>(kVaultBit);
    }
    if (!ours || !call->result) return;
    const uint32_t was = static_cast<uint32_t>(call->result[0]);
    const uint32_t now = (was & ~g_state_off.load(std::memory_order_relaxed)) | g_state_on.load(std::memory_order_relaxed);
    call->result[0] = (call->result[0] & ~0xFFFFFFFFull) | now;
    note('S', was, now, 0);
}
void on_state_bit(void* c)
{
    Call* const call = static_cast<Call*>(c);
    const bool ours = ours_fresh(call), real = real_now(call);
    const uint32_t bit = ours || real ? static_cast<uint32_t>(call->args[1]) : 0;
    g_hook[kStateBit].original(c);
    if (real && call->result && bit < 32 && (1u << bit) == kVaultBit) call->result[0] = g_real_robbed.load(std::memory_order_relaxed) ? 1 : 0;
    if (!ours || !call->result) return;
    const uint32_t was = static_cast<uint32_t>(call->result[0] & 1u);
    if (bit < 32) {
        const uint32_t mask = 1u << bit;
        if (g_state_on.load(std::memory_order_relaxed) & mask) call->result[0] = 1;
        else if (g_state_off.load(std::memory_order_relaxed) & mask) call->result[0] = 0;
    }
    note('s', bit, was, static_cast<uint32_t>(call->result[0]));
}

// ---------------------------------------------------------------- the bag
void on_tag(void* c)
{
    Call* const call = static_cast<Call*>(c);
    int32_t* out = nullptr;
    uint32_t item = 0;
    if (call && call->args && static_cast<int32_t>(static_cast<uint32_t>(call->args[2])) == kLootCategoryCount &&
        is_pointer(call->args[3])) {
        g_looks.fetch_add(1, std::memory_order_relaxed);
        if (g_bag.load(std::memory_order_relaxed)) {
            if (now_ms() < g_bag_until.load(std::memory_order_relaxed)) {
                item = static_cast<uint32_t>(call->args[0]);
                out = reinterpret_cast<int32_t*>(static_cast<uintptr_t>(call->args[3]));
            } else
                g_stale.fetch_add(1, std::memory_order_relaxed);
        }
    }
    const bool here = g_here.load(std::memory_order_relaxed) && call && call->args && call->result;
    const uint32_t asked = here ? static_cast<uint32_t>(call->args[0]) : 0, count = here ? static_cast<uint32_t>(call->args[2]) : 0;
    const uint64_t answer = here ? call->args[3] : 0;
    g_hook[kTag].original(c);
    if (here) {
        uint32_t v = 0;
        const bool yes = (call->result[0] & 0xFFu) != 0;
        if (yes) peek(answer, &v, sizeof v);
        if (g_tag_notes.load(std::memory_order_relaxed) < 120 && note('G', asked, count * 2u + (yes ? 1u : 0u), v)) g_tag_notes.fetch_add(1, std::memory_order_relaxed);
    }
    if (!out || !call->result || (call->result[0] & 0xFFu) == 0) return;
    const int32_t was = *out, want = static_cast<int32_t>(g_group.load(std::memory_order_relaxed));
    if (was > want) *out = want; // never bigger than in the plain game
    g_small.fetch_add(1, std::memory_order_relaxed);
    if (static_cast<uint32_t>(was) > g_most.load(std::memory_order_relaxed) && was < 100) g_most.store(static_cast<uint32_t>(was), std::memory_order_relaxed);
    note('B', item, static_cast<uint32_t>(was), static_cast<uint32_t>(*out));
}

// ---------------------------------------------------------------- which extras does the game put on its icons?
void watch_icon(HookId hook, uint32_t kind, void* c) noexcept
{
    const Call* const call = static_cast<const Call*>(c);
    const bool ok = call && call->args;
    const uint32_t blip = ok ? static_cast<uint32_t>(call->args[0]) : 0, what = ok ? static_cast<uint32_t>(call->args[1]) : 0;
    g_hook[hook].original(c);
    if (ok && what != 0 && blip != 0 && blip != g_blip.load(std::memory_order_relaxed)) note('M', what, kind, blip);
}
void on_mod_add(void* c) { watch_icon(kModAdd, 0, c); }
void on_mod_drop(void* c) { watch_icon(kModDrop, 1, c); }
void on_style_add(void* c) { watch_icon(kStyleAdd, 2, c); }
void on_style_set(void* c) { watch_icon(kStyleSet, 3, c); }

// ---------------------------------------------------------------- whole stacks
// The vault's money is made by the script: single pieces. The game's own stacks go into the bag as one batch of five, ours
// would go in one by one. The script says which pieces are one stack; when the game banks one of them, its request is sent
// again for the others, into the same batch. The game's own block is used (item +0x14, piece +0x18) and put back after.
struct FullCall {
    uint64_t* args;
    uint64_t* result;
    int32_t count;
    int32_t reserved;
};
constexpr uint32_t kReason = 0xC53CD33Bu; // block +0x08 of every money pickup
constexpr uint32_t kBag = 0x273D6E6Fu;    // the item a new stash bag is
constexpr uint32_t kLoot = 0x0537AEB1u;   // block +0x10, joaat("loot")
struct Piece {
    uint8_t id[16];
};
struct Stack {
    uint32_t id = 0, item = 0;
    int n = 0;
    Piece piece[5];
};
std::mutex g_stack_lock;
std::vector<Stack> g_stack, g_stack_new;
std::vector<uint32_t> g_stack_used;

void on_bank(void* c)
{
    g_hook[kBank].original(c);
    FullCall* const call = static_cast<FullCall*>(c);
    if (!call || !call->args || call->count < 2) return;
    uint8_t head[0x28];
    if (!peek(call->args[1], head, sizeof head)) return;
    uint32_t reason, loot, item;
    std::memcpy(&reason, head + 0x08, 4);
    std::memcpy(&loot, head + 0x10, 4);
    std::memcpy(&item, head + 0x14, 4);
    const bool here = g_here.load(std::memory_order_relaxed);
    uint32_t why = reason != kReason || loot != kLoot ? 1u : 0u, known = 0;
    if (why && here) step('Q', reason, loot, item);
    if (why) return;
    Stack hit;
    {
        std::lock_guard<std::mutex> lk(g_stack_lock);
        for (const Stack& s : g_stack)
            for (int i = 0; i < s.n; ++i)
                if (std::memcmp(s.piece[i].id, head + 0x18, 16) == 0) hit = s;
        known = static_cast<uint32_t>(g_stack.size());
        if (hit.n == 0) why = 2; // the game's own money
        for (const uint32_t u : g_stack_used) if (hit.n != 0 && u == hit.id) why = 3;
        if (!why) g_stack_used.push_back(hit.id);
    }
    if (why && here) step('q', why, known, item);
    if (why) return;
    uint8_t* const block = reinterpret_cast<uint8_t*>(static_cast<uintptr_t>(call->args[1]));
    uint32_t added = 0;
    for (int i = 0; i < hit.n; ++i) {
        if (std::memcmp(hit.piece[i].id, head + 0x18, 16) == 0) continue;
        std::memcpy(block + 0x14, &hit.item, 4);
        std::memcpy(block + 0x18, hit.piece[i].id, 16);
        alignas(16) uint64_t args[8] = {call->args[0], call->args[1]};
        alignas(16) uint64_t result[8] = {};
        FullCall again{args, result, call->count, call->reserved};
        g_hook[kBank].original(&again);
        ++added;
    }
    std::memcpy(block + 0x14, head + 0x14, 0x14);
    step('R', hit.id, added + 1, 0);
}
void on_use(void* c)
{
    const Call* const call = static_cast<const Call*>(c);
    uint8_t head[0x18];
    if (g_here.load(std::memory_order_relaxed) && call && call->args && peek(call->args[1], head, sizeof head)) {
        uint32_t reason, item;
        std::memcpy(&reason, head + 0x08, 4);
        std::memcpy(&item, head + 0x14, 4);
        if (reason == kReason && item == kBag) step('U', 0, 0, 0);
    }
    g_hook[kUse].original(c);
}

// "g": "1F=7465B636:<32 hex>,<32 hex>;20=.." (number of the stack = item : its pieces); "s" = the first part, "e" = the last
void VISE_CALL on_stacks(void*, vise_str_view_t, vise_str_view_t payload)
{
    std::string_view j = payload.data ? std::string_view(payload.data, payload.len) : std::string_view();
    const auto hex = [](char ch) -> int { return ch >= '0' && ch <= '9' ? ch - '0' : ch >= 'A' && ch <= 'F' ? ch - 'A' + 10 : ch >= 'a' && ch <= 'f' ? ch - 'a' + 10 : -1; };
    std::lock_guard<std::mutex> lk(g_stack_lock);
    if (j.find("\"s\"") != std::string_view::npos) g_stack_new.clear();
    size_t at = j.find("\"g\"");
    if (at != std::string_view::npos && (at = j.find('"', j.find(':', at))) != std::string_view::npos) {
        std::string_view g = j.substr(at + 1);
        g = g.substr(0, g.find('"'));
        while (!g.empty() && g_stack_new.size() < 200) {
            std::string_view one = g.substr(0, g.find(';'));
            g = one.size() < g.size() ? g.substr(one.size() + 1) : std::string_view();
            Stack st;
            size_t i = 0;
            for (; i < one.size() && hex(one[i]) >= 0; ++i) st.id = st.id * 16u + static_cast<uint32_t>(hex(one[i]));
            if (i >= one.size() || one[i] != '=') continue;
            for (++i; i < one.size() && hex(one[i]) >= 0; ++i) st.item = st.item * 16u + static_cast<uint32_t>(hex(one[i]));
            while (i < one.size() && st.n < 5 && i + 33 <= one.size()) {
                ++i;
                bool ok = true;
                for (int b = 0; b < 16; ++b) {
                    const int hi = hex(one[i + static_cast<size_t>(b) * 2]), lo = hex(one[i + static_cast<size_t>(b) * 2 + 1]);
                    if (hi < 0 || lo < 0) ok = false;
                    else st.piece[st.n].id[b] = static_cast<uint8_t>(hi * 16 + lo);
                }
                if (!ok) break;
                ++st.n;
                i += 32;
            }
            if (st.n > 0 && st.item != 0) g_stack_new.push_back(st);
        }
    }
    if (j.find("\"e\"") != std::string_view::npos) {
        g_stack.swap(g_stack_new);
        g_stack_new.clear();
    }
}

// {"vt":"57FF90E7","fl":"1","p":"07B6E194:E2607C48:1:1D4C0;.."}: a vault's kind, are the take numbers floats, then place : its
// question for the take value : robbed : dollars in the vault
void VISE_CALL on_places(void*, vise_str_view_t, vise_str_view_t payload)
{
    const std::string_view j = payload.data ? std::string_view(payload.data, payload.len) : std::string_view();
    uint32_t v = 0;
    if (field(j, "vt", v)) g_vault_type.store(v, std::memory_order_relaxed);
    if (field(j, "fl", v)) g_worth_float.store(v != 0, std::memory_order_relaxed);
    size_t at = j.find("\"p\"");
    if (at == std::string_view::npos || (at = j.find('"', at + 3)) == std::string_view::npos) return;
    std::vector<Place> now;
    uint32_t cell[4] = {};
    int n = 0;
    for (++at; at < j.size() && now.size() < 64; ++at) {
        const char ch = j[at];
        const int d = ch >= '0' && ch <= '9' ? ch - '0' : ch >= 'A' && ch <= 'F' ? ch - 'A' + 10 : -1;
        if (d >= 0) {
            cell[n] = cell[n] * 16u + static_cast<uint32_t>(d);
            continue;
        }
        if (ch == ':' && n < 3) {
            ++n;
            continue;
        }
        if (n == 3 && cell[0] != 0) now.push_back({cell[0], cell[1], cell[2], cell[3]});
        std::memset(cell, 0, sizeof cell);
        n = 0;
        if (ch != ';') break;
    }
    std::lock_guard<std::mutex> lk(g_places_lock);
    g_places.swap(now);
}

// ---------------------------------------------------------------- the closed message
bool is_closed_text(const char* text, size_t size) noexcept
{
    return std::string_view(text, size).find(std::string_view(kClosedMark, sizeof kClosedMark - 1)) != std::string_view::npos;
}
// Is it that one? The record holds the label's number or a pointer to the finished words
bool is_closed_message(uint64_t record) noexcept
{
    uint64_t cell[20];
    if (!peek(record, cell, sizeof cell)) return false;
    for (const uint64_t v : cell) {
        if (static_cast<uint32_t>(v) == kClosedLabel || static_cast<uint32_t>(v >> 32) == kClosedLabel) return true;
        uint64_t in[16];
        if (!is_pointer(v) || !peek(v, in, sizeof in)) continue;
        if (is_closed_text(reinterpret_cast<const char*>(in), sizeof in)) return true;
        for (const uint64_t w : in) {
            if (static_cast<uint32_t>(w) == kClosedLabel || static_cast<uint32_t>(w >> 32) == kClosedLabel) return true;
            char deep[96];
            if (is_pointer(w) && peek(w, deep, sizeof deep)) {
                if (is_closed_text(deep, sizeof deep)) return true;
                uint32_t d[24];
                std::memcpy(d, deep, sizeof d);
                for (const uint32_t x : d) if (x == kClosedLabel) return true;
            }
        }
    }
    return false;
}
void on_tip(void* c)
{
    Call* const call = static_cast<Call*>(c);
    if (g_here.load(std::memory_order_relaxed) && call && call->args && call->result) {
        const bool closed = is_closed_message(call->args[0]);
        uint32_t w[2] = {0, 0};
        if (!closed) peek(call->args[0], w, sizeof w);
        note('T', closed ? 1u : 0u, w[0], w[1]);
        if (closed) {
            call->result[0] = 0; // what a message that was turned down gives back
            return;
        }
    }
    g_hook[kTip].original(c);
}
void on_cool(void* c) // which cooldown keeps the bank closed?
{
    Call* const call = static_cast<Call*>(c);
    const bool here = g_here.load(std::memory_order_relaxed) && call && call->args && call->result;
    const uint32_t id = here ? static_cast<uint32_t>(call->args[0]) : 0;
    const uint64_t out = here ? call->args[1] : 0;
    g_hook[kCool].original(c);
    if (!here) return;
    uint32_t until = 0;
    const bool runs = (call->result[0] & 0xFFu) != 0;
    if (runs) peek(out, &until, sizeof until);
    note('C', id, runs ? 1u : 0u, until);
}

// ---------------------------------------------------------------- 5. badges in the game's icon row under the wanted stars
// The places of the row the game lights through wantedInfo, left to right (MV_HUD > PRE_Heat_Status_Indicators). The names are
// the UI data's own (joaat with case kept), the pictures are the game's single UI pictures (key = low 64 bits of MurmurHash3 x64-128
// of the name, the same key VISE's picture_load gives; all five are in data/ttdb/ui/ttdb_ui.ttpf, 64x64).
struct RowPlace {
    const char* what;
    uint32_t has, state;
    uint64_t picture;
};
constexpr int kPlaces = 5;
constexpr RowPlace kPlace[kPlaces] = {
    {"partner", 0xAAAD706Cu, 0xAD5E0303u, 0xE5313D9EDC38CA08ull},    // hasPartnerModeHeat, partnerModeHeatState, heat_partner
    {"outfit", 0x502368B2u, 0x57D8D3D1u, 0x778C9852D96332E3ull},     // hasOutfitHeat, outfitHeatState, heat_outfit
    {"appearance", 0x03AE2BCEu, 0xC85386A8u, 0x079EC2002BB7BB4Full}, // hasAppearanceHeat, appearanceHeatState, heat_apperance
    {"weapon", 0x4477F47Du, 0x71E3DE22u, 0x64997C28E185E481ull},     // hasWeaponHeat, weaponHeatState, heat_weapon
    {"vehicle", 0x99F720D0u, 0x733EB56Eu, 0xBE1E31370C017E5Bull},    // hasVehicleHeat, vehicleHeatState, heat_vehicle
};
constexpr int kPrefer[kPlaces] = {0, 4, 2, 1, 3}; // which free place first: the ones the game uses least inside a bank
constexpr uint32_t kWantedInfo = 0xF790A7D4u;     // "wantedInfo"
constexpr uint64_t kPutBoolNative = 0x6EFB988F547774B4ull, kPutIntNative = 0xC8994726CCA3C094ull;
// UIImage (1.0.2.1): its class table, the update (+0xF8) and the "a field changed" call (+0x168) in it; the picture key it
// is given at +0x198, the one it took (its picture reference's key) at +0x178
constexpr uint64_t kImageTable = 0x0619DBA0u, kImageUpdate = 0x022CAA20u, kImageChanged = 0x022CA4F0u;
constexpr size_t kImageKey = 0x198, kImageTook = 0x178;
constexpr uint32_t kTiledTextureId = 0x4374ABEBu; // the field's name, as the "changed" call compares it
// times on the row's own clock: it runs with the script ticks (at most 0.1 s a tick), so a pause or a hitch does not count
constexpr int64_t kRowFreshMs = 3000, kClaimLightMs = 300, kClaimGiveUpMs = 1500, kPokeMs = 500, kGiveMs = 1500;
constexpr int kRowBadges = 3, kRowGiveUps = 3, kImageNotes = 256;

using ImageUpdate = uint64_t(void*, void*, void*);
using ImageChanged = void(void*, const void*);
using ReadGame = bool(uint64_t, void*, size_t);
ImageChanged* g_changed = nullptr;
ReadGame* g_read_game = peek; // the offline test puts its own in
// -1: off (a check failed, or the script has the old badges), 0: not ready yet, 1: on, 2: given up this session
std::atomic<int> g_row{0};
std::atomic<bool> g_row_stop{false}; // the script said "old": give everything back, then take the hooks out
thread_local bool t_ours = false;     // our own writes pass the switch/number hooks untouched
std::atomic<int64_t> g_clock{0};      // ms, the row's clock

// learned when the game makes the data (scriptbase, once a session)
std::atomic<uint32_t> g_box{0};
std::atomic<uint32_t> g_has_id[kPlaces], g_state_id[kPlaces];
// for the picture swap on the UI thread: the picture each place shows now (0 = the game's) and how often that changed;
// what the images of the place took last (0 = the game's picture again) and for which change
std::atomic<uint64_t> g_show[kPlaces];
std::atomic<uint32_t> g_gen[kPlaces];
std::atomic<uint64_t> g_seen[kPlaces];
std::atomic<uint32_t> g_seen_gen[kPlaces];
std::atomic<uint32_t> g_row_images{0}; // updates of row images (any of the five places), to tell a hidden HUD from a refusal
std::atomic<uint64_t> g_known[8];      // every picture key the script ever sent

struct Slot {
    char badge = 0;        // 'A' alarm, 'C' camera, 'D' drill, 0 = the game's
    uint64_t picture = 0;
    int step = 0;          // 0 free, 1 claim (picture asked for), 2 lit, 3 give back
    int64_t since = 0;
    uint32_t images = 0;   // g_row_images when the wait began
    bool lit = false;      // we wrote "on"
    bool game_has = false; // what the game wrote last
    int32_t game_state = 0;
    bool poked = false;    // our state number differs from the game's, so the images update
    int64_t poke_at = 0;
    bool stale = false;    // an image of it may still show our picture
    bool kick = false;     // make its images update (the game lit a stale place, or its number is new)
};
struct RowWant {
    char badge;
    uint64_t picture;
};
struct RowJob {
    uint32_t id;
    bool is_bool;
    int32_t value;
    int place; // -1: a write for data that is gone or replaced
};
struct RowJobs { // a place needs at most 4 writes a tick
    RowJob job[8 * kPlaces];
    int n = 0;
    void push_back(const RowJob& j) noexcept
    {
        if (n < 8 * kPlaces) job[n++] = j;
    }
};
std::mutex g_row_lock;
Slot g_slot[kPlaces];
RowWant g_want[kRowBadges];
int g_wants = 0, g_give_ups = 0; // places that did not take a picture, in a row
int64_t g_want_at = 0;
bool g_row_ask = false;
char g_row_said[64];
RowJob g_late[2 * kPlaces]; // writes the hooks ask for, done by the next tick
int g_lates = 0;
vise_handle_t g_tick{}, g_row_hook[kHooks - kRowFirstHook]{};

int place_of_has(uint32_t id) noexcept
{
    if (id == 0) return -1;
    for (int i = 0; i < kPlaces; ++i)
        if (g_has_id[i].load(std::memory_order_relaxed) == id) return i;
    return -1;
}
int place_of_state(uint32_t id) noexcept
{
    if (id == 0) return -1;
    for (int i = 0; i < kPlaces; ++i)
        if (g_state_id[i].load(std::memory_order_relaxed) == id) return i;
    return -1;
}
bool row_learned() noexcept
{
    for (int i = 0; i < kPlaces; ++i)
        if (!g_has_id[i].load(std::memory_order_relaxed) || !g_state_id[i].load(std::memory_order_relaxed)) return false;
    return true;
}
void late(const RowJob& j) noexcept // under g_row_lock
{
    if (g_lates < 2 * kPlaces) g_late[g_lates++] = j;
}
void show(int i, uint64_t picture) noexcept // under g_row_lock
{
    g_show[i].store(picture, std::memory_order_release);
    g_gen[i].fetch_add(1, std::memory_order_acq_rel);
}
// under g_row_lock: the data behind place i is gone (removed, or made again with a new number)
void forget_place(Slot& p, int i) noexcept
{
    const bool ours = p.step != 0 || p.stale;
    show(i, 0);
    p = Slot{};
    p.stale = ours; // its images may still show our picture: put back once the game shows it again
}

// The game makes wantedInfo and its fields: note their numbers (nothing is changed)
void on_add_box(void* c)
{
    Call* const call = static_cast<Call*>(c);
    g_hook[kAddBox].original(c);
    if (g_row.load(std::memory_order_relaxed) >= 0 && call && call->args && call->result &&
        static_cast<uint32_t>(call->args[1]) == kWantedInfo && call->args[0] == 0) {
        const uint32_t id = static_cast<uint32_t>(call->result[0]);
        if (id && g_box.exchange(id, std::memory_order_relaxed) != id) note('K', id, 0, 0);
    }
}
void learn_field(Call* call, bool is_bool) noexcept
{
    if (g_row.load(std::memory_order_relaxed) < 0 || !call || !call->args || !call->result) return;
    const uint32_t box = static_cast<uint32_t>(call->args[0]), hash = static_cast<uint32_t>(call->args[1]);
    const uint32_t want = g_box.load(std::memory_order_relaxed);
    if (want && box != want) return;
    const uint32_t id = static_cast<uint32_t>(call->result[0]);
    for (int i = 0; i < kPlaces; ++i) {
        if (hash != (is_bool ? kPlace[i].has : kPlace[i].state) || id == 0) continue;
        std::atomic<uint32_t>& known = is_bool ? g_has_id[i] : g_state_id[i];
        const uint32_t old = known.load(std::memory_order_relaxed);
        {
            std::lock_guard<std::mutex> lk(g_row_lock);
            Slot& p = g_slot[i];
            if (old == id) {
                // the same field again: what we have there stays
            } else if (old == 0) {
                if (is_bool) p.game_has = static_cast<uint32_t>(call->args[2]) != 0;
                else p.game_state = static_cast<int32_t>(static_cast<uint32_t>(call->args[2]));
            } else if (is_bool) { // made again with a new number: the old switch off if it was ours, ours on again on the new one
                if (p.lit) late({old, true, 0, -1});
                p.game_has = static_cast<uint32_t>(call->args[2]) != 0;
                if (p.step == 1 || p.step == 2) {
                    p.lit = false;
                    p.step = 1;
                    p.since = g_clock.load(std::memory_order_relaxed);
                    p.images = g_row_images.load(std::memory_order_relaxed);
                } else {
                    p.lit = false;
                }
            } else { // a new number: the old one back to the game's value, the new one poked again if we need it
                if (p.poked) late({old, false, p.game_state, -1});
                p.poked = false;
                p.game_state = static_cast<int32_t>(static_cast<uint32_t>(call->args[2]));
                if (p.step != 0 || p.stale) p.kick = true;
            }
            known.store(id, std::memory_order_relaxed);
        }
        if (old != id) note(is_bool ? 'h' : 'x', static_cast<uint32_t>(i), id, 0);
    }
}
void on_add_bool(void* c)
{
    g_hook[kAddBool].original(c);
    learn_field(static_cast<Call*>(c), true);
}
void on_add_int(void* c)
{
    g_hook[kAddInt].original(c);
    learn_field(static_cast<Call*>(c), false);
}
// The game removes data (a save is loaded, a session ends): forget the numbers that went with it
void on_remove(void* c)
{
    Call* const call = static_cast<Call*>(c);
    const uint32_t id = g_row.load(std::memory_order_relaxed) >= 0 && call && call->args ? static_cast<uint32_t>(call->args[0]) : 0;
    g_hook[kRemove].original(c);
    if (id == 0) return;
    const bool box = id == g_box.load(std::memory_order_relaxed);
    bool hit = box;
    std::lock_guard<std::mutex> lk(g_row_lock);
    for (int i = 0; i < kPlaces; ++i) {
        const bool has = g_has_id[i].load(std::memory_order_relaxed) == id, state = g_state_id[i].load(std::memory_order_relaxed) == id;
        if (!box && !has && !state) continue;
        hit = true;
        if (box || has) g_has_id[i].store(0, std::memory_order_relaxed);
        if (box || state) g_state_id[i].store(0, std::memory_order_relaxed);
        forget_place(g_slot[i], i);
    }
    if (box) g_box.store(0, std::memory_order_relaxed);
    if (hit) {
        int one = 1;
        g_row.compare_exchange_strong(one, 0); // ready again once the game makes the data again
        if (box) { // a new session (a save is loaded): a give-up of the last one does not count
            int gave_up = 2;
            if (g_row.compare_exchange_strong(gave_up, 0)) g_give_ups = 0;
        }
        note('D', id, box ? 1u : 0u, 0);
    }
}

// The game writes one of the five switches or numbers: remember its wish; while a badge holds the place, ours stays on
void on_put_bool(void* c)
{
    Call* const call = static_cast<Call*>(c);
    const int i = !t_ours && g_row.load(std::memory_order_relaxed) >= 0 && call && call->args ? place_of_has(static_cast<uint32_t>(call->args[0])) : -1;
    if (i < 0) {
        g_hook[kPutBool].original(c);
        return;
    }
    const uint64_t was = call->args[1];
    const bool on = static_cast<uint32_t>(was) != 0;
    bool keep = false;
    {
        std::lock_guard<std::mutex> lk(g_row_lock);
        Slot& p = g_slot[i];
        if (on && !p.game_has && p.stale) p.kick = true;
        p.game_has = on;
        keep = !on && p.lit && p.badge != 0; // the game says "off" where our badge is: it stays on
    }
    if (keep) call->args[1] = 1;
    g_hook[kPutBool].original(c);
    call->args[1] = was;
}
void on_put_int(void* c)
{
    Call* const call = static_cast<Call*>(c);
    const int i = !t_ours && g_row.load(std::memory_order_relaxed) >= 0 && call && call->args ? place_of_state(static_cast<uint32_t>(call->args[0])) : -1;
    if (i < 0) {
        g_hook[kPutInt].original(c);
        return;
    }
    const uint64_t was = call->args[1];
    bool poked = false;
    {
        std::lock_guard<std::mutex> lk(g_row_lock);
        g_slot[i].game_state = static_cast<int32_t>(static_cast<uint32_t>(was));
        poked = g_slot[i].poked;
    }
    if (poked) call->args[1] = static_cast<uint32_t>(static_cast<int32_t>(static_cast<uint32_t>(was)) == 0 ? 1 : 0);
    g_hook[kPutInt].original(c);
    call->args[1] = was;
}

// ---- the UI thread: an image updates; if it is one of the five places, give it the picture it should show now
// Every image that got one of our pictures is noted with its place and the game's own key, so it always gets exactly that
// key back. A note is freed when the image has its own picture again; when all notes hold swapped images, new images keep theirs.
struct ImageNote {
    std::atomic<uint64_t> image{0};
    std::atomic<uint64_t> key{0}; // the game's picture key it had
    std::atomic<int> place{-1};
};
ImageNote g_image[kImageNotes];
std::mutex g_image_lock; // only the UI thread(s) take it, never with another lock
bool is_ours(uint64_t key) noexcept
{
    for (const auto& k : g_known)
        if (k.load(std::memory_order_relaxed) == key) return true;
    return false;
}
int stock_place(uint64_t key) noexcept
{
    for (int i = 0; i < kPlaces; ++i)
        if (key == kPlace[i].picture) return i;
    return -1;
}
ImageNote* note_of(uint64_t image) noexcept
{
    for (auto& n : g_image)
        if (n.image.load(std::memory_order_relaxed) == image) return &n;
    return nullptr;
}
void image_put(uint8_t* image, uint64_t key) noexcept
{
    std::memcpy(image + kImageKey, &key, sizeof key);
    alignas(16) uint32_t field[4] = {kTiledTextureId, 0, 0, 0};
    g_changed(image, field); // the game's own answer to a new TiledTextureId: asks for the picture, marks the image for drawing
}
// Is this note still an image holding one of our pictures? Read with peek, so a note of a destroyed image costs nothing
bool note_alive(const ImageNote& n) noexcept
{
    const uint64_t at = n.image.load(std::memory_order_relaxed);
    uint64_t table = 0, key = 0;
    return at && peek(at, &table, sizeof table) && table == g_base + kImageTable && peek(at + kImageKey, &key, sizeof key) && is_ours(key);
}
// under g_image_lock: a free note; when there is none, the notes of images that are gone (or hold no picture of ours) are freed
ImageNote* free_note() noexcept
{
    for (int pass = 0; pass < 2; ++pass) {
        for (auto& f : g_image)
            if (f.image.load(std::memory_order_relaxed) == 0) return &f;
        if (pass == 0)
            for (auto& f : g_image)
                if (!note_alive(f)) {
                    f.place.store(-1, std::memory_order_relaxed);
                    f.image.store(0, std::memory_order_relaxed);
                }
    }
    return nullptr;
}
// before the game's update: which place the image belongs to (-1: none), the picture the place wants now, and the key to
// give the image (0: none). The notes are kept under g_image_lock; the image itself is changed after it is let go.
int row_image_decide(uint8_t* image, uint64_t& want, uint32_t& gen, uint64_t& put) noexcept
{
    uint64_t table = 0, key = 0;
    std::memcpy(&table, image, sizeof table);
    if (table != g_base + kImageTable) return -1;
    std::memcpy(&key, image + kImageKey, sizeof key);
    if (key == 0) return -1;
    const uint64_t at = reinterpret_cast<uintptr_t>(image);
    int place = stock_place(key);
    const bool ours = place < 0 && is_ours(key);
    if (place < 0 && !ours) return -1;
    g_row_images.fetch_add(1, std::memory_order_relaxed);
    std::lock_guard<std::mutex> lk(g_image_lock);
    ImageNote* n = note_of(at);
    if (place >= 0) { // the game's own picture
        if (n) { // a note of an image that has its own picture again (or of a dead one whose address came back): free it
            n->place.store(-1, std::memory_order_relaxed);
            n->image.store(0, std::memory_order_relaxed);
        }
        gen = g_gen[place].load(std::memory_order_acquire);
        want = g_show[place].load(std::memory_order_acquire);
        if (!want) return -1; // nothing to do; only restores and swaps count as "seen"
        ImageNote* free = free_note();
        if (!free) return -1; // every note holds a live swapped image: this one keeps its picture
        free->key.store(key, std::memory_order_relaxed);
        free->place.store(place, std::memory_order_relaxed);
        free->image.store(at, std::memory_order_relaxed);
        put = want;
        return place;
    }
    // one of our pictures
    uint64_t own = 0;
    if (n) {
        place = n->place.load(std::memory_order_relaxed);
        own = n->key.load(std::memory_order_relaxed);
    } else { // not noted (the plugin was loaded again): only if exactly one place could have given it
        int found = -1, count = 0;
        for (int k = 0; k < kPlaces; ++k)
            if (g_show[k].load(std::memory_order_relaxed) == key) {
                found = k;
                ++count;
            }
        if (count != 1) return -1;
        place = found;
        own = kPlace[place].picture;
    }
    if (place < 0 || place >= kPlaces) return -1;
    gen = g_gen[place].load(std::memory_order_acquire);
    want = g_show[place].load(std::memory_order_acquire);
    if (want == key) return place;
    if (want) {
        put = want;
        return place;
    }
    put = own ? own : kPlace[place].picture;
    if (n) {
        n->place.store(-1, std::memory_order_relaxed);
        n->image.store(0, std::memory_order_relaxed);
    }
    return place;
}
uint64_t on_image(void* image, void* list, void* flags)
{
    int place = -1;
    uint64_t want = 0;
    uint32_t gen = 0;
    if (image && g_row.load(std::memory_order_acquire) >= 1 && g_changed) {
        uint64_t put = 0;
        place = row_image_decide(static_cast<uint8_t*>(image), want, gen, put);
        if (put) image_put(static_cast<uint8_t*>(image), put); // no lock of ours held while the game reacts
    }
    const uint64_t r = reinterpret_cast<ImageUpdate*>(g_hook[kImage].original)(image, list, flags);
    if (place >= 0) { // after the game's update: did the image take it?
        uint64_t took = 0;
        std::memcpy(&took, static_cast<uint8_t*>(image) + kImageTook, sizeof took);
        if (took == (want ? want : kPlace[place].picture)) {
            g_seen[place].store(want, std::memory_order_relaxed);
            g_seen_gen[place].store(gen, std::memory_order_release);
        }
    }
    return r;
}

// ---- the script thread: which place holds which badge
void row_write(uint64_t native, uint32_t id, int32_t value) noexcept
{
    if (!id) return;
    vise_native_ctx_v1 ctx{sizeof(vise_native_ctx_v1), 2u, 0u, 0u, {}, {}};
    ctx.args[0] = id;
    ctx.args[1] = static_cast<uint32_t>(value);
    t_ours = true;
    const vise_status_t st = g_host.invoke_native(native, &ctx);
    t_ours = false;
    if (st != VISE_OK) note('E', static_cast<uint32_t>(native), static_cast<uint32_t>(st), id);
}
bool seen(int i, uint64_t want) noexcept
{
    return g_seen_gen[i].load(std::memory_order_acquire) == g_gen[i].load(std::memory_order_acquire) &&
           g_seen[i].load(std::memory_order_relaxed) == want;
}
// under g_row_lock: make the images of place i update by changing its state number for a moment
void poke(Slot& p, int i, int64_t now, RowJobs& jobs)
{
    p.poked = true;
    p.poke_at = now;
    jobs.push_back({g_state_id[i].load(std::memory_order_relaxed), false, p.game_state == 0 ? 1 : 0, i});
}
void unpoke(Slot& p, int i, RowJobs& jobs)
{
    if (!p.poked) return;
    p.poked = false;
    jobs.push_back({g_state_id[i].load(std::memory_order_relaxed), false, p.game_state, i});
}
void give_back(Slot& p, int i, int64_t now, RowJobs& jobs)
{
    if (p.lit && !p.game_has) jobs.push_back({g_has_id[i].load(std::memory_order_relaxed), true, 0, i});
    p.lit = false;
    show(i, 0);
    p.badge = 0;
    p.picture = 0;
    p.step = 3;
    p.since = now;
    p.images = g_row_images.load(std::memory_order_relaxed);
    poke(p, i, now, jobs);
}
void row_say(const char* in) // to the script: which badges the game draws now
{
    const int row = g_row.load(std::memory_order_relaxed);
    char out[64];
    std::snprintf(out, sizeof out, "{\"ok\":%s,\"in\":\"%s\"}", row == 1 ? "true" : "false", in);
    {
        std::lock_guard<std::mutex> lk(g_row_lock);
        if (!g_row_ask && std::strcmp(g_row_said, out) == 0) return;
        g_row_ask = false;
        std::memcpy(g_row_said, out, sizeof out);
    }
    g_host.emit_event("bhm_heist_row", out, VISE_EVENT_EMIT_DEFERRED);
}
void row_unhook() noexcept // the script has the old badges: take the row's hooks out (the tick stays, idle)
{
    for (int i = kRowFirstHook; i < kHooks; ++i)
        if (g_hook[i].on && g_host.unregister_hook(g_row_hook[i - kRowFirstHook]) == VISE_OK) g_hook[i].on = false;
    note('O', 0, 0, 0);
}
void VISE_CALL row_tick(void*, double dt)
{
    const int row = g_row.load(std::memory_order_relaxed);
    if (row == -1) return;
    const int64_t step_ms = dt > 0 ? static_cast<int64_t>(std::min(dt, 0.1) * 1000.0) : 0;
    const int64_t now = g_clock.fetch_add(step_ms, std::memory_order_relaxed) + step_ms;
    if (row == 0 && row_learned()) {
        g_row.store(1, std::memory_order_release);
        note('R', 1, 0, 0);
    }
    const bool stopping = g_row_stop.load(std::memory_order_relaxed);
    RowJobs jobs;
    char in[8] = {};
    bool idle = true;
    {
        std::lock_guard<std::mutex> lk(g_row_lock);
        for (int k = 0; k < g_lates; ++k) jobs.push_back(g_late[k]);
        g_lates = 0;
        const bool fresh = !stopping && g_row.load(std::memory_order_relaxed) == 1 && now - g_want_at < kRowFreshMs;
        const int wants = fresh ? g_wants : 0;
        const uint32_t images = g_row_images.load(std::memory_order_relaxed);
        // 1. places we hold: give back what the game wants or the script dropped, change pictures
        for (int i = 0; i < kPlaces; ++i) {
            Slot& p = g_slot[i];
            if (p.kick && !p.poked) {
                p.kick = false;
                poke(p, i, now, jobs);
            }
            if (p.step == 3) {
                const bool back = seen(i, 0);
                if (back || now - p.since > kGiveMs) {
                    if (!back && p.images == images) { // nothing of the row updated (HUD hidden): wait on
                        p.since = now;
                    } else {
                        unpoke(p, i, jobs);
                        p.stale = !back;
                        p.step = 0;
                    }
                }
            } else if (p.step == 0) {
                if (p.poked && (seen(i, 0) || now - p.poke_at > kPokeMs)) {
                    if (seen(i, 0)) p.stale = false;
                    unpoke(p, i, jobs);
                }
            } else {
                uint64_t picture = 0;
                for (int w = 0; w < wants; ++w)
                    if (g_want[w].badge == p.badge) picture = g_want[w].picture;
                if (picture == 0 || p.game_has) {
                    if (p.game_has) note('g', static_cast<uint32_t>(i), static_cast<uint32_t>(p.badge), 0); // once per place and badge
                    give_back(p, i, now, jobs);
                } else {
                    if (picture != p.picture) { // a new picture (the drill's count): the images change it at their next update
                        p.picture = picture;
                        show(i, picture);
                        if (!p.poked) poke(p, i, now, jobs);
                    }
                    if (p.step == 1) {
                        if (seen(i, picture)) {
                            if (!p.lit) jobs.push_back({g_has_id[i].load(std::memory_order_relaxed), true, 1, i});
                            p.lit = true;
                            p.step = 2;
                            g_give_ups = 0; // only failures in a row count
                            unpoke(p, i, jobs);
                        } else if (!p.lit && now - p.since > kClaimLightMs) {
                            // its images may update only while it is shown: show it, it fades in from nothing
                            jobs.push_back({g_has_id[i].load(std::memory_order_relaxed), true, 1, i});
                            p.lit = true;
                        } else if (now - p.since > kClaimGiveUpMs) {
                            if (p.images == images) { // the HUD is hidden (pause, map, cutscene): not a refusal, wait on
                                p.since = now;
                            } else {
                                note('Q', static_cast<uint32_t>(i), static_cast<uint32_t>(p.badge), static_cast<uint32_t>(++g_give_ups));
                                give_back(p, i, now, jobs);
                                if (g_give_ups >= kRowGiveUps) g_row.store(2, std::memory_order_release);
                            }
                        }
                    } else if (p.poked && (seen(i, picture) || now - p.poke_at > kPokeMs)) {
                        unpoke(p, i, jobs);
                    }
                }
            }
            if (p.step != 0 || p.poked || p.kick) idle = false;
        }
        // 2. badges without a place: take a free one
        if (g_row.load(std::memory_order_relaxed) == 1)
            for (int w = 0; w < wants; ++w) {
                bool placed = false;
                for (const Slot& p : g_slot)
                    if (p.badge == g_want[w].badge) placed = true;
                if (placed) continue;
                for (const int i : kPrefer) {
                    Slot& p = g_slot[i];
                    if (p.step != 0 || p.game_has || p.poked) continue;
                    p.badge = g_want[w].badge;
                    p.picture = g_want[w].picture;
                    p.step = 1;
                    p.since = now;
                    p.images = images;
                    p.lit = false;
                    show(i, p.picture);
                    poke(p, i, now, jobs);
                    idle = false;
                    break;
                }
            }
        int n = 0;
        for (int i = 0; i < kPlaces; ++i)
            if (g_slot[i].step == 2 && n < 7) in[n++] = g_slot[i].badge;
    }
    for (int k = 0; k < jobs.n; ++k) {
        const RowJob& j = jobs.job[k];
        {
            std::lock_guard<std::mutex> lk(g_row_lock);
            if (j.place >= 0) { // the field must still have this number (not removed or made again since)
                if (j.id != (j.is_bool ? g_has_id[j.place] : g_state_id[j.place]).load(std::memory_order_relaxed)) continue;
                const Slot& p = g_slot[j.place];
                if (j.is_bool && j.value == 0 && (p.game_has || p.lit)) continue; // "off": only if nobody wants it on by now
            } else { // a write for an old number: not if that number belongs to a field we know now
                bool current = false;
                for (int i = 0; i < kPlaces; ++i)
                    if (g_has_id[i].load(std::memory_order_relaxed) == j.id || g_state_id[i].load(std::memory_order_relaxed) == j.id) current = true;
                if (current) continue;
            }
        }
        row_write(j.is_bool ? kPutBoolNative : kPutIntNative, j.id, j.value);
    }
    if (stopping && idle && jobs.n == 0) {
        g_row.store(-1, std::memory_order_release);
        row_unhook();
        return;
    }
    row_say(in);
}
// "rw":"A=0x0123456789ABCDEF;C=..;D=.." from the script (empty: no badges); "rq":"1" asks for an answer
void row_heard(std::string_view j) noexcept
{
    size_t at = j.find("\"rw\"");
    if (at == std::string_view::npos) return;
    at = j.find('"', j.find(':', at));
    if (at == std::string_view::npos) return;
    std::string_view v = j.substr(at + 1);
    v = v.substr(0, v.find('"'));
    RowWant got[kRowBadges];
    int n = 0;
    while (!v.empty() && n < kRowBadges) {
        std::string_view one = v.substr(0, v.find(';'));
        v = one.size() < v.size() ? v.substr(one.size() + 1) : std::string_view();
        if (one.size() < 3 || one[1] != '=' || (one[0] != 'A' && one[0] != 'C' && one[0] != 'D')) continue;
        std::string_view hex = one.substr(2);
        if (hex.size() > 2 && hex[0] == '0' && (hex[1] == 'x' || hex[1] == 'X')) hex = hex.substr(2);
        uint64_t key = 0;
        bool ok = !hex.empty() && hex.size() <= 16;
        for (const char ch : hex) {
            const int d = ch >= '0' && ch <= '9' ? ch - '0' : ch >= 'A' && ch <= 'F' ? ch - 'A' + 10 : ch >= 'a' && ch <= 'f' ? ch - 'a' + 10 : -1;
            if (d < 0) ok = false;
            else key = key << 4 | static_cast<uint64_t>(d);
        }
        bool twice = false;
        for (int k = 0; k < n; ++k)
            if (got[k].badge == one[0] || got[k].picture == key) twice = true;
        if (!ok || key == 0 || twice || stock_place(key) >= 0) continue; // never one of the game's own pictures
        got[n++] = {one[0], key};
        bool known = is_ours(key);
        for (auto& k : g_known)
            if (!known && k.load(std::memory_order_relaxed) == 0) {
                k.store(key, std::memory_order_relaxed);
                known = true;
            }
        for (auto& k : g_known) { // full: one that no place shows and no image holds goes
            if (known) break;
            bool used = false;
            for (const auto& s : g_show)
                if (s.load(std::memory_order_relaxed) == k.load(std::memory_order_relaxed)) used = true;
            if (!used) {
                k.store(key, std::memory_order_relaxed);
                known = true;
            }
        }
    }
    std::lock_guard<std::mutex> lk(g_row_lock);
    for (int k = 0; k < n; ++k) g_want[k] = got[k];
    g_wants = n;
    g_want_at = g_clock.load(std::memory_order_relaxed);
    if (j.find("\"rq\"") != std::string_view::npos) g_row_ask = true;
}

// The row's checks, before its hooks go in: the class table and the "changed" call are the ones this was made for
bool row_checks(uint64_t base) noexcept
{
    uint64_t update = 0, changed = 0;
    if (!g_read_game(base + kImageTable + 0xF8, &update, sizeof update) || update != base + kImageUpdate) return false;
    if (!g_read_game(base + kImageTable + 0x168, &changed, sizeof changed) || changed != base + kImageChanged) return false;
    // "changed": compares the field name with TiledTextureId, then reads the key at +0x198 and the picture at +0x170
    static const uint8_t head[] = {0x56, 0x48, 0x83, 0xEC, 0x30, 0x8B, 0x02, 0x48, 0x89, 0xCE, 0x3D, 0x29, 0x90, 0xAE, 0x5A,
                                   0x74, 0x12, 0x3D, 0xEB, 0xAB, 0x74, 0x43, 0x74, 0x4A};
    static const uint8_t key[] = {0x48, 0x8B, 0x96, 0x98, 0x01, 0x00, 0x00, 0x48, 0x8D, 0x8E, 0x70, 0x01, 0x00, 0x00};
    uint8_t got[sizeof head];
    if (!g_read_game(base + kImageChanged, got, sizeof head) || std::memcmp(got, head, sizeof head) != 0) return false;
    if (!g_read_game(base + kImageChanged + 0x9B, got, sizeof key) || std::memcmp(got, key, sizeof key) != 0) return false;
    g_changed = reinterpret_cast<ImageChanged*>(static_cast<uintptr_t>(base + kImageChanged));
    return true;
}

// ---------------------------------------------------------------- the script's event: {"blip":"30D07","place":"..",..,"bag":"1"}
bool field(std::string_view json, std::string_view key, uint32_t& out) noexcept
{
    char want[32];
    const int n = std::snprintf(want, sizeof want, "\"%.*s\"", static_cast<int>(key.size()), key.data());
    size_t at = json.find(std::string_view(want, static_cast<size_t>(n)));
    if (at == std::string_view::npos) return false;
    at += static_cast<size_t>(n);
    while (at < json.size() && (json[at] == ' ' || json[at] == ':' || json[at] == '"')) ++at;
    uint32_t v = 0;
    int digits = 0;
    for (; at < json.size() && digits < 8; ++at, ++digits) {
        const char ch = json[at];
        if (ch >= '0' && ch <= '9') v = v * 16u + static_cast<uint32_t>(ch - '0');
        else if (ch >= 'A' && ch <= 'F') v = v * 16u + static_cast<uint32_t>(ch - 'A' + 10);
        else if (ch >= 'a' && ch <= 'f') v = v * 16u + static_cast<uint32_t>(ch - 'a' + 10);
        else break;
    }
    if (digits == 0) return false;
    out = v;
    return true;
}

void send_mod(uint32_t what)
{
    char mod[40];
    std::snprintf(mod, sizeof mod, "{\"mod\":\"%08X\"}", what);
    g_host.emit_event("bhm_heist_mod", mod, VISE_EVENT_EMIT_DEFERRED);
}
void tell() // the notes, on the script tick
{
    const uint32_t have = g_notes.load(std::memory_order_acquire);
    for (; g_told < have && g_told < kNotes; ++g_told) {
        const Note& n = g_note[g_told];
        if (!n.ready.load(std::memory_order_acquire)) return;
        switch (n.kind) {
        case 'F': logf(VISE_LOG_INFO, "map asked for our marker %u, answered place 0x%08X", n.a, n.b); break;
        case 'L': logf(VISE_LOG_INFO, "map lights up 0x%08X, changed to 0x%08X", n.a, n.b); break;
        case 'I': logf(VISE_LOG_INFO, "card words %u: name 0x%08X text 0x%08X, changed to ours", n.c, n.a, n.b); break;
        case 'N': logf(VISE_LOG_INFO, "card number 0x%08X = %d", n.a, static_cast<int32_t>(n.c)); break;
        case 'H': logf(VISE_LOG_INFO, "card name 0x%08X = 0x%08X", n.a, n.c); break;
        case 'G': logf(VISE_LOG_INFO, "bag question: item 0x%08X, %u tags, %s, answer %u", n.a, n.b / 2u, n.b & 1u ? "yes" : "no", n.c); break;
        case 'P': logf(VISE_LOG_INFO, "card of place 0x%08X: has %u%s", n.a, n.b & 0xFFu, n.b & 0x100u ? ", our vault added" : ""); break;
        case 'w': logf(VISE_LOG_INFO, "the game's own take value there: %08X - %08X (vault 0x%08X)", n.a, n.b, n.c); break;
        case 'W': logf(VISE_LOG_INFO, "take value of place 0x%08X: %u more", n.a, n.b); break;
        case 'B': logf(VISE_LOG_INFO, "bag: item 0x%08X, size group %u, now %u", n.a, n.b, n.c); break;
        case 'M': {
            static const char* const how[] = {"extra on", "extra off", "style on", "style"};
            logf(VISE_LOG_INFO, "icon %s: 0x%08X, first on marker %u", how[n.b & 3u], n.a, n.c);
            if (n.b == 0) send_mod(n.a);
            break;
        }
        case 'T':
            if (n.a) logf(VISE_LOG_INFO, "the bank's closed message: turned down");
            else logf(VISE_LOG_INFO, "another message at the bank, shown (%08X %08X)", n.b, n.c);
            break;
        case 'V': logf(VISE_LOG_INFO, "take value: %08X - %08X, changed to ours (up to %08X)", n.a, n.b, n.c); break;
        case 'S': logf(VISE_LOG_INFO, "card state %08X, now %08X", n.a, n.b); break;
        case 's': logf(VISE_LOG_INFO, "card state bit %u: %u, now %u", n.a, n.b, n.c); break;
        case 'C': logf(VISE_LOG_INFO, "cooldown 0x%08X: %s, until %u", n.a, n.b ? "running" : "not running", n.c); break;
        case 'K': logf(VISE_LOG_INFO, "icon row: the game made wantedInfo (%u)", n.a); break;
        case 'h': logf(VISE_LOG_INFO, "icon row: %s switch is %u", kPlace[n.a % kPlaces].what, n.b); break;
        case 'x': logf(VISE_LOG_INFO, "icon row: %s number is %u", kPlace[n.a % kPlaces].what, n.b); break;
        case 'R': logf(VISE_LOG_INFO, "icon row: ready, badges go into the game's icon row"); break;
        case 'g': logf(VISE_LOG_INFO, "icon row: the game wants its %s place, badge %c moves", kPlace[n.a % kPlaces].what, static_cast<char>(n.b)); break;
        case 'Q':
            logf(VISE_LOG_WARN, "icon row: the %s place did not take badge %c's picture (%u of %d)%s", kPlace[n.a % kPlaces].what, static_cast<char>(n.b), n.c, kRowGiveUps,
                 n.c >= static_cast<uint32_t>(kRowGiveUps) ? ", the script draws its badges itself from now on" : "");
            break;
        case 'E': logf(VISE_LOG_WARN, "icon row: a write was refused (%s)", vise_status_name(static_cast<vise_status_t>(n.b))); break;
        case 'D': logf(VISE_LOG_INFO, "icon row: the game removed %s (%u); waiting for it to be made again", n.b ? "wantedInfo" : "one of its fields", n.a); break;
        case 'O': logf(VISE_LOG_INFO, "icon row: the script has badge_row = \"old\", the row's hooks are out"); break;
        default: break;
        }
    }
}

void tell_steps()
{
    std::vector<Step> now;
    {
        std::lock_guard<std::mutex> lk(g_step_lock);
        now.swap(g_step);
    }
    for (const Step& s : now) {
        switch (s.kind) {
        case 'R': {
            logf(VISE_LOG_INFO, "bag step: stack %u, %u pieces in the batch", s.a, s.b);
            char out[64];
            std::snprintf(out, sizeof out, "{\"id\":%u,\"n\":%u}", s.a, s.b);
            g_host.emit_event("bhm_heist_stack", out, VISE_EVENT_EMIT_DEFERRED);
            break;
        }
        case 'q': logf(VISE_LOG_INFO, "bag step: one piece alone, %s, %u stacks known, item 0x%08X", s.a == 2 ? "in no stack" : "its stack was taken before", s.b, s.c); break;
        case 'Q': logf(VISE_LOG_INFO, "bag step: something else, reason 0x%08X, kind 0x%08X, item 0x%08X", s.a, s.b, s.c); break;
        case 'U':
            logf(VISE_LOG_INFO, "bag step: a new bag");
            g_host.emit_event("bhm_heist_bag", "{\"new\":true}", VISE_EVENT_EMIT_DEFERRED);
            break;
        default: break;
        }
    }
}

// how full the game's own lists for things people and bags hold are: +0x10 to +0x2F of each, as they stand (only read)
void tell_bag()
{
    logf(VISE_LOG_INFO, "bag looks since the last report: %u, made small %u (largest was %u), word too old %u, bigger bag %s", g_looks.exchange(0), g_small.exchange(0),
         g_most.exchange(0), g_stale.exchange(0), g_bag.load() ? "on" : "off");
    static const uint32_t pool[] = {0x07ED55E8u, 0x07ED55D0u, 0x07ED55E0u, 0x07ED5620u, 0x07ED55D8u, 0x07ED5610u};
    for (const uint32_t rva : pool) {
        uint64_t at = 0;
        uint32_t w[12] = {};
        if (!g_base || !peek(g_base + rva, &at, sizeof at) || !peek(at, w, sizeof w)) continue;
        logf(VISE_LOG_INFO, "bag list %X: %X %X %X %X %X %X %X %X", rva & 0xFFFF, w[4], w[5], w[6], w[7], w[8], w[9], w[10], w[11]);
    }
}

void VISE_CALL on_event(void*, vise_str_view_t, vise_str_view_t payload)
{
    const std::string_view j = payload.data ? std::string_view(payload.data, payload.len) : std::string_view();
    uint32_t v = 0;
    if (field(j, "place", v)) g_place.store(v, std::memory_order_relaxed);
    if (field(j, "name", v)) g_name.store(v, std::memory_order_relaxed);
    if (field(j, "desc", v)) g_desc.store(v, std::memory_order_relaxed);
    if (field(j, "lit", v)) g_lit.store(v, std::memory_order_relaxed);
    if (field(j, "blip", v)) g_blip.store(v, std::memory_order_relaxed);
    if (field(j, "worth", v)) g_worth_id.store(v, std::memory_order_relaxed);
    if (field(j, "loat", v)) g_lo_at.store(v, std::memory_order_relaxed);
    if (field(j, "hiat", v)) g_hi_at.store(v, std::memory_order_relaxed);
    if (field(j, "lo", v)) g_lo.store(v, std::memory_order_relaxed);
    if (field(j, "hi", v)) g_hi.store(v, std::memory_order_relaxed);
    if (field(j, "stoff", v)) g_state_off.store(v, std::memory_order_relaxed);
    if (field(j, "ston", v)) g_state_on.store(v, std::memory_order_relaxed);
    if (field(j, "here", v)) g_here.store(v != 0, std::memory_order_relaxed);
    if (field(j, "group", v)) g_group.store(v, std::memory_order_relaxed);
    if (field(j, "bag", v)) {
        g_bag_until.store(v ? now_ms() + kBagFreshMs : 0, std::memory_order_relaxed);
        if (g_bag.exchange(v != 0, std::memory_order_relaxed) != (v != 0)) logf(VISE_LOG_INFO, "bigger bag: %s", v ? "on" : "off");
    }
    if (field(j, "look", v)) tell_bag();
    row_heard(j);
    if (field(j, "row", v) && g_row.load(std::memory_order_relaxed) >= 0) g_row_stop.store(v == 0, std::memory_order_relaxed); // "0": badge_row = "old"
    if (field(j, "hello", v)) {
        {
            std::lock_guard<std::mutex> lk(g_stack_lock);
            g_stack_used.clear(); // a fresh script counts from one again
        }
        char here[160];
        std::snprintf(here, sizeof here, "{\"map\":%s,\"bag\":%s,\"tip\":%s,\"stack\":%s,\"row\":%s}", g_hook[kFind].on && g_hook[kFindIndex].on && g_hook[kInfo].on ? "true" : "false",
                      g_hook[kTag].on ? "true" : "false", g_hook[kTip].on ? "true" : "false", g_hook[kBank].on ? "true" : "false",
                      g_row.load(std::memory_order_relaxed) >= 0 ? "true" : "false");
        g_host.emit_event("bhm_heist_here", here, VISE_EVENT_EMIT_DEFERRED);
        for (uint32_t i = 0; i < g_told; ++i) // the script was loaded again: what it missed
            if (g_note[i].kind == 'M' && g_note[i].b == 0) send_mod(g_note[i].a);
    }
    tell();
    tell_steps();
}

} // namespace

VISE_PLUGIN_ENTRY(const vise_host_api_v1* host, vise_plugin_info_v1* info)
{
    const vise::Host api(host);
    // made for every VISE from ABI 1.6 (hooks) on, not only for the one this was built with
    if (!host || !info || host->abi_major != VISE_ABI_MAJOR || host->abi_minor < 6 ||
        host->size < offsetof(vise_host_api_v1, unregister_hook) + sizeof(void*))
        return VISE_ERR_ABI_MISMATCH;
    if (g_host) return VISE_ERR_ALREADY_REGISTERED;
    info->size = sizeof(*info);
    info->abi_major = VISE_ABI_MAJOR;
    info->abi_minor = 6;
    info->name = {kName, std::strlen(kName)};
    info->version = {kVersion, std::strlen(kVersion)};
    info->author = {"bank-heist-mod", 14};
    g_host = api;

    if (!api.has_hooks() || !api.has_events()) {
        logf(VISE_LOG_WARN, "this VISE has no hooks or events, not active");
        return VISE_OK;
    }
    vise_target_image_info_v1 image{};
    image.size = sizeof image;
    if (api.target_image(&image) != VISE_OK || image.coff_timestamp != kGameBuildTimestamp) {
        logf(VISE_LOG_WARN, "not game build 1.0.2.1 (%u), not active", image.coff_timestamp);
        return VISE_OK;
    }
    g_base = image.base_address;
    static const uint8_t tag_start[] = {0x56, 0x57, 0x48, 0x83, 0xEC, 0x38};
    // the icon row only where everything it needs is there; otherwise its functions are not hooked at all
    const bool row = row_checks(g_base) && api.has_natives();
    if (!row) {
        g_row.store(-1, std::memory_order_relaxed);
        logf(VISE_LOG_WARN, "icon row: the game's picture code is not the expected one (or VISE has no natives), not active");
    }
    for (int i = 0; i < kHooks; ++i) {
        if (i >= kRowFirstHook && g_row.load(std::memory_order_relaxed) < 0) break;
        vise_hook_desc_v1 d{};
        d.size = sizeof d;
        d.target_rva = g_hook[i].rva;
        d.detour = reinterpret_cast<void*>(kDetour[i]);
        d.original = reinterpret_cast<void**>(&g_hook[i].original);
        const auto expect = [&d](const uint8_t* bytes, size_t len) {
            d.expected = bytes;
            d.expected_len = static_cast<uint32_t>(len);
        };
        switch (i) {
        case kTag: expect(tag_start, sizeof tag_start); break;
        case kAddBox: expect(kBoxStart, sizeof kBoxStart); break;
        case kAddBool: expect(kBoolStart, sizeof kBoolStart); break;
        case kAddInt: expect(kIntStart, sizeof kIntStart); break;
        case kRemove: expect(kRemoveStart, sizeof kRemoveStart); break;
        case kPutBool: expect(kPutBoolStart, sizeof kPutBoolStart); break;
        case kPutInt: expect(kPutIntStart, sizeof kPutIntStart); break;
        case kImage: expect(kImageStart, sizeof kImageStart); break;
        default: break;
        }
        vise_handle_t h{};
        const auto status = api.register_hook(&d, &h);
        g_hook[i].on = status == VISE_OK && g_hook[i].original;
        logf(g_hook[i].on ? VISE_LOG_INFO : VISE_LOG_WARN, "%s: %s (+0x%llX)", g_hook[i].what,
             g_hook[i].on ? "ready" : vise_status_name(status), static_cast<unsigned long long>(g_hook[i].rva));
        if (i >= kRowFirstHook) {
            g_row_hook[i - kRowFirstHook] = h;
            if (!g_hook[i].on) g_row.store(-1, std::memory_order_relaxed);
        }
    }
    if (row && g_row.load(std::memory_order_relaxed) == 0 && api.register_tick(&row_tick, nullptr, &g_tick) != VISE_OK)
        g_row.store(-1, std::memory_order_relaxed);
    if (row && g_row.load(std::memory_order_relaxed) < 0) { // all or none: take back the ones that went in
        for (int i = kRowFirstHook; i < kHooks; ++i)
            if (g_hook[i].on && api.unregister_hook(g_row_hook[i - kRowFirstHook]) == VISE_OK) g_hook[i].on = false;
        logf(VISE_LOG_WARN, "icon row: not active, the script draws its badges itself");
    }
    if (const auto status = api.subscribe_event("bhm_heist", &on_event, nullptr, &g_sub); status != VISE_OK)
        logf(VISE_LOG_WARN, "cannot hear the script: %s", vise_status_name(status));
    if (const auto status = api.subscribe_event("bhm_heist_stacks", &on_stacks, nullptr, &g_sub_stacks); status != VISE_OK)
        logf(VISE_LOG_WARN, "cannot hear about the stacks: %s", vise_status_name(status));
    if (const auto status = api.subscribe_event("bhm_heist_places", &on_places, nullptr, &g_sub_places); status != VISE_OK)
        logf(VISE_LOG_WARN, "cannot hear about the places: %s", vise_status_name(status));
    return VISE_OK;
}

VISE_PLUGIN_SHUTDOWN(const vise_host_api_v1* host)
{
    if (g_host.get() != host) return;
    g_blip.store(0);
    g_bag.store(false);
    g_here.store(false);
    g_real.store(0);
    g_row.store(-1); // the row's hooks pass everything through from now on
    // the hooks are already gone; "original" stays, a call may still be finishing
    g_host = vise::Host(nullptr);
}
