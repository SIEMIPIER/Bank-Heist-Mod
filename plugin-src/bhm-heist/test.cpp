// offline test: a pretend VISE and a pretend game around the real plugin code
#include "src/main.cpp"
#include <map>
#include <string>
#include <vector>
#include <cassert>
#include <utility>
#include <thread>
#include <chrono>
static std::map<uint64_t, void*> hooks; static vise_event_fn heard, stacks, places; static std::vector<std::pair<uint32_t, std::string>> bank; static std::vector<std::string> sents; static std::vector<std::string> logs; static std::string sent; static uint32_t stamp = 1794606036u; static bool deny = false;
static uint32_t litnow = 0; static int calls = 0;
static std::map<uint32_t, uint64_t> uidata; static uint32_t uinext = 0x500; static int images = 0; static vise_tick_fn ticker; static std::vector<std::pair<void*, uint32_t>> changed;
static bool fake_took_nothing = false; static uint32_t sameId = 0;
static uint64_t img_orig(void* i, void*, void*) { ++images; if (!fake_took_nothing) memcpy((uint8_t*)i + 0x178, (uint8_t*)i + 0x198, 8); return 0; }
static void img_changed(void* i, const void* f) { changed.push_back({i, *(const uint32_t*)f}); }
static const uint64_t B = 0x140000000ull; static std::map<uint64_t, std::vector<uint8_t>> gamemem;
static bool read_fake(uint64_t at, void* to, size_t n) { for (auto& [a, v] : gamemem) if (at >= a && at + n <= a + v.size()) { memcpy(to, v.data() + (at - a), n); return true; } return false; }
static void game(uint64_t rva, uint64_t* a, uint64_t* r) {
    ++calls;
    switch (rva) {
    case 0x03CD0560: case 0x03CD0510: r[0] = a[0] == 500 ? 0x22C7CE5A : a[0] == 600 ? 0x07B6E194 : a[0] == 601 ? 0x7E8E1A62 : 0; break;
    case 0x03E907E0: litnow = (uint32_t)a[0]; break;
    case 0x04509C50: { auto* o = (uint32_t*)a[2]; if ((uint32_t)a[0] == 0x22C7CE5A) { o[2] = 0x22C7CE5A; o[3] = 0x2B09B9A7; r[0] = 1; } else r[0] = 0; break; }
    case 0x03CD18A0: r[0] = a[1] == kHas ? 3 : 22000; break; case 0x03CD1900: r[0] = a[1] == kVaultType ? 0 : 7; break;
    case 0x04469150: { auto* o = (uint32_t*)a[4]; o[2] = 26000; o[3] = 60000; if (a[0] == 0xF10A) { float f = 5000, g = 20000; memcpy(o + 2, &f, 4); memcpy(o + 3, &g, 4); o[5] = (uint32_t)a[2]; } r[0] = 1; break; }
    case 0x03CD33E0: r[0] = 0x80E81; break; case 0x03CD4AC0: r[0] = (0x80E81 >> a[1]) & 1; break;
    case 0x044C1970: r[0] = 55; break; case 0x04A96770: *(uint32_t*)a[1] = 999; r[0] = a[0] == 5; break;
    case 0x044BC2F0: case 0x044BC550: case 0x044BC350: case 0x044BC630: r[0] = 1; break;
    case 0x03E89A60: { auto* b = (uint8_t*)a[1]; uint32_t it; memcpy(&it, b + 0x14, 4); char h[40] = {}; for (int i = 0; i < 16; ++i) snprintf(h + i * 2, 3, "%02X", b[0x18 + i]); bank.push_back({it, h}); r[0] = bank.size() - 1; break; } case 0x03E89B20: case 0x03E896A0: r[0] = 1; break;
    case 0x03E8CA20: if (a[0] == 0xF3A2B841 || a[0] == 0x1234) { *(int32_t*)a[3] = 9; r[0] = 1; } else r[0] = 0; break;
    case 0x044BBE70: r[0] = (uint32_t)a[1] == 0xF790A7D4 ? 0x77 : 0x78; break;
    case 0x044BBD50: case 0x044BBF30: if (sameId) { r[0] = sameId; break; } r[0] = ++uinext; uidata[uinext] = a[2]; break;
    case 0x044CD300: break;
    case 0x044CE600: if (uidata.count((uint32_t)a[0])) uidata[(uint32_t)a[0]] = a[1] != 0; break;
    case 0x044CE6A0: if (uidata.count((uint32_t)a[0])) uidata[(uint32_t)a[0]] = (uint32_t)a[1]; break;
    }
}
template <uint64_t R> static void orig(void* c) { auto* k = (Call*)c; game(R, k->args, k->result); }
static void* origs(uint64_t r) { switch (r) { case 0x03CD0560: return (void*)orig<0x03CD0560>; case 0x03CD0510: return (void*)orig<0x03CD0510>; case 0x03E907E0: return (void*)orig<0x03E907E0>; case 0x04509C50: return (void*)orig<0x04509C50>; case 0x03CD18A0: return (void*)orig<0x03CD18A0>; case 0x03CD1900: return (void*)orig<0x03CD1900>; case 0x044C1970: return (void*)orig<0x044C1970>; case 0x04469150: return (void*)orig<0x04469150>; case 0x03CD33E0: return (void*)orig<0x03CD33E0>; case 0x03CD4AC0: return (void*)orig<0x03CD4AC0>; case 0x04A96770: return (void*)orig<0x04A96770>; case 0x044BC2F0: return (void*)orig<0x044BC2F0>; case 0x03E89A60: return (void*)orig<0x03E89A60>; case 0x03E89B20: return (void*)orig<0x03E89B20>; case 0x03E896A0: return (void*)orig<0x03E896A0>; case 0x044BC550: return (void*)orig<0x044BC550>; case 0x044BC350: return (void*)orig<0x044BC350>; case 0x044BC630: return (void*)orig<0x044BC630>; case 0x044BBE70: return (void*)orig<0x044BBE70>; case 0x044BBD50: return (void*)orig<0x044BBD50>; case 0x044BBF30: return (void*)orig<0x044BBF30>; case 0x044CD300: return (void*)orig<0x044CD300>; case 0x044CE600: return (void*)orig<0x044CE600>; case 0x044CE6A0: return (void*)orig<0x044CE6A0>; case 0x022CAA20: return (void*)img_orig; } return (void*)orig<0x03E8CA20>; }
static uint64_t call(uint64_t rva, uint64_t a0, uint64_t a1 = 0, uint64_t a2 = 0, uint64_t a3 = 0, uint64_t a4 = 0) { uint64_t a[5] = {a0, a1, a2, a3, a4}, r[2] = {0, 0}; Call c{a, r}; ((Handler*)hooks[rva])(&c); assert(a[0] == a0); return r[0]; }
static void say(const char* j) { heard(nullptr, {"bhm_heist", 9}, {j, strlen(j)}); }
int main(int argc, char**) {
    if (argc > 1) stamp = 1;
    vise_host_api_v1 h{}; h.size = sizeof h; h.abi_major = VISE_ABI_MAJOR; h.abi_minor = 6;
    h.query_capability = [](void*, vise_str_view_t, int32_t* o) -> vise_status_t { *o = 1; return VISE_OK; };
    h.log = [](void*, vise_log_level_t, vise_str_view_t m) { logs.emplace_back(m.data, m.len); };
    h.target_image = [](void*, vise_target_image_info_v1* i) -> vise_status_t { i->coff_timestamp = stamp; i->base_address = B; return VISE_OK; };
    h.register_tick = [](void*, vise_tick_fn f, void*, vise_handle_t* o) -> vise_status_t { ticker = f; o->id = 2; return VISE_OK; };
    h.unregister_hook = [](void*, vise_handle_t) -> vise_status_t { return VISE_OK; };
    h.invoke_native = [](void*, uint64_t hash, vise_native_ctx_v1* c) -> vise_status_t { const uint64_t rva = hash == 0x6EFB988F547774B4ull ? 0x044CE600 : hash == 0xC8994726CCA3C094ull ? 0x044CE6A0 : 0; if (!rva || c->arg_count != 2) return VISE_ERR_NOT_FOUND;
        uint64_t a[2] = {c->args[0], c->args[1]}, r[2] = {}; Call k{a, r}; ((Handler*)hooks[rva])(&k); return VISE_OK; };
    { // the game image the row checks look at
        auto put = [](uint64_t at, std::vector<uint8_t> v) { gamemem[at] = v; }; auto q = [](uint64_t v) { std::vector<uint8_t> o(8); memcpy(o.data(), &v, 8); return o; };
        put(B + 0x619DBA0 + 0xF8, q(B + 0x22CAA20)); put(B + 0x619DBA0 + 0x168, q(B + 0x22CA4F0));
        put(B + 0x22CA4F0, {0x56, 0x48, 0x83, 0xEC, 0x30, 0x8B, 0x02, 0x48, 0x89, 0xCE, 0x3D, 0x29, 0x90, 0xAE, 0x5A, 0x74, 0x12, 0x3D, 0xEB, 0xAB, 0x74, 0x43, 0x74, 0x4A});
        put(B + 0x22CA58B, {0x48, 0x8B, 0x96, 0x98, 0x01, 0x00, 0x00, 0x48, 0x8D, 0x8E, 0x70, 0x01, 0x00, 0x00});
        g_read_game = read_fake;
    }
    h.register_hook = [](void*, const vise_hook_desc_v1* d, vise_handle_t* o) -> vise_status_t { if (deny) return VISE_ERR_NOT_SUPPORTED; *d->original = origs(d->target_rva); hooks[d->target_rva] = d->detour; o->id = 1; return VISE_OK; };
    h.subscribe_event = [](void*, vise_str_view_t n, vise_event_fn f, void*, vise_handle_t*) -> vise_status_t { if (std::string(n.data, n.len) == "bhm_heist") heard = f; else if (std::string(n.data, n.len) == "bhm_heist_stacks") stacks = f; else places = f; return VISE_OK; };
    h.emit_event = [](void*, vise_str_view_t, vise_str_view_t p, uint32_t) -> vise_status_t { sent.assign(p.data, p.len); sents.push_back(sent); return VISE_OK; };
    vise_plugin_info_v1 info{}; info.size = sizeof info;
    assert(vise_plugin_init(&h, &info) == VISE_OK);
    if (argc > 1) { assert(hooks.empty()); puts("wrong game build: nothing hooked"); return 0; }
    assert(hooks.size() == 25 && ticker && g_changed == reinterpret_cast<ImageChanged*>(B + 0x22CA4F0) && g_row == 0);
    g_changed = img_changed;
    // before the script says anything: all as in the plain game
    int32_t g = 0; assert(call(0x03CD0560, 77) == 0); assert(call(0x03E8CA20, 0xF3A2B841, 0, 19, (uint64_t)&g) == 1 && g == 9);
    say("{\"blip\":\"4D\",\"place\":\"22C7CE5A\",\"name\":\"D47021CF\",\"desc\":\"DEADBEEF\",\"lit\":\"1FB50A82\",\"bag\":\"0\",\"hello\":\"1\"}");
    assert(sent == "{\"map\":true,\"bag\":true,\"tip\":true,\"stack\":true,\"row\":true}");
    uint32_t o[8] = {};
    for (uint64_t f : {0x03CD0560ull, 0x03CD0510ull}) {
        assert(call(f, 77) == 0x22C7CE5A); call(0x03E907E0, 0x22C7CE5A); assert(litnow == 0x1FB50A82);
        assert(call(0x04509C50, 0x22C7CE5A, 0, (uint64_t)o) == 1 && o[2] == 0xD47021CF && o[3] == 0xDEADBEEF);
        assert(call(0x03CD18A0, 0x22C7CE5A, 0xAA) == 22000);
        // the real Fleeca keeps its own card and building
        assert(call(f, 500) == 0x22C7CE5A); call(0x03E907E0, 0x22C7CE5A); assert(litnow == 0x22C7CE5A);
        assert(call(0x04509C50, 0x22C7CE5A, 0, (uint64_t)o) == 1 && o[2] == 0x22C7CE5A && o[3] == 0x2B09B9A7);
        assert(call(f, 3) == 0); call(0x03E907E0, 0); assert(litnow == 0);
    }
    g = 0; call(0x03E8CA20, 0xF3A2B841, 0, 19, (uint64_t)&g); assert(g == 9); // bag off
    say("{\"bag\":\"1\",\"group\":\"0\"}");
    call(0x03E8CA20, 0xF3A2B841, 0, 19, (uint64_t)&g); assert(g == 0);
    call(0x03E8CA20, 0x1234, 0, 19, (uint64_t)&g); assert(g == 0); say("{\"group\":\"6\"}"); call(0x03E8CA20, 0x1234, 0, 19, (uint64_t)&g); assert(g == 6); say("{\"group\":\"B\"}"); call(0x03E8CA20, 0x1234, 0, 19, (uint64_t)&g); assert(g == 9);
    call(0x03E8CA20, 0xF3A2B841, 0, 5, (uint64_t)&g); assert(g == 9);         // another question
    g_bag_until = now_ms() - 1; call(0x03E8CA20, 0xF3A2B841, 0, 19, (uint64_t)&g); assert(g == 9); // script gone
    say("{\"blip\":\"0\",\"bag\":\"0\"}"); assert(call(0x03CD0560, 77) == 0);
    { // take value
        say("{\"blip\":\"4D\",\"worth\":\"E2607C48\",\"loat\":\"3\",\"hiat\":\"4\",\"lo\":\"186A0\",\"hi\":\"222E0\"}");
        uint32_t w[8] = {}; auto worth = [&](uint64_t id) { call(0x04469150, id, 1, 2, 1, (uint64_t)w); return w[3]; };
        call(0x03CD0510, 77); assert(worth(0xE2607C48) == 140000 && w[2] == 100000);
        assert(worth(0x1111) == 60000);                                         // another bank's value
        g_ours_at = now_ms() - 5000; assert(worth(0xE2607C48) == 60000 && w[2] == 26000); // a real robbery later
        call(0x03CD0510, 77); call(0x03CD0510, 500); assert(worth(0xE2607C48) == 60000); // the map moved on to another marker
        call(0x03CD0510, 77); say("{\"hiat\":\"0\"}"); assert(worth(0xE2607C48) == 60000);
        say("{\"hiat\":\"FFFF\"}"); assert(worth(0xE2607C48) == 60000);
    }
    { // check marks
        say("{\"stoff\":\"E00\",\"ston\":\"0\"}"); call(0x03CD0510, 77);
        assert(call(0x03CD33E0, 0x22C7CE5A) == 0x80081 && call(0x03CD4AC0, 0x22C7CE5A, 11) == 0 && call(0x03CD4AC0, 0x22C7CE5A, 7) == 1);
        say("{\"ston\":\"800\"}"); assert(call(0x03CD33E0, 0x22C7CE5A) == 0x80881 && call(0x03CD4AC0, 0x22C7CE5A, 11) == 1 && call(0x03CD4AC0, 0x22C7CE5A, 9) == 0);
        assert(call(0x03CD33E0, 0x999) == 0x80E81);                                    // another place
        call(0x03CD0510, 500); assert(call(0x03CD33E0, 0x22C7CE5A) == 0x80E81);       // the real bank itself
        call(0x03CD0510, 77); g_ours_at = now_ms() - 5000; assert(call(0x03CD33E0, 0x22C7CE5A) == 0x80E81); // later, map closed
    }
    { // a real bank with our vault
        auto pl = [](const char* j) { places(nullptr, {"bhm_heist_places", 16}, {j, strlen(j)}); };
        const uint64_t P = 0x07B6E194; say("{\"loat\":\"3\",\"hiat\":\"4\"}");
        call(0x03CD0510, 600); assert(call(0x03CD18A0, P, kHas) == 3);          // nothing told yet
        pl("{\"vt\":\"57FF90E7\",\"fl\":\"1\",\"p\":\"07B6E194:F10A:0:1D4C0;1234:5:1:0\"}");
        for (uint64_t f : {0x03CD0560ull, 0x03CD0510ull}) {
            assert(call(f, 600) == P && call(0x03CD18A0, P, kHas) == 7 && call(0x03CD18A0, P, 0xAA) == 22000 && call(0x03CD1900, P, kVaultType) == 0x57FF90E7 && call(0x03CD1900, P, 5) == 7);
            call(0x03E907E0, P); assert(litnow == P);
            assert(call(0x03CD33E0, P) == 0x80681 && call(0x03CD4AC0, P, 11) == 0 && call(0x03CD4AC0, P, 9) == 1);
            uint32_t w[8] = {}; float lo, hi; call(0x04469150, 0xF10A, 1, 0x57FF90E7, 1, (uint64_t)w); memcpy(&lo, w + 2, 4); memcpy(&hi, w + 3, 4); assert(lo == 125000.f && hi == 140000.f && w[5] == 0);
            assert(call(f, 601) == 0x7E8E1A62 && call(0x03CD18A0, 0x7E8E1A62, kHas) == 3 && call(0x03CD18A0, P, kHas) == 3 && call(0x03CD33E0, P) == 0x80E81); // another bank on the map
        }
        pl("{\"p\":\"07B6E194:F10A:1:0\"}"); call(0x03CD0510, 600); assert(call(0x03CD33E0, P) == 0x80E81 && call(0x03CD4AC0, P, 11) == 1);
        g_real_at = now_ms() - 5000; assert(call(0x03CD18A0, P, kHas) == 3 && call(0x03CD1900, P, kVaultType) == 0); // map closed: a robbery sees the plain game
        { uint32_t w[8] = {}; float lo; call(0x04469150, 0xF10A, 1, 2, 1, (uint64_t)w); memcpy(&lo, w + 2, 4); assert(lo == 5000.f && w[5] == 2); }
        pl("{\"p\":\"07B6E194:F1\"}"); call(0x03CD0510, 600); assert(call(0x03CD18A0, P, kHas) == 3); pl("{\"p\":\"zz\"}"); pl(""); pl("{\"p\":\"\"}"); pl("{\"p\"");
    }
    { // messages
        alignas(16) static uint64_t rec[20] = {}, sub[16] = {}; static char words[96]; static uint32_t deep[24] = {};
        auto tip = [&] { return call(0x044C1970, (uint64_t)rec); };
        rec[3] = 0x5D143BBF; assert(tip() == 55);             // not at the bank: shown
        say("{\"here\":\"1\"}"); assert(tip() == 0);
        rec[3] = 0; assert(tip() == 55);
        rec[4] = 0x5D143BBFull << 32; assert(tip() == 0); rec[4] = 0;
        strcpy(words, "Sinfrontera"); rec[5] = (uint64_t)sub; sub[2] = (uint64_t)words; assert(tip() == 55);
        strcpy(words, kClosedMark); assert(tip() == 0); strcpy(words, "Press F"); assert(tip() == 55);
        sub[2] = (uint64_t)deep; deep[7] = 0x5D143BBF; assert(tip() == 0); sub[2] = 0;
        rec[5] = (uint64_t)words; static char big[160]; strcpy(big, "x "); strcat(big, kClosedMark); rec[5] = (uint64_t)big; assert(tip() == 0); rec[5] = 0; assert(tip() == 55);
        assert(call(0x044C1970, 0) == 55);
        uint32_t u = 0; assert(call(0x04A96770, 5, (uint64_t)&u) == 1 && u == 999); assert(call(0x04A96770, 6, (uint64_t)&u) == 0);
        say("{\"here\":\"0\"}"); rec[3] = 0x5D143BBF; assert(tip() == 55);
    }
    { // whole stacks
        auto id = [](int n) { char h[40]; snprintf(h, sizeof h, "C100DB422F92822F0666316B%02X000200", n); return std::string(h); };
        auto tell_stacks = [&](const std::string& j) { stacks(nullptr, {"bhm_heist_stacks", 16}, {j.data(), j.size()}); };
        auto grp = [&](int g, int a, int n) { char h[24]; snprintf(h, sizeof h, "%X=7465B636:", g); std::string s = h; for (int i = 0; i < n; ++i) s += (i ? "," : "") + id(a + i); return s; };
        struct Block { uint64_t cb = 0; uint32_t reason = 0xC53CD33B, z = 0, loot = 0x0537AEB1, item = 0x7465B636; uint8_t h[16]; uint8_t rest[0x100] = {}; };
        auto take = [&](int n, uint32_t reason = 0xC53CD33B) { static Block b; b.reason = reason; std::string h = id(n); for (int i = 0; i < 16; ++i) b.h[i] = (uint8_t)strtoul(h.substr((size_t)i * 2, 2).c_str(), nullptr, 16);
            uint8_t before[0x40]; memcpy(before, &b, 0x40); uint64_t a[4] = {0x200000000ull, (uint64_t)&b}, res[4] = {}; FullCall c{a, res, 2, 0}; bank.clear(); ((Handler*)hooks[0x03E89A60])(&c); assert(memcmp(before, &b, 0x40) == 0 && res[0] == 0); return bank.size(); };
        assert(take(1) == 1);                                                  // nothing known: the game's own money
        tell_stacks("{\"s\":\"1\",\"g\":\"" + grp(1, 1, 5) + ";" + grp(2, 6, 5) + "\"}"); assert(take(1) == 1); // not finished yet
        tell_stacks("{\"g\":\"" + grp(3, 11, 3) + ";" + grp(0x1F, 20, 1) + "\",\"e\":\"1\"}");
        assert(take(2, 5) == 1);                                               // another reason
        assert(take(3) == 5 && bank[0].second == id(3) && bank[1].second == id(1) && bank[4].second == id(5) && bank[4].first == 0x7465B636);
        assert(take(3) == 1 && take(4) == 1);                                  // each stack once
        assert(take(12) == 3); assert(take(20) == 1); assert(take(99) == 1);
        sents.clear(); say("{}"); assert(sents.size() == 3 && sents[0] == "{\"id\":1,\"n\":5}" && sents[1] == "{\"id\":3,\"n\":3}" && sents[2] == "{\"id\":31,\"n\":1}");
        tell_stacks("{\"s\":\"1\",\"g\":\"" + grp(2, 6, 5) + "\",\"e\":\"1\"}"); assert(take(12) == 1 && take(6) == 5);
        tell_stacks("{\"s\":\"1\",\"g\":\"zz;=;5=;7=1:ab,;" + grp(9, 40, 2).substr(0, 60) + "\",\"e\":\"1\"}"); assert(take(40) == 1); // rubbish
        tell_stacks("{\"s\":\"1\",\"e\":\"1\"}"); assert(take(7) == 1); tell_stacks("");
        std::string big = "{\"s\":\"1\",\"e\":\"1\",\"g\":\""; for (int i = 0; i < 300; ++i) big += grp(1000 + i, 1, 5) + ";"; tell_stacks(big + "\"}");
        tell_stacks("{\"s\":\"1\",\"g\":\"" + grp(1, 1, 5) + "\",\"e\":\"1\"}"); assert(take(1) == 1); say("{\"hello\":\"1\"}"); assert(take(1) == 5); // the script was loaded again
        say("{\"here\":\"1\"}"); static Block b; b.item = 0x273D6E6F; assert(call(0x03E89B20, 0xC0000002, (uint64_t)&b) == 1); sents.clear(); say("{}"); assert(sents.size() == 1 && sents[0] == "{\"new\":true}"); b.item = 5; call(0x03E89B20, 1, (uint64_t)&b); sents.clear(); say("{}"); assert(sents.empty()); call(0x03E89B20, 1, 0); say("{\"here\":\"0\"}");
        for (int i = 0; i < 3000; ++i) step('x', 1, 13, 0); say("{}");
    }
    { // icons
        say("{\"blip\":\"4D\"}"); sent.clear(); assert(call(0x044BC2F0, 77, 0xAAAA) == 1); say("{}"); assert(sent.empty()); // our own marker
        assert(call(0x044BC2F0, 12, 0xC10C) == 1); assert(call(0x044BC550, 12, 0xD0D0) == 1); assert(call(0x044BC630, 12, 0xE0E0) == 1); say("{}"); assert(sent == "{\"mod\":\"0000C10C\"}");
        sent.clear(); call(0x044BC2F0, 13, 0xC10C); say("{}"); assert(sent.empty()); say("{\"hello\":\"1\"}"); assert(sent == "{\"mod\":\"0000C10C\"}"); // each once, and again for a new script
    }
    { // badges in the game's icon row
        const uint32_t hasH[5] = {0xAAAD706C, 0x502368B2, 0x03AE2BCE, 0x4477F47D, 0x99F720D0}, stH[5] = {0xAD5E0303, 0x57D8D3D1, 0xC85386A8, 0x71E3DE22, 0x733EB56E};
        const uint64_t pic[5] = {0xE5313D9EDC38CA08ull, 0x778C9852D96332E3ull, 0x079EC2002BB7BB4Full, 0x64997C28E185E481ull, 0xBE1E31370C017E5Bull};
        uint32_t hasId[5], stId[5];
        auto tick = [](double dt = 0.016) { ticker(nullptr, dt); };
        auto ticks = [&](int ms) { for (int t = 0; t < ms; t += 100) tick(0.1); }; // the row's clock: 0.1 s a tick at most
        auto rowsaid = [&] { std::string r; for (auto& s : sents) if (s.find("\"in\"") != std::string::npos) r = s; return r; };
        alignas(16) static uint8_t img[8][0x1C0];
        auto mkimg = [](uint8_t* im, uint64_t table, uint64_t key) { memset(im, 0, 0x1C0); memcpy(im, &table, 8); memcpy(im + 0x198, &key, 8); memcpy(im + 0x178, &key, 8); };
        auto keyof = [](uint8_t* im) { uint64_t k; memcpy(&k, im + 0x198, 8); return k; };
        auto update = [](uint8_t* im) { return reinterpret_cast<ImageUpdate*>(hooks[0x022CAA20])(im, nullptr, nullptr); };
        tick(); assert(g_row == 0); // nothing learned yet
        // the game makes its data (scriptbase): some other group first, then wantedInfo
        call(0x044BBE70, 0, 0x1234); assert(g_box == 0); assert(call(0x044BBE70, 0, 0xF790A7D4) == 0x77 && g_box == 0x77);
        call(0x044BBD50, 0x78, hasH[0], 0); assert(g_has_id[0] == 0); // the same name in another group
        for (int i = 0; i < 5; ++i) { hasId[i] = (uint32_t)call(0x044BBD50, 0x77, hasH[i], 0); stId[i] = (uint32_t)call(0x044BBF30, 0x77, stH[i], 0); }
        for (int i = 0; i < 5; ++i) assert(g_has_id[i] == hasId[i] && g_state_id[i] == stId[i]);
        sents.clear(); tick(); assert(g_row == 1 && rowsaid() == "{\"ok\":true,\"in\":\"\"}");
        sents.clear(); tick(); assert(rowsaid().empty()); // said once
        call(0x044CE600, hasId[3], 1); assert(uidata[hasId[3]] == 1); // the game lights its weapon place
        call(0x044CE600, 0x999, 1);                                    // something else entirely
        // the script wants three badges; one with the game's own picture is refused
        say("{\"rw\":\"A=0x00000000000000A1;C=0xE5313D9EDC38CA08;D=00000000000000D1\",\"rq\":\"1\"}");
        assert(g_wants == 2 && g_want[0].badge == 'A' && g_want[1].badge == 'D' && g_want[1].picture == 0xD1);
        say("{\"rw\":\"A=0x00000000000000A1;C=0x00000000000000C1;D=0x00000000000000D1\",\"rq\":\"1\"}"); assert(g_wants == 3);
        sents.clear(); tick();
        // free places in order: partner, vehicle, appearance (weapon is the game's)
        assert(g_slot[0].badge == 'A' && g_slot[4].badge == 'C' && g_slot[2].badge == 'D' && g_slot[3].badge == 0);
        assert(g_show[0] == 0xA1 && g_show[4] == 0xC1 && g_show[2] == 0xD1 && g_show[1] == 0);
        assert(uidata[stId[0]] == 1 && uidata[stId[4]] == 1 && uidata[stId[2]] == 1 && uidata[hasId[0]] == 0); // poked, not lit yet
        assert(rowsaid() == "{\"ok\":true,\"in\":\"\"}"); // asked: answered again
        // the images update: the partner image takes the alarm picture; another class and other places are left alone
        mkimg(img[0], B + 0x619DBA0, pic[0]); mkimg(img[1], B + 0x619DBA0, pic[3]); mkimg(img[7], B + 0x619DB00, pic[0]);
        changed.clear(); int before = images; update(img[0]); update(img[1]); update(img[7]);
        assert(images == before + 3 && keyof(img[0]) == 0xA1 && keyof(img[1]) == pic[3] && keyof(img[7]) == pic[0]);
        assert(changed.size() == 1 && changed[0].first == img[0] && changed[0].second == 0x4374ABEB);
        update(img[0]); assert(changed.size() == 1); // already right
        sents.clear(); tick(); assert(uidata[hasId[0]] == 1 && uidata[stId[0]] == 0 && g_slot[0].step == 2 && rowsaid() == "{\"ok\":true,\"in\":\"A\"}");
        // #6: an image that did not take the key (its reference stays the old one) is not "seen"
        fake_took_nothing = true; mkimg(img[2], B + 0x619DBA0, pic[4]); update(img[2]); fake_took_nothing = false;
        assert(keyof(img[2]) == 0xC1 && !seen(4, 0xC1));
        // the other two never update while hidden: shown after 0.3 s (they fade in from nothing), then they update
        ticks(400); assert(uidata[hasId[4]] == 1 && uidata[hasId[2]] == 1 && g_slot[4].step == 1);
        update(img[2]); assert(seen(4, 0xC1)); tick(); assert(g_slot[4].step == 2 && uidata[stId[4]] == 0);
        // the game says "off" for a place our badge holds: stays on; the game's numbers are kept as its wish
        call(0x044CE600, hasId[0], 0); assert(uidata[hasId[0]] == 1 && !g_slot[0].game_has);
        call(0x044CE6A0, stId[2], 0); assert(uidata[stId[2]] == 1 && g_slot[2].game_state == 0); // still poked: our number stays
        // the drill's count changes twice before its image updates: it gets the newest
        mkimg(img[3], B + 0x619DBA0, pic[2]); update(img[3]); assert(keyof(img[3]) == 0xD1);
        say("{\"rw\":\"A=0x00000000000000A1;C=0x00000000000000C1;D=0x00000000000000D2\"}"); tick();
        say("{\"rw\":\"A=0x00000000000000A1;C=0x00000000000000C1;D=0x00000000000000D3\"}"); tick();
        assert(g_show[2] == 0xD3); update(img[3]); assert(keyof(img[3]) == 0xD3);
        // the game wants its partner place: it gets it back, the alarm moves to the outfit place
        call(0x044CE600, hasId[0], 1); tick();
        assert(g_show[0] == 0 && g_slot[0].step == 3 && uidata[hasId[0]] == 1 && g_slot[1].badge == 'A');
        update(img[0]); assert(keyof(img[0]) == pic[0]); // the game's picture again
        tick(); assert(g_slot[0].step == 0 && !g_slot[0].stale && uidata[stId[0]] == 0);
        { // #1: every swapped image gets its own game key back, whatever happened to the notes
            mkimg(img[4], B + 0x619DBA0, pic[1]); update(img[4]); assert(keyof(img[4]) == 0xA1); // outfit image takes the alarm
            say("{\"rw\":\"A=0x00000000000000A1;C=0x00000000000000C1;D=0x00000000000000D3\"}");
            // the alarm moves from outfit to partner (the game wanted outfit) while the outfit image still holds it
            call(0x044CE600, hasId[0], 0); call(0x044CE600, hasId[1], 1); tick();
            assert(g_slot[1].step == 3 && g_slot[0].badge == 'A' && g_show[0] == 0xA1);
            mkimg(img[5], B + 0x619DBA0, pic[0]); update(img[5]); assert(keyof(img[5]) == 0xA1);
            update(img[4]); assert(keyof(img[4]) == pic[1]); // outfit, not partner, although partner shows the alarm now
            // all notes full of swapped images: a new image keeps its own picture
            static uint8_t many[260][0x1C0]; int took = 0;
            for (auto& m : many) { mkimg(m, B + 0x619DBA0, pic[0]); update(m); if (keyof(m) == 0xA1) ++took; }
            assert(took < 256 && keyof(many[259]) == pic[0]);
            alignas(16) static uint8_t extra[0x1C0];
            mkimg(extra, B + 0x619DBA0, pic[0]); update(extra); assert(keyof(extra) == pic[0]); // still full: all alive
            const uint64_t gone = 0x1234; memcpy(many[0], &gone, 8);                           // one is destroyed (memory reused)
            update(extra); assert(keyof(extra) == 0xA1);                                       // its note was found dead and freed
            mkimg(many[0], B + 0x619DBA0, pic[0]);                                             // a fresh image there again
            // the alarm leaves: every swapped image gets the partner picture back and its note comes free
            say("{\"rw\":\"C=0x00000000000000C1;D=0x00000000000000D3\"}"); tick(); assert(g_show[0] == 0);
            for (auto& m : many) { update(m); assert(keyof(m) == pic[0]); }
            update(extra); assert(keyof(extra) == pic[0]);
            update(img[5]); assert(keyof(img[5]) == pic[0]); tick(); tick();
            say("{\"rw\":\"A=0x00000000000000A1;C=0x00000000000000C1;D=0x00000000000000D3\"}"); tick(); tick(); assert(g_show[0] == 0xA1);
            mkimg(img[6], B + 0x619DBA0, pic[0]); update(img[6]); assert(keyof(img[6]) == 0xA1); // notes came free
            update(img[5]); assert(keyof(img[5]) == 0xA1);
            call(0x044CE600, hasId[1], 0); ticks(2000);
        }
        // the script stops: everything goes back
        say("{\"rw\":\"\"}"); tick();
        for (int i : {0, 2, 4}) assert(g_slot[i].step == 3 && uidata[hasId[i]] == 0 && g_show[i] == 0);
        update(img[2]); update(img[3]); assert(keyof(img[2]) == pic[4] && keyof(img[3]) == pic[2]);
        update(img[5]); update(img[6]); assert(keyof(img[5]) == pic[0] && keyof(img[6]) == pic[0]);
        ticks(1600);
        for (int i = 0; i < 5; ++i) assert(g_slot[i].step == 0 && !g_slot[i].poked && uidata[stId[i]] == 0);
        // #2: a pause (no ticks, or the HUD hidden) is not a refusal and does not drop the badges
        say("{\"rw\":\"C=0x00000000000000C1\"}"); tick(); const int c = g_slot[0].badge == 'C' ? 0 : 4; assert(g_slot[c].badge == 'C');
        std::this_thread::sleep_for(std::chrono::milliseconds(50)); // wall time does not count any more
        for (int t = 0; t < 100; ++t) { if (t % 10 == 0) say("{\"rw\":\"C=0x00000000000000C1\"}"); tick(0.1); } // 10 s, no row image updating (HUD hidden), the script still talking
        assert(g_slot[c].step == 1 && g_give_ups == 0 && g_row == 1); // waits on: nothing updated, nothing given up
        g_want_at -= 4000; tick(); assert(g_slot[c].badge == 0); // a script that stops talking: its badges go after 3 s
        ticks(2000);
        // #3: wantedInfo made again: the same numbers keep what we hold; a new number for a lit switch moves our light
        say("{\"rw\":\"A=0x00000000000000A1\"}"); tick(); const int a = g_slot[0].badge == 'A' ? 0 : 4;
        mkimg(img[0], B + 0x619DBA0, pic[a]); update(img[0]); tick(); assert(g_slot[a].step == 2 && uidata[hasId[a]] == 1);
        assert(call(0x044BBD50, 0x77, hasH[a], 0) != 0 && false == false); // made again: our fake gives a new number
        const uint32_t newId = g_has_id[a]; assert(newId != hasId[a] && g_slot[a].step == 1 && !g_slot[a].lit);
        tick(); assert(uidata[hasId[a]] == 0 && uidata[newId] == 1 && g_slot[a].step == 2); // old switch off, the new one lit
        hasId[a] = newId;
        sameId = hasId[a]; call(0x044BBD50, 0x77, hasH[a], 0); sameId = 0; assert(g_has_id[a] == hasId[a] && g_slot[a].step == 2 && g_slot[a].lit);
        {
            const uint32_t oldHas = hasId[a]; const int other = (a + 1) % 5;
            call(0x044BBD50, 0x77, hasH[a], 0); assert(g_lates == 1 && g_late[0].id == oldHas); // "off" left for the old number
            sameId = oldHas; call(0x044BBF30, 0x77, stH[other], 0); sameId = 0;                // the old number now names another field
            uidata[oldHas] = 7; tick(); assert(uidata[oldHas] != 0);                           // the "off" is not written (a poke may be)
            hasId[a] = g_has_id[a]; stId[other] = oldHas;
            tick(); assert(g_slot[a].step == 2 && uidata[hasId[a]] == 1);
        }
        // #5: the game removes wantedInfo (a save is loaded): ids and places are forgotten, ready again once it is made again
        call(0x044CD300, 0x77); assert(g_row == 0 && g_box == 0 && g_has_id[a] == 0 && g_slot[a].badge == 0 && g_slot[a].stale);
        call(0x044BBE70, 0, 0xF790A7D4); for (int i = 0; i < 5; ++i) { hasId[i] = (uint32_t)call(0x044BBD50, 0x77, hasH[i], 0); stId[i] = (uint32_t)call(0x044BBF30, 0x77, stH[i], 0); }
        tick(); assert(g_row == 1);
        update(img[0]); assert(keyof(img[0]) == pic[a]); // its noted image gets its own picture back at the next update
        say("{\"rw\":\"\"}"); ticks(2000);
        // pictures that are never taken while row images do update: after three places gave up, the script draws its badges
        say("{\"rw\":\"A=0x00000000000000A1;C=0x00000000000000C1;D=0x00000000000000D2\"}"); tick();
        mkimg(img[1], B + 0x619DBA0, pic[3]); // a row image that keeps updating (weapon, the game's)
        sents.clear(); for (int t = 0; t < 20; ++t) { update(img[1]); tick(0.1); }
        tick();
        assert(g_row == 2 && rowsaid() == "{\"ok\":false,\"in\":\"\"}");
        for (int i = 0; i < 5; ++i) assert(g_slot[i].badge == 0);
        call(0x044CD300, 0x77); assert(g_row == 0 && g_give_ups == 0);
        call(0x044BBE70, 0, 0xF790A7D4); for (int i = 0; i < 5; ++i) { hasId[i] = (uint32_t)call(0x044BBD50, 0x77, hasH[i], 0); stId[i] = (uint32_t)call(0x044BBF30, 0x77, stH[i], 0); }
        tick(); assert(g_row == 1);
        // #8: the script says "old": everything goes back, then the row's hooks come out
        g_row = 1; say("{\"hello\":\"1\",\"row\":\"0\"}"); for (int t = 0; t < 40; ++t) { update(img[1]); tick(0.1); }
        assert(g_row == -1 && !g_hook[kImage].on && !g_hook[kPutBool].on && g_hook[kFind].on);
    }
    say("rubbish"); say("{\"blip\":}"); say("{\"rw\":\"A=zz;D=;C=0x;Q=1;A\"}"); heard(nullptr, {}, {nullptr, 0});
    for (uint32_t i = 0; i < 500; ++i) { note('N', i, 0, 0); } say("{}");
    vise_plugin_shutdown(&h);
    for (auto& l : logs) if (l.find("bag step") != std::string::npos) puts(l.c_str());
    puts("ALL OK");
}
