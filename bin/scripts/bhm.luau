-- bhm.luau — Bank Heist Mod: rob the 8 bank vaults of Leonida yourself (VISE Luau script, GTA VI 1.0.2.1, single player)
-- Copyright (c) 2026 the Bank Heist Mod authors (SIEMIPIER). Free to use with public credit, see LICENSE.txt. Needs VISE 0.9.
-- Locker loot, robbed-bank sites, criminal profile, card payment and the mission pause are adapted from Perfect Heist
-- (Copyright (c) 2026 Raptor Legend, MIT License).

local RELEASE = true
local MOD_VERSION = "1.1.5"

local TR: any = { lang = "en", game = "en", force = nil, fold = false, t0 = 0.0, col = { de = 1, fr = 2, es = 3, zh = 4 },
	names = { en = "English", de = "Deutsch", fr = "Français", es = "Español", zh = "简体中文" }, order = { "en", "de", "fr", "es", "zh" } }
require("bhm_words")({ TR = TR })
TR.plain = { ["Ä"] = "AE", ["Ö"] = "OE", ["Ü"] = "UE", ["ä"] = "ae", ["ö"] = "oe", ["ü"] = "ue", ["ß"] = "ss", ["É"] = "E", ["È"] = "E", ["Ê"] = "E",
	["À"] = "A", ["Â"] = "A", ["Ç"] = "C", ["Î"] = "I", ["Ô"] = "O", ["Û"] = "U", ["é"] = "e", ["è"] = "e", ["ê"] = "e", ["ë"] = "e", ["à"] = "a", ["â"] = "a", ["ç"] = "c",
	["î"] = "i", ["ï"] = "i", ["ô"] = "o", ["ù"] = "u", ["û"] = "u", ["Á"] = "A", ["Í"] = "I", ["Ó"] = "O", ["Ú"] = "U", ["Ñ"] = "N", ["á"] = "a", ["í"] = "i",
	["ó"] = "o", ["ú"] = "u", ["ñ"] = "n", ["¿"] = "", ["¡"] = "" }
function TR.t(str: string): string
	local c = TR.col[TR.lang]
	local w = c and TR.words[str]
	if not w then return str end
	local out = w[c]
	if TR.fold then out = string.gsub(out, "[\xC2-\xC3][\x80-\xBF]", TR.plain) end
	return out
end
function TR.f(str: string, ...): string return string.format(TR.t(str), ...) end
function TR.n(one: string, many: string, n: number): string return n == 1 and TR.t(one) or TR.f(many, n) end
function TR.up(str: string): string
	return (string.gsub(string.upper(str), "\xC3([\xA0-\xBE])", function(c: string): string
		if c == "\xB7" then return "\xC3\xB7" end
		return "\xC3" .. string.char(string.byte(c) - 32)
	end))
end
function TR.read(): string
	local ok, v = pcall(vise.native.call, "0x397CA033246E825A", "->i32")
	if not ok or type(v) ~= "number" then return "en" end
	TR.raw = v
	if v >= 0 and v < 32 then return ({ [1] = "fr", [2] = "de", [4] = "es", [11] = "es" })[v] or "en" end
	v = v % 4294967296
	for code, l in { ["de"] = "de", ["de-de"] = "de", ["german"] = "de", ["fr"] = "fr", ["fr-fr"] = "fr", ["french"] = "fr",
		["es"] = "es", ["es-es"] = "es", ["es-mx"] = "es", ["mx"] = "es", ["spanish"] = "es", ["mexican"] = "es",
		["zh"] = "zh", ["zh-cn"] = "zh", ["zh-hans"] = "zh", ["zh-hant"] = "zh", ["chinese"] = "zh", ["cn"] = "zh" } do
		if v == vise.joaat(code) % 4294967296 then return l end
	end
	return "en"
end

local CFG = {
	dev_keys = false, -- Ctrl+Numpad set-up keys and Ctrl+arrow drill nudges (for mapping)
	mapping_menu = false, -- F9 mapping menu (add or fix a vault yourself). Set true to turn it on
	drill_seconds = 45.0,          -- time to hold E until the vault opens (only without the minigame)
	door_radius = 1.5,             -- how close to the vault's door spot Lucia must stand to start drilling
	cancel_radius = 2.0,           -- walking further than this from the door stops the drill
	alarm_radius = 1.6,            -- how close to the alarm box you must be to cut the alarm
	alarm_link_radius = 60.0,      -- an alarm box belongs to a vault door within this distance
	pc_radius = 1.2,               -- how close to the security PC you must be to cut the alarm there
	pc_seconds = 4,                -- hold E this long at the security PC to cut the vault alarm
	vault_scan_radius = 15.0,      -- cash piles within this distance mark a vault
	wanted_on_alarm = 3,           -- wanted level when the vault opens with the alarm still armed
	bank_radius = 45.0,            -- "in the bank": within this distance of the vault door
	leave_radius = 120.0,          -- "left the bank" after a robbery: further than this
	jason_model = "0xFBF1DAE41545B75D", -- Jason's model key
	weld_scenario = 0xA3A131C9,    -- kneel_weld_wall scenario (fallback when the drill animation does not play)
	door_ray_length = 4.0,         -- how far ahead of the door spot to look for the vault door
	map_key = "F9",                -- opens the mapping menu (F7 is the game's first-person switch)
	open_step_back = 0.6,          -- before the door swings, Lucia must be this far behind the door spot
	rot_radians = true,            -- entity rotations are in radians on this game version
	door_swing_deg = 95.0,         -- how far the door is swung open when set directly (degrees)
	door_swing_seconds = 1.5,      -- how long the swing-open takes
	door_try_push = false,         -- open the door with a physics push (makes it spin) - leave off
	door_push = 60.0,              -- force per tick for the physics push
	door_hold_open = true,         -- keep re-applying the open rotation if the door does not stay open
	door_hide_fallback = true,     -- if all else fails: hide the door and turn its collision off
	teleport_fallback = false,     -- old behaviour: move Lucia into the vault instead of opening the door
	door_system = true,            -- open the vault door through the game's door system (smooth, real swing)
	drill_anim = true,             -- play the heist drilling animation on Lucia; falls back to the weld pose
	drill_minigame = true,         -- the drill minigame; false = just hold the interact key (key_interact)
	mg_seconds = 40.0,             -- drilling time with both needles in their zones the whole time
	mg_zone = 0.34,                -- size of the pink zones (part of the gauge)
	mg_drift = 0.05,               -- how fast the zones wander
	mg_rise = 0.40,                -- needle speed up while its button is held
	mg_fall = 0.28,                -- needle speed down while it is not
	mg_heat_up = 0.15,             -- heat per second for each needle outside its zone
	mg_heat_down = 0.20,           -- cooling per second while both needles are inside
	mg_jam_seconds = 3.0,          -- full heat jams the drill this long
	mg_jam_penalty = 0.10,         -- progress lost when the drill jams (part of 1)
	mg_easy_mode = false,          -- easier drilling: faster, wider zones, less heat (also in VISE's menu)
	status_badges = true,          -- bank status as round badges at the top right (they go away when done); false = the old rows
	badge_dx = 0,                  -- move the badge row left (+) / right (-) in screen units
	badge_dy = 0,                  -- move the badge row down (+) / up (-) in screen units
	badge_row = "old",             -- "game": the badges go into the game's own icon row under the wanted stars (needs bhm-heist.asi 0.8.0; restart the game after changing it); "old": drawn as in 1.1.0
	native_gauges = true,          -- drill gauges in the game's own HUD style (game glow + buttons); false = the old dials
	mg_mouse = false,              -- also use the mouse buttons (off: the left button would fire a weapon in hand)
	key_ring_left = "Q",           -- presses the left drill ring
	key_ring_right = "E",          -- presses the right drill ring
	key_stop = "X",                -- stops drilling (Backspace always works too)
	key_drill = "F",               -- starts the drill at the door (the game's prompt works as well)
	key_interact = "E",            -- Yasmani's counter, cutting the alarm, holding the drill without the minigame
	pad_ring_left = "LT",
	pad_ring_right = "RT",
	pad_stop = "B",
	pad_drill = "Y",
	pad_interact = "Y",
	mg_pad_follow = 3.0,           -- how fast a needle follows its controller trigger
	drill_sound = true,            -- drill sounds (scripts\bhm_sounds\)
	drill_sound_realistic = false, -- true: recorded drill sounds, false: the ones made for this mod (also in VISE's menu)
	drill_sound_volume = 0.5,      -- drill sound volume, 0 to 1 (also in VISE's menu: Bank Heist Mod)
	sound_switch_delay = 0.6,      -- seconds in / out of the pink zone before the drill sound changes
	drill_shake = 0.004,           -- how much the drill vibrates while it runs, in metres (0 = off)
	hold_wanted = true,            -- in a bank whose alarm you cut, no wanted stars at all (unless a witness calls)
	close_robbed_bank = true,      -- after a clean getaway the game counts the bank as robbed too (closed, like after its own heists)
	pro_points_big = 10,           -- the same for the Sinfrontera National Bank
	pro_points = 3,                -- clean getaway: points toward "Professional" in the game's criminal profile (0 = off)
	locker_fill = 0.5,             -- small lockers you shoot open after the vault: chance of real loot in an empty one (0 = never)
	locker_max = 10,               -- at most this many lockers get loot per robbery
	locker_gems = 0.8,             -- of those: share with gems, the rest marked bills
	minigame_alarm = false,        -- find a code at the security PC instead of waiting for the hack
	big_heist = true,              -- false: no Sinfrontera heist and no breaching charge at Yasmani's (counts from the next start of the game)
	vault_music = false, -- your own song plays in its big vault: scripts/bhm_sounds/vault_song.wav or .opus (the installer sets it up)
	vault_music_volume = 0.6,      -- 0 to 1
	vault_closed_days = 3,         -- game days until there is money again in a vault you robbed (the ones without money of the game's own)
	big_closed_days = 3,           -- game days the Sinfrontera bank stays closed after you robbed it and got away; then the money is back
	breach_price = 20000,          -- a breaching charge at Yasmani's (the first one is free)
	big_bag_max = 140000,          -- dollars of marked bills from the big vault until a bag is full (one stack is $20,000)
	big_bag = true,                -- at the Sinfrontera bank marked bills take less room in the bag (needs bhm-heist.asi)
	minigame_cctv = false,         -- a mirror puzzle at the server rack instead of shooting it
	pause_in_missions = true,      -- during a game mission the mod stays out of the way (a robbery already started goes on)
	pc_typing = true,              -- Lucia types at the security PC while she cuts the alarm
	jason_can_drill = false,       -- true lets Jason drill the vault too (UNTESTED: the drill clips are made for Lucia)
	kit_required = true,           -- drilling needs Yasmani's vault kit and one charge per vault
	kit_after_story = true,        -- Yasmani only gets in touch once the story mission VCIA Takedown is done
	kit_gift_charges = 2,          -- charges that come with the kit
	charge_price = 2500,           -- price of one pack of charges
	charges_per_pack = 2,          -- charges in one pack
	charge_packs = { { 2, 2500 }, { 4, 4800 }, { 8, 9000 } }, -- Yasmani's list: { charges, price }
	pay_card = true,               -- at Yasmani's: pay by card (bank account) first, cash when the account is short
	yasmani_text_after = 20.0,     -- seconds before Yasmani's text (once; with kit_after_story: after the mission)
	phone_text = false,            -- put Yasmani's text into the phone's Messages app (stays in your save); v1.20d: off for now
	yasmani_words = "Got something for you to pick up at the store.", -- what Yasmani's message says
	shop_radius = 3.0,             -- how close to Yasmani's counter for his prompts
	drill_prop = true,             -- put the drill on the vault door
	drill_fwd = 0.55,              -- metres in front of Lucia where the drill sits
	drill_up = -0.07,              -- metres up from Lucia's hips
	drill_side = 0.0,              -- metres to her right
	kneel_dist = 0.50,             -- Lucia kneels this far from the door
	walk_in = 0.98,                -- how far the kneel-down animation moves her forward
	min_start = 0.75,              -- Lucia starts at least this far from the door surface
	anim_back = 0.35,              -- step Lucia back this far before the drill animation
	drill_gap = -0.01,             -- the drill sits this far in front of the door surface
	lock_heading = true,           -- keep Lucia facing the door while drilling
	drill_pitch = 0.0,             -- drill tipped forward/back (degrees)
	drill_roll = 270.0,            -- drill leaned left/right (degrees)
	drill_yaw = 95.0,              -- drill turned from Lucia's heading (degrees)
}
for _, k in ipairs({ "key_ring_left", "key_ring_right", "key_stop", "key_drill", "key_interact" }) do
	CFG[k] = string.upper(tostring(CFG[k] or ""))
end

local N = {
	SET_CURRENT_WEAPON = { "0xAB6883F352096D4D", "h,u32,b,i32,b,b,i32->" },
	GET_SELECTED_WEAPON = { "0xA8FED2547BDA3A0F", "h->u32" },
	UNARMED_HASH = { "0x12D191DEF700EF66", "h->u32" },
	PLAYER_PED_ID = { "PLAYER::PLAYER_PED_ID", "->h" },
	GET_ENTITY_COORDS = { "ENTITY::GET_ENTITY_COORDS", "h,b->v3" },
	GET_ENTITY_HEADING = { "0x91D0AAF83DCF226A", "h->f32" },
	SET_ENTITY_HEADING = { "0xBA3B9AE430D463F9", "h,f32->" },
	GET_ENTITY_MODEL = { "0x6DEF2C9A2589560C", "h->u64" },
	SET_COORDS = { "0x53E25C7ADC65CCAE", "h,v3,b,b,b,f32->" },
	OBJ_EXISTS = { "OBJECT::DOES_OBJECT_OF_TYPE_EXIST_AT_COORDS", "v3,f32,u64,b->b" },
	SCENARIO = { "0xEDD6EAB0ADB4ABC9", "h,u32,i32,b,u32,f32,b->" },
	CLEAR_TASKS = { "0x834CDF67555CB075", "h,b,b->" },
	GO_TO_COORD = { "0x8705C177A43BB734", "h,v3,f32,h,u64,u32,f32->" },
	SET_WANTED = { "0x88C97E5E37D82C5F", "h,i32->" },
	LOS_PROBE = { "0x5CE1AA79C886F927", "v3,v3,i32,h,i32->i32" },
	SHAPE_RESULT = { "0xAEF704E212175383", "i32,buf,buf,buf,buf,b->i32" },
	GET_ROT = { "0x3CD34B701F635079", "h,i32->v3" },
	SET_ROT = { "0x0121BBE16337CEB2", "h,v3,i32,b->" },
	FREEZE = { "0x294E68AB82610485", "h,b->" },
	INTERIOR_AT = { "0xA3B96F8F322C9361", "v3->i32" },
	PIN_INTERIOR = { "0x4097FE9742C2CC15", "i32->" },
	INTERIOR_READY = { "0x2BA240376BEA9F2D", "i32->b" },
	SET_DYNAMIC = { "0x09931CBB0403BB8C", "h,b->" },
	ACT_PHYSICS = { "0x0F1DF8CF8EFCEE52", "h->" },
	APPLY_FORCE = { "0xCCC0F63B0EA170A2", "h,i32,v3,v3,i32,b,b,b,b,b->" },
	GET_WANTED = { "0xF6740262543ACD06", "h->i32" },
	CLEAR_WANTED = { "0x6D738559B1B46693", "h->" },
	WITNESSES = { "0xD7790B74961E7E88", "h->b" },
	DAMAGED_BY_PED = { "0xD2AD278166CB163B", "h->b" },
	ABSOLVE = { "0x18C604751D80CE34", "h,i32,b->" },
	CAM_COORD = { "0xF467A691A6ACDFDF", "->v3" },
	CAM_ROT = { "0xA7D6A859FDAD2D4A", "i32->v3" },
	SHOOTING = { "0x32F80E5ECB9E97D7", "h->b" },
	WANTED_SCORE = { "0xB7E09B7422A029FE", "h->i32" },
	BULLET_HIT = { "0x30BEE7EB3EAC1A43", "v3,f32,b,b->b" },
	CLOSEST_OBJ = { "OBJECT::GET_CLOSEST_OBJECT_OF_TYPE", "v3,f32,u64,u64,b->h" },
	REQ_ANIM_DICT = { "0xCDE06B4B579D5D52", "u32->" },
	ANIM_DICT_LOADED = { "0xFF64BF35D8009017", "u32->b" },
	PLAY_SCRIPTED_ANIM = { "0xB818030E885E113A", "h,buf->" },
	IS_PLAYING_ANIM = { "0x593B6EB7211B62A3", "h,u32,u32,i32->b" },
	STOP_ANIM_TASK = { "0x2BF15FF56800C95E", "h,u32,u32,f32->" },
	DOOR_FROM_ENTITY = { "0x00D31BCE46639701", "h->u64" },
	DOOR_FLAGS = { "0x395269F19E3F424E", "u64,b,i32,i32,i32->" },
	DOOR_SET_RATIO = { "0xD86113579EC79365", "u64,f32,b,i32->" },
	DOOR_GET_RATIO = { "0x568293CB26F4DBBC", "u64->f32" },
	DOOR_IS_LOCKED = { "0x3ADEA79DDF95AD81", "u64->b" },
	DOOR_LOCK_STATE = { "0x1DE879FD25AF2169", "u64,i32->" },
	ITEMSET_NEW = { "0xCCDFF9A55E50E9F7", "b->u64" },
	ITEMSET_FREE = { "0xEFAB646D8ED43960", "u64->" },
	ITEMSET_SIZE = { "0x539FE756AA0D1C8A", "u64->i32" },
	ITEMSET_AT = { "0xF05489EDD8A5D1D3", "i32,u64->u64" },
	ITEM_ENTITY = { "0x2B1050F111FB3F50", "u64->h" },
	ATTACHED_TO = { "0x75A99B7EA928EC77", "h->h" },
	IS_ATTACHED = { "0x40A63F48119529C5", "h->b" },
	IS_MISSION_ENT = { "0xB24B442EEC7E6F09", "h->b" },
	INV_CHILD = { "0xD4C7C4BB3265B7A0", "i32,buf,i32,buf->b" },
	DETACH = { "0x4071352C9B321629", "h,b,b->" },
	NEAR_POINT = { "0xF9ACE1E1A64A83B4", "v3,f32,u64,i32->i32" },
	CARRIED_ALL = { "0xC5BC713F4A53174D", "h,u64->" },
	INV_OF_OBJ = { "0x406BB357E4B54984", "h->i32" },
	INV_LIST = { "0xC1A5C0029BF076F3", "i32,buf,buf->i32" },
	INV_LIST_AT = { "0x2C0326487D05DB3C", "i32,i32,buf->b" },
	INV_LIST_FREE = { "0xE6BD179ABD5D0CC5", "i32->b" },
	ADD_CASH = { "VISE::_ADD_CASH", "u32,i64->i64" },
	BANK_DEBIT = { "VISE::_BANK_DEBIT", "i64->i64" },
	CREATE_OBJECT = { "VISE::_CREATE_OBJECT", "u64,v3,b->i32" },
	REQ_MODEL = { "0x9DB903CF05D701C5", "u64,b->" },
	MODEL_LOADED = { "0x622A2E49ED7C4747", "u64->b" },
	OFFSET_IN_WORLD = { "ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS", "h,v3->v3" },
	DELETE_OBJECT = { "OBJECT::DELETE_OBJECT", "buf->" },
	ENTITY_EXISTS = { "ENTITY::DOES_ENTITY_EXIST", "h->b" },
	NEAREST_SITE = { "0x9CC1940246AC4957", "v3,f32,b,b->u32" },
	RESET_SITE = { "0xEF59D745E01C1081", "u32->" },
	SITE_INFO = { "0x31A680B23ADA811A", "u32,buf->b" },
	SITE_STATE = { "0x4BE4B4294A8DD724", "u32,i32->" },
	PRO_WHO = { "0x726FFB7950D1EB82", "->u32" },
	PRO_GET = { "0xDBC5FD94E329B1B7", "u32->f32" },
	PRO_SET = { "0x4FA3A918D3A62600", "u32,f32->" },
	PRO_BROKEN = { "0x8E7E5529D775CC9F", "u32->i32" },
	SET_VISIBLE = { "0x37B27ED0E86B4B03", "h,b->" },
	SET_COLLISION = { "0xF6BAC47309907DF6", "h,b,b,b->" },
}
local NAMES_RESOLVED = false
local function resolve_names(): ()
	if NAMES_RESOLVED then return end
	NAMES_RESOLVED = true
	for _, e in pairs(N) do
		if type(e) == "table" and type(e[1]) == "string" and string.find(e[1], "::", 1, true) then
			local ok, h = pcall(vise.native.resolve, e[1])
			if ok and type(h) == "string" and #h > 2 then e[1] = h else NAMES_RESOLVED = false end
		end
	end
end
pcall(resolve_names)

local LOGN = { n = 0 }
local function log_(msg: string): ()
	LOGN.n = LOGN.n + 1
	if LOGN.n > 8 then return end
	vise.log("[bhm] " .. msg)
end

local function nat(entry, ...)
	local ok, a, b, c = pcall(vise.native.call, entry[1], entry[2], ...)
	if not ok then
		if string.find(tostring(a), "unavailable", 1, true) then return nil end
		log_("native " .. entry[1] .. " failed: " .. tostring(a))
		return nil
	end
	return a, b, c
end

local function dist(ax: number, ay: number, az: number, bx: number, by: number, bz: number): number
	local dx, dy, dz = ax - bx, ay - by, az - bz
	return math.sqrt(dx * dx + dy * dy + dz * dz)
end

local VAULTS = {}

local BUILTIN = {
	{
	  door = { x = -947.54, y = -1089.72, z = 2.58, h = 1.3422 },
	  server = { x = -940.83, y = -1080.94, z = 2.58, h = 6.0457, hit = { x = -940.64, y = -1080.16, z = 3.08 } },
	  pc = { x = -941.61, y = -1082.14, z = 2.58, h = 1.1855 },
	  area = { { x = -938.91, y = -1102.26, z = 2.79 }, { x = -946.25, y = -1099.54, z = 2.65 },
		{ x = -947.12, y = -1088.45, z = 2.16 }, { x = -942.06, y = -1079.73, z = 2.31 },
		{ x = -935.39, y = -1072.39, z = 2.38 }, { x = -928.80, y = -1075.13, z = 2.11 },
		{ x = -929.72, y = -1076.96, z = 2.22 }, { x = -936.43, y = -1091.50, z = 2.65 },
		{ x = -935.41, y = -1092.65, z = 2.10 }, { x = -939.08, y = -1102.37, z = 2.68 } },
	},
	{
	  door = { x = 1704.29, y = 61.10, z = 3.30, h = 0.0486 },
	  server = { x = 1722.99, y = 61.21, z = 3.30, h = 4.7143, hit = { x = 1723.77, y = 61.21, z = 3.80 } },
	  pc = { x = 1722.01, y = 61.50, z = 3.30, h = 0.1092 },
	  area = { { x = 1681.35, y = 60.97, z = 3.27 }, { x = 1680.49, y = 66.35, z = 3.58 },
		{ x = 1684.16, y = 66.18, z = 3.40 }, { x = 1685.14, y = 63.32, z = 3.56 },
		{ x = 1685.43, y = 62.13, z = 3.56 }, { x = 1690.97, y = 62.32, z = 3.38 },
		{ x = 1690.42, y = 65.87, z = 3.24 }, { x = 1712.51, y = 66.37, z = 2.87 },
		{ x = 1713.05, y = 62.53, z = 2.95 }, { x = 1716.85, y = 62.67, z = 3.24 },
		{ x = 1718.65, y = 62.32, z = 3.32 }, { x = 1723.15, y = 62.32, z = 3.44 },
		{ x = 1723.41, y = 59.52, z = 3.44 }, { x = 1728.75, y = 59.49, z = 3.27 },
		{ x = 1729.08, y = 57.04, z = 3.23 }, { x = 1718.39, y = 56.76, z = 2.56 },
		{ x = 1717.08, y = 57.56, z = 2.66 }, { x = 1714.61, y = 57.63, z = 3.15 },
		{ x = 1713.39, y = 57.60, z = 3.11 }, { x = 1712.90, y = 55.12, z = 2.93 },
		{ x = 1707.28, y = 54.76, z = 3.02 }, { x = 1701.86, y = 54.45, z = 2.84 },
		{ x = 1695.32, y = 53.14, z = 2.74 }, { x = 1695.44, y = 49.01, z = 3.38 },
		{ x = 1682.15, y = 49.61, z = 3.09 }, { x = 1682.81, y = 55.43, z = 3.03 },
		{ x = 1682.11, y = 60.26, z = 2.78 }, { x = 1681.59, y = 60.96, z = 2.73 },
		{ x = 1680.88, y = 60.37, z = 2.80 } },
	},
	{
	  door = { x = 1626.97, y = 39.61, z = 3.10, h = 0.1175 },
	  server = { x = 1618.12, y = 48.17, z = 3.13, h = 0.0328, hit = { x = 1618.09, y = 49.02, z = 3.63 } },
	  pc = { x = 1619.15, y = 27.12, z = 3.10, h = 3.3733 },
	  area = { { x = 1650.11, y = 30.65, z = 3.01 }, { x = 1650.21, y = 29.88, z = 3.01 },
		{ x = 1653.68, y = 30.40, z = 3.06 }, { x = 1653.79, y = 25.60, z = 3.20 },
		{ x = 1622.15, y = 23.04, z = 2.60 }, { x = 1621.85, y = 25.98, z = 2.61 },
		{ x = 1610.29, y = 21.87, z = 3.30 }, { x = 1607.65, y = 51.33, z = 2.50 },
		{ x = 1643.68, y = 51.99, z = 1.91 }, { x = 1643.44, y = 40.31, z = 1.18 },
		{ x = 1641.43, y = 42.60, z = 3.11 }, { x = 1643.83, y = 39.85, z = 2.77 },
		{ x = 1645.78, y = 39.49, z = 2.55 }, { x = 1648.72, y = 35.36, z = 2.81 },
		{ x = 1648.93, y = 34.64, z = 2.81 }, { x = 1652.88, y = 35.38, z = 3.31 },
		{ x = 1653.10, y = 33.81, z = 3.40 }, { x = 1649.94, y = 33.53, z = 2.88 },
		{ x = 1650.60, y = 30.70, z = 2.63 } },
	},
	{
	  door = { x = 1398.60, y = 371.78, z = 3.66, h = 1.5694 },
	  server = { x = 1400.57, y = 367.75, z = 3.66, h = 4.5129, hit = { x = 1401.37, y = 367.59, z = 4.16 } },
	  pc = { x = 1396.23, y = 367.72, z = 3.66, h = 0.0600 },
	  fit = { side = 0, up = -0.07, gap = -0.01, yaw = 95, pitch = 0, roll = 270 },
	  area = { { x = 1392.69, y = 352.99, z = 3.88 }, { x = 1403.63, y = 354.20, z = 3.09 },
		{ x = 1407.17, y = 356.92, z = 3.21 }, { x = 1408.93, y = 360.04, z = 3.48 },
		{ x = 1408.60, y = 372.31, z = 3.20 }, { x = 1402.92, y = 371.81, z = 3.36 },
		{ x = 1401.95, y = 373.59, z = 3.21 }, { x = 1392.56, y = 373.39, z = 3.17 },
		{ x = 1393.05, y = 369.70, z = 2.79 }, { x = 1397.49, y = 369.78, z = 3.00 },
		{ x = 1399.29, y = 369.41, z = 3.47 }, { x = 1395.67, y = 368.74, z = 3.56 },
		{ x = 1395.83, y = 363.26, z = 3.61 }, { x = 1395.97, y = 358.17, z = 3.20 },
		{ x = 1395.49, y = 357.16, z = 3.18 }, { x = 1394.85, y = 357.52, z = 3.19 },
		{ x = 1394.79, y = 358.73, z = 3.24 }, { x = 1391.31, y = 358.75, z = 3.63 },
		{ x = 1391.92, y = 352.85, z = 3.65 } },
	},
	{
	  door = { x = 1786.91, y = 1166.22, z = 4.03, h = 0.0847 },
	  server = { x = 1785.20, y = 1160.98, z = 4.05, h = 1.0845, hit = { x = 1784.57, y = 1161.32, z = 4.55 } },
	  pc = { x = 1785.40, y = 1159.04, z = 4.03, h = 1.4474 },
	  area = { { x = 1770.55, y = 1144.03, z = 4.15 }, { x = 1766.49, y = 1148.93, z = 3.77 },
		{ x = 1765.74, y = 1149.58, z = 3.64 }, { x = 1769.13, y = 1152.17, z = 3.65 },
		{ x = 1769.15, y = 1155.44, z = 3.41 }, { x = 1765.26, y = 1156.40, z = 3.47 },
		{ x = 1764.93, y = 1158.98, z = 3.54 }, { x = 1769.39, y = 1158.97, z = 3.66 },
		{ x = 1769.34, y = 1161.59, z = 3.35 }, { x = 1769.29, y = 1165.47, z = 3.54 },
		{ x = 1767.41, y = 1166.94, z = 3.34 }, { x = 1767.33, y = 1168.89, z = 3.52 },
		{ x = 1769.99, y = 1169.10, z = 3.78 }, { x = 1770.22, y = 1174.14, z = 4.08 },
		{ x = 1775.43, y = 1174.65, z = 3.84 }, { x = 1775.43, y = 1170.12, z = 3.92 },
		{ x = 1785.51, y = 1171.19, z = 3.83 }, { x = 1788.02, y = 1171.27, z = 3.94 },
		{ x = 1788.81, y = 1166.48, z = 4.10 }, { x = 1788.81, y = 1147.35, z = 3.79 },
		{ x = 1782.36, y = 1147.10, z = 3.50 }, { x = 1782.30, y = 1142.49, z = 3.82 },
		{ x = 1778.44, y = 1142.70, z = 3.59 }, { x = 1779.00, y = 1146.66, z = 3.47 },
		{ x = 1773.17, y = 1147.15, z = 3.67 }, { x = 1770.68, y = 1144.19, z = 3.72 } },
	},
	{
	  door = { x = -606.76, y = -292.14, z = 3.39, h = 3.1026 },
	  server = { x = -614.00, y = -297.05, z = 3.39, h = 1.7390, hit = { x = -614.79, y = -297.18, z = 3.89 } },
	  pc = { x = -610.19, y = -297.43, z = 3.39, h = 3.1694 },
	  area = { { x = -600.86, y = -308.93, z = 3.28 }, { x = -595.75, y = -311.55, z = 3.15 },
		{ x = -594.30, y = -308.45, z = 3.30 }, { x = -589.22, y = -311.28, z = 3.41 },
		{ x = -588.76, y = -309.17, z = 3.28 }, { x = -586.69, y = -307.07, z = 3.11 },
		{ x = -583.70, y = -306.30, z = 2.97 }, { x = -583.73, y = -304.27, z = 2.89 },
		{ x = -586.72, y = -302.00, z = 3.14 }, { x = -584.19, y = -300.26, z = 2.90 },
		{ x = -583.72, y = -298.10, z = 2.85 }, { x = -586.41, y = -295.64, z = 3.19 },
		{ x = -586.44, y = -293.77, z = 3.00 }, { x = -583.16, y = -293.82, z = 3.17 },
		{ x = -583.99, y = -291.42, z = 3.22 }, { x = -586.37, y = -288.48, z = 3.14 },
		{ x = -586.89, y = -286.97, z = 3.16 }, { x = -591.43, y = -287.29, z = 3.34 },
		{ x = -602.85, y = -287.21, z = 3.55 }, { x = -608.56, y = -287.81, z = 3.19 },
		{ x = -610.70, y = -285.89, z = 3.34 }, { x = -619.43, y = -286.25, z = 3.37 },
		{ x = -619.65, y = -293.51, z = 3.65 }, { x = -614.92, y = -293.04, z = 3.54 },
		{ x = -614.39, y = -298.51, z = 3.50 }, { x = -620.32, y = -299.35, z = 3.34 },
		{ x = -620.26, y = -300.70, z = 3.10 }, { x = -602.24, y = -302.45, z = 3.17 },
		{ x = -599.40, y = -301.97, z = 3.04 }, { x = -597.30, y = -303.54, z = 2.78 },
		{ x = -601.27, y = -304.15, z = 3.17 }, { x = -601.33, y = -309.15, z = 3.30 } },
	},
	{
	  door = { x = -725.24, y = -157.03, z = 2.94, h = 1.6495 },
	  server = { x = -723.98, y = -143.84, z = 2.94, h = 1.3767, hit = { x = -724.76, y = -143.69, z = 3.44 } },
	  pc = { x = -723.04, y = -144.13, z = 2.94, h = 3.4245 },
	  area = { { x = -720.89, y = -173.81, z = 3.25 }, { x = -724.89, y = -173.20, z = 2.77 },
		{ x = -725.96, y = -173.34, z = 2.74 }, { x = -725.30, y = -177.82, z = 2.80 },
		{ x = -730.40, y = -178.27, z = 3.14 }, { x = -729.02, y = -164.82, z = 2.62 },
		{ x = -730.24, y = -163.16, z = 2.80 }, { x = -730.33, y = -141.95, z = 1.57 },
		{ x = -726.71, y = -140.40, z = 2.80 }, { x = -726.67, y = -136.13, z = 3.11 },
		{ x = -722.08, y = -136.12, z = 2.90 }, { x = -722.44, y = -144.58, z = 2.58 },
		{ x = -721.33, y = -145.71, z = 2.34 }, { x = -720.37, y = -148.08, z = 2.56 },
		{ x = -719.29, y = -154.07, z = 2.56 }, { x = -721.00, y = -154.42, z = 2.57 },
		{ x = -720.93, y = -158.33, z = 2.87 }, { x = -720.75, y = -173.71, z = 2.93 } },
	},
	{
	  door = { x = -1740.97, y = -497.27, z = 4.65, h = 1.4768 },
	  server = { x = -1737.90, y = -492.57, z = 4.65, h = 1.6285, hit = { x = -1739.05, y = -492.64, z = 5.15 } },
	  pc = { x = -1737.83, y = -492.58, z = 4.65, h = 1.2775 },
	  area = { { x = -1718.36, y = -490.52, z = 4.83 }, { x = -1719.96, y = -497.82, z = 4.41 },
		{ x = -1716.38, y = -499.78, z = 4.50 }, { x = -1717.10, y = -505.56, z = 4.69 },
		{ x = -1720.46, y = -506.83, z = 4.39 }, { x = -1723.26, y = -513.78, z = 4.77 },
		{ x = -1736.83, y = -510.05, z = 4.15 }, { x = -1742.64, y = -508.98, z = 4.45 },
		{ x = -1738.24, y = -504.77, z = 4.57 }, { x = -1737.15, y = -502.38, z = 4.39 },
		{ x = -1741.68, y = -499.92, z = 4.34 }, { x = -1739.95, y = -493.71, z = 4.73 },
		{ x = -1738.38, y = -493.30, z = 4.24 }, { x = -1738.11, y = -490.29, z = 4.56 },
		{ x = -1729.65, y = -488.34, z = 4.74 }, { x = -1718.11, y = -490.40, z = 4.54 } },
	},
}

CFG.more_banks = {
	{
	  place = 0x0C2F516B,
	  door = { x = -1289.33, y = -1685.67, z = 3.92, h = 1.1332 },
	  server = { x = -1289.25, y = -1691.28, z = 3.92, h = 0.2575, hit = { x = -1289.40, y = -1690.72, z = 4.42 } },
	  pc = { x = -1289.62, y = -1692.06, z = 3.92, h = 1.4338 },
	  area = "-1264.48,-1694.80,3.92;-1266.28,-1699.32,3.92;-1272.15,-1696.63,3.92;-1272.02,-1699.51,3.92;-1268.33,-1700.60,3.93;-1269.67,-1704.01,3.98;-1273.73,-1701.71,3.92;-1274.45,-1701.86,3.92;-1281.23,-1698.41,3.92;-1280.60,-1697.06,3.92;-1282.10,-1695.57,4.18;-1281.59,-1693.64,3.92;-1283.39,-1691.97,3.92;-1285.82,-1692.51,3.92;-1287.11,-1696.57,3.91;-1288.63,-1695.82,3.92;-1290.01,-1692.88,3.95;-1289.19,-1691.08,3.92;-1290.51,-1688.68,4.07;-1294.64,-1685.20,3.87;-1293.33,-1681.68,4.07;-1288.56,-1684.09,4.22;-1287.82,-1682.77,4.00;-1292.86,-1680.93,4.04;-1288.67,-1675.41,4.07;-1281.75,-1678.48,3.97;-1277.11,-1678.75,3.77;-1275.38,-1684.58,3.94;-1274.63,-1684.82,3.55;-1267.96,-1687.23,3.77;-1262.37,-1688.88,4.38;-1264.13,-1694.75,3.82;-1266.05,-1699.45,3.62",
	  money = {
		{ id = 101, own = true, n = 2, v = 2000, x = -1292.955, y = -1683.187, z = 3.978, h = 1.3850 },
		{ id = 102, own = true, n = 5, v = 2000, x = -1292.744, y = -1682.673, z = 3.612, h = 1.3850 },
		{ id = 103, own = true, n = 5, v = 2000, x = -1292.790, y = -1683.015, z = 3.972, h = 1.3850 },
	  } },
	{
	  place = 0x1566072A,
	  door = { x = 1516.60, y = 1831.19, z = 5.86, h = 3.0730 },
	  server = { x = 1510.34, y = 1843.26, z = 5.86, h = 1.5074, hit = { x = 1509.53, y = 1843.31, z = 6.36 } },
	  pc = { x = 1510.39, y = 1841.38, z = 5.86, h = 1.3290 },
	  area = "1503.99,1811.47,5.86;1507.64,1809.69,6.29;1511.46,1809.53,5.86;1516.21,1811.15,5.78;1517.32,1822.62,5.94;1518.20,1826.49,5.76;1518.63,1834.42,6.38;1520.52,1839.91,5.81;1516.54,1842.07,5.68;1509.80,1843.52,6.09;1509.21,1840.51,5.72;1506.64,1840.37,6.22;1502.45,1840.97,6.28;1500.86,1828.34,5.56;1500.50,1814.48,6.04",
	  money = {
		{ id = 106, own = true, n = 5, v = 4000, x = 1515.536, y = 1827.583, z = 5.913, h = 3.2924 },
		{ id = 107, own = true, n = 5, v = 1000, x = 1515.285, y = 1827.461, z = 5.913, h = 3.2924 },
	  } },
	{
	  place = 0x9DAAA2F6,
	  door = { x = -1321.23, y = -1793.33, z = 3.95, h = 1.1895 },
	  server = { x = -1328.54, y = -1789.98, z = 3.95, h = 3.8987, hit = { x = -1327.97, y = -1790.58, z = 4.45 } },
	  pc = { x = -1327.66, y = -1789.14, z = 3.95, h = 4.4693 },
	  area = "-1321.67,-1804.14,3.94;-1323.92,-1804.22,3.95;-1329.03,-1795.22,3.95;-1329.33,-1794.22,3.95;-1332.78,-1789.27,4.26;-1327.18,-1787.57,3.95;-1324.47,-1788.80,4.12;-1315.96,-1794.07,3.79;-1317.71,-1798.27,4.36",
	  money = {
		{ id = 104, own = true, n = 5, v = 4000, x = -1323.949, y = -1789.749, z = 4.007, h = 2.2328 },
		{ id = 105, own = true, n = 3, v = 2000, x = -1323.832, y = -1790.024, z = 4.007, h = 2.2328 },
	  } },
	{
	  place = 0x1DCAC6D7,
	  door = { x = 1757.97, y = 1310.95, z = 3.81, h = 4.6516 },
	  server = { x = 1761.90, y = 1306.57, z = 3.93, h = 0.4297, hit = { x = 1761.60, y = 1307.22, z = 4.43 } },
	  pc = { x = 1763.03, y = 1306.33, z = 3.79, h = 6.0415 },
	  area = "1766.90,1317.91,3.21;1748.14,1318.75,3.47;1747.88,1313.95,3.64;1745.03,1311.19,3.66;1746.08,1298.45,3.96;1749.26,1298.99,3.76;1748.78,1295.78,4.03;1754.90,1295.68,3.64;1754.28,1287.72,3.41;1762.03,1287.28,3.71;1762.36,1295.40,3.45;1764.13,1304.42,3.33;1764.68,1306.00,3.38",
	  money = {
		{ id = 108, own = true, n = 5, v = 2000, x = 1762.089, y = 1309.548, z = 3.851, h = 5.9711 },
		{ id = 109, own = true, n = 2, v = 2000, x = 1761.773, y = 1309.582, z = 3.851, h = 5.9362 },
		{ id = 110, own = true, n = 4, v = 4000, x = 1761.653, y = 1309.806, z = 3.851, h = 5.9362 },
	  } },
	{
	  place = 0x7E8E1A62,
	  door = { x = -368.08, y = 1614.97, z = 2.88, h = 2.7704 },
	  server = { x = -363.22, y = 1615.45, z = 2.88, h = 0.2966, hit = { x = -363.37, y = 1615.94, z = 3.38 } },
	  pc = { x = -365.51, y = 1612.36, z = 2.88, h = 1.1101 },
	  area = "-354.93,1600.11,2.88;-349.56,1609.14,2.86;-350.53,1609.79,2.80;-349.93,1611.69,2.75;-350.53,1614.77,2.62;-350.29,1615.80,2.36;-352.70,1618.89,2.71;-353.34,1620.17,2.53;-361.55,1625.19,3.05;-367.93,1620.19,2.83;-372.52,1610.92,3.02",
	  money = {
		{ id = 111, own = true, n = 4, v = 4000, x = -371.183, y = 1611.851, z = 2.934, h = 4.3157 },
		{ id = 112, own = true, n = 4, v = 4000, x = -371.102, y = 1612.017, z = 2.941, h = 4.3157 },
	  } },
	{
	  place = 0x2B79E9B6,
	  door = { x = -1365.09, y = 812.28, z = 4.60, h = 1.4984 },
	  server = { x = -1356.61, y = 811.86, z = 4.60, h = 4.3395, hit = { x = -1355.80, y = 811.54, z = 5.10 } },
	  pc = { x = -1357.43, y = 812.30, z = 4.60, h = 0.3129 },
	  area = "-1351.12,803.08,5.16;-1360.51,802.83,4.75;-1362.05,808.81,4.32;-1362.53,810.98,4.64;-1370.71,810.02,4.10;-1369.45,814.13,4.52;-1360.36,814.22,4.77;-1358.81,813.44,4.36;-1358.74,810.97,3.99;-1358.29,813.29,3.97;-1355.79,813.50,3.97;-1351.71,813.51,4.44",
	  money = {
		{ id = 113, own = true, n = 4, v = 1000, x = -1368.182, y = 810.661, z = 4.660, h = 2.9707 },
		{ id = 114, own = true, n = 4, v = 1000, x = -1368.317, y = 810.917, z = 4.658, h = 2.9707 },
		{ id = 115, own = true, n = 5, v = 4000, x = -1368.612, y = 811.116, z = 4.660, h = 2.9707 },
	  } },
	{
	  place = 0xED362A35,
	  door = { x = -5053.55, y = -3284.02, z = 3.18, h = 5.3257 },
	  server = { x = -5060.65, y = -3282.23, z = 3.18, h = 0.2688, hit = { x = -5060.81, y = -3281.65, z = 3.68 } },
	  pc = { x = -5061.84, y = -3282.33, z = 3.18, h = 0.4001 },
	  area = "-5057.35,-3271.37,3.50;-5065.56,-3279.17,3.21;-5057.01,-3289.45,2.94;-5048.42,-3282.06,3.05",
	  money = {
		{ id = 116, own = true, n = 5, v = 4000, x = -5052.949, y = -3282.295, z = 3.223, h = 1.1805 },
	  } },
	{
	  place = 0x9B0E2588,
	  door = { x = -6939.36, y = 288.60, z = 14.29, h = 0.3537 },
	  server = { x = -6939.73, y = 287.93, z = 18.29, h = 1.3588, hit = { x = -6940.88, y = 288.18, z = 18.79 } },
	  pc = { x = -6933.83, y = 295.17, z = 14.29, h = 4.9748 },
	  area = "-6938.87,270.43,14.78;-6930.01,273.28,14.38;-6931.94,287.07,14.60;-6933.04,296.30,13.39;-6942.18,295.71,12.81",
	  money = {
		{ id = 117, own = true, n = 5, v = 4000, x = -6938.726, y = 292.539, z = 14.344, h = 1.5225 },
		{ id = 118, own = true, n = 5, v = 4000, x = -6938.720, y = 292.188, z = 14.334, h = 1.5225 },
	  } },
	{
	  place = 0xA973392D,
	  door = { x = -1399.04, y = 2783.46, z = 10.76, h = 0.1136 },
	  server = { x = -1403.32, y = 2789.04, z = 10.76, h = 3.6678, hit = { x = -1402.89, y = 2788.30, z = 11.26 } },
	  pc = { x = -1393.43, y = 2782.59, z = 10.76, h = 3.8441 },
	  area = "-1379.63,2804.54,11.02;-1407.19,2804.32,10.79;-1406.80,2781.58,11.03;-1380.33,2781.72,10.40",
	  money = {
		{ id = 119, own = true, n = 5, v = 4000, x = -1400.227, y = 2784.566, z = 10.804, h = 4.4245 },
		{ id = 120, own = true, n = 5, v = 4000, x = -1400.158, y = 2784.808, z = 10.813, h = 4.4245 },
		{ id = 121, own = true, n = 5, v = 1000, x = -1400.027, y = 2785.003, z = 10.803, h = 4.4245 },
	  } },
} :: any
function CFG.corners(a: any): any
	if type(a) ~= "string" then return a end
	local t = {}
	for x, y, z in string.gmatch(a, "([%-%d%.]+),([%-%d%.]+),([%-%d%.]+)") do t[#t + 1] = { x = tonumber(x), y = tonumber(y), z = tonumber(z) } end
	return #t > 0 and t or nil
end
local function load_vaults(): ()
	local ok, saved = pcall(vise.storage.get, "vaults")
	saved = (ok and type(saved) == "table") and saved or {}
	table.clear(VAULTS)
	for _, b in ipairs(BUILTIN) do VAULTS[#VAULTS + 1] = b end
	if CFG.heist_on then VAULTS[#VAULTS + 1] = { door = { x = -969.34, y = -1258.70, z = 5.62, h = 1.2312 }, big = true } :: any end
	for _, b in CFG.more_banks do
		b.area = CFG.corners(b.area)
		VAULTS[#VAULTS + 1] = b
	end
end

local function save_vaults(): ()
	local out = {}
	for i, v in VAULTS do
		local c = table.clone(v)
		if v.area then
			local t = {}
			for _, q in v.area do t[#t + 1] = string.format("%.2f,%.2f,%.2f", q.x, q.y, q.z or 0) end
			c.area = table.concat(t, ";")
		end
		out[i] = c
	end
	local ok, done = pcall(vise.storage.set, "vaults", out)
	if not ok or done == false then log_("NOT SAVED: the list of banks (" .. tostring(done) .. ")") end
end

local function nearest_vault(x: number, y: number, z: number, maxd: number)
	local best, bi, bd = nil, nil, maxd
	for i = 1, #VAULTS do
		local d = VAULTS[i].door
		local dd = dist(x, y, z, d.x, d.y, d.z)
		if dd < bd and not (VAULTS[i].big and CFG.big_locked) then best, bi, bd = VAULTS[i], i, dd end
	end
	return best, bi, bd
end

local save_state: () -> ()

local S = {
	mode = "idle",
	progress = 0.0,
	vault = nil,
	alarm_off = {},
	footage_off = {},
	robbed = {},
	server_ent = {},
	server_looked = {},
	hud_lines = {},
	toast = nil,
	toast_t = 0.0,
	near_cash = false,
}

local UI: any = nil
do
	local ok, kit = pcall(require, "ui_kit")
	if ok and type(kit) == "table" then
		UI = kit
		pcall(UI.input.bind, "extra", { CFG.key_interact }, { CFG.pad_interact }, CFG.key_interact, CFG.pad_interact)
	end
end
local OBJ: any = nil
local PANEL: any = nil
local STATUS = { lines = {} :: { any }, badges = nil :: any, badge_h = 0, preview = false, stars = false }
if UI then
	pcall(function()
		local Draw, Look = UI.draw, UI.look
		local H, C = Look.hud, Look.colors
		local BOX = { 32, 32, 44, 0.85 }
		local W = 360
		local LABEL = { 190, 190, 196, 1 }
		PANEL = UI.hud(function(_dt: number)
			local rows = STATUS.lines
			if #rows == 0 or (UI.busy and UI.busy()) then return end
			local step = 30
			local right = Draw.width() - H.margin
			local y = H.margin + H.panel_below + (STATUS.badge_h or 0) + 10
			local cap = 15
			local size = Draw.cap_size(cap, "condensed")
			for i, r in ipairs(rows) do
				local ry = y + (i - 1) * step
				local text, warn
				if type(r) == "table" then
					text, warn = TR.t(tostring(r[1])) .. "   " .. TR.t(tostring(r[2])), r[3]
				else
					text, warn = TR.t(tostring(r)), false
				end
				text = string.gsub(text, "%.$", "")
				local o = { size = size, face = "condensed", capline = true, tracking = 1.1, align = "right",
					color = warn and C.pink or { 240, 240, 244, 1 } }
				local sh = table.clone(o)
				sh.color = { 0, 0, 0, 0.6 }
				UI.text(TR.up(text), right + 1.5, ry + 1.5, sh)
				UI.text(TR.up(text), right, ry, o)
			end
		end)
	end)
end

if UI then
	pcall(function()
		local Draw, Look = UI.draw, UI.look
		local H = Look.hud
		local B = { pic = nil :: any, tries = 0, wait = 0.0, a = { alarm = 0.0, cctv = 0.0, drill = 0.0 } }
		local RIM, RED, GREY, WHITE = { 22, 20, 26, 0.95 }, { 150, 24, 34, 1 }, { 64, 62, 70, 1 }, { 255, 255, 255, 1 }
		local CELL = { alarm = 0, cctv = 1, drill = 2 }
		local WANT = { alarm = false, cctv = false, drill = false }
		local ORDER = { "drill", "cctv", "alarm" }
		local PREVIEW = { alarm = true, cctv = true, drill = 2 }
		local F1, F2, F3, F4 = { 0, 0, 0, 1 }, { 0, 0, 0, 1 }, { 0, 0, 0, 1 }, { 0, 0, 0, 1 }
		local BUV = { 0, 0, 0, 0 }
		local CHIP = { size = 9 / 0.7, face = "heavy", align = "center", capline = true, color = F4 }
		local CHIP_ROW = { size = 8 / 0.7, face = "heavy", align = "center", capline = true, color = F4 }
		local function fade(o: { number }, c: { number }, a: number): { number }
			o[1], o[2], o[3], o[4] = c[1], c[2], c[3], (c[4] or 1) * a
			return o
		end
		local function pic(dt: number): any
			if B.pic or B.tries >= 5 then return B.pic end
			local g = (vise :: any).gameui
			if not (g and g.picture_load) then return nil end
			B.wait -= dt
			if B.wait > 0 then return nil end
			B.wait, B.tries = 1.0, B.tries + 1
			local ok, key, why = pcall(g.picture_load, "bhm_images/badges.png", "bhm_badges_2x2")
			if ok and type(key) == "string" then B.pic = { key = key, name = "bhm_badges_2x2" }
			elseif B.tries == 1 then log_("badges picture not loaded: " .. tostring(ok and why or key)) end
			return B.pic
		end
		-- badge_row = "game": bhm-heist.asi puts the badges into the game's own icon row under the wanted stars. That row shows
		-- one whole picture per icon, so each badge becomes a 64x64 picture of its own (bhm_badge_art.luau, made from badges.png;
		-- the drill's count is drawn into its picture). Badges the plugin did not place are drawn here as before.
		local ROW = { ok = false, heard = false, inn = { alarm = false, cctv = false, drill = false }, said = "", wait = 0.0,
			cur = {} :: { [string]: string? }, parts = {} :: { string }, art = nil :: any, pics = {} :: { [string]: string },
			drill = "", flip = 0, broken = false, override = false, ov_wait = 0.0, told = false, placed = "", waited = 0.0 }
		local ROW_ORDER = { "alarm", "cctv", "drill" }
		local LETTER = { alarm = "A", cctv = "C", drill = "D" }
		local INK = { 22, 20, 26 }
		local DIGITS = { -- on a 6 x 10 grid, the same as tools/badge-art/make_badge_art.py
			["0"] = { { 1, 1.6, 1, 8.4, 2.4, 9.6, 3.6, 9.6, 5, 8.4, 5, 1.6, 3.6, 0.4, 2.4, 0.4, 1, 1.6 } },
			["1"] = { { 1.6, 2, 3.4, 0.4, 3.4, 9.6 } },
			["2"] = { { 1, 2, 2.2, 0.4, 3.8, 0.4, 5, 1.8, 5, 3.4, 1, 9.6, 5.2, 9.6 } },
			["3"] = { { 1, 1.2, 2.2, 0.4, 3.8, 0.4, 5, 1.6, 5, 3.6, 3.8, 4.8, 2.4, 4.8 }, { 3.8, 4.8, 5, 6, 5, 8.4, 3.8, 9.6, 2.2, 9.6, 1, 8.8 } },
			["4"] = { { 4, 9.6, 4, 0.4, 0.8, 6.8, 5.4, 6.8 } },
			["5"] = { { 5, 0.4, 1.2, 0.4, 1, 4.4, 3.8, 4.2, 5, 5.4, 5, 8.4, 3.8, 9.6, 2.2, 9.6, 1, 8.8 } },
			["6"] = { { 4.6, 0.8, 3.4, 0.4, 2.2, 0.6, 1, 2.2, 1, 8.4, 2.2, 9.6, 3.8, 9.6, 5, 8.4, 5, 6, 3.8, 4.8, 2.2, 4.8, 1, 6 } },
			["7"] = { { 0.8, 0.4, 5.2, 0.4, 2.4, 9.6 } },
			["8"] = { { 3, 4.8, 1.4, 3.8, 1.2, 1.6, 2.2, 0.4, 3.8, 0.4, 4.8, 1.6, 4.6, 3.8, 3, 4.8, 1, 6, 1, 8.4, 2.2, 9.6, 3.8, 9.6, 5, 8.4, 5, 6, 3, 4.8 } },
			["9"] = { { 5, 4, 3.8, 5.2, 2.2, 5.2, 1, 4, 1, 1.6, 2.2, 0.4, 3.8, 0.4, 5, 1.6, 5, 7.8, 3.8, 9.4, 2.6, 9.6, 1.4, 9.2 } },
			["-"] = { { 1.4, 5, 4.6, 5 } },
		}
		local function over(px: buffer, i: number, r: number, g: number, b: number, a: number)
			if a <= 0 then return end
			if a > 1 then a = 1 end
			local da = buffer.readu8(px, i + 3) / 255
			local keep = da * (1 - a)
			local oa = a + keep
			buffer.writeu8(px, i, math.floor((r * a + buffer.readu8(px, i) * keep) / oa + 0.5))
			buffer.writeu8(px, i + 1, math.floor((g * a + buffer.readu8(px, i + 1) * keep) / oa + 0.5))
			buffer.writeu8(px, i + 2, math.floor((b * a + buffer.readu8(px, i + 2) * keep) / oa + 0.5))
			buffer.writeu8(px, i + 3, math.floor(oa * 255 + 0.5))
		end
		local ROW_SAID: { [string]: boolean } = {}
		local function row_note(id: string, msg: string) -- why the badges are where they are, once per reason
			if ROW_SAID[id] then return end
			ROW_SAID[id] = true
			pcall(vise.log, "[bhm] badges: " .. msg)
		end
		-- the strokes of one digit at one place of the chip, worked out once: alpha per pixel of the chip's square
		local DIGIT_CACHE: { [string]: { number } } = {}
		local function digit_alpha(ch: string, k: number, n: number, S: number, top0: number): { number }
			local id = ch .. k .. n
			local cached = DIGIT_CACHE[id]
			if cached then return cached end
			local out = {}
			local cx, cy, scale, width = S - 15.5, S - 15.5, 1.5, 1.35
			local left, top = cx - (n * 6 * scale) / 2, cy - 5 * scale
			local lines = DIGITS[ch] or {}
			for y = top0, S - 1 do
				for x = top0, S - 1 do
					local best = 99
					for _, l in lines do
						for s = 1, #l - 3, 2 do
							local ax, ay = left + ((k - 1) * 6 + l[s]) * scale, top + l[s + 1] * scale
							local dx, dy = ((k - 1) * 6 + l[s + 2]) * scale + left - ax, top + l[s + 3] * scale - ay
							local qx, qy = x + 0.5 - ax, y + 0.5 - ay
							local t = math.clamp((qx * dx + qy * dy) / (dx * dx + dy * dy), 0, 1)
							local ex, ey = qx - t * dx, qy - t * dy
							best = math.min(best, math.sqrt(ex * ex + ey * ey))
						end
					end
					out[#out + 1] = math.clamp(width + 0.5 - best, 0, 1)
				end
			end
			DIGIT_CACHE[id] = out
			return out
		end
		-- the picture's key, or nil and whether that is final (false: VISE's picture override is not ready yet, ask again later)
		local function row_picture(name: string, glyph: string, chip: string?): (string?, boolean)
			local g = (vise :: any).gameui
			if not (g and g.picture_rgba) then return nil, true end
			if not ROW.override then -- the game finds our pictures by their keys only through VISE's picture override
				if ROW.ov_wait > 0 then return nil, false end
				ROW.ov_wait = 10.0
				local ok, s = pcall(g.status)
				ROW.override = ok and type(s) == "string" and string.find(s, "override=ready", 1, true) ~= nil
				if not ROW.override then
					row_note("override", "VISE's picture override is not ready, drawn by the script for now (" .. tostring(s) .. ")")
					return nil, false
				end
			end
			if ROW.art == nil then
				local ok, art = pcall(require, "bhm_badge_art")
				ROW.art = (ok and type(art) == "table") and art or false
			end
			local art = ROW.art
			if not art or type(art[glyph]) ~= "string" then return nil, true end
			local S, G, mask = art.size, art.glyph, art[glyph]
			local px = buffer.create(S * S * 4)
			local o = (S - G) // 2
			for y = 0, G - 1 do
				for x = 0, G - 1 do
					local c = string.byte(mask, y * G + x + 1)
					local v = c <= 57 and c - 48 or c - 87
					if v > 0 then over(px, ((y + o) * S + x + o) * 4, 255, 255, 255, v / 15) end
				end
			end
			if chip then
				local cx, cy, rad = S - 15.5, S - 15.5, 15
				local top0 = math.max(0, math.floor(cy - rad - 1))
				for y = top0, S - 1 do
					for x = top0, S - 1 do
						local d = math.sqrt((x + 0.5 - cx) ^ 2 + (y + 0.5 - cy) ^ 2)
						over(px, (y * S + x) * 4, INK[1], INK[2], INK[3], math.clamp(rad + 0.5 - d, 0, 1))
						over(px, (y * S + x) * 4, 255, 255, 255, math.clamp(rad - 2.5 + 0.5 - d, 0, 1))
					end
				end
				for k = 1, #chip do
					local alpha, i = digit_alpha(string.sub(chip, k, k), k, #chip, S, top0), 0
					for y = top0, S - 1 do
						for x = top0, S - 1 do
							i += 1
							over(px, (y * S + x) * 4, INK[1], INK[2], INK[3], alpha[i])
						end
					end
				end
			end
			local ok, key = pcall(g.picture_rgba, name, S, S, px)
			if ok and type(key) == "string" then return key, true end
			row_note("picture", "picture for the game's icon row not made (" .. tostring(ok and "refused" or key) .. "), drawn by the script")
			return nil, true
		end
		local DRILL_NAMES = { "bhm_row_drill_a", "bhm_row_drill_b", "bhm_row_drill_c" }
		local function row_key(k: string, charges: number?): string?
			local key, final = ROW.pics[k], true
			if k == "drill" then
				local text = (type(charges) == "number" and charges >= 0) and tostring(math.min(math.floor(charges), 99)) or "-"
				if text ~= ROW.drill then
					-- a new name each time (three in turn), so the game asks for the new picture even when the count
					-- changes again before the last one was shown
					local name = DRILL_NAMES[ROW.flip % 3 + 1]
					key, final = row_picture(name, "drill", text)
					if key then ROW.flip, ROW.drill = ROW.flip + 1, text end
					ROW.pics.drill = key :: any
				end
			elseif not key then
				key, final = row_picture("bhm_row_" .. k, k, nil)
				ROW.pics[k] = key :: any
			end
			if not ROW.pics[k] and final then ROW.broken = true end
			return ROW.pics[k]
		end
		pcall(function() vise.events.on("bhm_heist_row", function(d: any)
			if type(d) ~= "table" then return end
			local was = ROW.ok
			ROW.ok, ROW.heard = d.ok == true, true
			local s = type(d["in"]) == "string" and d["in"] or ""
			for k, letter in LETTER do ROW.inn[k] = ROW.ok and string.find(s, letter, 1, true) ~= nil end
			if was ~= ROW.ok then
				ROW.wait, LOGN.n = 0, 0
				log_("badges in the game's icon row: " .. (ROW.ok and "on" or "off"))
			end
			if ROW.ok and s ~= ROW.placed then
				ROW.placed = s
				pcall(vise.log, "[bhm] badges: in the game's icon row now: " .. (s == "" and "none" or s))
				if s ~= "" then ROW.waited = 0 end
			end
		end) end)
		local function row_send(dt: number, st: any)
			if CFG.badge_row == "old" then
				if not ROW.told then -- once: the plugin takes its row hooks out
					ROW.told = true
					pcall(vise.events.emit, "bhm_heist", { row = "0" })
				end
				return
			end
			ROW.wait -= dt
			ROW.ov_wait -= dt
			if st ~= nil then -- why not in the row yet (logged once per reason)
				ROW.waited += dt
				if not ROW.heard and ROW.waited > 5 then
					row_note("plugin", "no answer from bhm-heist.asi about the icon row (missing or older plugin): drawn by the script next to the row")
				elseif ROW.heard and not ROW.ok and ROW.waited > 5 then
					row_note("off", "bhm-heist.asi says the icon row is not available (see its 'icon row:' lines): drawn by the script next to the row")
				elseif ROW.ok and ROW.said ~= "" and ROW.placed == "" and ROW.waited > 4 then
					row_note("hidden", "asked for places in the game's icon row (" .. ROW.said:gsub("=0x%x+", "") .. ") but none taken yet: the game shows its heat icons only with heat or stars; drawn by the script next to the row until then")
				end
			else
				ROW.waited = 0
			end
			local cur, any = ROW.cur, false
			for _, k in ROW_ORDER do
				local on = st ~= nil and ROW.ok and not ROW.broken and ((k == "drill" and st.drill ~= nil) or (k ~= "drill" and st[k] == true))
				local key = on and row_key(k, st.drill) or nil
				if key ~= cur[k] then cur[k], ROW.wait = key, 0 end
				any = any or key ~= nil
			end
			if ROW.wait > 0 then return end
			ROW.wait = ROW.heard and 1.0 or 2.0
			if not any and ROW.heard and ROW.said == "" then return end -- nothing to say, and the plugin knows
			local parts = ROW.parts
			table.clear(parts)
			for _, k in ROW_ORDER do
				if cur[k] then parts[#parts + 1] = LETTER[k] .. "=" .. cur[k] end
			end
			ROW.said = table.concat(parts, ";") -- sent again every second while there are badges: the plugin drops them after 3 s of silence
			pcall(vise.events.emit, "bhm_heist", { rw = ROW.said, rq = not ROW.heard and "1" or nil })
		end
		UI.hud(function(dt: number)
			pcall(row_send, dt or 0, STATUS.badges)
			local st = STATUS.badges
			if STATUS.preview then st = PREVIEW end
			local want = WANT
			want.alarm = st ~= nil and st.alarm == true
			want.cctv = st ~= nil and st.cctv == true
			want.drill = st ~= nil and st.drill ~= nil
			local any = false
			for k, on in want do
				B.a[k] = math.clamp(B.a[k] + (on and 1 or -1) * (dt or 0) * 4, 0, 1)
				if B.a[k] > 0.01 then any = true end
			end
			local size, gap = 30, 6
			if not any or (UI.busy and UI.busy()) then STATUS.badge_h = 0 return end
			local p = pic(dt or 0)
			STATUS.badge_h = 0
			local x = Draw.width() - 22 - size - (CFG.badge_dx or 0)
			local y = 118 + (CFG.badge_dy or 0)
			local in_row = CFG.badge_row ~= "old" and ROW.ok and not STATUS.preview
			if CFG.badge_row ~= "old" and not STATUS.preview then
				-- not (yet) in the game's row: drawn on the row's own line, left of the game's icons, same size and spacing
				-- (the row's geometry at 1080: right edge W - 32, places 26 wide every 34, top 67 under the stars, 31
				-- without them). One place is kept for the game's camera icon, plus one for each badge the game draws.
				local placed = 0
				for _, k in ORDER do
					if in_row and ROW.inn[k] then placed += 1 end
				end
				size, gap = 26, 8
				x = Draw.width() - 32 - size - 34 * (1 + placed) - (CFG.badge_dx or 0)
				y = (STATUS.stars and 67 or 31) + (CFG.badge_dy or 0)
			end
			for _, k in ORDER do
				local a = B.a[k]
				if a > 0.01 and not (in_row and ROW.inn[k]) then
					local charges = st and st.drill
					local disc = (k == "drill" and type(charges) == "number" and charges > 0) and GREY or RED
					Draw.shape("circle", x, y, size, size, fade(F1, RIM, a))
					Draw.shape("circle", x + 2, y + 2, size - 4, size - 4, fade(F2, disc, a))
					local gs = size * 0.78
					if p then
						local u, v = (CELL[k] % 2) / 2, (CELL[k] // 2) / 2
						BUV[1], BUV[2], BUV[3], BUV[4] = u, v, u + 0.5, v + 0.5
						Draw.image(p, x + (size - gs) / 2, y + (size - gs) / 2, gs, gs, fade(F3, WHITE, a), BUV)
					end
					if k == "drill" and type(charges) == "number" then
						local cs = size == 30 and 14 or 12
						local chx, chy = x + size - cs + 3, y + size - cs + 3
						Draw.shape("circle", chx, chy, cs, cs, fade(F1, RIM, a))
						Draw.shape("circle", chx + 1.5, chy + 1.5, cs - 3, cs - 3, fade(F3, WHITE, a))
						fade(F4, RIM, a)
						local chip = size == 30 and CHIP or CHIP_ROW
						Draw.text(charges < 0 and "-" or tostring(charges), chx + cs / 2, chy + cs / 2 - chip.size * 0.35, chip)
					end
					x -= (size + gap) * a
				end
			end
		end)
	end)
end

local PromptLib: any = nil
do
	local ok, m = pcall(require, "prompt_helpers")
	if ok and type(m) == "table" then PromptLib = m end
end
if not UI or not PromptLib then
	vise.log("[bhm] Bank Heist Mod needs VISE 0.9 or newer (its ui_kit / prompt_helpers scripts are missing) - not started.")
	return
end
local WP: { [string]: any } = {
	drill = { id = nil, vi = 0, text = "", want = false, failed = 0.0 },
	pc = { id = nil, vi = 0, text = "", want = false, failed = 0.0 },
	kit = { id = nil, vi = 0, text = "", want = false, failed = 0.0 },
	box = { id = nil, vi = 0, text = "", want = false, failed = 0.0, pos = nil :: any },
	rack = { id = nil, vi = 0, text = "", want = false, failed = 0.0 },
	buy = { id = nil, vi = 0, text = "", want = false, failed = 0.0 },
}
local DRILL_P = WP.drill
local function wp_drop(slot: string): ()
	local P = WP[slot]
	if P.id and PromptLib then pcall(PromptLib.remove, P.id) end
	P.id, P.vi, P.text = nil, 0, ""
end
local function world_prompt(slot: string, vi: number, spot: any, ahead: number, up: number, text: string, dt: number): boolean
	local P = WP[slot]
	P.want = true
	text = TR.t(text)
	if not PromptLib or not spot or not spot.z then return false end
	if P.id and (P.vi ~= vi or not PromptLib.exists(P.id)) then wp_drop(slot) end
	if not P.id then
		P.failed -= dt
		if P.failed > 0 then return false end
		local h = spot.h or 0.0
		local px, py = spot.x - math.sin(h) * ahead, spot.y + math.cos(h) * ahead
		local ok, id = pcall(PromptLib.at, px, py, spot.z + up, text)
		if ok and type(id) == "number" then
			P.id, P.vi, P.text = id, vi, text
		else
			P.failed = 2.0
			return false
		end
	elseif P.text ~= text then
		pcall(PromptLib.set_text, P.id, text)
		P.text = text
	end
	local ok, pressed = pcall(PromptLib.pressed, P.id)
	return ok and pressed == true
end
local function drill_prompt(vi: number, door: any, text: string, dt: number): boolean
	return world_prompt("drill", vi, door, 0.7, 0.35, text, dt)
end

local HACK = { on = false, t = 0.0, done = 0.0, code = "", code_t = 0.0 }
local ACQ = { t = 0.0, len = 3.2, title = "", sub = "",
	m = { t = 0.0, len = 3.0, title = "", sub = "", warn = false } }
function ACQ.say(title: string, sub: string?, warn: boolean?): ()
	ACQ.m.title, ACQ.m.sub, ACQ.m.warn = TR.up(TR.t(title)), sub and TR.up(TR.t(sub)) or "", warn == true
	ACQ.m.t = ACQ.m.len
end

local function toast(msg: string): ()
	log_(msg)
	msg = TR.t(msg)
	if UI then
		local ok = pcall(function()
			if OBJ then OBJ:set(msg, 5) else OBJ = UI.objective(msg, { time = 5 }) end
		end)
		if ok then
			S.obj_t = 5.5
			return
		end
	end
	S.toast = msg
	S.toast_t = 4.0
end
function ACQ.tell(title: string, sub: string?, warn: boolean?, plain: string): ()
	if UI then
		log_(plain)
		ACQ.say(title, sub, warn)
	else
		toast(plain)
	end
end

local KIT = { drill = false, charges = 0, texted = false }
local KIT_T = 0.0
local SHOP = nil
local WALLET = 0x96F2DE61

local function save_kit(): ()
	pcall(vise.storage.set, "kit", KIT)
	if SHOP then pcall(vise.storage.set, "shop", SHOP) end
end

local function load_kit(): ()
	local ok, k = pcall(vise.storage.get, "kit")
	if ok and type(k) == "table" then
		KIT.drill = k.drill == true
		KIT.charges = tonumber(k.charges) or 0
		KIT.texted = k.texted == true
		local kk, K = k :: any, KIT :: any
		K.big, K.breach = kk.big == true, tonumber(kk.breach) or 0
		K.gift = kk.gift == true or kk.big == true
		K.soon, K.order = kk.soon == true, tonumber(kk.order) or 0
	end
	local ok2, sh = pcall(vise.storage.get, "shop")
	if ok2 and type(sh) == "table" and type(sh.x) == "number" then SHOP = sh end
	if SHOP == nil or SHOP.sign then SHOP = { x = -1220.53, y = 84.14, z = 1.06 } end
end

local UI_KEEP = { t = 0.0 }
local function notice(title: string, text: string): ()
	text = TR.t(text)
	local shown = false
	if UI then
		local okn, id = pcall(UI.notify, text, { title = title, seconds = 8 })
		shown = okn and id ~= false and id ~= nil
		if shown then UI_KEEP.t = 9.0 end
	end
	if not shown and type(vise.gameui) == "table" then
		local ok, avail = pcall(vise.gameui.available)
		if ok and avail then
			local ok2, id = pcall(vise.gameui.notice, "tip", title, text, nil, 8)
			shown = ok2 and type(id) == "number"
		end
	end
	if not shown then
		S.toast = title .. ": " .. text
		S.toast_t = 8.0
	end
	log_(title .. ": " .. text)
end

local YAS = { take = nil :: any, buy = nil :: any, talk = nil :: any, greeted = false, list = nil :: any, pick = false, at_counter = false,
	packs = nil :: any }

local function money(n: number): string
	local s = tostring(math.floor(n))
	local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	if out:sub(1, 1) == "," then out = out:sub(2) end
	return "$" .. out
end

local function yas_say(line: string): ()
	line = TR.t(line)
	local sub = (vise :: any).subtitle
	if type(sub) == "table" and type(sub.show) == "function" then
		local ms = math.clamp(#line * 70, 3000, 9000)
		local ok, handle = pcall(sub.show, "Yasmani: " .. line, ms)
		if ok and type(handle) == "number" and handle ~= 0 then return end
		log_("native subtitle refused: " .. tostring(handle))
	else
		log_("Yasmani (no native subtitles in this VISE): " .. line)
	end
end

function YAS.drill_wav(name: string): string return "bhm_sounds/" .. (CFG.drill_sound_realistic and "real_" or "") .. name .. ".wav" end
local function yas_give(): ()
	if KIT.drill then return end
	KIT.drill = true
	KIT.charges = KIT.charges + CFG.kit_gift_charges
	KIT.texted = true
	save_kit()
	if YAS.at_counter then
		YAS.pick = true
		return
	end
	yas_say("Here. Drill's yours to keep. The charges run out - you come back to me for more.")
	pcall(function()
		local ped = nat(N.PLAYER_PED_ID)
		local px, py, pz = nat(N.GET_ENTITY_COORDS, ped, true)
		if type(px) == "number" and type(vise.audio) == "table" and type(vise.audio.play_at) == "function" then
			vise.audio.play_at(YAS.drill_wav("drill_start"), px, py, pz, { near = 2, far = 20, volume = CFG.drill_sound_volume })
		end
	end)
	if UI then
		ACQ.title, ACQ.sub = TR.t("VAULT KIT ACQUIRED"), TR.f("DRILL + %d CHARGES", CFG.kit_gift_charges)
		ACQ.t = ACQ.len
	else
		toast(string.format("Got the **vault drill** and **%d charges**.", CFG.kit_gift_charges))
	end
end

local function yas_buy(i: number): ()
	local pack = CFG.charge_packs[i]
	local breach = not pack and CFG.heist_on and (KIT :: any).big and i == #CFG.charge_packs + 1
	if breach then pack = { 1, CFG.breach_price } end
	if not pack then return end
	local n, price = pack[1], pack[2]
	local ACCOUNT = 0x545AA73A
	local can, card = false, false
	local cash = nat(N.ADD_CASH, WALLET, 0)
	local bank = CFG.pay_card and nat(N.ADD_CASH, ACCOUNT, 0) or nil
	if type(bank) == "number" and bank >= price then can, card = true, true
	elseif type(cash) == "number" and cash >= price then can = true end
	if not can then
		if (type(cash) ~= "number" or cash < 0) and (type(bank) ~= "number" or bank < 0) then
			ACQ.tell("Purchase failed", "Could not read your money", true, "Could not read your money.")
			return
		end
		yas_say(TR.f("That's %s. Come back when you got it.", money(price)))
		ACQ.tell("Not enough money", TR.f("%s needed", money(price)), true, "Not enough money on card or in cash: " .. money(price) .. " needed.")
		return
	end
	local after = -1
	if card then
		local took = nat(N.BANK_DEBIT, price)
		if took == nil then after = nat(N.ADD_CASH, ACCOUNT, -price)
		elseif took == price then after = 0
		elseif took == 0 and type(cash) == "number" and cash >= price then card, after = false, nat(N.ADD_CASH, WALLET, -price) end
		log_("card: BuckMe answered " .. tostring(took))
	else after = nat(N.ADD_CASH, WALLET, -price) end
	if type(after) == "number" and after >= 0 then
		if breach then
			local K = KIT :: any
			if K.gift and (K.order or 0) == 0 then
				K.breach = (K.breach or 0) + 1
				save_kit()
				yas_say("Pleasure doing business.")
				ACQ.tell("Breaching charge bought", TR.f(card and "Paid by card - you have %d" or "Paid in cash - you have %d", K.breach), false,
					string.format("Bought a breaching charge (%s, %s). You have %d.", money(price), card and "card" or "cash", K.breach))
				log_(string.format("Yasmani: breaching charge for %d, paid %s, she has %d", price, card and "by card" or "in cash", K.breach))
				return
			end
			K.order = (K.order or 0) + 1
			save_kit()
			yas_say("All yours. It's right there on the counter.")
			ACQ.tell("Breaching charge bought", "It's on his counter", false, string.format("Bought a breaching charge (%s). It's on his counter.", money(price)))
			log_(string.format("Yasmani: breaching charge for %d, paid %s", price, card and "by card" or "in cash"))
			return
		end
		KIT.charges = KIT.charges + n
		save_kit()
		yas_say("Pleasure doing business.")
		ACQ.tell(TR.f("%d drill charges bought", n), TR.f(card and "Paid by card - you have %d" or "Paid in cash - you have %d", KIT.charges), false,
			string.format("Bought %d charges (%s, %s). You have %d.", n, money(price), card and "card" or "cash", KIT.charges))
		log_(string.format("Yasmani: %d charges for %d, paid %s", n, price, card and "by card" or "in cash"))
	else
		ACQ.tell("Purchase failed", nil, true, "The purchase did not go through.")
	end
end

local function yas_shop_close(): ()
	if YAS.packs then
		for _, h in ipairs(YAS.packs) do pcall(function() h:hide() end) end
	end
	YAS.list = nil
end

YAS.CTL = { up = { "INPUT_GAME_MENU_UP", "INPUT_CURSOR_SCROLL_UP" }, down = { "INPUT_GAME_MENU_DOWN", "INPUT_CURSOR_SCROLL_DOWN" },
	ok = { "INPUT_GAME_MENU_ACCEPT" }, back = { "INPUT_GAME_MENU_CANCEL" } }
YAS.KEYS = { up = { "UP", "W" }, down = { "DOWN", "S" }, ok = { "ENTER", "SPACE" }, back = { "BACK" } }
YAS.PAD = { up = "DPAD_UP", down = "DPAD_DOWN", ok = "A", back = "B" }
function YAS.nav_down(k: string): boolean
	for _, c in YAS.CTL[k] do
		local hsh = vise.joaat(c)
		for grp = 0, 2, 2 do
			local ok, on = pcall(vise.native.call, "0x6A8DA5B50C5DE432", "i32,u32->b", grp, hsh)
			if ok and on == true then return true end
		end
	end
	for _, key in YAS.KEYS[k] do
		local ok, on = pcall(vise.input.is_down, key)
		if ok and on == true then return true end
	end
	local okc, con = pcall(vise.input.pad_connected)
	if not okc or con ~= true then return false end
	local ok, on = pcall(vise.input.pad_is_down, YAS.PAD[k])
	return ok and on == true
end
function YAS.nav_close(): ()
	local V = YAS.nav
	if not V then return end
	YAS.nav, YAS.list = nil, nil
	pcall(V.lm.close)
end
function YAS.nav_tick(): ()
	local V = YAS.nav
	if not V then return end
	local new = {}
	for _, k in { "up", "down", "ok", "back" } do
		local on = YAS.nav_down(k)
		new[k] = on and not V.down[k]
		V.down[k] = on
	end
	if new.up or new.down then
		V.at = (V.at + (new.up and -1 or 1)) % V.n
		V.moves += 1
		V.sync = 15
	elseif V.down.up or V.down.down then V.sync = math.max(V.sync, 10) end
	for i = 1, V.n do
		local ok, on = pcall(vise.input.just_pressed, tostring(i))
		if ok and on == true then V.at, V.sync = i - 1, 1 V.moves += 1 end
	end
	if new.ok then
		local row = V.at + 1
		log_(string.format("charges list: row %d of %d picked after %d moves", row, V.n, V.moves))
		YAS.nav_close()
		YAS.on_pick(row)
		return
	elseif new.back then YAS.nav_close() return end
	V.sync -= 1
	if V.sync <= 0 then
		V.sync = 30
		pcall(vise.native.call, "HUD::_SET_ENTITY_LIST_MENU_HIGHLIGHT", "i32->", V.at)
	end
end
function YAS.on_pick(i: number): ()
	if i <= #CFG.charge_packs or (CFG.heist_on and (KIT :: any).big and i == #CFG.charge_packs + 1) then yas_buy(i) end
end
local function yas_game_list(): boolean
	local rows = {}
	for _, pk in ipairs(CFG.charge_packs) do
		rows[#rows + 1] = TR.f("%d Drill Charges   %s", pk[1], money(pk[2]))
	end
	if CFG.heist_on and (KIT :: any).big then rows[#rows + 1] = TR.t("Breaching Charge") .. "   " .. money(CFG.breach_price) end
	rows[#rows + 1] = TR.t("Leave")
	local g = (vise :: any).gameui
	if type(g) == "table" and type(g.text_set) == "function" then
		local hashed, all = {}, true
		for i, words in ipairs(rows) do
			local hsh = vise.joaat("bhm_charge_row_" .. i)
			local okt, set = pcall(g.text_set, hsh, TR.up(words))
			if okt and set ~= false and set ~= nil then hashed[i] = hsh else all = false break end
		end
		if all then
			rows = hashed
		else
			log_("charges list: text_set refused - trying the label route")
		end
	end
	local okm, LM = pcall(require, "list_menu_helpers")
	local ok, h, why = okm, false, LM
	if okm then ok, h, why = pcall(LM.open, rows) end
	if ok and h then
		YAS.nav = { lm = LM, n = #rows, at = 0, moves = 0, sync = 5, down = {} }
		for _, k in { "up", "down", "ok", "back" } do YAS.nav.down[k] = YAS.nav_down(k) end
		YAS.list = "game"
		return true
	end
	log_("charges list: the game's list did not open (" .. tostring(ok and why or h) .. ") - using the hint rows")
	return false
end

local function yas_open_list(): ()
	if not UI or YAS.list then return end
	if yas_game_list() then
		yas_say(TR.n("What you need? You got 1 charge left.", "What you need? You got %d charges left.", KIT.charges))
		return
	end
	local ok, err = pcall(function()
		if not YAS.packs then
			local keys, pads = { "1", "2", "3" }, { "A", "X", "Y" }
			local H = UI.look.hints
			local up = (H.cap_top or 991) - 220
			local gap = (H.cap or 30) + 40
			local n = math.min(3, #CFG.charge_packs)
			YAS.packs = {}
			for i = 1, n do
				local act = "bhm_pack" .. i
				UI.input.bind(act, { keys[i] }, { pads[i] }, keys[i], pads[i])
				local pk = CFG.charge_packs[i]
				YAS.packs[i] = UI.hold(act, TR.f("%d Drill Charges   %s", pk[1], money(pk[2])), {
					time = 0.5, block = true, cap_top = up - (n - i + 1) * gap,
					on_done = function()
						yas_shop_close()
						yas_buy(i)
					end,
				})
			end
			if CFG.heist_on and (KIT :: any).big then
				UI.input.bind("bhm_pack4", { "4" }, { "RB" }, "4", "RB")
				YAS.packs[n + 1] = UI.hold("bhm_pack4", TR.t("Breaching Charge") .. "   " .. money(CFG.breach_price), {
					time = 0.5, block = true, cap_top = up - (n + 1) * gap,
					on_done = function()
						yas_shop_close()
						yas_buy(#CFG.charge_packs + 1)
					end,
				})
			end
			YAS.packs[#YAS.packs + 1] = UI.hold("back", TR.t("Leave"), { time = 0.3, block = true, cap_top = up, on_done = yas_shop_close })
		end
		for _, h in ipairs(YAS.packs) do
			h:show()
			h.progress, h.armed = 0, false
		end
	end)
	if not ok then
		log_("charges rows did not open: " .. tostring(err))
		ACQ.tell("Yasmani's list did not open", nil, true, "Yasmani's charges did not open (" .. tostring(err) .. ").")
		return
	end
	YAS.list = "packs"
	yas_say(TR.n("What you need? You got 1 charge left.", "What you need? You got %d charges left.", KIT.charges))
end

local function yas_tick(near: boolean, at_spot: boolean, buy_hold: boolean): ()
	if not UI then return end
	pcall(function()
		local up = (UI.look.hints.cap_top or 991) - 220
		YAS.take = YAS.take or UI.hold("extra", TR.t("Take the Vault Kit"), { time = 1.0, on_done = yas_give, cap_top = up })
		YAS.buy = YAS.buy or UI.hold("extra", TR.t("Buy Drill Charges"), { time = 0.6, on_done = yas_open_list, cap_top = up })
		local want_take = near and at_spot and KIT.texted and not KIT.drill
		local want_buy = near and buy_hold and KIT.drill and YAS.list == nil and not YAS.pick and ACQ.t <= 0
		if want_take then YAS.take:show() else YAS.take:hide() end
		if want_buy then YAS.buy:show() else YAS.buy:hide() end
		if near and not YAS.greeted and KIT.texted then
			YAS.greeted = true
			yas_say(KIT.drill and "You again. Need more charges?" or "There you are. Got something special for you in the back.")
		elseif not near then
			YAS.greeted = false
		end
		if not near and YAS.nav then YAS.nav_close() end
		if not near and YAS.list == "packs" then yas_shop_close() end
	end)
end

local PHONE_CANDIDATES = { 0x7F8BA80D, 0x86F5101F, 0x03731E31, 0x810F3C3C }

local function phone_words(hash: number): boolean
	local ok, shown = pcall(vise.native.call, "VISE::_SET_TEXT_LABEL", "u32,str->b", hash, TR.t(CFG.yasmani_words))
	return ok and shown == true
end

local function phone_text(): boolean
	if not CFG.phone_text then return false end
	local okp, had = pcall(vise.storage.get, "phone_msg")
	if okp and type(had) == "number" then
		log_(string.format("phone text 0x%08X is already in the phone - not adding another", had))
		return true
	end
	for _, hash in ipairs(PHONE_CANDIDATES) do
		local labelled = phone_words(hash)
		if not labelled then
			log_(string.format("phone text 0x%08X: our words cannot be put on it here - card notice only", hash))
			return false
		end
		local ok, added = pcall(vise.native.call, "VISE::_ADD_TEXT_MESSAGE", "u32->b", hash)
		log_(string.format("phone text 0x%08X: words %s, added %s", hash, tostring(labelled), tostring(added)))
		if not ok then
			log_("phone text: this VISE cannot add text messages - card notice only")
			if labelled then pcall(vise.native.call, "VISE::_CLEAR_TEXT_LABEL", "u32->b", hash) end
			return false
		end
		if added == true then
			pcall(vise.storage.set, "phone_msg", hash)
			return true
		end
		if labelled then pcall(vise.native.call, "VISE::_CLEAR_TEXT_LABEL", "u32->b", hash) end
	end
	return false
end

local PHONE_LABEL_DONE = false
local function phone_relabel(): ()
	if PHONE_LABEL_DONE then return end
	PHONE_LABEL_DONE = true
	if not CFG.phone_text then return end
	local ok, h = pcall(vise.storage.get, "phone_msg")
	if ok and type(h) == "number" then
		log_(string.format("phone text 0x%08X: our words again: %s", h, tostring(phone_words(h))))
	end
end

local function player(): unknown
	local h = nat(N.PLAYER_PED_ID)
	if h ~= nil and vise.native.handle_valid(h) then return h end
	return nil
end

local SLOW = { t = 0.0, ptext_n = -999, ptext = "", jn = 0, jv = false,
	lines = {} :: { any }, badges = { alarm = false, cctv = false, drill = nil :: number? } }
local function is_jason(ped): boolean
	SLOW.jn -= 1
	if SLOW.jn > 0 then return SLOW.jv end
	SLOW.jn = 30
	local m = nat(N.GET_ENTITY_MODEL, ped)
	SLOW.jv = type(m) == "string" and string.upper(string.sub(m, 3)) == string.upper(string.sub(CFG.jason_model, 3))
	return SLOW.jv
end

local function hex16(b): string
	local t = {}
	for i = 0, buffer.len(b) - 1 do t[#t + 1] = string.format("%02x", buffer.readu8(b, i)) end
	return table.concat(t)
end

local DOOR_KEYS = { "0x6019027016986FC1", "0xEE9320A659DC5F42", "0x88F8E77793317CE0", "0xAC811E2FB2108556" }

local LAST_HIT = nil
local DOOR_RAY_FLAGS: number? = nil

local function find_door(ped, door)
	local rad = type(door.h) == "number" and door.h or 0
	local fx, fy = -math.sin(rad), math.cos(rad)
	local sx, sy, sz = door.x, door.y, door.z + 0.5
	local ex, ey, ez = sx + fx * CFG.door_ray_length, sy + fy * CFG.door_ray_length, sz
	local flags = DOOR_RAY_FLAGS or 16
	local probe = nat(N.LOS_PROBE, sx, sy, sz, ex, ey, ez, flags, ped, 4)
	if type(probe) ~= "number" or probe == 0 then
		log_("door ray: no probe handle")
		return nil
	end
	local hit = buffer.create(64)
	local hpos = buffer.create(64)
	local hnorm = buffer.create(64)
	local hent = buffer.create(16)
	local status = nat(N.SHAPE_RESULT, probe, hit, hpos, hnorm, hent, false)
	local did = buffer.readi32(hit, 0)
	local ent = buffer.tostring(hent)
	log_(string.format("door ray flags=" .. tostring(flags) .. ": status=%s hit=%d at (%.2f, %.2f, %.2f) entity_valid=%s",
		tostring(status), did, buffer.readf32(hpos, 0), buffer.readf32(hpos, 4), buffer.readf32(hpos, 8),
		tostring(vise.native.handle_valid(ent))))
	log_("door ray: raw entity bytes " .. hex16(hent) .. "  raw hit " .. hex16(hit):sub(1, 16))
	LAST_HIT = { buffer.readf32(hpos, 0), buffer.readf32(hpos, 4), buffer.readf32(hpos, 8) }
	if did ~= 0 and vise.native.handle_valid(ent) then
		local model = nat(N.GET_ENTITY_MODEL, ent)
		log_("door ray: hit entity model " .. tostring(model))
		return ent, model
	end
	return nil
end

local function aim_ray(ped)
	local cx, cy, cz = nat(N.CAM_COORD)
	local rx, _, rz = nat(N.CAM_ROT, 2)
	if type(cx) ~= "number" or type(rx) ~= "number" then return nil end
	if math.abs(rx) > 6.3 or math.abs(rz) > 6.3 then rx, rz = math.rad(rx), math.rad(rz) end
	local dx, dy, dz = -math.sin(rz) * math.cos(rx), math.cos(rz) * math.cos(rx), math.sin(rx)
	local probe = nat(N.LOS_PROBE, cx, cy, cz, cx + dx * 40, cy + dy * 40, cz + dz * 40, -1, ped, 4)
	if type(probe) ~= "number" or probe == 0 then return nil end
	local hit, hpos, hnorm, hent = buffer.create(64), buffer.create(64), buffer.create(64), buffer.create(16)
	nat(N.SHAPE_RESULT, probe, hit, hpos, hnorm, hent, false)
	if buffer.readi32(hit, 0) == 0 then return nil end
	local pos = { x = buffer.readf32(hpos, 0), y = buffer.readf32(hpos, 4), z = buffer.readf32(hpos, 8) }
	local ent = buffer.tostring(hent)
	local model = vise.native.handle_valid(ent) and nat(N.GET_ENTITY_MODEL, ent) or nil
	return model, pos
end

local OPENED = {}

local function load_vault_interior(v): ()
	local ix, iy, iz
	if v.inside then
		ix, iy, iz = v.inside.x, v.inside.y, v.inside.z
	else
		local rad = type(v.door.h) == "number" and v.door.h or 0
		ix, iy, iz = v.door.x - math.sin(rad) * 3.0, v.door.y + math.cos(rad) * 3.0, v.door.z
	end
	local int = nat(N.INTERIOR_AT, ix, iy, iz)
	log_(string.format("vault interior at (%.1f, %.1f, %.1f) = %s", ix, iy, iz, tostring(int)))
	if type(int) ~= "number" or int == 0 then return end
	nat(N.PIN_INTERIOR, int)
	for t = 1, 90 do
		if nat(N.INTERIOR_READY, int) == true then
			log_("vault interior ready after " .. t .. " tick(s)")
			return
		end
		vise.wait(0)
	end
	log_("vault interior not ready after 90 ticks")
end

local function find_door_by_model(door)
	for i = 1, #DOOR_KEYS do
		local k = DOOR_KEYS[i]
		if nat(N.OBJ_EXISTS, door.x, door.y, door.z, 5.0, k, false) == true then
			local ent = nat(N.CLOSEST_OBJ, door.x, door.y, door.z, 5.0, k, "0x0000000000000000", false)
			log_("door by model " .. k .. ": present, handle_valid=" .. tostring(ent ~= nil and vise.native.handle_valid(ent)))
			if ent ~= nil and vise.native.handle_valid(ent) then return ent, k end
		end
	end
	return nil
end

local function find_server(ped, v)
	if not v.server then return nil end
	DOOR_RAY_FLAGS = -1
	local ent = find_door(ped, v.server)
	DOOR_RAY_FLAGS = nil
	return ent
end

local SWING_DEFAULT = -1
local DOOR_KEEP_T = 0
local LAST_DOOR_REC = nil

local function open_door(ped, door, v): boolean
	local sign = (v and v.swing) or SWING_DEFAULT
	DOOR_RAY_FLAGS = -1
	local ent, model = find_door(ped, door)
	DOOR_RAY_FLAGS = nil
	if not ent then
		if v then load_vault_interior(v) end
		ent, model = find_door_by_model(door)
	end
	if not ent then
		ACQ.tell("No vault door found", "In front of the door spot", true, "Could not find the vault door in front of the door spot.")
		return false
	end
	local rx, ry, rz = nat(N.GET_ROT, ent, 2)
	if type(rx) ~= "number" then rx, ry, rz = 0.0, 0.0, 0.0 end
	local rec: any = { ent = ent, rot = { rx, ry, rz }, hidden = false, vault = v }
	OPENED[#OPENED + 1] = rec

	if CFG.door_system then
		local id = nat(N.DOOR_FROM_ENTITY, ent)
		if type(id) == "string" and id ~= "0x0000000000000000" and id ~= "0" then
			CFG.shut_note(v, id, nat(N.DOOR_IS_LOCKED, id) == true)
			nat(N.DOOR_FLAGS, id, true, 1, 0, 0)
			vise.wait(0)
			vise.wait(0)
			local r0 = nat(N.DOOR_GET_RATIO, id)
			if type(r0) ~= "number" then r0 = 0.0 end
			nat(N.DOOR_SET_RATIO, id, sign * 1.0, false, 2)
			local moved_ds, r = false, r0
			for _ = 1, 240 do
				vise.wait(0)
				local rr = nat(N.DOOR_GET_RATIO, id)
				if type(rr) == "number" then r = rr end
				if math.abs(r - r0) > 0.02 then moved_ds = true break end
			end
			log_(string.format("door system: id %s ratio %.2f -> %.2f (target %.0f) moved=%s", id, r0, r, sign, tostring(moved_ds)))
			if moved_ds then
				rec.door_id = id
				rec.sign = sign
				rec.vault = v
				LAST_DOOR_REC = rec
				return true
			end
			nat(N.DOOR_SET_RATIO, id, r0, false, 2)
		else
			log_("door system: no door id for this entity (" .. tostring(id) .. ")")
		end
	end

	local function yaw_moved(): (boolean, number?)
		local _, _, nz = nat(N.GET_ROT, ent, 2)
		if type(nz) ~= "number" then return false, nil end
		if CFG.rot_radians then
			return math.abs(((nz - rz + 3 * math.pi) % (2 * math.pi)) - math.pi) > math.rad(20), nz
		end
		return math.abs(((nz - rz + 540) % 360) - 180) > 20, nz
	end

	local moved, nz = false, nil
	if CFG.door_try_push then
	nat(N.FREEZE, ent, false)
	nat(N.SET_DYNAMIC, ent, true)
	nat(N.ACT_PHYSICS, ent)
	local rad = door.h
	local fx, fy = -math.sin(rad), math.cos(rad)
	for _, dir in ipairs({ -1.0, 1.0 }) do
		for _, side in ipairs({ 0.6, -0.6 }) do
			for t = 1, 12 do
				nat(N.APPLY_FORCE, ent, 1, fx * dir * CFG.door_push, fy * dir * CFG.door_push, 0.0,
					side, 0.0, 0.0, 0, false, true, true, false, true)
				vise.wait(0)
			end
			moved, nz = yaw_moved()
			log_(string.format("door push dir=%.0f side=%.1f -> yaw %s (moved=%s)", dir, side, tostring(nz), tostring(moved)))
			if moved then break end
		end
		if moved then break end
	end

	end
	if moved then nat(N.FREEZE, ent, true) end
	log_(string.format("door swing: yaw %.1f -> %s (moved=%s, model %s)", rz, tostring(nz), tostring(moved), tostring(model)))
	if not moved and CFG.door_hold_open then
		rec.hold = { rx, ry, rz }
		rec.target = rz + sign * (CFG.rot_radians and math.rad(CFG.door_swing_deg) or CFG.door_swing_deg)
		rec.base = rz
		rec.vault = v
		LAST_DOOR_REC = rec
		nat(N.SET_COLLISION, ent, false, false, false)
		log_("door: holding it open by re-applying the rotation every tick (test)")
		return true
	end
	if not moved and CFG.door_hide_fallback then
		nat(N.SET_COLLISION, ent, false, false, false)
		nat(N.SET_VISIBLE, ent, false)
		rec.hidden = true
		log_("door: swing did not stick - hidden and collision off")
	end
	return true
end

local DRILL_DICT = "scripted@contact_interaction@ci_up_hcrbpr@ig1_safe_cracking"
local DRILL_CLIPS = { "drill_loop_lucia", "drill_use_idle_lucia", "drill_base_idle_lucia" }
local DRILL_ENTER = "drill_enter_lucia"
local DRILL_EXIT = "drill_exit_lucia"

local function j32(str: string): number
	local h = vise.joaat(str)
	if h < 0 then h = h + 4294967296 end
	return h
end

local ANIM_VARIANTS = {
	{ name = "loop", dur = -1, flags = 1 },
	{ name = "hold", dur = -1, flags = 2 },
}
local ANIM_BLEND = 0.25

local function anim_params(dict: number, clip: number, var): buffer
	local p = buffer.create(0x200)
	buffer.writeu32(p, 0x08, dict)
	buffer.writeu32(p, 0x0C, clip)
	buffer.writef32(p, 0x10, 0.0)
	buffer.writef32(p, 0x14, 1.0)
	buffer.writef32(p, 0x18, 1.0)
	buffer.writef32(p, 0x20, ANIM_BLEND)
	buffer.writef32(p, 0x24, ANIM_BLEND)
	buffer.writei32(p, 0x28, var.dur)
	buffer.writeu32(p, 0x38, var.flags)
	buffer.writef32(p, 0x50, ANIM_BLEND)
	return p
end

local ANIM_STATE = { playing = false, tried = false, clip = "" }

local function play_drill_anim(ped): boolean
	ANIM_STATE.playing = false
	if not CFG.drill_anim then return false end
	local dh = j32(DRILL_DICT)
	nat(N.REQ_ANIM_DICT, dh)
	local loaded = false
	for _ = 1, 120 do
		if nat(N.ANIM_DICT_LOADED, dh) == true then loaded = true break end
		vise.wait(0)
	end
	if not loaded then
		log_("drill anim: dict did not load")
		return false
	end
	local order = {}
	local ok, saved = pcall(vise.storage.get, "anim_variant3")
	if ok and type(saved) == "string" then
		for _, var in ipairs(ANIM_VARIANTS) do if var.name == saved then order[#order + 1] = var end end
	end
	if ANIM_STATE.tried and #order == 0 then return false end
	if #order == 0 then order = ANIM_VARIANTS end
	local eh = j32(DRILL_ENTER)
	nat(N.PLAY_SCRIPTED_ANIM, ped, anim_params(dh, eh, { name = "enter", dur = -1, flags = 2 }))
	for _ = 1, 12 do vise.wait(0) end
	local entered = nat(N.IS_PLAYING_ANIM, ped, dh, eh, 3) == true
	log_("drill anim: " .. DRILL_ENTER .. " playing=" .. tostring(entered))
	if entered then for _ = 1, 90 do vise.wait(0) end end
	for _, clip in ipairs(DRILL_CLIPS) do
		local chash = j32(clip)
		for _, var in ipairs(order) do
			nat(N.PLAY_SCRIPTED_ANIM, ped, anim_params(dh, chash, var))
			for _ = 1, 12 do vise.wait(0) end
			if nat(N.IS_PLAYING_ANIM, ped, dh, chash, 3) == true then
				log_("drill anim: " .. clip .. " playing (variant " .. var.name .. ")")
				pcall(vise.storage.set, "anim_variant3", var.name)
				ANIM_STATE.playing = true
				ANIM_STATE.clip = clip
				ANIM_STATE.heading = nat(N.GET_ENTITY_HEADING, ped)
				return true
			end
		end
		log_("drill anim: " .. clip .. " did not play")
	end
	ANIM_STATE.tried = true
	return false
end

local DRILL_PROP_KEY = "0x608107FCED69F20E"
local DRILL_PROP_CLIP = "drill_loop_drill"
local PROP = { ent = nil, at = nil, fresh = nil :: boolean? }
local ANCHOR = nil
local function anchor_offset(side: number, fwd: number, up: number): (number, number, number)
	local a = ANCHOR :: any
	local fx, fy = -math.sin(a.h), math.cos(a.h)
	local rx, ry = math.cos(a.h), math.sin(a.h)
	return a.x + rx * side + fx * fwd, a.y + ry * side + fy * fwd, a.z + up
end

local ROT_DEG: boolean? = nil
do
	local ok, u = pcall(vise.storage.get, "rot_unit")
	if ok and u == "deg" then ROT_DEG = true else ROT_DEG = false end
end
local function apply_drill_rot(h, ped_heading: number): ()
	local yaw = ped_heading + math.rad(CFG.drill_yaw)
	nat(N.SET_ENTITY_HEADING, h, yaw)
	if CFG.drill_pitch == 0 and CFG.drill_roll == 0 then return end
	if ROT_DEG == nil then
		vise.wait(0)
		local _, _, rz0 = nat(N.GET_ROT, h, 2)
		local yd = math.deg(yaw)
		if type(rz0) == "number" then
			local dd = (rz0 - yd) % 360
			if math.abs(rz0) > 6.3 or ((dd < 2 or dd > 358) and math.abs(yd) > 20) then
				ROT_DEG = true
			elseif math.abs(math.abs((rz0 - yaw + math.pi) % (2 * math.pi) - math.pi)) < 0.03 and math.abs(yaw) > 0.4 then
				ROT_DEG = false
			end
			if ROT_DEG ~= nil then
				pcall(vise.storage.set, "rot_unit", ROT_DEG and "deg" or "rad")
				log_("drill rotation unit: " .. (ROT_DEG and "degrees" or "radians"))
			end
		end
	end
	local degrees = ROT_DEG ~= false
	local rz = degrees and math.deg(yaw) or yaw
	local pt, rl = CFG.drill_pitch, CFG.drill_roll
	if not degrees then pt, rl = math.rad(pt), math.rad(rl) end
	pcall(vise.native.call, N.SET_ROT[1], N.SET_ROT[2], h, pt, rl, rz, 2, true)
end

local function spawn_drill_prop(ped): ()
	if not CFG.drill_prop then return end
	LOGN.n = 0
	local okr, res = pcall(vise.native.resolve, "VISE::_CREATE_OBJECT")
	if not okr or not res then
		log_("drill prop: VISE::_CREATE_OBJECT not available (VISE older than 0.5.2)")
		return
	end
	do
		local ax, ay, az = nat(N.GET_ENTITY_COORDS, ped, true)
		if type(ax) ~= "number" then return end
		local hh = ANCHOR and ANCHOR.h or (nat(N.GET_ENTITY_HEADING, ped) or 0.0)
		ANCHOR = { x = ax, y = ay, z = az, h = hh }
	end
	local px, py, pz = anchor_offset(CFG.drill_side, CFG.drill_fwd, CFG.drill_up)
	local ox, oy, oz = ANCHOR.x, ANCHOR.y, ANCHOR.z
	do
		LAST_HIT = nil
		DOOR_RAY_FLAGS = -1
		find_door(ped, { x = ox, y = oy, z = oz, h = ANCHOR.h })
		DOOR_RAY_FLAGS = nil
		local hp = LAST_HIT
		if hp and (hp[1] ~= 0 or hp[2] ~= 0) then
			local dx, dy = hp[1] - ox, hp[2] - oy
			local d = math.sqrt(dx * dx + dy * dy)
			if d > 0.1 and d < 2.5 then
				px, py = hp[1] - dx / d * CFG.drill_gap, hp[2] - dy / d * CFG.drill_gap
				if CFG.kneel_dist and math.abs(d - CFG.kneel_dist) > 0.15 then
					local kx, ky = hp[1] - dx / d * CFG.kneel_dist, hp[2] - dy / d * CFG.kneel_dist
					nat(N.SET_COORDS, ped, kx, ky, oz, false, false, false, 0.0)
					nat(N.SET_ENTITY_HEADING, ped, ANCHOR.h)
					ANCHOR.x, ANCHOR.y = kx, ky
					if ANIM_STATE.playing and ANIM_STATE.clip ~= "" then
						nat(N.PLAY_SCRIPTED_ANIM, ped, anim_params(j32(DRILL_DICT), j32(ANIM_STATE.clip), { name = "loop", dur = -1, flags = 1 }))
					end
					log_(string.format("kneel: moved from %.2f to %.2f m", d, CFG.kneel_dist))
				end
				px, py = px + math.cos(ANCHOR.h) * CFG.drill_side, py + math.sin(ANCHOR.h) * CFG.drill_side
				log_(string.format("drill prop: surface %.2f m ahead", d))
			end
		end
	end
	local old = SLOW.closest_old(px, py, pz, 0.3, DRILL_PROP_KEY)
	if nat(N.CREATE_OBJECT, DRILL_PROP_KEY, px, py, pz, false) ~= 1 then
		log_("drill prop: spawn request refused")
		return
	end
	for _ = 1, 180 do
		vise.wait(0)
		local h = SLOW.fresh_closest(px, py, pz, 0.3, DRILL_PROP_KEY, old)
		if h then
			PROP.ent, PROP.at = h, { px, py, pz }
			nat(N.FREEZE, h, true)
			apply_drill_rot(h, ANCHOR.h)
			nat(N.SET_COLLISION, h, false, false, false)
			nat(N.PLAY_SCRIPTED_ANIM, h, anim_params(j32(DRILL_DICT), j32(DRILL_PROP_CLIP), { name = "loop", dur = -1, flags = 1 }))
			log_(string.format("drill prop: placed at (%.2f, %.2f, %.2f)", px, py, pz))
			for _ = 1, 10 do vise.wait(0) end
			log_("drill prop: own clip playing=" .. tostring(nat(N.IS_PLAYING_ANIM, h, j32(DRILL_DICT), j32(DRILL_PROP_CLIP), 3)))
			PROP.fresh = true
			return
		end
	end
	log_("drill prop: spawned object not found")
end

local DEFAULT_FIT = {}
local function load_drill_fit(): ()
	DEFAULT_FIT = { side = CFG.drill_side, up = CFG.drill_up, gap = CFG.drill_gap, yaw = CFG.drill_yaw,
		pitch = CFG.drill_pitch, roll = CFG.drill_roll }
end
local function use_drill_fit(v): ()
	local f = (v and type(v.fit) == "table") and v.fit or DEFAULT_FIT
	for k, c in pairs({ side = "drill_side", up = "drill_up", gap = "drill_gap", yaw = "drill_yaw", pitch = "drill_pitch", roll = "drill_roll" }) do
		local x = f[k]
		CFG[c] = type(x) == "number" and x or DEFAULT_FIT[k]
	end
	if SLOW.jv then
		CFG.drill_side -= 0.02
		CFG.drill_up -= 0.031
	end
end

local function remove_drill_prop(): ()
	local h = PROP.ent
	PROP.ent = nil
	SLOW.kill(h)
end

local function stop_drill_anim(ped, finished: boolean?): ()
	remove_drill_prop()
	if ANIM_STATE.playing and ped then
		local dh = j32(DRILL_DICT)
		nat(N.STOP_ANIM_TASK, ped, dh, j32(ANIM_STATE.clip), ANIM_BLEND)
		if finished then
			nat(N.PLAY_SCRIPTED_ANIM, ped, anim_params(dh, j32(DRILL_EXIT), { name = "exit", dur = -1, flags = 2 }))
			for _ = 1, 90 do vise.wait(0) end
		end
	end
	ANIM_STATE.playing = false
	ANIM_STATE.heading = nil
	ANCHOR = nil
end

local MG = { a = 0.0, b = 0.0, za = 0.5, zb = 0.5, da = 1, db = -1, heat = 0.0, jam = 0.0, ina = false, inb = false, pad = nil :: boolean? }
local RNG = 12345
local function rnd(): number
	RNG = (RNG * 1103515245 + 12345) % 2147483648
	return RNG / 2147483648
end

local function key_vk(vk: number): boolean
	local ok, down = pcall(vise.input.is_key_down, vk)
	return ok and down == true
end
local function key_name(name: string): boolean
	local ok, down = pcall(vise.input.is_down, name)
	return ok and down == true
end
function SLOW.key_just(name: string): boolean
	local ok, j = pcall(vise.input.just_pressed, name)
	return ok and j == true
end

local function pad_on(): boolean
	local ok, c = pcall(vise.input.pad_connected)
	return ok and c == true
end
local function pad_down(b: string): boolean
	if not pad_on() then return false end
	local ok, d = pcall(vise.input.pad_is_down, b)
	return ok and d == true
end
local function pad_just(b: string): boolean
	if not pad_on() then return false end
	local ok, d = pcall(vise.input.pad_just_pressed, b)
	return ok and d == true
end
local function pad_axis(a: string): number
	if not pad_on() then return 0 end
	local ok, v = pcall(vise.input.pad_axis, a)
	return (ok and type(v) == "number") and v or 0
end
function SLOW.pad_val(b: string): number
	if b == "LT" or b == "RT" or b == "L2" or b == "R2" then return math.clamp(pad_axis(b), 0, 1) end
	return pad_down(b) and 1 or 0
end
SLOW.GLYPH = { LT = "btn_lt", RT = "btn_rt", LB = "btn_lb", RB = "btn_rb", A = "btn_a", B = "btn_b", X = "btn_x", Y = "btn_y" }
SLOW.PS = { A = "Cross", B = "Circle", X = "Square", Y = "Triangle", LB = "L1", RB = "R1", LT = "L2", RT = "R2",
	LS = "L3", RS = "R3", BACK = "Create", START = "Options" }
function SLOW.pad_label(b: string): string
	local okt, t = pcall((vise.input :: any).pad_type)
	if okt and (t == "dualsense" or t == "dualshock") and SLOW.PS[b] then return SLOW.PS[b] end
	return b
end
local function btn(key: string, pad: string): string
	return pad_on() and SLOW.pad_label(pad) or key
end

local SND = { id = nil :: number?, cur = "", ok = nil :: boolean?, want = "", hold = 0.0 }
local function snd_ok(): boolean
	if SND.ok == nil then
		SND.ok = CFG.drill_sound and type(vise.audio) == "table" and type(vise.audio.play_at) == "function"
	end
	return SND.ok == true
end
local function snd_at(): (number?, number?, number?)
	local p = PROP.at
	if p then return p[1], p[2], p[3] end
	return nil, nil, nil
end
local function snd_stop(): ()
	if SND.id then pcall(vise.audio.stop, SND.id) end
	SND.id, SND.cur = nil, ""
end
local function snd_once(name: string): ()
	if not snd_ok() then return end
	local x, y, z = snd_at()
	if not x then return end
	pcall(vise.audio.play_at, YAS.drill_wav(name), x, y, z, { near = 3, far = 35, volume = CFG.drill_sound_volume })
end
local function snd_loop(name: string): ()
	if not snd_ok() then return end
	if name == "" then snd_stop() return end
	local playing = false
	if SND.id then
		local okp, pl = pcall(vise.audio.playing, SND.id)
		playing = okp and pl == true
	end
	if SND.cur == name and playing then return end
	if SND.cur ~= name then snd_stop() end
	local x, y, z = snd_at()
	if not x then return end
	local okp, id = pcall(vise.audio.play_at, YAS.drill_wav(name), x, y, z,
		{ near = 3, far = 35, volume = CFG.drill_sound_volume })
	if okp and id then
		SND.id, SND.cur = id, name
	else
		if SND.ok ~= false then log_("drill sound: could not play " .. YAS.drill_wav(name) .. " (copied the folder?)") end
		SND.ok = false
	end
end
local function snd_listener(): ()
	if not snd_ok() then return end
	local cx, cy, cz = nat(N.CAM_COORD)
	local _, _, hz = nat(N.CAM_ROT, 2)
	if type(cx) == "number" and type(hz) == "number" then pcall(vise.audio.listener, cx, cy, cz, hz) end
end
local SHAKE_T = 0
local function shake_drill(on: boolean): ()
	local h, p = PROP.ent, PROP.at
	if not (h and p) or CFG.drill_shake <= 0 then return end
	SHAKE_T = SHAKE_T + 1
	local a = on and CFG.drill_shake or 0
	local ox = (rnd() - 0.5) * 2 * a
	local oy = (rnd() - 0.5) * 2 * a
	local oz = (rnd() - 0.5) * 2 * a
	nat(N.SET_COORDS, h, p[1] + ox, p[2] + oy, p[3] + oz, false, false, false, 0.0)
end

local function mg_reset(): ()
	MG.a, MG.b = 0.0, 0.0
	MG.za, MG.zb = 0.3 + rnd() * 0.4, 0.3 + rnd() * 0.4
	MG.da = (rnd() < 0.5) and -1 or 1
	MG.db = (rnd() < 0.5) and -1 or 1
	MG.heat, MG.jam = 0.0, 0.0
end

local function mg_tick(dt: number): string
	local easy = CFG.mg_easy_mode == true
	local function by(v: number, f: number): number return easy and v * f or v end
	local half = math.min(0.45, by(CFG.mg_zone, 1.3) / 2)
	local rise, fall, drift, turn = by(CFG.mg_rise, 1.15), by(CFG.mg_fall, 0.86), by(CFG.mg_drift, 0.64), easy and 0.08 or 0.15
	local left = key_name(CFG.key_ring_left) or (CFG.mg_mouse and key_vk(0x02))
	local right = key_name(CFG.key_ring_right) or (CFG.mg_mouse and key_vk(0x01))
	local lt, rt = SLOW.pad_val(CFG.pad_ring_left), SLOW.pad_val(CFG.pad_ring_right)
	local function follow(cur: number, target: number): number
		local d = target - cur
		local st = CFG.mg_pad_follow * dt
		if math.abs(d) <= st then return target end
		return cur + (d > 0 and st or -st)
	end
	if lt > 0.02 and not left then MG.a = follow(MG.a, lt)
	else MG.a = math.clamp(MG.a + (left and rise or -fall) * dt, 0, 1) end
	if rt > 0.02 and not right then MG.b = follow(MG.b, rt)
	else MG.b = math.clamp(MG.b + (right and rise or -fall) * dt, 0, 1) end
	MG.pressing = left or right or lt > 0.02 or rt > 0.02
	if left or right then MG.pad = false elseif lt > 0.02 or rt > 0.02 then MG.pad = true end
	MG.za = MG.za + MG.da * drift * dt
	MG.zb = MG.zb + MG.db * drift * 1.3 * dt
	if MG.za < half or MG.za > 1 - half or rnd() < turn * dt then MG.da = -MG.da end
	if MG.zb < half or MG.zb > 1 - half or rnd() < turn * dt then MG.db = -MG.db end
	MG.za = math.clamp(MG.za, half, 1 - half)
	MG.zb = math.clamp(MG.zb, half, 1 - half)
	MG.ina = math.abs(MG.a - MG.za) <= half
	MG.inb = math.abs(MG.b - MG.zb) <= half
	if MG.jam > 0 then
		MG.jam = MG.jam - dt
		return "The drill jammed - wait for it to cool down."
	end
	if MG.ina and MG.inb then
		S.progress = math.min(1.0, S.progress + dt / by(CFG.mg_seconds, 0.6))
		MG.heat = math.max(0, MG.heat - by(CFG.mg_heat_down, 1.5) * dt)
	else
		local out = (MG.ina and 0 or 1) + (MG.inb and 0 or 1)
		MG.heat = MG.heat + by(CFG.mg_heat_up, 0.67) * out * dt
		if MG.heat >= 1 then
			MG.heat = 0
			MG.jam = by(CFG.mg_jam_seconds, 0.6)
			MG.jammed_now = true
			S.progress = math.max(0, S.progress - by(CFG.mg_jam_penalty, 0.5))
			if not (UI and CFG.native_gauges) then toast("The drill jammed!") else log_("the drill jammed") end
		end
	end
	return string.format("Drilling %d%%   %s/%s   %s: stop", math.floor(S.progress * 100),
		btn(CFG.key_ring_left, CFG.pad_ring_left), btn(CFG.key_ring_right, CFG.pad_ring_right), btn(CFG.key_stop, CFG.pad_stop))
end

local GAME_HUD_SET = "0xF8BC25F8571FC0C1"
local GAUGE = { set = false, held = false, retry = 0.0, t = 0.0, bound = false }
if UI then
	pcall(function()
		local Draw = UI.draw
		local PINK, PINK_FILL, FILL = { 236, 96, 160, 1 }, { 246, 150, 200, 1 }, { 214, 214, 222, 1 }
		local TRACK, CENTRE = { 118, 110, 118, 0.88 }, { 10, 10, 14, 0.5 }
		local WHITE = { 255, 255, 255, 1 }
		local function at(cx: number, cy: number, r: number, f: number): (number, number)
			local a = f * 2 * math.pi
			return cx + r * math.sin(a), cy - r * math.cos(a)
		end
		local function arc(cx: number, cy: number, r: number, f0: number, f1: number, th: number, c: any, gap: number?)
			if f1 <= f0 then return end
			local step = (th * (gap or 0.6)) / (2 * math.pi * r)
			local n = math.max(1, math.ceil((f1 - f0) / step))
			for k = 0, n do
				local x, y = at(cx, cy, r, f0 + (f1 - f0) * k / n)
				Draw.shape("circle", x - th / 2, y - th / 2, th, th, c)
			end
		end
		local GRING = { fill = nil :: any, zone = nil :: any, drill = nil :: any, tries = 0, wait = 0.0, steps = 32, t = 0.0 }
		local function ring_ready(dt: number): boolean
			if GRING.fill and GRING.zone and GRING.drill then return true end
			local g = (vise :: any).gameui
			if GRING.tries >= 5 or not (g and g.picture_load) then return false end
			GRING.wait = GRING.wait - dt
			if GRING.wait > 0 then return false end
			GRING.wait, GRING.tries = 1.0, GRING.tries + 1
			for _, n in { "fill", "zone", "drill" } do
				if not GRING[n] then
					local file = n == "drill" and "bhm_images/drill.png" or ("bhm_images/ring_" .. n .. ".png")
					local ok, key = pcall(g.picture_load, file, "bhm_ring_" .. n)
					if ok and type(key) == "string" then GRING[n] = { key = key, name = "bhm_ring_" .. n } end
				end
			end
			return GRING.fill ~= nil and GRING.zone ~= nil
		end
		local RQ_C, RQ_UV = { 0, 0, 0, 1 }, { 0, 0, 0, 0 }
		local function rq_cell(pic: any, x: number, y: number, R: number, q: number, anchor: number, n: number, kk: number, a: number, c: any)
			if kk < 1 then return end
			local idx = (q * 2 + anchor) * n + (kk - 1)
			local u1, v1 = ((idx % 16) * 128 + 2) / 2048, ((idx // 16) * 128 + 2) / 2048
			RQ_C[1], RQ_C[2], RQ_C[3], RQ_C[4] = c[1], c[2], c[3], (c[4] or 1) * a
			RQ_UV[1], RQ_UV[2], RQ_UV[3], RQ_UV[4] = u1, v1, u1 + 124 / 2048, v1 + 124 / 2048
			Draw.image(pic, x, y, R, R, RQ_C, RQ_UV)
		end
		local function ring_quarter(pic: any, cx: number, cy: number, R: number, q: number, anchor: number, len: number, c: any)
			local n = GRING.steps
			local f = len * n
			local k = math.floor(f)
			local frac = f - k
			local x = (q == 2 or q == 3) and cx - R or cx
			local y = (q == 0 or q == 3) and cy - R or cy
			rq_cell(pic, x, y, R, q, anchor, n, math.min(k, n), 1, c)
			if frac > 0.01 and k < n then rq_cell(pic, x, y, R, q, anchor, n, k + 1, frac, c) end
		end
		local function ring_fits(f0: number, f1: number): boolean
			for q = 0, 3 do
				local qa = q * 0.25
				if f0 > qa + 1e-6 and f1 < qa + 0.25 - 1e-6 and f0 < qa + 0.25 and f1 > qa then return false end
			end
			return true
		end
		local function ring_arc(pic: any, cx: number, cy: number, R: number, f0: number, f1: number, c: any)
			for q = 0, 3 do
				local qa = q * 0.25
				local s, e = math.max(f0, qa), math.min(f1, qa + 0.25)
				if e - s > 1e-4 then
					ring_quarter(pic, cx, cy, R, q, (s <= qa + 1e-6) and 0 or 1, (e - s) * 4, c)
				end
			end
		end
		local function set_ready(dt: number): boolean
			local g = (vise :: any).gameui
			if GAUGE.set or not (g and g.texture_set) then return GAUGE.set end
			GAUGE.retry = GAUGE.retry - dt
			if GAUGE.retry > 0 then return false end
			local ok, ready = pcall(g.texture_set, GAME_HUD_SET)
			if ok and ready ~= nil then GAUGE.held = true end
			GAUGE.set = ok and ready == true
			if not GAUGE.set then GAUGE.retry = (ok and ready == false) and 0.0 or 1.0 end
			return GAUGE.set
		end
		local GLOW_PIC = { key = GAME_HUD_SET, name = "hud_i8d3" }
		local GLOW_PINK, KEY_RIM, KEY_FACE = { 255, 140, 200, 0.4 }, { 28, 28, 33, 1 }, { 249, 249, 249, 1 }
		local KEY_TEXT = { size = 14 / 0.7, face = "heavy", align = "center", capline = true, color = { 28, 28, 33, 1 } }
		local KEY_SIZE_OK, BTN_WH = false, {} :: { [string]: { number } }
		local PS_BTN: { [string]: string } = { btn_lt = "L2", btn_rt = "R2", btn_lb = "L1", btn_rb = "R1" }
		local PS_TEXT = { size = 12 / 0.7, face = "heavy", align = "center", capline = true, color = { 28, 28, 33, 1 } }
		local function gauge(cx: number, cy: number, val: number, zc: number, inside: boolean, btn_name: string, key: string)
			local D = 104
			local T = D * 5 / 64
			local B = T * 0.8
			if inside and GAUGE.set then
				local gw = D * 1.45
				Draw.image(GLOW_PIC, cx - gw / 2, cy - gw / 2, gw, gw, GLOW_PINK)
			end
			local ri = D / 2 - 2 * B
			Draw.shape("circle", cx - ri, cy - ri, ri * 2, ri * 2, CENTRE)
			local th = T * 0.5
			local half = CFG.mg_zone / 2
			local z0, z1 = math.clamp(zc - half, 0, 1), math.clamp(zc + half, 0, 1)
			local v = math.clamp(val, 0, 1)
			if GRING.fill and GRING.zone and ring_fits(z0, z1) then
				local R = 60 * D / 104
				ring_arc(GRING.fill, cx, cy, R, 0, 1, TRACK)
				ring_arc(GRING.fill, cx, cy, R, 0, v, inside and PINK_FILL or FILL)
				ring_arc(GRING.zone, cx, cy, R, z0, z1, PINK)
			else
				local di = D - 2 * B
				Draw.shape("ring", cx - D / 2, cy - D / 2, D, D, TRACK)
				Draw.shape("ring", cx - di / 2, cy - di / 2, di, di, TRACK)
				arc(cx, cy, D / 2 - B, 0, v, 2 * B, inside and PINK_FILL or FILL, 0.35)
				arc(cx, cy, D / 2 + th / 2 + 1.5, z0, z1, th, PINK, 0.6)
			end
			local use_pad = MG.pad
			if use_pad == nil then use_pad = pad_on() end
			if use_pad and btn_name ~= "" then
				local bw, bh = 34, 20
				local wh = BTN_WH[btn_name]
				if wh then
					bw, bh = wh[1], wh[2]
				elseif Draw.button_size then
					local ok, w, h = pcall(Draw.button_size, btn_name, 30)
					if ok and type(w) == "number" and type(h) == "number" then
						bw, bh = w, h
						BTN_WH[btn_name] = { w, h }
					end
				end
				local ps = PS_BTN[btn_name]
				local okt, t = false, nil
				if ps then okt, t = pcall((vise.input :: any).pad_type) end
				if ps and okt and (t == "dualsense" or t == "dualshock") then
					Draw.round_rect(cx - 19, cy - 12, 38, 24, 7, KEY_RIM)
					Draw.round_rect(cx - 17, cy - 10, 34, 20, 6, KEY_FACE)
					Draw.text(ps, cx, cy - 6, PS_TEXT)
				else
					Draw.icon(btn_name, cx - bw / 2, cy - bh / 2, bw, bh, WHITE)
				end
			else
				local k, cap = 30, 14
				Draw.round_rect(cx - k / 2, cy - k / 2, k, k, 5, KEY_RIM)
				Draw.round_rect(cx - k / 2 + 2, cy - k / 2 + 2, k - 4, k - 4, 4, KEY_FACE)
				if not KEY_SIZE_OK and Draw.cap_size then
					local ok, sz = pcall(Draw.cap_size, cap, "heavy")
					if ok and type(sz) == "number" then KEY_TEXT.size, KEY_SIZE_OK = sz, true end
				end
				Draw.text(key, cx, cy - cap / 2, KEY_TEXT)
			end
		end
		UI.hud(function(dt: number)
			dt = dt or 0
			if ACQ.t <= 0 then return end
			if UI.busy and UI.busy() then return end
			ACQ.t = math.max(0, ACQ.t - dt)
			set_ready(dt)
			ring_ready(dt)
			local age = ACQ.len - ACQ.t
			local a_in = math.clamp(age / 0.25, 0, 1)
			local a_out = math.clamp(ACQ.t / 0.5, 0, 1)
			local fade = math.min(a_in, a_out)
			local function fa(c: any, m: number?): any return { c[1], c[2], c[3], (c[4] or 1) * fade * (m or 1) } end
			local k = math.clamp(age / 0.4, 0, 1)
			local scale = k < 0.6 and (0.7 + 0.38 * (k / 0.6)) or (1.08 - 0.08 * ((k - 0.6) / 0.4))
			local sweep = math.clamp((age - 0.1) / 0.5, 0, 1)
			sweep = 1 - (1 - sweep) * (1 - sweep)
			local cx, cy = Draw.width() / 2, 1080 * 0.42
			local D = 112 * scale
			local B = D * 5 / 64 * 0.8
			if GAUGE.set then
				local ga = 0.25 + 0.45 * math.clamp(1 - math.abs(age - 0.6) / 0.6, 0, 1)
				local gw = D * 1.7
				Draw.image({ key = GAME_HUD_SET, name = "hud_i8d3" }, cx - gw / 2, cy - gw / 2, gw, gw, fa({ 255, 140, 200, ga }))
			end
			local ri = D / 2 - 2 * B
			Draw.shape("circle", cx - ri, cy - ri, ri * 2, ri * 2, fa({ 10, 10, 14, 0.75 }))
			if GRING.fill then
				local R = 60 * D / 104
				ring_arc(GRING.fill, cx, cy, R, 0, 1, fa(TRACK))
				if sweep > 0 then ring_arc(GRING.fill, cx, cy, R, 0, sweep, fa(PINK_FILL)) end
			else
				Draw.shape("ring", cx - D / 2, cy - D / 2, D, D, fa(PINK_FILL))
			end
			if GRING.drill then
				local ds = D * 0.5
				Draw.image(GRING.drill, cx - ds / 2, cy - ds / 2, ds, ds, fa(WHITE))
			end
			local ty = cy + 112 / 2 + 24
			local cap = 20
			local size = Draw.cap_size and Draw.cap_size(cap, "condensed") or cap / 0.7
			local o = { size = size, face = "condensed", align = "center", capline = true, tracking = 1.4, color = fa(WHITE) }
			local sh = table.clone(o)
			sh.color = fa({ 0, 0, 0, 0.55 })
			Draw.text(ACQ.title, cx + 1.5, ty + 1.5, sh)
			Draw.text(ACQ.title, cx, ty, o)
			local cap2 = 13
			local size2 = Draw.cap_size and Draw.cap_size(cap2, "heavy") or cap2 / 0.7
			local o2 = { size = size2, face = "heavy", align = "center", capline = true, tracking = 1.0, color = fa(PINK) }
			local sh2 = table.clone(o2)
			sh2.color = fa({ 0, 0, 0, 0.55 })
			Draw.text(ACQ.sub, cx + 1.2, ty + cap + 12 + 1.2, sh2)
			Draw.text(ACQ.sub, cx, ty + cap + 12, o2)
		end)
		UI.hud(function(dt: number)
			local M = ACQ.m
			if M.t <= 0 or ACQ.t > 0 then return end
			if UI.busy and UI.busy() then return end
			M.t = math.max(0, M.t - (dt or 0))
			local age = M.len - M.t
			local fade = math.min(math.clamp(age / 0.2, 0, 1), math.clamp(M.t / 0.5, 0, 1))
			local function fa(c: any): any return { c[1], c[2], c[3], (c[4] or 1) * fade } end
			local cx, ty = Draw.width() / 2, 1080 * 0.30
			local cap = 22
			local size = Draw.cap_size and Draw.cap_size(cap, "condensed") or cap / 0.7
			local o = { size = size, face = "condensed", align = "center", capline = true, tracking = 1.4, color = fa(WHITE) }
			local sh = table.clone(o)
			sh.color = fa({ 0, 0, 0, 0.55 })
			Draw.text(M.title, cx + 1.5, ty + 1.5, sh)
			Draw.text(M.title, cx, ty, o)
			local lw = 46
			Draw.rect(cx - lw / 2, ty + cap + 10, lw, 3, fa(M.warn and { 226, 52, 52, 1 } or PINK))
			if M.sub ~= "" then
				local cap2 = 13
				local size2 = Draw.cap_size and Draw.cap_size(cap2, "heavy") or cap2 / 0.7
				local o2 = { size = size2, face = "heavy", align = "center", capline = true, tracking = 1.0,
					color = fa({ 235, 235, 240, 0.92 }) }
				local sh2 = table.clone(o2)
				sh2.color = fa({ 0, 0, 0, 0.55 })
				Draw.text(M.sub, cx + 1.2, ty + cap + 26 + 1.2, sh2)
				Draw.text(M.sub, cx, ty + cap + 26, o2)
			end
		end)
		local STEPS = { "CONNECTING TO THE ALARM CONTROLLER", "BYPASSING THE SENSOR LOOP", "DISABLING THE VAULT ALARM" }
		local HEX = "0123456789ABCDEF"
		local SHADOW = { 0, 0, 0, 0.55 }
		local SH_O, SH_C = {} :: any, { 0, 0, 0, 1 }
		local function shadowed(text: string, x: number, y: number, o: any)
			text = TR.t(text)
			table.clear(SH_O)
			for k2, v2 in o do SH_O[k2] = v2 end
			SH_C[4] = SHADOW[4] * ((o.color and o.color[4]) or 1)
			SH_O.color = SH_C
			Draw.text(text, x + 1.5, y + 1.5, SH_O)
			Draw.text(text, x, y, o)
		end
		UI.hud(function(dt: number)
			dt = dt or 0
			if not (HACK.on or HACK.done > 0) then return end
			if UI.busy and UI.busy() then return end
			if HACK.done > 0 then HACK.done = math.max(0, HACK.done - dt) end
			set_ready(dt)
			ring_ready(dt)
			local fin = not HACK.on
			local t = fin and 1 or math.clamp(HACK.t, 0, 1)
			local fade = fin and math.clamp(HACK.done / 0.5, 0, 1) or 1
			local function fa(c: any, m: number?): any return { c[1], c[2], c[3], (c[4] or 1) * fade * (m or 1) } end
			HACK.code_t -= dt
			if HACK.code_t <= 0 then
				local b = {}
				for k = 1, 20 do
					local r = math.random(1, 16)
					b[k] = string.sub(HEX, r, r) .. ((k % 4 == 0) and " " or "")
				end
				HACK.code_t, HACK.code = 0.06, table.concat(b)
			end
			local cx, cy = Draw.width() / 2, 1080 * 0.64
			local D = 104
			local T = D * 5 / 64
			local B = T * 0.8
			if GAUGE.set then
				local ga = fin and (0.25 + 0.5 * fade) or (0.12 + 0.1 * math.sin(t * 40))
				local gw = D * 1.5
				Draw.image({ key = GAME_HUD_SET, name = "hud_i8d3" }, cx - gw / 2, cy - gw / 2, gw, gw, fa({ 255, 140, 200, ga }))
			end
			local ri = D / 2 - 2 * B
			Draw.shape("circle", cx - ri, cy - ri, ri * 2, ri * 2, fa(CENTRE))
			if GRING.fill then
				local R = 60 * D / 104
				ring_arc(GRING.fill, cx, cy, R, 0, 1, fa(TRACK))
				ring_arc(GRING.fill, cx, cy, R, 0, t, fa(PINK_FILL))
			else
				Draw.shape("ring", cx - D / 2, cy - D / 2, D, D, fa(TRACK))
				arc(cx, cy, D / 2 - B, 0, t, 2 * B, fa(PINK_FILL), 0.35)
			end
			if fin then
				Draw.shape("check", cx - 13, cy - 13, 26, 26, fa(WHITE))
			else
				local cap = 16
				local size = Draw.cap_size and Draw.cap_size(cap, "heavy") or cap / 0.7
				Draw.text(string.format("%d%%", math.floor(t * 100)), cx, cy - cap / 2,
					{ size = size, face = "heavy", align = "center", capline = true, color = fa(WHITE) })
			end
			local step = fin and "ALARM DISABLED" or STEPS[math.min(3, math.floor(t * 3) + 1)]
			local ty = cy + D / 2 + 22
			local cap = 17
			local size = Draw.cap_size and Draw.cap_size(cap, "condensed") or cap / 0.7
			shadowed(step, cx, ty, { size = size, face = "condensed", align = "center", capline = true, tracking = 1.2,
				color = fin and fa(PINK) or fa(WHITE) })
			if not fin then
				local csz = Draw.cap_size and Draw.cap_size(9, "plain") or 13
				shadowed(HACK.code, cx, ty + cap + 12, { size = csz, align = "center", capline = true, tracking = 1.5,
					color = fa({ 220, 220, 230, 0.55 }) })
			end
		end)
		local DG = {
			l = { size = 15, face = "condensed", capline = true, tracking = 1.2, color = WHITE },
			r = { size = 15, face = "condensed", capline = true, tracking = 1.2, align = "right", color = WHITE },
			pct = -1, pct_s = "0%",
			bar = { 60, 58, 66, 0.85 }, jam = { 150, 60, 100, 1 },
			hints = { { "bhm_stop", "Stop drilling" } },
			cool = { 236, 236, 240, 1 }, warm = { 255, 150, 60, 1 }, hot = { 240, 40, 30, 1 },
			mixed = { 0, 0, 0, 1 }, glow = { 0, 0, 0, 1 },
			heat_bg = { 44, 44, 52, 0.75 }, heat_fg = { 240, 110, 60, 1 },
			mix = nil :: any,
		}
		DG.mix = function(a: any, b: any, f: number): any
			local m = DG.mixed
			m[1], m[2], m[3], m[4] = a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f, a[3] + (b[3] - a[3]) * f, 1
			return m
		end
		UI.hud(function(dt: number)
			if (SLOW.hold_t or 0) <= 0 then return end
			SLOW.hold_t -= (dt or 0)
			if S.mode ~= "drilling" or CFG.drill_minigame then return end
			if UI.busy and UI.busy() then return end
			local cx, by, bw = Draw.width() / 2, 1080 * 0.64 - 104, 300
			local p = math.clamp(S.progress, 0, 1)
			local cap = 15
			local size = Draw.cap_size and Draw.cap_size(cap, "condensed") or cap / 0.7
			DG.l.size, DG.l.color, DG.r.size = size, WHITE, size
			local pct = math.floor(p * 100)
			if pct ~= DG.pct then DG.pct, DG.pct_s = pct, string.format("%d%%", pct) end
			local title = SLOW.hold_paused and TR.f("PAUSED - HOLD %s", string.upper(btn(CFG.key_interact, CFG.pad_interact))) or TR.t("DRILLING")
			shadowed(title, cx - bw / 2, by - cap - 10, DG.l)
			shadowed(DG.pct_s, cx + bw / 2, by - cap - 10, DG.r)
			Draw.rect(cx - bw / 2, by, bw, 5, DG.bar)
			if p > 0 then Draw.rect(cx - bw / 2, by, bw * p, 5, PINK) end
		end)
		UI.hud(function(dt: number)
			local on = S.mode == "drilling" and CFG.drill_minigame and CFG.native_gauges
			if not on then
				if GAUGE.held and not (HACK.on or HACK.done > 0 or ACQ.t > 0) then
					local g = (vise :: any).gameui
					if g and g.texture_set_release then pcall(g.texture_set_release, GAME_HUD_SET) end
					GAUGE.held, GAUGE.set = false, false
				end
				return
			end
			if UI.busy and UI.busy() then return end
			set_ready(dt or 0)
			ring_ready(dt or 0)
			local cx, cy = Draw.width() / 2, 1080 * 0.64
			do
				local bw, by = 300, cy - 104
				local p = math.clamp(S.progress, 0, 1)
				local cap = 15
				local size = Draw.cap_size and Draw.cap_size(cap, "condensed") or cap / 0.7
				local jam = MG.jam > 0
				DG.l.size, DG.l.color, DG.r.size = size, jam and PINK or WHITE, size
				local pct = math.floor(p * 100)
				if pct ~= DG.pct then DG.pct, DG.pct_s = pct, string.format("%d%%", pct) end
				shadowed(TR.t(jam and "DRILL JAMMED" or "DRILLING"), cx - bw / 2, by - cap - 10, DG.l)
				shadowed(DG.pct_s, cx + bw / 2, by - cap - 10, DG.r)
				Draw.rect(cx - bw / 2, by, bw, 5, DG.bar)
				if p > 0 then Draw.rect(cx - bw / 2, by, bw * p, 5, jam and DG.jam or PINK) end
				if not GAUGE.bound or SLOW.rebind then
					GAUGE.bound, SLOW.rebind = true, false
					pcall(UI.input.bind, "bhm_stop", { CFG.key_stop }, { CFG.pad_stop }, CFG.key_stop, CFG.pad_stop)
				end
				DG.hints[1][2] = TR.t("Stop drilling")
				pcall(UI.hints, DG.hints)
			end
			local usep = MG.pad
			if usep == nil then usep = pad_on() end
			local gl, gr = SLOW.GLYPH[CFG.pad_ring_left], SLOW.GLYPH[CFG.pad_ring_right]
			gauge(cx - 78, cy, MG.a, MG.za, MG.ina, gl or "", (usep and not gl) and CFG.pad_ring_left or CFG.key_ring_left)
			gauge(cx + 78, cy, MG.b, MG.zb, MG.inb, gr or "", (usep and not gr) and CFG.pad_ring_right or CFG.key_ring_right)
			local heat = math.clamp(MG.heat, 0, 1)
			if GRING.drill then
				GRING.t = GRING.t + (dt or 0)
				local COOL, WARM, HOT = DG.cool, DG.warm, DG.hot
				local col = heat < 0.5 and DG.mix(COOL, WARM, heat / 0.5) or DG.mix(WARM, HOT, (heat - 0.5) / 0.5)
				local glow = 0.0
				if MG.jam > 0 then
					col = HOT
					glow = (math.floor(GRING.t * 4) % 2 == 0) and 0.8 or 0.25
				elseif heat > 0.4 then
					local speed = 2 + heat * 8
					glow = (heat - 0.4) / 0.6 * (0.55 + 0.35 * math.sin(GRING.t * speed))
				end
				local ds, dy = 50, cy + 72
				if glow > 0.02 and GAUGE.set then
					local gw = ds * 1.9
					local gc = DG.glow
					gc[1], gc[2], gc[3], gc[4] = col[1], col[2] * 0.8, col[3] * 0.6, glow
					Draw.image(GLOW_PIC, cx - gw / 2, dy - gw / 2, gw, gw, gc)
				end
				Draw.image(GRING.drill, cx - ds / 2, dy - ds / 2, ds, ds, col)
			else
				local hw, hy = 240, cy + 80
				Draw.rect(cx - hw / 2, hy, hw, 8, DG.heat_bg)
				Draw.rect(cx - hw / 2, hy, hw * heat, 8, MG.jam > 0 and PINK or DG.heat_fg)
			end
		end)
	end)
end

local function stop_drilling(ped, reason: string): ()
	snd_stop()
	stop_drill_anim(ped)
	if ped then nat(N.CLEAR_TASKS, ped, false, false) end
	S.mode = "idle"
	S.vault = nil
	if reason ~= "" then
		local why = string.match(reason, " %- (.+)%.?$")
		ACQ.tell("Drilling stopped", why and string.gsub(why, "%.$", "") or nil, false, reason)
	end
end

local function open_vault(ped, vi: number): ()
	local v = VAULTS[vi]
	snd_stop()
	stop_drill_anim(ped, true)
	if CFG.drill_anim then
		nat(N.STOP_ANIM_TASK, ped, j32(DRILL_DICT), j32(DRILL_EXIT), ANIM_BLEND)
	else
		nat(N.CLEAR_TASKS, ped, false, false)
	end
	if CFG.kit_required then
		KIT.charges = math.max(0, KIT.charges - 1)
		save_kit()
	end
	if not S.alarm_off[vi] then
		nat(N.SET_WANTED, ped, CFG.wanted_on_alarm)
		ACQ.tell("Vault open", "The alarm went off - step back", true, "The vault alarm went off! Step back - the vault door swings out.")
	else
		ACQ.tell("Vault open", "Silent - step back, the door swings out", false, "Vault open. The alarm stayed silent. Step back - the vault door swings out.")
	end
	S.robbed[vi] = true
	SLOW.site_remember(vi)
	if v.money then SLOW.cash_start(ped, v) end
	S.pending_open = vi
	S.mode = "idle"
	S.vault = nil
	S.progress = 0.0
end

local RACK_KEYS = { "0x1D76C3A09945F3A7" }

local function in_area(area: any, x: number, y: number, z: number): boolean
	local n = #area
	local lo, hi = math.huge, -math.huge
	for i = 1, n do lo, hi = math.min(lo, area[i].z), math.max(hi, area[i].z) end
	if z < lo - 1.5 or z > hi + 6.0 then return false end
	local inside = false
	local j = n
	for i = 1, n do
		local a, b = area[i], area[j]
		if (a.y > y) ~= (b.y > y) and x < (b.x - a.x) * (y - a.y) / (b.y - a.y) + a.x then inside = not inside end
		j = i
	end
	return inside
end

local INB = { vi = 0, n = 0, inside = false, door_int = {} :: { [number]: number } }

local D_HD2 = "ambient@iteminteraction@inspection@misc@harddrive@righthand@female@2h"
N.ANIM_TIME = { "0x61D7758C9D8ADFC7", "h,u32,u32->f32" }
local function anim_once(ped, dict: string, clip: string, at: number?, fn: (() -> ())?, cut: boolean?): (boolean, number)
	local dh, ch = j32(dict), j32(clip)
	nat(N.REQ_ANIM_DICT, dh)
	for _ = 1, 120 do
		if nat(N.ANIM_DICT_LOADED, dh) == true then break end
		vise.wait(0)
	end
	nat(N.PLAY_SCRIPTED_ANIM, ped, anim_params(dh, ch, { name = "once", dur = -1, flags = 0 }))
	local n, seen, done = 0, false, fn == nil
	for f = 1, 480 do
		vise.wait(0)
		local on = nat(N.IS_PLAYING_ANIM, ped, dh, ch, 3) == true
		if on then
			seen = true
			n = f
			if not done then
				local ph = nat(N.ANIM_TIME, ped, dh, ch)
				if type(ph) == "number" and ph >= (at or 0.5) then
					done = true
					log_(string.format("anim: %s phase %.2f at frame %d", clip, ph, f))
					pcall(fn :: any)
					if cut then return true, f end
				end
			end
		elseif seen or f > 20 then break end
	end
	if not done and fn then pcall(fn) end
	return seen, n
end
N.PED_BONE = { "0x41A551CEC0BD72F7", "h,i32->i32" }
N.BONE_BY_NAME = { "0x3893EDB145357016", "h,u32->i32" }
N.ATTACH = { "0x54F86920946442C7", "h,h,i32,v3,v3,b,b,b,b,i32->" }
local HAND = { ent = nil :: any, bone = -1, grab = false :: any, mode = "carry",
	fits = {
		carry = { x = -0.10, y = 0.0, z = 0.35, rx = -75, ry = -15, rz = 30 },
		look = { x = 0.12, y = 0.02, z = -0.05, rx = -90, ry = -60, rz = 30 },
		c_carry = { x = -0.04, y = 0.14, z = 0.0, rx = -90, ry = 0, rz = 0 },
		c_look = { x = 0.0, y = -0.02, z = 0.01, rx = -90, ry = 0, rz = 15 },
	} :: any, fit = nil :: any }
HAND.fit = HAND.fits.carry
local function hand_bone(ped): number
	local tries = {
		{ "GET_PED_BONE_INDEX 28422 (PH_R_Hand)", function() return nat(N.PED_BONE, ped, 28422) end },
		{ "GET_PED_BONE_INDEX 57005 (SKEL_R_Hand)", function() return nat(N.PED_BONE, ped, 57005) end },
		{ "BY_NAME PH_R_Hand", function() return nat(N.BONE_BY_NAME, ped, vise.joaat("PH_R_Hand")) end },
		{ "BY_NAME SKEL_R_Hand", function() return nat(N.BONE_BY_NAME, ped, vise.joaat("SKEL_R_Hand")) end },
	}
	local pick = -1
	for _, t in ipairs(tries) do
		local ok, b = pcall(t[2])
		log_(string.format("hand drill: %s -> %s", t[1], tostring(ok and b or "error")))
		if pick < 1 and ok and type(b) == "number" and b > 0 then pick = b end
	end
	return pick
end
local function hand_attach(ped): ()
	if not HAND.ent or HAND.bone < 1 then return end
	local f = HAND.fit
	nat(N.ATTACH, HAND.ent, ped, HAND.bone, f.x, f.y, f.z, f.rx, f.ry, f.rz, false, false, false, true, 2)
end
local function hand_use(mode: string, ped): ()
	if HAND.thing then mode = "c_" .. mode end
	HAND.mode = mode
	HAND.fit = HAND.fits[mode]
	hand_attach(ped)
end
local function hand_remove(): ()
	local h = HAND.ent
	HAND.ent = nil
	SLOW.kill(h)
end
local COUNTER = { ent = nil :: any, kit = false, retry = 0.0, base = nil :: any,
	fit = { fwd = 0.57, side = -0.04, up = -0.13, yaw = 75, pitch = -270, roll = 0 } }
local PICK_SPOT: any = { x = -1220.5557, y = 84.1378, z = 1.0563, h = 3.3055 }
local function pickup_snap(ped): ()
	if not PICK_SPOT then return end
	nat(N.SET_COORDS, ped, PICK_SPOT.x, PICK_SPOT.y, PICK_SPOT.z, false, false, false, 0.0)
	nat(N.SET_ENTITY_HEADING, ped, PICK_SPOT.h)
end
local function counter_remove(): ()
	local h = COUNTER.ent
	COUNTER.ent = nil
	COUNTER.kit = false
	SLOW.kill(h)
end
COUNTER.fits = { drill = COUNTER.fit, charge = { fwd = 0.57, side = -0.04, yaw = 0, pitch = -90, roll = 0 } :: any }
COUNTER.use = function(thing: string): ()
	if (COUNTER.thing or "drill") == thing then return end
	counter_remove()
	COUNTER.thing, COUNTER.key, COUNTER.fails = thing, thing == "charge" and "0xB2B62A11DCDF59C3" or nil, 0
	HAND.thing = thing == "charge"
	local f = COUNTER.fits[thing]
	if not f.up then
		local function dims(key: string): (number, number)
			local a, b = buffer.create(32), buffer.create(32)
			pcall(vise.native.call, "0x2FAB58182347222A", "u64,buf,buf->", key, a, b)
			return buffer.readf32(a, 4), buffer.readf32(b, 4)
		end
		local d0 = dims(DRILL_PROP_KEY)
		local _, c1 = dims(COUNTER.key)
		f.up = COUNTER.fits.drill.up + d0 + c1
		log_(string.format("counter: the charge lies at up %.3f (drill low %.3f, charge foot %.3f)", f.up, d0, c1))
	end
	COUNTER.fit = f
end
local function counter_pose(ped): ()
	local h = COUNTER.ent
	if not h then return end
	local x, y, z = nat(N.GET_ENTITY_COORDS, ped, true)
	local hd = nat(N.GET_ENTITY_HEADING, ped) or 0.0
	if type(x) ~= "number" then return end
	if COUNTER.base == nil then COUNTER.base = PICK_SPOT or { x = x, y = y, z = z, h = hd } end
	local b = COUNTER.base
	local f = COUNTER.fit
	local fx, fy = -math.sin(b.h), math.cos(b.h)
	local rx, ry = math.cos(b.h), math.sin(b.h)
	nat(N.SET_COORDS, h, b.x + fx * f.fwd + rx * f.side, b.y + fy * f.fwd + ry * f.side, b.z + f.up, false, false, false, 0.0)
	nat(N.SET_ROT, h, math.rad(f.pitch), math.rad(f.roll), b.h + math.rad(f.yaw), 2, false)
end
local function drills_sweep(x: number, y: number, z: number, r: number): number
	local n = 0
	for _ = 1, 10 do
		local h = nat(N.CLOSEST_OBJ, x, y, z, r, (COUNTER.key or DRILL_PROP_KEY), "0x0000000000000000", false)
			or nat(N.CLOSEST_OBJ, x, y, z, r, (COUNTER.key or DRILL_PROP_KEY), "0x0000000000000000", true)
		if not SLOW.kill(h) then break end
		n += 1
		vise.wait(0)
	end
	if n > 0 then log_(string.format("pickup: removed %d leftover drill(s)", n)) end
	return n
end
local T_ENTER = "ambient@scenarios@carry@pickup@hammer@counter@male_a@average@stand_enter"
local T_BASE = "ambient@scenarios@carry@pickup@hammer@counter@male_a@average@base"
local T_EXIT = "ambient@scenarios@carry@pickup@hammer@counter@male_a@average@stand_exit_withprop"
local TOOL = { side = "enter_back_rf", grab_at = 0.40, lift_fit = "look", cut = false }
COUNTER.spawn = function(ped): boolean
	local p = PICK_SPOT
	if not p then return false end
	drills_sweep(p.x, p.y, p.z + 0.5, 4.0)
	nat(N.REQ_MODEL, (COUNTER.key or DRILL_PROP_KEY), false)
	for _ = 1, 120 do
		if nat(N.MODEL_LOADED, (COUNTER.key or DRILL_PROP_KEY)) == true then break end
		vise.wait(0)
	end
	local old = SLOW.closest_old(p.x, p.y, p.z + 1.0, 1.5, (COUNTER.key or DRILL_PROP_KEY))
	local r = nat(N.CREATE_OBJECT, (COUNTER.key or DRILL_PROP_KEY), p.x, p.y, p.z + 1.0, false)
	if r ~= 1 then
		COUNTER.fails = (COUNTER.fails or 0) + 1
		if COUNTER.fails == 1 or COUNTER.fails % 20 == 0 then
			log_(string.format("pickup: VISE refused the counter drill spawn (%s), try %d", tostring(r), COUNTER.fails))
		end
		return false
	end
	for _ = 1, 180 do
		vise.wait(0)
		local h = SLOW.fresh_closest(p.x, p.y, p.z + 1.0, 1.5, (COUNTER.key or DRILL_PROP_KEY), old)
		if h then
			COUNTER.ent = h
			COUNTER.kit = true
			COUNTER.base = p
			nat(N.SET_COLLISION, h, false, false, false)
			nat(N.FREEZE, h, true)
			counter_pose(ped)
			log_("pickup: the " .. (COUNTER.thing or "drill") .. " is on Yasmani's counter")
			return true
		end
	end
	log_("pickup: counter drill not found after the spawn")
	return false
end
COUNTER.pickup = function(ped): boolean
	if not COUNTER.ent then return false end
	pickup_snap(ped)
	HAND.bone = hand_bone(ped)
	local function grab()
		local h = COUNTER.ent
		COUNTER.ent = nil
		COUNTER.kit = false
		if h then
			nat(N.FREEZE, h, false)
			HAND.ent = h
			hand_use(TOOL.lift_fit, ped)
		end
	end
	do
		local dicts = { T_ENTER, T_BASE, T_EXIT, D_HD2 }
		for _, d in ipairs(dicts) do nat(N.REQ_ANIM_DICT, j32(d)) end
		for _ = 1, 240 do
			local all = true
			for _, d in ipairs(dicts) do
				if nat(N.ANIM_DICT_LOADED, j32(d)) ~= true then all = false end
			end
			if all then break end
			vise.wait(0)
		end
	end
	yas_say(HAND.thing and "Easy with that. Don't drop it." or "There it is. Careful, it's heavier than it looks.")
	local steps = TOOL.grab_at < 0
		and { { T_ENTER, TOOL.side }, { T_BASE, "base", 0.95, grab }, { T_EXIT, "exit_front" } }
		or { { T_ENTER, TOOL.side }, { T_BASE, "base" }, { T_EXIT, "exit_front", TOOL.grab_at, grab, TOOL.cut } }
	for _, st in ipairs(steps) do
		local ok, frames = anim_once(ped, st[1], st[2], st[3], st[4], st[5])
		log_(string.format("pickup: %s played=%s, ~%d frames", st[2], tostring(ok), frames))
	end
	if not HAND.ent then grab() end
	hand_use("look", ped)
	local function rev()
		if HAND.thing then return end
		local px, py, pz = nat(N.GET_ENTITY_COORDS, ped, true)
		if type(px) == "number" and type(vise.audio) == "table" then
			SLOW.ear()
			pcall(vise.audio.play_at, YAS.drill_wav("drill_start"), px, py, pz + 1.0, { near = 2, far = 20, volume = CFG.drill_sound_volume })
		end
	end
	for _, st in ipairs({ { D_HD2, "base" }, { D_HD2, "flip_to_back", 0.3, rev }, { D_HD2, "flipped_base" }, { D_HD2, "flip_to_front" } }) do
		local ok, frames = anim_once(ped, st[1], st[2], st[3], st[4])
		log_(string.format("pickup: look %s played=%s, ~%d frames", st[2], tostring(ok), frames))
		if not ok then break end
	end
	hand_use("look", ped)
	anim_once(ped, D_HD2, "putaway", 0.5, function() hand_remove() end)
	hand_remove()
	return true
end

local MAP = { grab = false, page = "main", on = false, sel = 1, fire = nil :: string?, status = {} :: { string }, bank = "" }
SLOW.MINE = {} :: any
SLOW.HID = {} :: any
pcall(function()
	for _, h in vise.hot.take() or {} do SLOW.MINE[string.gsub(h, "%x%x", function(b) return string.char(tonumber(b, 16) :: number) end)] = true end
	vise.hot.keep(function()
		local t = {}
		for e in SLOW.MINE do
			if vise.native.handle_valid(e) then t[#t + 1] = string.gsub(e, ".", function(c) return string.format("%02X", string.byte(c)) end) end
		end
		return t
	end)
end)
function SLOW.kill(e: any, person: boolean?): boolean
	if not e or not SLOW.MINE[e] then return false end
	SLOW.MINE[e] = nil
	if not (vise.native.handle_valid(e) and nat(N.ENTITY_EXISTS, e) == true) then return false end
	if nat(N.IS_ATTACHED, e) == true then nat(N.DETACH, e, false, false) end
	if person then pcall(vise.native.call, "PED::DELETE_PED", "buf->", buffer.fromstring(e)) else nat(N.DELETE_OBJECT, buffer.fromstring(e)) end
	return true
end
function SLOW.seen_near(ped, x: number, y: number, z: number, r: number): any
	local t = {}
	for _, o in SLOW.scan_near(ped, x, y, z, r, true) do t[o.e] = true end
	return t
end
function SLOW.fresh_closest(x: number, y: number, z: number, r: number, key: string, old: any): any
	for _, script in { true, false } do
		local h = nat(N.CLOSEST_OBJ, x, y, z, r, key, "0x0000000000000000", script)
		if h and vise.native.handle_valid(h) and not old[h] then
			SLOW.MINE[h] = true
			return h
		end
	end
	return nil
end
function SLOW.closest_old(x: number, y: number, z: number, r: number, key: string): any
	local t = {}
	for _, script in { true, false } do
		local h = nat(N.CLOSEST_OBJ, x, y, z, r, key, "0x0000000000000000", script)
		if h then t[h] = true end
	end
	return t
end
function SLOW.scan_near(ped, x: number, y: number, z: number, r: number, all: boolean?): { any }
	local pm = tostring(nat(N.GET_ENTITY_MODEL, ped))
	local list, seen = {}, {}
	for typ = 0, 4 do
		local set = nat(N.ITEMSET_NEW, true)
		if set ~= nil then
			nat(N.NEAR_POINT, x, y, z, r, set, typ)
			local sz = tonumber(nat(N.ITEMSET_SIZE, set)) or 0
			for i = 0, math.min(sz, 400) - 1 do
				local item = nat(N.ITEMSET_AT, i, set)
				local e = item ~= nil and nat(N.ITEM_ENTITY, item) or nil
				if e ~= nil and vise.native.handle_valid(e) then
					local m = tostring(nat(N.GET_ENTITY_MODEL, e))
					local ex, ey, ez = nat(N.GET_ENTITY_COORDS, e, true)
					ex, ey, ez = tonumber(ex) or 0, tonumber(ey) or 0, tonumber(ez) or 0
					local key = string.format("%s %.3f %.3f %.3f", m, ex, ey, ez)
					if m ~= pm and (all or not seen[key]) then
						seen[key] = true
						list[#list + 1] = { e = e, m = m, x = ex, y = ey, z = ez,
							d = math.sqrt((ex - x) ^ 2 + (ey - y) ^ 2 + (ez - z) ^ 2) }
					end
				end
			end
			nat(N.ITEMSET_FREE, set)
		end
	end
	table.sort(list, function(a, b) return a.d < b.d end)
	return list
end
SLOW.SG_ITEM = { BDC9610CA967B2BB = "7465B636", ["96CBFC2474941578"] = "26A61AB8", CD618C56171950A2 = "59D07DB0" }
SLOW.sg_no, SLOW.sg_wait = setmetatable({}, { __mode = "k" }) :: any, setmetatable({}, { __mode = "k" }) :: any
function SLOW.stack_save(): ()
	local out, part, size = {}, {}, 0
	for _, g in SLOW.sg or {} do
		if not SLOW.sg_no[g] then
			SLOW.sg_id = (SLOW.sg_id or 0) + 1
			SLOW.sg_no[g] = SLOW.sg_id
		end
		local t = {}
		for _, o in g do t[#t + 1] = o.hex end
		part[#part + 1] = string.format("%X=%s:%s", SLOW.sg_no[g], g[1].item, table.concat(t, ","))
		if #part >= 20 then out[#out + 1] = table.concat(part, ";") part = {} end
	end
	out[#out + 1] = table.concat(part, ";")
	local ev = (vise :: any).events
	if not ev then return end
	for k, w in out do pcall(ev.emit, "bhm_heist_stacks", { s = k == 1 and "1" or nil, g = w, e = k == #out and "1" or nil }) end
end
require("bhm_heist")({ ACQ = ACQ, ANIM_BLEND = ANIM_BLEND, CFG = CFG, KIT = KIT, LOGN = LOGN, MAP = MAP, N = N, RELEASE = RELEASE, S = S, SLOW = SLOW, STATUS = STATUS, TR = TR, UI = UI, UI_KEEP = UI_KEEP, VAULTS = VAULTS, WP = WP, YAS = YAS, anim_once = anim_once, anim_params = anim_params, dist = dist, j32 = j32, log_ = log_, nat = nat, nearest_vault = nearest_vault, notice = notice, pad_axis = pad_axis, pad_down = pad_down, pad_just = pad_just, pad_on = pad_on, player = player, save_kit = save_kit, save_state = function(...) return save_state(...) end, toast = toast, world_prompt = world_prompt, wp_drop = wp_drop, yas_say = yas_say })
pcall(function() vise.events.on("bhm_heist_here", function(d: any)
	SLOW.NAT.here = type(d) == "table" and d or {}
	LOGN.n = 0
	log_(string.format("plugin bhm-heist: map card %s, bigger bag %s", tostring(SLOW.NAT.here.map), tostring(SLOW.NAT.here.bag)) .. ", closed message " .. tostring(SLOW.NAT.here.tip) .. ", whole stacks " .. tostring(SLOW.NAT.here.stack))
end) end)
function SLOW.nat_place(step: number): ()
	local T = SLOW.NAT
	if not T.list then
		T.list = {}
		local rank = {}
		for i, w in { "low", "med", "medium", "high" } do
			rank[vise.joaat("bankvault" .. w)], rank[vise.joaat("bank" .. w)] = i * 10, i
		end
		local best = -1
		for _, loc in T.banks do
			local b = buffer.create(1024)
			if SLOW.gar_call("0x6C86541175C8A400", "i32,i32,buf->b", loc, 0, b) == true then
				local vault = SLOW.gar_call("0xD4D69ABE605E6C2A", "i32,u32->u32", loc, 0xE23067E6) or 0
				local size = SLOW.gar_call("0xD4D69ABE605E6C2A", "i32,u32->u32", loc, 0x383A8519) or 0
				local has = SLOW.gar_call("0x583F7E82D7AEF40D", "i32,u32->i32", loc, 0xC24C3F65) or 0
				local state = SLOW.gar_call("0x9F423A432B425A7F", "u32->i32", loc) or 0
				local e = { loc = loc, vault = vault, n = (rank[vault] or 0) + (rank[size] or 0) }
				T.list[#T.list + 1] = e
				if e.n > best then best, T.pick = e.n, #T.list end
				LOGN.n = 0
				log_(string.format("map card: bank %d = 0x%08X, words 0x%08X, vault 0x%08X, size 0x%08X, has %d, state %X, rank %d", #T.list, loc, buffer.readu32(b, 12), vault, size, has, state, e.n))
			end
		end
		local ok, keep = pcall(vise.storage.get, "big_card")
		for i, e in T.list do if ok and keep == e.loc then T.pick = i end end
	end
	if step ~= 0 and #T.list > 0 then
		T.pick = ((T.pick or 1) - 1 + step) % #T.list + 1
		pcall(vise.storage.set, "big_card", T.list[T.pick].loc)
	end
	local e = T.list[T.pick or 0]
	LOGN.n = 0
	if e then SLOW.nat_worth(e.loc) end
	LOGN.n = 0
	log_(e and string.format("map card: takes the rows of bank %d of %d, place 0x%08X", T.pick, #T.list, e.loc) or "map card: the game gave no bank to borrow from")
end
function SLOW.nat_worth(loc: number): ()
	local T = SLOW.NAT
	T.worth = nil
	local id = SLOW.gar_call("0x583F7E82D7AEF40D", "i32,u32->i32", loc, 0x7A4BEC4F) or 0
	if id < 0 then id += 4294967296 end
	local size = SLOW.gar_call("0xD4D69ABE605E6C2A", "i32,u32->u32", loc, 0x383A8519) or 0
	local vault = SLOW.gar_call("0xD4D69ABE605E6C2A", "i32,u32->u32", loc, 0xE23067E6) or 0
	local b = buffer.create(1024)
	if id == 0 or SLOW.gar_call("0xCE1480EC0FB9D9B8", "u32,u32,u32,b,buf->b", id, size, vault, true, b) ~= true then log_("map card: the game gave no take value") return end
	local out, ints, floats = {}, {}, {}
	for i = 0, 63 do
		local n, f = buffer.readu32(b, i * 4), buffer.readf32(b, i * 4)
		if n ~= 0 then out[#out + 1] = string.format("%d:%08X", i, n) end
		if n >= 1000 and n <= 100000000 then ints[#ints + 1] = { i, n } end
		if f == f and f >= 1000 and f <= 100000000 then floats[#floats + 1] = { i, f } end
	end
	log_("map card: take value answer " .. table.concat(out, " "))
	local list, float = #floats >= 2 and floats or ints, #floats >= 2
	for k = 1, #list - 1 do
		local lo, hi = list[k], list[k + 1]
		if lo[2] < hi[2] and hi[2] < lo[2] * 10 then
			local cents = lo[2] >= 1000000 and 100 or 1
			local function put(v: number): number
				local w = buffer.create(4)
				if float then buffer.writef32(w, 0, v * cents) else buffer.writeu32(w, 0, v * cents) end
				return buffer.readu32(w, 0)
			end
			T.worth = { id = id, lo_at = lo[1] + 1, hi_at = hi[1] + 1, put = put, float = float, cents = cents }
			log_(string.format("map card: take value %d - %d in cells %d and %d%s", lo[2], hi[2], lo[1], hi[1], float and " (float)" or ""))
			return
		end
	end
	log_("map card: the two numbers of the take value were not found")
end
pcall(function() vise.events.on("bhm_heist_bag", function()
	local T = SLOW.NAT
	if T.rep == 3 and T.last then T.inbag = T.last T.t = 0.0 else T.fresh = true end
end) end)
function SLOW.nat_got(money: number): ()
	local T = SLOW.NAT
	T.got = (T.got or 0) + money
	if T.fresh then T.fresh, T.inbag = nil, 0 end
	T.inbag, T.last = (T.inbag or 0) + money, money
	T.t, T.rep = 0.0, 3
	LOGN.n = 0
	log_(string.format("bigger bag: $%d of $%d in this bag, $%d in all", T.inbag, CFG.big_bag_max, T.got))
end
function SLOW.bag_group(): number
	local T = SLOW.NAT
	if not T.group then
		local ok, g = pcall(vise.storage.get, "bag_group")
		T.group = ok and tonumber(g) or 0
	end
	return T.group
end
function SLOW.nat_banks(): ()
	local T = SLOW.NAT
	T.of = T.of or {}
	local parts = {}
	for _, v in VAULTS do
		if not v.money or #v.money == 0 then continue end
		local k = SLOW.cash_key(v)
		local e = T.of[k] or { loc = v.place, id = 0 }
		T.of[k] = e
		if not e.loc then continue end
		if e.id == 0 then e.id = (SLOW.gar_call("0x583F7E82D7AEF40D", "i32,u32->i32", e.loc, 0x7A4BEC4F) or 0) % 4294967296 end
		local robbed, sum = SLOW.cash_resting(v), 0
		for _, m in v.money do sum += m.n * 5 * (m.v or 4000) end
		parts[#parts + 1] = string.format("%X:%X:%d:%X", e.loc, e.id, robbed and 1 or 0, sum * (T.worth and T.worth.cents or 1))
	end
	local vt = 0
	for _, e in T.list or {} do if vt == 0 and e.vault ~= 0 then vt = e.vault end end
	pcall(vise.events.emit, "bhm_heist_places", { p = table.concat(parts, ";"), vt = string.format("%X", vt), fl = T.worth and T.worth.float and "1" or "0" })
end
function SLOW.nat_say(blip: number, bag: boolean): ()
	local T = SLOW.NAT
	local e = T.list and T.list[T.pick or 0]
	local function h(n: number): string return string.format("%X", n) end
	local w = T.worth
	local sum = 0
	for _, s in w and SLOW.vm_spots() or {} do sum += math.max(0, SLOW.vm_need(s)) * 4000 end
	if w and sum ~= T.sum then
		T.sum = sum
		log_(string.format("map card: $%d on the tables", sum))
	end
	pcall(vise.events.emit, "bhm_heist", { stoff = "E00", ston = SLOW.REST.closed and "800" or "0", worth = h(w and w.id or 0), loat = h(w and w.lo_at or 0), hiat = h(w and w.hi_at or 0), lo = h(w and w.put(sum) or 0), hi = h(w and w.put(sum) or 0), blip = h(e and blip or 0), place = h(e and e.loc or 0), name = h(SLOW.MARK.name), desc = h(T.worded and T.desc or 0x39A0AD05),
		lit = h(T.lit), bag = bag and "1" or "0", group = h(SLOW.bag_group()), here = SLOW.CLOSED_TIP.near and blip ~= 0 and "1" or "0", hello = not T.here and "1" or nil, row = not T.here and (CFG.badge_row == "game" and "1" or "0") or nil })
end
SLOW.REST = { words = "Sinfrontera National Bank is closed after a robbery. Come back in a few days." } :: any
function SLOW.game_minute(): number?
	local function g(h: string): number? return tonumber(SLOW.gar_call(h, "->i32") or 0) end
	local y, m, d = g("0x73B5B7451EC9235D") or 0, (g("0x86154E53D2BB1703") or 0) + 1, g("0x3ABB7F5A20D02869") or 0
	if y < 1900 then return nil end
	if m <= 2 then y -= 1 m += 12 end
	local days = 365 * y + y // 4 - y // 100 + y // 400 + (153 * (m - 3) + 2) // 5 + d
	return days * 1440 + (g("0x3D4E6E6637D30DF7") or 0) * 60 + (g("0x47DC2440B1E9DDCE") or 0)
end
function SLOW.rest_save(): ()
	local took = {}
	for spot, piles in SLOW.vm_took do for pile in piles do took[#took + 1] = { s = spot, p = pile } end end
	pcall(vise.storage.set, "big_robbed", SLOW.REST.at and { at = SLOW.REST.at, took = took } or {})
end
function SLOW.rest_end(why: string): ()
	local V = SLOW.REST
	V.at, V.closed = nil, false
	SLOW.NAT.got, SLOW.NAT.base = 0, nil
	SLOW.vm_done, SLOW.vm_took, SLOW.vm_chk, SLOW.vm_lost_n = {}, {}, {}, {}
	SLOW.rest_save()
	SLOW.rest_sign(false)
	LOGN.n = 0
	log_("closed bank: open again, " .. why)
	local ped = player()
	if ped and SLOW.sg then
		for _, s in SLOW.vm_spots() do if SLOW.vm_base[s.id] then SLOW.vm_wipe(ped, s) end end
		SLOW.stack_save()
	end
end
function SLOW.rest_sign(on: boolean): ()
	local V, id = SLOW.REST, SLOW.MARK.id
	if not id or V.sign_on == (on and id or nil) then return end
	if not V.sign then
		local ok, h = pcall(vise.storage.get, "clock_name")
		V.sign = ok and tonumber(h) or SLOW.MODS[1]
	end
	SLOW.gar_call(on and "0x40E921D099D2C9B5" or "0xC2873E904FA62842", "i32,u32->b", id, V.sign)
	V.sign_on = on and id or nil
end
SLOW.MODS = {} :: any
for _, w in { "clock", "unavailable", "decay", "locked", "complete" } do SLOW.MODS[#SLOW.MODS + 1] = vise.joaat("blip_modifier_" .. w) end
function SLOW.big_away(): ()
	local V, ped = SLOW.REST, player()
	if not ped then return end
	local okd, dead = pcall(vise.native.call, "ENTITY::IS_ENTITY_DEAD", "h->b", ped)
	if okd and dead == true then V.away = nil log_("big bank: no getaway, she died") return end
	if (tonumber(nat(N.GET_WANTED, ped)) or 0) > 0 or nat(N.WITNESSES, ped) == true then return end
	V.away = nil
	if not V.clean then ACQ.tell("Getaway", "But the cameras recorded you", true, "Big bank: getaway - but the cameras recorded you.") return end
	SLOW.clean_crimes(ped, "nobody after you")
	SLOW.clean_left = 15
	if not SLOW.reward(CFG.pro_points_big, "Clean getaway") then
		ACQ.tell("Clean getaway", "The cameras have nothing on you", false, "Big bank: clean getaway - the cameras have nothing on you.")
	end
end
function SLOW.rest_tick(x: number, y: number, z: number, near: boolean): ()
	local V = SLOW.REST
	local now = SLOW.game_minute()
	if not now then return end
	if V.at == nil and not V.read then
		V.read = true
		local ok, d = pcall(vise.storage.get, "big_robbed")
		if ok and type(d) == "table" and type(d.at) == "number" then
			V.at = d.at
			for _, e in type(d.took) == "table" and d.took or {} do
				SLOW.vm_took[e.s] = SLOW.vm_took[e.s] or {}
				SLOW.vm_took[e.s][e.p] = true
			end
		end
	end
	if not V.at and next(SLOW.vm_took) ~= nil and not near then
		V.at = now
		SLOW.rest_save()
		LOGN.n = 0
		log_("closed bank: robbed, she is away, closed for " .. CFG.big_closed_days .. " days")
		V.away, V.clean = true, V.wiped == true or SLOW.cards.wiped == true
	end
	if V.at and now < V.at then SLOW.rest_end("an older save is loaded") end
	if V.at and now - V.at >= CFG.big_closed_days * 1440 and not near then SLOW.rest_end("the days are over") end
	if near then V.wiped = nil end
	if V.away then SLOW.big_away() end
	V.closed = V.at ~= nil
	SLOW.rest_sign(V.closed)
	if V.closed then
		local d = math.sqrt((x + 940) ^ 2 + (y + 1249) ^ 2)
		if d < 9.0 and not V.told then
			V.told = true
			local ok, id = pcall(function() return (vise :: any).gameui.notice("tip", "", TR.t(V.words), nil, 7) end)
			if not (ok and type(id) == "number") then toast(V.words) end
		elseif d > 25.0 then V.told = false end
	end
end
function SLOW.bag_report(when: string): ()
	local ped = player()
	local set = ped and nat(N.ITEMSET_NEW, false)
	if not set then return end
	nat(N.CARRIED_ALL, ped, set)
	local n, out = tonumber(nat(N.ITEMSET_SIZE, set)) or 0, {}
	for i = 0, math.min(n, 12) - 1 do
		local item = nat(N.ITEMSET_AT, i, set)
		local e = item ~= nil and nat(N.ITEM_ENTITY, item) or nil
		if e == nil or not vise.native.handle_valid(e) then out[#out + 1] = "[?]" continue end
		local inv = nat(N.INV_OF_OBJ, e)
		if type(inv) ~= "number" or inv == -1 then out[#out + 1] = "[" .. tostring(nat(N.GET_ENTITY_MODEL, e)) .. ", no inventory]" continue end
		local filt, cnt = buffer.create(64), buffer.create(8)
		for k = 0, 8 do buffer.writei32(filt, k * 4, -1) end
		buffer.writei32(filt, 0x34, -1)
		local slot, by, pieces = nat(N.INV_LIST, inv, filt, cnt), {}, 0
		if type(slot) == "number" and slot >= 0 then
			for k = 0, math.min(buffer.readi32(cnt, 0), 60) - 1 do
				local rec = buffer.create(128)
				if nat(N.INV_LIST_AT, slot, k, rec) == true then
					local id = string.format("%08X", buffer.readu32(rec, 0x10))
					by[id] = (by[id] or 0) + buffer.readi32(rec, 0x30)
					local guid, kid = buffer.create(64), buffer.create(256)
					buffer.copy(guid, 0, rec, 0, 56)
					for c = 0, 99 do
						if nat(N.INV_CHILD, inv, guid, c, kid) ~= true then break end
						pieces += 1
					end
				end
			end
			nat(N.INV_LIST_FREE, slot)
		end
		local t = {}
		for id, q in by do t[#t + 1] = id .. " x" .. q end
		out[#out + 1] = string.format("[%s: %s, %d pieces in it]", tostring(nat(N.GET_ENTITY_MODEL, e)), #t > 0 and table.concat(t, ", ") or "empty", pieces)
	end
	nat(N.ITEMSET_FREE, set)
	LOGN.n = 0
	log_(string.format("bags %s: %d thing(s) carried %s", when, n, table.concat(out, " ")))
	local okr, room = pcall(vise.native.call, "0x356EA71DCEC88712", "->i32")
	local alive = 0
	for _, L in SLOW.NPC.live do if L.e then alive += 1 end end
	log_(string.format("bags: free places for people %s, ours there %d", okr and tostring(room) or "?", alive))
	pcall(vise.events.emit, "bhm_heist", { look = "1" })
end
function SLOW.nat_tick(dt: number, x: number, y: number, z: number): ()
	local T = SLOW.NAT
	T.t -= dt
	if T.t > 0 then return end
	T.t = 1.0
	if not T.list then SLOW.nat_place(0) end
	T.bt = (T.bt or 0) - 1
	if T.bt <= 0 then
		T.bt = 5
		SLOW.nat_banks()
	end
	local near = (x + 960) ^ 2 + (y + 1240) ^ 2 < (CFG.leave_radius * 2) ^ 2
	T.got = T.got or 0
	SLOW.rest_tick(x, y, z, near)
	if near and not T.base and (x + 960) ^ 2 + (y + 1240) ^ 2 < 900 then T.base = true pcall(SLOW.bag_report, "before the first stack") end
	if T.rep then
		T.rep -= 1
		if T.rep <= 0 then T.rep = nil pcall(SLOW.bag_report, "after $" .. T.got) end
	end
	SLOW.nat_say(SLOW.MARK.id or 0, CFG.big_bag and (x + 960) ^ 2 + (y + 1240) ^ 2 < 10000 and (T.inbag or 0) < CFG.big_bag_max - 20000)
end
SLOW.gar = { on = false, t = 0 } :: any
function SLOW.gar_size(m: string): (number, number, number)
	local a, b = buffer.create(32), buffer.create(32)
	pcall(vise.native.call, "0x2FAB58182347222A", "u64,buf,buf->", m, a, b)
	return buffer.readf32(b, 0) - buffer.readf32(a, 0), buffer.readf32(b, 4) - buffer.readf32(a, 4), buffer.readf32(b, 8) - buffer.readf32(a, 8)
end
function SLOW.gar_find(ped, m: any): any
	local best, seen = nil, {}
	LOGN.n = 0
	for _, up in { 0.0, 0.6 } do
		for deg = 0, 350, 10 do
			local r = math.rad(deg)
			local e, hp = SLOW.ray(ped, m.x, m.y, m.z + up, m.x - math.sin(r) * 9, m.y + math.cos(r) * 9, m.z + up)
			if e and hp and not seen[e] then
				seen[e] = true
				local model = SLOW.model_of(e)
				local w, d, h = SLOW.gar_size(model)
				local id = nat(N.DOOR_FROM_ENTITY, e)
				local has = type(id) == "string" and id ~= "0x0000000000000000" and id ~= "0"
				local wide, thin = math.max(w, d), math.min(w, d)
				LOGN.n = 0
				log_(string.format("garage: %s at %d deg, %.1f m, size %.2f x %.2f x %.2f, door id %s", model, deg,
					dist(m.x, m.y, m.z, hp.x, hp.y, hp.z), w, d, h, tostring(id)))
				if wide > 2.4 and wide < 12 and thin < 1.0 and h > 1.8 and h < 7 then
					local score = wide + (has and 100 or 0)
					if not best or score > best.score then best = { e = e, id = has and id or nil, h = h, score = score, model = model } end
				end
			end
		end
		vise.wait(0)
	end
	return best
end
SLOW.GAR_MODEL = "0xB2EFDA3CC04CCBD2"
SLOW.GAR_BLAST = 4.5
function SLOW.gar_restore(m: any): ()
	local G = SLOW.gar
	if m then
		for _, hard in { true, false } do SLOW.gar_call("0x8909DEC5C0C7567A", "v3,f32,u64,b->", m.x, m.y, m.z, 12.0, SLOW.GAR_MODEL, hard) end
	end
	if G.door and G.door.id then nat(N.DOOR_SET_RATIO, G.door.id, 0.0, true, 2) end
end
function SLOW.gar_free(): ()
	local D = SLOW.gar.door
	if not D or not D.id then return end
	nat(N.DOOR_LOCK_STATE, D.id, 0)
	nat(N.DOOR_FLAGS, D.id, true, 0x380001, 0, 0)
end
function SLOW.gar_open(why: string): ()
	local G = SLOW.gar
	if not G.door or not G.door.id then return end
	SLOW.gar_free()
	G.opening = 300
	LOGN.n = 0
	log_("garage: opened by " .. why)
end
function SLOW.gar_tick(ped, x: number, y: number, z: number): ()
	if SLOW.REST.closed then return end
	local G = SLOW.gar
	G.t -= 1
	if G.t <= 0 then
		G.t = 120
		G.mark = nil
		local ok, marks = SLOW.heist_data("heist_marks")
		if ok and type(marks) == "table" then for _, m in marks do if type(m) == "table" and m.kind == "garage_btn" then G.mark = m end end end
		G.near = G.mark ~= nil and dist(x, y, z, G.mark.x, G.mark.y, G.mark.z) < 60.0
		if G.near then
			if not G.restored then
				G.restored = true
				SLOW.gar_restore(G.mark)
			end
			if not G.door then
				local okp, D = SLOW.heist_data("garage_prop")
				if okp and type(D) == "table" and type(D.x) == "number" and type(D.id) == "string" then
					G.door = D
				elseif dist(x, y, z, G.mark.x, G.mark.y, G.mark.z) < 25.0 then
					local f = SLOW.gar_find(ped, G.mark)
					if f and f.id then
						local fx, fy, fz = nat(N.GET_ENTITY_COORDS, f.e, true)
						if type(fx) == "number" then
							G.door = { id = f.id, model = f.model, size_h = f.h, x = fx, y = fy, z = fz }
							pcall(vise.storage.set, "garage_prop", G.door)
						end
					end
				end
				if G.door then
					LOGN.n = 0
					log_(string.format("garage: door %s at %.1f, %.1f, %.1f - unblocked, the game's own button works", G.door.id, G.door.x, G.door.y, G.door.z))
				end
			end
			SLOW.gar_free()
		end
	end
	if not G.near or not G.door then return end
	if G.opening then
		G.opening -= 1
		if G.opening % 30 == 10 then nat(N.DOOR_SET_RATIO, G.door.id, 1.0, false, 2) end
		if G.opening <= 0 then
			G.opening = nil
			LOGN.n = 0
			log_("garage: ratio now " .. tostring(nat(N.DOOR_GET_RATIO, G.door.id)))
		end
		return
	end
	for _, tag in { 1, 58 } do
		if SLOW.gar_call("0x27D3446F29D227B9", "i32,v3,f32->b", tag, G.door.x, G.door.y, G.mark.z + 0.5, SLOW.GAR_BLAST) == true then
			local r = tonumber(nat(N.DOOR_GET_RATIO, G.door.id)) or 0
			if r < 0.5 then SLOW.gar_open(tag == 1 and "a sticky bomb" or "a breaching charge") end
			return
		end
	end
end

local SCAN_ACC = 0.0
local GUARD = { on = false, t = 0.0, n = 0, hold = false, max = 5 }
N.SET_MAX_WANTED = { "0x11DC91E6D75B42D3", "i32->" }
N.GET_MAX_WANTED = { "0x1D4867B52FB3052E", "->i32" }

local function in_bank_interior(vi: number, v, x: number, y: number, z: number): boolean
	if v.area and #v.area >= 3 then
		return in_area(v.area, x, y, z) or dist(x, y, z, v.door.x, v.door.y, v.door.z) <= 4.0
	end
	INB.n = INB.n + 1
	if INB.vi == vi and INB.n % 30 ~= 0 then return INB.inside end
	INB.vi = vi
	local di = INB.door_int[vi]
	if di == nil then
		di = nat(N.INTERIOR_AT, v.door.x, v.door.y, v.door.z)
		di = type(di) == "number" and di or 0
		INB.door_int[vi] = di
	end
	if di ~= 0 then
		local pi = nat(N.INTERIOR_AT, x, y, z)
		INB.inside = pi == di
	else
		INB.inside = dist(x, y, z, v.door.x, v.door.y, v.door.z) <= 20.0
	end
	return INB.inside
end

save_state = function(): ()
	local a, f = {}, {}
	for i, on in pairs(S.alarm_off) do if on then a[#a + 1] = i end end
	for i, on in pairs(S.footage_off) do if on then f[#f + 1] = i end end
	pcall(vise.storage.set, "state", { alarm_off = a, footage_off = f })
end
local function load_state(): ()
	local ok, st = pcall(vise.storage.get, "state")
	if ok and type(st) == "table" then
		for _, i in ipairs(st.alarm_off or {}) do S.alarm_off[i] = true end
		for _, i in ipairs(st.footage_off or {}) do S.footage_off[i] = true end
	end
end
local STORY = { done = false, t = 10.0, after = nil :: any, before = nil :: any, clear = 0, said = false }
STORY.BRIDGE = { [0xC0247E09] = true, [0x3F7D2082] = true, [0x3515AEE3] = true, [0x92B06BCD] = true, [0x1EC7958D] = true }
function STORY.cap(): number?
	local bank = nat(N.ADD_CASH, 0x545AA73A, 0)
	local ok, room = pcall(vise.native.call, "VISE::_BANK_ROOM", "->i64")
	bank, room = tonumber(bank), ok and tonumber(room) or nil
	if not bank or not room or bank < 0 or room < 0 then return nil end
	return bank + room
end
function STORY.past(dt: number): boolean return STORY.done or STORY.check(dt) end
function STORY.check(dt: number): boolean
	if STORY.auto then return true end
	STORY.t += dt
	if STORY.t < 10.0 then return false end
	STORY.t = 0.0
	local st = (vise :: any).story
	local function give_up(why: string): boolean
		if not STORY.said then
			STORY.said = true
			log_("story check off (" .. why .. "): Yasmani gets in touch on the timer")
		end
		STORY.auto = true
		return true
	end
	if type(st) ~= "table" or type(st.list_missions) ~= "function" or type(st.flow_active_count) ~= "function" then
		return give_up("this VISE has no story reading")
	end
	if not STORY.after then
		local ok, list = pcall(st.list_missions)
		if not ok or type(list) ~= "table" then return give_up("no mission list") end
		local after, before, n = {}, {}, 0
		for _, e in ipairs(list) do
			if type(e) == "table" and type(e.node) == "number" and type(e.chapter) == "number" then
				if e.chapter >= 5 and e.category == "Story" or e.title == "Sunset" or e.title == "Starting From Zero" then
					after[e.node] = true
					n += 1
				elseif e.category == "Story" then
					before[e.node] = e.title or true
				elseif STORY.BRIDGE[e.node] then
					before[e.node] = e.title or true
				end
			end
		end
		if n == 0 then return give_up("VCIA Takedown's later missions not found") end
		STORY.after, STORY.before = after, before
	end
	local okc, count = pcall(st.flow_active_count)
	if not okc or type(count) ~= "number" then return false end
	local open_before, main, bridge = false, false, false
	local _, saves = pcall(vise.native.call, "VISE::_STORY_SAVE_WRITE_COUNT", "->u64")
	local key, L = count .. ":" .. tostring(saves), STORY.last
	STORY.looks = (STORY.looks or 0) + 1
	if L and L[1] == key and STORY.looks < 12 then
		open_before, main, bridge = L[2], L[3], L[4]
	else
		STORY.looks = 0
		for i = 0, count - 1 do
			local okn, h = pcall(st.flow_active_node, i)
			if okn and STORY.after[h] then
				STORY.auto = true
				log_(string.format("story: past VCIA Takedown (active node 0x%08X) - Yasmani gets in touch in %d s", h,
					math.floor(CFG.yasmani_text_after)))
				return true
			end
			if okn and STORY.before[h] then
				if STORY.BRIDGE[h] then bridge = true else main = true end
				open_before = true
				STORY.blocker = h
			end
		end
		STORY.last = { key, open_before, main, bridge }
	end
	local okm, in_mission = pcall(st.is_mission_active)
	STORY.lone = bridge and not main and (STORY.lone or 0) + 1 or 0
	if STORY.lone >= 60 then open_before = false end
	if open_before or (okm and in_mission == true) then
		STORY.clear = 0
		STORY.waits = (STORY.waits or 0) + 1
		if STORY.waits == 30 and open_before then
			local t = STORY.before[STORY.blocker]
			log_(string.format("story: still before VCIA Takedown - open main mission 0x%08X (%s). Already past it? "
				.. "VISE menu > Bank Heist Mod > skip the mission check", STORY.blocker or 0, type(t) == "string" and t or "no title"))
		end
		return false
	end
	local cap = STORY.cap()
	if cap and cap <= 500000 then
		if not STORY.told then
			STORY.told = true
			log_(string.format("story: no main mission open, but BuckMe holds %d at most, that is before chapter 4 - no text yet", cap))
		end
		STORY.clear = 0
		return false
	end
	STORY.clear = (STORY.clear or 0) + 1
	if STORY.clear >= (cap and 6 or 12) then
		STORY.auto = true
		log_(string.format("story: no mission up to VCIA Takedown open (%d active nodes) - Yasmani gets in touch in %d s",
			count, math.floor(CFG.yasmani_text_after)))
		return true
	end
	return false
end

SLOW.BIG = { t = 0.0 } :: any
function SLOW.big_open(ped, x: number, y: number, dt: number): boolean
	local B = SLOW.BIG
	if not B.sure then
		if B.ok == nil then
			local ok, v = pcall(vise.storage.get, "story_past")
			B.ok = ok and v == true
		end
		local was = B.ok
		if not STORY.auto and (KIT.texted or KIT.drill or not CFG.kit_after_story or STORY.done) then STORY.check(dt) end
		if STORY.auto then B.ok, B.sure = true, true
		elseif STORY.last and STORY.last[3] then B.ok = false end
		if B.ok ~= was then pcall(vise.storage.set, "story_past", B.ok) end
	end
	local open = B.ok == true or STORY.done == true
	if open ~= B.open then
		LOGN.n = 0
		log_("big heist: " .. (B.ok and "open, VCIA Takedown is done" or open and "open, the mission check is off" or "waits for VCIA Takedown"))
		if B.open then
			pcall(SLOW.heist_pack, ped, true)
			pcall(SLOW.mark_drop)
		end
		B.open = open
	end
	CFG.big_locked = not open
	if not open then
		local d = math.sqrt((x + 940) ^ 2 + (y + 1249) ^ 2)
		if d > 60.0 then B.told = nil
		elseif d < 25.0 and not B.told and STORY.last and STORY.last[3] then
			B.told = true
			local ok, id = pcall(function() return (vise :: any).gameui.notice("tip", "", TR.t("The Sinfrontera heist opens after the story mission VCIA Takedown."), nil, 7) end)
			if not (ok and type(id) == "number") then toast("The Sinfrontera heist opens after the story mission VCIA Takedown.") end
		end
	end
	return open
end

SLOW.shut = {} :: any
function SLOW.shut_save(): ()
	local out = {}
	for vi, d in SLOW.shut do out[#out + 1] = { vi = vi, id = d.id, locked = d.locked } end
	pcall(vise.storage.set, "doors_open", out)
end
function CFG.shut_note(v: any, id: string, locked: boolean): ()
	local vi = v and table.find(VAULTS, v)
	if not vi then return end
	local old = SLOW.shut[vi]
	SLOW.shut[vi] = { id = id, locked = locked or (old ~= nil and old.locked), n = 0 }
	SLOW.shut_save()
end
do
	local ok, d = pcall(vise.storage.get, "doors_open")
	if ok and type(d) == "table" then
		for _, o in d do
			if type(o) == "table" and type(o.vi) == "number" and type(o.id) == "string" then SLOW.shut[o.vi] = { id = o.id, locked = o.locked == true, n = 0 } end
		end
	end
end
function SLOW.shut_far(x: number, y: number, z: number): ()
	for i = #OPENED, 1, -1 do
		local r: any = OPENED[i]
		local d = r.vault and r.vault.door
		if d and dist(x, y, z, d.x, d.y, d.z) > CFG.leave_radius then
			if r.door_id then
				nat(N.DOOR_SET_RATIO, r.door_id, 0.0, false, 2)
			elseif vise.native.handle_valid(r.ent) and nat(N.ENTITY_EXISTS, r.ent) == true then
				nat(N.FREEZE, r.ent, false)
				nat(N.SET_COLLISION, r.ent, true, true, true)
				nat(N.SET_VISIBLE, r.ent, true)
			end
			table.remove(OPENED, i)
			log_("vault door: you left the bank, it closes again")
		end
	end
end
function SLOW.shut_near(vi: number, near: number): ()
	local d = SLOW.shut[vi]
	if not d or S.robbed[vi] or S.pending_open == vi or S.mode ~= "idle" then return end
	for _, r in OPENED do if (r :: any).door_id == d.id then return end end
	local r = nat(N.DOOR_GET_RATIO, d.id)
	if type(r) == "number" and math.abs(r) > 0.02 and d.n < 80 then
		if d.n % 4 == 0 then nat(N.DOOR_SET_RATIO, d.id, 0.0, false, 2) end
		d.n += 1
		return
	end
	if near > 12.0 then return end
	if d.locked then nat(N.DOOR_FLAGS, d.id, true, 1, 1, 0) end
	log_(string.format("vault %d door: closed again, ratio %s, locked %s", vi, tostring(r), tostring(nat(N.DOOR_IS_LOCKED, d.id))))
	SLOW.shut[vi] = nil
	SLOW.dopen[vi] = nil
	SLOW.shut_save()
end

SLOW.dopen = {}
function SLOW.door_open(ped, vi: number, v, dt: number): boolean
	local c = SLOW.dopen[vi]
	if not c then c = { t = 0.0, open = false }; SLOW.dopen[vi] = c end
	c.t -= dt
	if c.t > 0 then return c.open end
	c.t = 1.0
	DOOR_RAY_FLAGS = -1
	local ent = find_door(ped, v.door)
	DOOR_RAY_FLAGS = nil
	local id = ent and nat(N.DOOR_FROM_ENTITY, ent)
	if type(id) ~= "string" or id == "0x0000000000000000" or id == "0" then c.open = false return false end
	local r = nat(N.DOOR_GET_RATIO, id)
	local open = type(r) == "number" and math.abs(r) > 0.2
	if open ~= c.open then log_(string.format("vault %d door: open ratio %.2f (%s)", vi, r, open and "already open" or "closed")) end
	c.open = open
	return open
end
SLOW.N_INCIDENT = { "0xC6083B9EAAA46238", "h,i32,b->i32" }
SLOW.N_INCIDENT_OK = { "0x2BEDDB95C60D4E45", "i32,b->b" }
SLOW.N_DELETE_INCIDENT = { "0x9551F511A302F0F2", "i32->" }
SLOW.N_CANCEL_REPORTS = { "0x898F4E904B06F050", "->" }
SLOW.N_END_RESPONSE = { "0x9016459C981FF906", "h->" }
SLOW.N_CRIME_AREA = { "0xDF2317713B018019", "h,i32->b" }
SLOW.N_DISCARD_CRIMES = { "0x26C0FED09E467C98", "h->" }
SLOW.N_CLEAR_RECORD = { "0xDE5E897C76041647", "h,b->" }
function SLOW.absolve_tick(ped): ()
	local w = nat(N.GET_WANTED, ped)
	if type(w) == "number" and w > 0 then return end
	if nat(N.WITNESSES, ped) == true then return end
	SLOW.absolve_wait = false
	SLOW.clean_crimes(ped, "nobody after you")
	SLOW.clean_left = 15
	SLOW.reward(CFG.pro_points, "Clean getaway")
end
function SLOW.clean_again(ped, dt: number): ()
	SLOW.clean_t = (SLOW.clean_t or 0) + dt
	if SLOW.clean_t < 2.0 then return end
	SLOW.clean_t = 0.0
	SLOW.clean_left -= 1
	local w = nat(N.GET_WANTED, ped)
	if type(w) == "number" and w > 0 then SLOW.clean_left = 0 return end
	SLOW.LOGQ = true
	SLOW.clean_crimes(ped, "late check")
	SLOW.LOGQ = nil
end
function SLOW.clean_crimes(ped, why: string): ()
	nat(N.ABSOLVE, ped, 0, false)
	local function areas(): string
		local t = {}
		for ft = 0, 3 do t[#t + 1] = tostring(nat(SLOW.N_CRIME_AREA, ped, ft)) end
		return table.concat(t, "/")
	end
	local before = areas()
	nat(SLOW.N_DISCARD_CRIMES, ped)
	nat(SLOW.N_CLEAR_RECORD, ped, true)
	nat(SLOW.N_CANCEL_REPORTS)
	nat(SLOW.N_END_RESPONSE, ped)
	local gone = {}
	for kind = 0, 3 do
		for _, inactive in { false, true } do
			local id = nat(SLOW.N_INCIDENT, ped, kind, inactive)
			if type(id) == "number" and id > 0 and nat(SLOW.N_INCIDENT_OK, id, inactive) == true then
				nat(SLOW.N_DELETE_INCIDENT, id)
				gone[#gone + 1] = string.format("%d", id)
			end
		end
	end
	if #gone > 0 then log_("getaway: police call-out(s) removed: " .. table.concat(gone, ", ")) end
	if not SLOW.LOGQ or #gone > 0 then
		log_("getaway: witnesses and crimes cleared (" .. why .. "); in a crime area " .. before .. " -> " .. areas())
	end
end

local FREED_ON_LOAD = false
local shop_line: string? = nil

local FAR = { on = false, t = 1.0, r = 75.0 }
local EMPTY_LINES = {}
local function quiet_here(x: number, y: number, z: number): boolean
	if SLOW.REST.away or next(SLOW.NPC.live) ~= nil then return false end
	if S.mode ~= "idle" or S.pending_open or HACK.on or HACK.done > 0 or MAP.on or CFG.dev_keys then return false end
	if next(SLOW.TRY) ~= nil then return false end
	if GUARD.on or GUARD.hold or #OPENED > 0 or ACQ.t > 0 or ACQ.m.t > 0 or S.toast_t > 0 or (S.obj_t or 0) > 0 then return false end
	if next(S.robbed) ~= nil or next(S.alarm_off) ~= nil or next(S.footage_off) ~= nil then return false end
	if YAS.list ~= nil or YAS.pick or COUNTER.ent ~= nil or HAND.ent ~= nil then return false end
	if SLOW.typing or #SLOW.FILL.made > 0 then return false end
	if SLOW.absolve_wait or (SLOW.clean_left or 0) > 0 then return false end
	if nearest_vault(x, y, z, FAR.r) then return false end
	if SHOP and dist(x, y, z, SHOP.x, SHOP.y, SHOP.z) <= FAR.r then return false end
	if PICK_SPOT and dist(x, y, z, PICK_SPOT.x, PICK_SPOT.y, PICK_SPOT.z) <= FAR.r then return false end
	return true
end

SLOW.FILL = { q = {} :: { any }, spots = {} :: { any }, made = {} :: { any }, asked = false,
	wall = "0xAC811E2FB2108556", boxes = { "0xE4A78CEC641A1112", "0xA46BCC5B8CC063F4" },
	cash = "0xCD618C56171950A2", gems = "0x69C287D1C3AEC28E",
	loot = {
		"0xC7C9683ED955DFAE", "0x30310B5AE0CB1AA4", "0xC5A418B61A19EE87", "0xD9D20D66C1F566C0", "0xD3D3CFCA17D54A6D", "0x7C2A6834E8126EBC",
		"0xCFC2061A2F863A6C", "0x04AEB13B59C6E82E", "0x5BB1AE42914D08D8", "0x431D7D57B87B378B", "0x2575665343C693A1", "0x027F7D402D6E72C6",
		"0x511584C421A8E33D", "0xABBC0CD7075A8806", "0x1C98EAD6BDF2E1C0", "0x157AF4612453B94D", "0xE80FA4F45C021B76", "0x5470C83CD5D34AB5",
		"0xEFFFD54F1D2716A5", "0x87404901322AE615", "0xB8F7F201163058E3", "0x02F0A54EDC3001D2", "0xA696888355E27D7A", "0x835467D409DEC45F",
		"0xA52EB6EE3D6D2989", "0x4AC0C875D0CA22B7", "0x6AEB78E1D02E5460", "0x7B6FEE9FCA26241B", "0x8670CFF00E6A21A2", "0x12607DC663ABA62B",
		"0x553E0B96439B7133", "0xA58F01EEDEA115E1", "0x36B249628227C613", "0xC8EBED70ABE6C7A3", "0x6E0051F4509277B7", "0x96CBFC2474941578",
		"0xBDC9610CA967B2BB", "0xCD618C56171950A2", "0xBD2A16E130122F21", "0x12ED3C80EFE31982", "0xDFBAD4AE3DE8D159", "0xC245A457A083B27E",
		"0xD272163847A7E566", "0x700A7B9C80F38305", "0x016D1AEB8A3E48D9", "0xE9B93D92C153ECB5", "0x3599C138B724163D", "0xC02B1330023C3C80",
		"0x33812FEADA58AB2F", "0xCBB396010E97BBD7", "0x53F5C08B01E85891", "0x9DD354F039C69EC7", "0xDDDCF9C971EFC8D6", "0x43D7F2A355812703",
		"0x99B4D5245434442A", "0x984F3DE9F93EE2CD", "0x4622341466E1FC28", "0x6CE1C77FC589BB0A", "0xAB291F1A62BEA86E", "0xB70B0947AD626E7B",
		"0xFD9524DB2F9E8205", "0x4BE895B7477AA36D", "0xDB571EC1D236377B", "0x6617D8869E9FB710", "0x69C287D1C3AEC28E", "0xEDE127ABF12E9D32",
		"0x829A6A27DD16B256", "0xEAC5CEF31D1D305D", "0x61BB9BF638014684", "0xC6A6113C2A8959A1", "0xAC5D0B28C1F6FA64", "0x45075705CC9B5130",
		"0x74EFFD6EDC188807", "0xE469D8051CD462C4", "0xF1F19320D4AE81EE", "0xB1DD460FE6E62BEF", "0xFA161DCB900A9258", "0xC8BBEB480E43AB44",
		"0x948126A18D535287", "0x6B8A49D58760F47B", "0x874395619D7154EA", "0x65D943A461954265", "0xCD54D8DFD62038EC", "0x5C326CD71A2E708D",
		"0xE6CF196F34C8891E", "0xE3827BCEDEDAF9E6", "0x62A5397F8EF19F47", "0xFEB687F05F668B2D", "0x3ACB277CF79A37B2", "0x39C1F616D04E11E6",
		"0xEC2CD56AA352595B", "0xC2AF22DA1DFBF013", "0xC25BCF927B3C3022", "0xE8F3AE49843C38A3", "0x2DA4072112343E0F", "0xAE5B79177A968498",
		"0x4C2D6B9B0289C890", "0x0B3602A3CBB4B3C7", "0xBFBE1F3F93A833CE", "0xFF8B3E411C1167FA", "0xC96D64D0BC1F5C56", "0x213AA1F7B0845B0B",
		"0x4A543B4CBC6C0C83", "0x7D70BEC5A5387907", "0xDE13AF301EE7E397", "0x411529DFA70F0826", "0x2BB078243368D79B", "0x9BC373C8FACDF075",
		"0x1C2DD82D1452E9FB", "0x925FE2D690EE519F", "0xC14E0D0278ACCDA4", "0x95AF6A8E855DF338", "0x6035749AC4139137", "0x41054BB62A72C184",
		"0x7C5A02ED6570C399", "0x1E9400161524EE6D", "0x1C855826A2F5AFD2", "0xAC1E7338AB198C8E", "0xE26DFC73F93B57C0", "0x2404839A23947A30",
		"0x9BCBE90817360D1A", "0x236919E55A2F6956", "0x30F7B02D4308A168", "0x98D776DCAB6FE0ED", "0x9AFAF447BC1C96CE", "0xFBE7A0A7D75D8BCB",
		"0xFBC74DA20F40423A", "0x6BE6672496CB1ADA", "0xEDF226BDECAD13E9", "0x9DC39A3EE8BFF591", "0x7028CDB93BB82548", "0xEE2D64A931532A79",
		"0xAC0D7BEF9C9804C7", "0x3262AF799F4256B0", "0x780D34CA17DD268C", "0xCED5A017FA6A2C9F", "0x9BDEAD2FDBB494AB", "0x52D38534A0CBDA9D",
		"0x87158C198ED5847D", "0xB8332A1FE58BBBE5", "0xF638699B0D21B98E", "0x767D8C9098EBA3AE", "0x0B27F31D60A35201", "0x8BC412577E254F4D",
		"0x3CD0FB9012983D63", "0x573170C776ED1B37", "0x2695DBAD08642C13", "0xCD9EBF3EB5AFC126", "0x3599B79B4F0E2AB1", "0xF1245EA5F5417FCB",
		"0xABAA2C79CB0F5EDC", "0xABAA27E4E327F32C", "0x74755A92DD1AF8E8", "0xA518D6DC1179B9BE", "0xBB5ED1E0C1B81E14", "0x9299CB3BAF0623E0",
		"0x10971A2D91887CE8", "0xECB750FA16E48A15", "0xCA3D1140C610471F", "0x80939A7D642026F0", "0xCF401F1574C4DCCC", "0xEA25E4FF5818FB02",
		"0x6015259DC161C3B1", "0x381ABB59DEFECB36", "0xDEBC49E32D51FEA7", "0x81D1446432C248DA", "0x15139100C3264604", "0xA9D07EFF4C8C2BD3",
		"0xFBD6767189E79FD7", "0xCC49653CA89E7856", "0x0C8BD86BA2414B35", "0x6ECA459002E6AB17", "0xB133DD68681E47E6", "0x00F9A4E7D615EFAB",
		"0x52A8146D048E377F", "0x3678CF35C3A425B8", "0x6C00709E9E7EA450", "0xE0E79A942FE47901", "0xEB20CCF9E20A45E8", "0x487BEFFAF4956610",
		"0x02EE69B8D83DC9AD", "0xEAE8E3A3756BD62E", "0x416271DB8B6E1F37", "0x5ED0DE1F61F75D51", "0xA6F23023D0252F8E", "0xAF67CE8A6A4FDB04",
		"0xC1E86424F1CECDCB", "0xB3378AB85DE9E166", "0xB2C19A7049F9C5AB", "0x50FFEDFD1E072396", "0xF13972907929244D", "0xF40688934D08F508",
		"0x8F60140FF705A341", "0xFAC30A996732A3F1", "0xC278E526D92A4F0C", "0xEAC83181A182AAAE", "0x469760037144CCB4", "0x482B36F9313E2381",
		"0x32A76E4D3DC29C0E", "0xBB57A5ECE4B7BDC1", "0xA72C773CC75195F6", "0xEC04EA63BEC22302", "0x47F147C481712832", "0x44E32B2C09F77DEE",
		"0x9A4384230EBB2B11", "0x3AF8F7FDB4624662", "0xB5830C0B19B19B15", "0x31A39E901CF8A1E0", "0x3D4E6BAB298C4404", "0x6400BAAC1F0E6FCC",
		"0xDF1B1A0786278C9C", "0xE8FDDEEB91AE4AF3", "0x6141F469A30D7A68", "0xD39A6963F2650FB5", "0xE21E936483AAA52E", "0x7475CF12A70F63A0",
		"0xBD1A9B240250278D", "0x550AFCF066DFCD33", "0xB99790C7B0BD7BE9", "0x7795F744C7EA9EAB", "0x1B5C3BB49E81530B", "0x5C9FFF05286B9054",
		"0x5028F5B83E364D18", "0x6B58CA7138F6819A", "0x7A14F2F38548AEB7", "0x6B9EF4A0594238CC", "0x4D59533840BD4C6D", "0x6F30E2D2D291506E",
		"0xCD86B441BF06884A", "0x7DAF62A15C4762F4", "0x89BFA0CC9F8FEE26", "0xE021D46233012D51", "0x19B6868FF30B2A5C", "0x38D594D67231B5E3",
		"0xBE5DF6901672317A", "0x892FA7F8E9AF9CA9", "0xBEE66D3D1E04FBD2", "0x2ED3EE33ED341BB8", "0x0A72316A154ED3DC", "0x0BFF230EA48D183A",
		"0x75E5091F00937DAB", "0x9B3B085FA81A1E2C", "0xEF0E41BF77FF0880", "0xF39C66B122D440B1", "0x0F9AD4AE26839A80", "0x88D08EC933D1A04C",
		"0x43B79C4FE23EC459", "0xA3C3545CDECDAA3C", "0x01562FD6ACE829C9", "0xE2DE160ED8CD10C7", "0xA1D4316986F67948", "0x3C9505901757566A",
		"0x3CE38E8B9614E598", "0x5F99F9E7ED86C391", "0xDC7CE92A3A44B3DE", "0x2035B2DB76704308", "0xD7A291FA6F10405B", "0x9D2F2608BEE30465",
		"0x4F90BA394C93F049", "0x1BA065CABD498193", "0xD2CC05B1FD0C4990", "0xDB074155EC59BB12", "0x084A601BAD8B21BA", "0x684E9E02C2D3DADF",
		"0x65DD0D4A9217254B", "0xFAD3AA4D58CAA593", "0x66F7326C4DA64C21", "0x1CF5FF086CF6A253", "0x27D177B62588F5C5", "0xF3A314AE974B8C75",
	 } }
function SLOW.fill_clear(): ()
	for _, o in ipairs(SLOW.FILL.made) do
		SLOW.kill(o.ent)
	end
	SLOW.FILL.q, SLOW.FILL.spots, SLOW.FILL.made = {}, {}, {}
end
function SLOW.fill_near(o: any): any
	local ped = player()
	for _, c in ped and SLOW.scan_near(ped, o.x, o.y, o.z, 0.8, true) or {} do
		if string.lower(c.m) == string.lower(o.key) and not o.old[c.e] and not SLOW.MINE[c.e] then
			SLOW.MINE[c.e] = true
			return c.e
		end
	end
	return nil
end
function SLOW.fill_shot(p: any): ()
	local F = SLOW.FILL
	if #F.q < 20 then F.q[#F.q + 1] = { x = p.x, y = p.y, z = p.z, t = 1.0, tries = 0 } end
	if not F.asked then
		F.asked = true
		nat(N.REQ_MODEL, F.cash, false)
		nat(N.REQ_MODEL, F.gems, false)
	end
end
function SLOW.fill_ray(ped, q: any, x: number, y: number, z: number): (string?, any, any)
	local dx, dy, dz = q.x - x, q.y - y, q.z - (z + 0.5)
	local k = 1 + 0.4 / math.max(0.3, math.sqrt(dx * dx + dy * dy + dz * dz))
	local probe = nat(N.LOS_PROBE, x, y, z + 0.5, x + dx * k, y + dy * k, z + 0.5 + dz * k, -1, ped, 4)
	if type(probe) ~= "number" or probe == 0 then return nil, nil, nil end
	local hit, hpos, hnorm, hent = buffer.create(64), buffer.create(64), buffer.create(64), buffer.create(16)
	nat(N.SHAPE_RESULT, probe, hit, hpos, hnorm, hent, false)
	local e = buffer.tostring(hent)
	if buffer.readi32(hit, 0) == 0 or not vise.native.handle_valid(e) then return nil, nil, nil end
	local m = nat(N.GET_ENTITY_MODEL, e)
	return type(m) == "string" and "0x" .. string.upper(string.sub(m, 3)) or nil,
		{ x = buffer.readf32(hpos, 0), y = buffer.readf32(hpos, 4), z = buffer.readf32(hpos, 8) }, e
end
function SLOW.fill_open(ped, q: any, x: number, y: number, z: number): boolean
	local F = SLOW.FILL
	if not q.at then
		local m, at, e = SLOW.fill_ray(ped, q, x, y, z)
		for _, k in ipairs(F.loot) do
			if k == m then log_("locker: already full, seen " .. k) return true end
		end
		local box = m == F.boxes[1] or m == F.boxes[2]
		if not at or (m ~= F.wall and not box) then
			q.tries += 1
			q.t = 0.5
			if q.tries >= 8 then log_("locker: view blocked by " .. tostring(m)) return true end
			return false
		end
		for _, s in ipairs(F.spots) do
			if dist(s.x, s.y, s.z, q.x, q.y, q.z) < 0.2 then return true end
		end
		F.spots[#F.spots + 1] = q
		local deep = dist(q.x, q.y, q.z, at.x, at.y, at.z)
		q.at = { x = q.x, y = q.y, z = q.z }
		q.hole = m == F.wall and deep > 0.08 and deep < 0.8 and { x = at.x, y = at.y, z = at.z } or nil
		log_(string.format("locker %d: ray hits %s, %.2f m behind the shot", #F.spots, box and "its door" or "the wall", deep))
	end
	local at = q.at
	local where = string.format("shot (%.2f, %.2f, %.2f)", q.x, q.y, q.z)
	local from = q.k or 1
	for i = from, math.min(#F.loot, from + 44) do
		local k = F.loot[i]
		if nat(N.OBJ_EXISTS, at.x, at.y, at.z, 0.25, k, false) == true then
			log_("locker: already full, " .. k .. ", " .. where)
			return true
		end
	end
	q.k = from + 45
	if q.k <= #F.loot then return false end
	if q.roll == nil then q.roll, q.gems = math.random() < CFG.locker_fill, math.random() < CFG.locker_gems end
	if #F.made >= CFG.locker_max then log_("locker: enough loot for this vault") return true end
	if not q.roll then log_("locker: stays empty, " .. where) return true end
	local gems = q.gems
	local key = gems and F.gems or F.cash
	if nat(N.MODEL_LOADED, key) ~= true then log_("locker: model not loaded yet") q.t = 0.5 q.tries += 1 return q.tries >= 8 end
	local dx, dy = x - at.x, y - at.y
	local d = math.max(0.1, math.sqrt(dx * dx + dy * dy))
	local o = { x = at.x + dx / d * 0.15, y = at.y + dy / d * 0.15, z = at.z + 0.05, key = key, t = 0.3, n = 0 } :: any
	if q.hole then o.x, o.y, o.z = (at.x + q.hole.x) / 2, (at.y + q.hole.y) / 2, at.z end
	o.old = SLOW.seen_near(ped, o.x, o.y, o.z, 1.5)
	local ok = nat(N.CREATE_OBJECT, key, o.x, o.y, o.z, false) == 1
	log_("locker: " .. (gems and "gems" or "cash") .. " created=" .. tostring(ok) .. ", " .. where)
	if ok then F.made[#F.made + 1] = o end
	return true
end
function SLOW.fill_tick(ped, x: number, y: number, z: number, dt: number): ()
	local F = SLOW.FILL
	for i = #F.q, 1, -1 do
		local q = F.q[i]
		q.t -= dt
		if q.t <= 0 and SLOW.fill_open(ped, q, x, y, z) then table.remove(F.q, i) end
	end
	for _, o in ipairs(F.made) do
		if not o.done then
			o.t -= dt
			if o.t <= 0 then
				o.t = 1.0
				if not o.ent then
					o.ent = SLOW.fill_near(o)
					o.n += 1
					if not o.ent and o.n >= 5 then o.done = true log_("locker: object not found") end
				elseif not vise.native.handle_valid(o.ent) or nat(N.ENTITY_EXISTS, o.ent) ~= true then
					o.ent, o.done = nil, true
					log_("locker: object taken")
				elseif not o.told then
					o.told = true
					local ex, ey, ez = nat(N.GET_ENTITY_COORDS, o.ent, true)
					if type(ex) == "number" then log_(string.format("locker: object asked (%.2f, %.2f, %.2f), rests at (%.2f, %.2f, %.2f)", o.x, o.y, o.z, ex, ey, ez)) end
				end
			end
		end
	end
end

SLOW.close = {} :: { [number]: any }
SLOW.site_of = {} :: { [number]: number }
SLOW.BANK_SITE, SLOW.SITE_ROBBED = 0x3A15DB98, 3
function SLOW.site_info(id: number)
	local b = buffer.create(1024)
	if nat(N.SITE_INFO, id, b) ~= true then return nil, nil end
	return buffer.readu32(b, 32), buffer.readu32(b, 36), buffer.readf32(b, 8), buffer.readf32(b, 12)
end
function SLOW.neighbour(vi: number, sx: number, sy: number): boolean
	local d = VAULTS[vi].door
	local mine = (d.x - sx) ^ 2 + (d.y - sy) ^ 2
	for i = 1, #VAULTS do
		local o = VAULTS[i].door
		local gap = (o.x - sx) ^ 2 + (o.y - sy) ^ 2
		if i ~= vi and gap < mine and gap < 10000 then return true end
	end
	return false
end
function SLOW.site_remember(vi: number): ()
	local d = VAULTS[vi] and VAULTS[vi].door
	if not d then return end
	local id = nat(N.NEAREST_SITE, d.x, d.y, d.z, 100.0, false, false)
	if type(id) == "number" and id > 0 and id < 4294967295 then
		SLOW.site_of[vi] = id
		local kind, state = SLOW.site_info(id)
		log_(string.format("robbery site of vault %d: %d, kind 0x%08X, state %s", vi, id, tonumber(kind) or 0, tostring(state)))
	end
end
function SLOW.close_bank(vi: number): ()
	if not CFG.close_robbed_bank then return end
	local d = VAULTS[vi] and VAULTS[vi].door
	if d and (d.x + 960) ^ 2 + (d.y + 1240) ^ 2 < 3600 then return end
	if not SLOW.site_of[vi] then SLOW.site_remember(vi) end
	local id = SLOW.site_of[vi]
	if id then SLOW.close[vi] = { id = id, n = 0 } else log_("close bank " .. vi .. ": no robbery site found") end
end
function SLOW.close_tick(dt: number): ()
	SLOW.close_t = (SLOW.close_t or 0) - dt
	if SLOW.close_t > 0 then return end
	SLOW.close_t = 1.0
	for vi, c in pairs(SLOW.close) do
		c.n += 1
		local kind, before, sx, sy = SLOW.site_info(c.id)
		if kind then
			SLOW.close[vi] = nil
			SLOW.site_of[vi] = nil
			if SLOW.neighbour(vi, sx, sy) then
				log_("close bank " .. vi .. ": site " .. c.id .. " belongs to the bank next door, left open")
			elseif kind ~= SLOW.BANK_SITE then
				log_(string.format("close bank %d: site %d is not a bank (0x%08X)", vi, c.id, kind))
			elseif before == SLOW.SITE_ROBBED then
				log_("close bank " .. vi .. ": the game has it as robbed already")
			else
				nat(N.SITE_STATE, c.id, SLOW.SITE_ROBBED)
				local _, after = SLOW.site_info(c.id)
				log_("close bank " .. vi .. ": site " .. c.id .. " state " .. tostring(before) .. " -> " .. tostring(after))
			end
		elseif c.n >= 60 then
			SLOW.close[vi] = nil
			log_("close bank " .. vi .. ": site " .. c.id .. " did not answer, left as it is")
		end
	end
end

function SLOW.reward(points: number, title: string): boolean
	if points <= 0 then return false end
	local who = nat(N.PRO_WHO)
	if who ~= vise.joaat("jason") and who ~= vise.joaat("lucia") then return false end
	local old = nat(N.PRO_GET, who)
	if type(old) ~= "number" or old ~= old or old >= 10 then return false end
	if (tonumber(nat(N.PRO_BROKEN, who)) or 0) >= 3 then return false end
	nat(N.PRO_SET, who, math.min(10, old + points))
	local new = nat(N.PRO_GET, who)
	log_(string.format("criminal profile: %.1f -> %s", old, tostring(new)))
	if type(new) == "number" and new > old then
		local n = math.max(1, math.floor(new - old + 0.5))
		ACQ.tell(title, TR.f("Criminal profile +%d", n), false, string.format("%s: criminal profile +%d.", title, n))
		return true
	end
	return false
end

function SLOW.mission_pause(dt: number): boolean
	SLOW.mclock = (SLOW.mclock or 0) + dt
	SLOW.mission_t = (SLOW.mission_t or 0) - dt
	if SLOW.mission_t <= 0 then
		SLOW.mission_t = 0.5
		local st = (vise :: any).story
		if CFG.pause_in_missions and type(st) == "table" and type(st.is_mission_active) == "function" then
			local ok, on = pcall(st.is_mission_active)
			if ok and on == true then SLOW.mission_seen = SLOW.mclock end
		end
	end
	local busy = SLOW.mission_seen ~= nil and SLOW.mclock - SLOW.mission_seen < 3.0
	if SLOW.paused then
		if busy then return true end
		SLOW.paused = false
		log_("mission over: mod resumed")
		return false
	end
	if not busy or S.mode ~= "idle" or S.pending_open or next(S.robbed) ~= nil or HACK.on or SLOW.CODE.on or SLOW.MIR.on then return false end
	if SLOW.absolve_wait or (SLOW.clean_left or 0) > 0 then return false end
	SLOW.paused = true
	log_("mission active: mod paused")
	if CFG.heist_on and SLOW.HEIST.calm > 0 then
		local lucia = player()
		if lucia then pcall(SLOW.heist_pack, lucia, true) end
	end
	if GUARD.hold then
		GUARD.hold = false
		nat(N.SET_MAX_WANTED, GUARD.max)
	end
	if GUARD.on then
		GUARD.on = false
		pcall(vise.storage.set, "alarm_guard", 0)
	end
	for slot, P in WP do if P.id then wp_drop(slot) end end
	pcall(yas_shop_close)
	pcall(yas_tick, false, false, false)
	S.hud_lines, STATUS.lines, STATUS.badges = EMPTY_LINES, EMPTY_LINES, nil
	ACQ.t, ACQ.m.t, S.toast_t, S.obj_t = 0, 0, 0, 0
	UI_KEEP.t = math.max(UI_KEEP.t, 1.0)
	return true
end

SLOW.POSE = "ambient@scenarios@stand@counter@computer@female_a@average@base"
function SLOW.type_on(ped, pc: any): ()
	if not CFG.pc_typing or not pc or pc.auto or SLOW.typing then return end
	if type(pc.h) ~= "number" then return end
	local gun = nat(N.GET_SELECTED_WEAPON, ped)
	if type(gun) == "number" and gun ~= 0 and gun ~= 0xA2719263 then
		SLOW.type_gun = gun
		nat(N.SET_CURRENT_WEAPON, ped, 0xA2719263, true, 0, false, false, 0)
	end
	nat(N.SET_COORDS, ped, pc.x, pc.y, pc.z, false, false, false, 0.0)
	nat(N.SET_ENTITY_HEADING, ped, pc.h)
	nat(N.REQ_ANIM_DICT, j32(SLOW.POSE))
	SLOW.typing, SLOW.type_t, SLOW.posed = true, 3.0, false
end
function SLOW.type_tick(ped, dt: number): ()
	if SLOW.posed then return end
	SLOW.type_t -= dt
	local dh = j32(SLOW.POSE)
	if nat(N.ANIM_DICT_LOADED, dh) == true then
		SLOW.posed = true
		nat(N.PLAY_SCRIPTED_ANIM, ped, anim_params(dh, j32("base"), { name = "loop", dur = -1, flags = 1 }))
	elseif SLOW.type_t <= 0 then
		log_("typing at the PC: the pose did not load")
		SLOW.typing = nil
	end
end
function SLOW.type_off(ped): ()
	if not SLOW.typing then return end
	if SLOW.posed then nat(N.STOP_ANIM_TASK, ped, j32(SLOW.POSE), j32("base"), ANIM_BLEND) end
	nat(N.CLEAR_TASKS, ped, false, false)
	if SLOW.type_gun then nat(N.SET_CURRENT_WEAPON, ped, SLOW.type_gun, true, 0, false, false, 0) end
	SLOW.typing, SLOW.type_gun, SLOW.posed = nil, nil, false
end

function SLOW.save_loaded(): ()
	LOGN.n = 0
	log_("a save was loaded: the banks are back to the start")
	S.alarm_off, S.footage_off, S.robbed = {}, {}, {}
	save_state()
	if not CFG.heist_on or not SLOW.BIG.open then return end
	local C = SLOW.cards
	if SLOW.eye_dirty() or next(C.have) ~= nil or next(C.open) ~= nil or C.alarm_cut or C.wiped or (SLOW.NAT.got or 0) > 0 or SLOW.BANG.blown then
		SLOW.big_fresh("a save was loaded")
	end
end
function SLOW.load_tick(): ()
	local g = (vise :: any).gameui
	if type(g) ~= "table" or type(g.save_get) ~= "function" then return end
	local ok, gen = pcall(g.save_get, "Bank Heist Mod")
	if not ok or type(gen) ~= "number" or gen == SLOW.save_gen then return end
	local first = SLOW.save_gen == nil
	SLOW.save_gen = gen
	if not first then SLOW.save_loaded() end
end
function SLOW.mark_lost(ped): ()
	local M = SLOW.MARK
	if not M.id or SLOW.mark_there(M.id) then return end
	if type((nat(N.GET_ENTITY_COORDS, ped, true))) ~= "number" then return end
	M.id, M.t = nil, 0.0
	SLOW.save_loaded()
end
vise.on_tick(function(dt: number)
	SLOW.save_t = (SLOW.save_t or 0) - (dt or 0)
	if SLOW.save_t > 0 or not vise.native.available() then return end
	local ped = player()
	if not ped then return end
	SLOW.save_t = 0.5
	pcall(SLOW.load_tick)
	pcall(SLOW.mark_lost, ped)
end)
vise.on_tick(function(dt: number)
	if not CFG.heist_on or not SLOW.BIG.open or not vise.native.available() or SLOW.paused then return end
	local ped = player()
	if not ped then return end
	local x, y, z = nat(N.GET_ENTITY_COORDS, ped, true)
	if type(x) ~= "number" then return end
	if SLOW.NPC.react then pcall(SLOW.eye_fell, ped, x, y, z) end
	local okn, errn = pcall(SLOW.npc_tick, ped, x, y, z, dt or 0)
	if not okn and SLOW.npc_err ~= tostring(errn) then SLOW.npc_err = tostring(errn) LOGN.n = 0 log_("people: " .. tostring(errn)) end
end)
if UI then
	vise.on_tick(function(dt: number)
		UI_KEEP.t = math.max(0, UI_KEEP.t - (dt or 0))
		if SLOW.BANG and SLOW.BANG.t then SLOW.BANG.t -= dt or 0 end
		pcall(YAS.nav_tick)
		if FAR.on and UI_KEEP.t <= 0 then return end
		if not SLOW.game_on then
			local ok, n = pcall(vise.native.call, "MISC::GET_FRAME_COUNT", "->i32")
			if not ok or type(n) ~= "number" then return end
			SLOW.game_on = true
		end
		pcall(UI.tick, dt)
	end)
end

local function kit_text_tick(dt: number): ()
	if not CFG.kit_required then return end
	if CFG.heist_on and SLOW.BIG.open then SLOW.breach_wait(dt) end
	if not KIT.texted and not KIT.drill and (not CFG.kit_after_story or STORY.past(dt)) then
		KIT_T = KIT_T + dt
		if KIT_T >= CFG.yasmani_text_after then
			KIT.texted = true
			save_kit()
			if CFG.phone_text then phone_text() end
			SLOW.yas_text(CFG.yasmani_words)
		end
	end
end

SLOW.vols = { 1.0, 0.75, 0.5, 0.35, 0.25, 0.1, 0.0 }
SLOW.menu_t = 0.0
SLOW.SLOTS = {
	{ id = "drill", name = "Start drilling" },
	{ id = "ring_left", name = "Left ring" },
	{ id = "ring_right", name = "Right ring" },
	{ id = "stop", name = "Stop drilling" },
	{ id = "interact", name = "Interact (Yasmani, alarm, hold-drill)" },
}
SLOW.DEF = {} :: { [string]: string }
for _, sl in SLOW.SLOTS do
	SLOW.DEF["key_" .. sl.id], SLOW.DEF["pad_" .. sl.id] = CFG["key_" .. sl.id], CFG["pad_" .. sl.id]
end
SLOW.KEYS = { "SPACE", "SHIFT", "CTRL", "LALT", "TAB", "CAPSLOCK", "MOUSE3", "MOUSE4", "MOUSE5",
	"NUMPAD0", "NUMPAD1", "NUMPAD2", "NUMPAD3", "NUMPAD4", "NUMPAD5", "NUMPAD6", "NUMPAD7", "NUMPAD8", "NUMPAD9",
	"F1", "F2", "F3", "F4", "F5", "F6", "F7", "F8", "F9", "F10", "F11", "F12" } :: { string }
for c = string.byte("A"), string.byte("Z") do
	local ch = string.char(c)
	if not string.find("WASD", ch, 1, true) then table.insert(SLOW.KEYS, 1, ch) end
end
for d = 0, 9 do table.insert(SLOW.KEYS, tostring(d)) end
SLOW.PADS = { "A", "B", "X", "Y", "LB", "RB", "LT", "RT", "LS", "RS", "DPAD_UP", "DPAD_DOWN", "DPAD_LEFT", "DPAD_RIGHT" }
function SLOW.bind_extra(): ()
	if SLOW.ex_k == CFG.key_interact and SLOW.ex_p == CFG.pad_interact then return end
	SLOW.ex_k, SLOW.ex_p = CFG.key_interact, CFG.pad_interact
	pcall(UI.input.bind, "extra", { CFG.key_interact }, { CFG.pad_interact }, CFG.key_interact, CFG.pad_interact)
end
function SLOW.load_keys(keys: any): ()
	local OLD = { key_ring_left = "Q", key_ring_right = "E", key_stop = "X", key_drill = "F",
		pad_ring_left = "LT", pad_ring_right = "RT", pad_stop = "B", pad_drill = "Y" }
	for k, e in keys do
		if type(k) == "string" and SLOW.DEF[k] ~= nil then
			if type(e) == "table" and type(e.v) == "string" and e.v ~= "" and e.file == SLOW.DEF[k] then
				CFG[k] = e.v
			elseif type(e) == "string" and e ~= "" and e ~= OLD[k] and SLOW.DEF[k] == OLD[k] then
				CFG[k] = e
			end
		end
	end
end
SLOW.DEF_MUSIC = CFG.vault_music
SLOW.DEF_ALL = { drill_sound_volume = CFG.drill_sound_volume, drill_sound_realistic = CFG.drill_sound_realistic, mg_easy_mode = CFG.mg_easy_mode, minigame_alarm = CFG.minigame_alarm, minigame_cctv = CFG.minigame_cctv,
	jason_can_drill = CFG.jason_can_drill, big_heist = CFG.big_heist, big_bag = CFG.big_bag, vault_music = CFG.vault_music } :: any
function SLOW.reset_all(): ()
	for k, v in SLOW.DEF do CFG[k] = v end
	for k, v in SLOW.DEF_ALL do CFG[k] = v end
	STORY.done, STORY.auto, STORY.t, STORY.clear = false, nil, 10.0, 0
	SLOW.cap, SLOW.rebind, TR.force = nil, true, nil
	if not CFG.vault_music then SLOW.song_stop() end
	SLOW.lang_set()
	SLOW.save_settings()
	for id, k in { story_done = "", mg_easy = "mg_easy_mode", real_sound = "drill_sound_realistic", mg_alarm = "minigame_alarm", mg_cctv = "minigame_cctv", jason = "jason_can_drill", big_heist = "big_heist", big_bag = "big_bag", music = "vault_music" } do
		SLOW.menu_show(id, k ~= "" and CFG[k] == true)
	end
	log_("settings: all back to default")
	if CFG.big_heist ~= (CFG :: any).heist_on then
		notice("Bank Heist Mod", CFG.big_heist and "The Sinfrontera heist is on. Restart the game to use it." or "The Sinfrontera heist is off. Restart the game to remove it.")
	else notice("Bank Heist Mod", "All settings are back to default.") end
end
function SLOW.save_settings(): ()
	local keys = {}
	for k, def in SLOW.DEF do
		if CFG[k] ~= def then keys[k] = { v = CFG[k], file = def } end
	end
	pcall(vise.storage.set, "settings", { story_skip = STORY.done, drill_volume = CFG.drill_sound_volume, keys = keys,
		language = TR.force, mg_easy = CFG.mg_easy_mode, real_sound = CFG.drill_sound_realistic, mg_alarm = CFG.minigame_alarm, mg_cctv = CFG.minigame_cctv, big_bag = CFG.big_bag, jason = CFG.jason_can_drill,
		big_heist = CFG.big_heist, music = CFG.vault_music ~= SLOW.DEF_MUSIC and { v = CFG.vault_music, file = SLOW.DEF_MUSIC } or nil })
end
function SLOW.vol_label(): string
	local v = CFG.drill_sound_volume
	return v <= 0 and TR.t("Drill sound: off") or TR.f("Drill sound: %d%%", math.floor(v * 100 + 0.5))
end
function SLOW.key_label(sl: any): string
	if SLOW.cap and SLOW.cap.slot == sl then return TR.f("%s: hold the new key or button...", TR.t(sl.name)) end
	return string.format("%s: %s  /  %s", TR.t(sl.name), tostring(CFG["key_" .. sl.id]), SLOW.pad_label(tostring(CFG["pad_" .. sl.id])))
end
function SLOW.relabel(): ()
	local page = SLOW.page
	if not page then return end
	for _, sl in SLOW.SLOTS do page:set_label("key_" .. sl.id, SLOW.key_label(sl)) end
	page:set_label("drill_volume", SLOW.vol_label())
	page:set_label("language", SLOW.lang_label())
	for _, m in { { "story_done", "Skip the mission check (VCIA Takedown done)" }, { "give_kit", "Give me the vault kit now" },
		{ "mg_easy", "Easier vault drilling" }, { "real_sound", "Realistic drill sounds" }, { "mg_alarm", "Minigame: vault alarm" }, { "mg_cctv", "Minigame: camera recordings" }, { "jason", "Jason can drill too" }, { "big_heist", "Sinfrontera bank heist" }, { "big_bag", "Bigger bag at the Sinfrontera bank" }, { "music", "Music in the big vault" }, { "key_reset", "Reset keys and buttons" }, { "reset_all", "Reset all settings" }, { "guide", "How this mod works" } } do
		page:set_label(m[1], TR.t(m[2]))
	end
	for id, d in SLOW.MENU_HELP do
		local it = page._items_by_id and page._items_by_id[id]
		if it then it.description = id == "give_kit" and TR.f(d, CFG.kit_gift_charges) or TR.t(d) end
	end
end
SLOW.MENU_HELP = {
	story_done = "On: Yasmani texts you without waiting for VCIA Takedown, and the Sinfrontera heist is open. For saves past it, or with the story finished.",
	give_kit = "Skips Yasmani: the drill and %d charges, right now.",
	drill_volume = "Select to change: 100, 75, 50, 35, 25, 10 %, off.",
	mg_easy = "On: drilling is faster and more forgiving: wider target zones, slower drift, less heat and shorter jams. Off: the classic balance.",
	real_sound = "On: recorded drill sounds. Off: the classic ones made for this mod.",
	mg_alarm = "On: at the security PC you have to find a code. Three failed rounds set off the alarm and lock the PC. Off: the hack runs by itself.",
	jason = "On: Jason can drill vaults too. Off: only Lucia drills.",
	big_heist = "The big heist with keycards, guards and the vault in the basement. Off: none of it, and Yasmani sells no breaching charge. Restart the game after changing it.",
	music = "On: your own song plays when you walk into the big vault. The installer asks for the music file.",
	big_bag = "On: a bag holds up to $140,000 of marked bills from this bank's vault. Everywhere else it is as in the game. Needs bhm-heist.asi.",
	mg_cctv = "On: you wipe the recordings at the server rack with a mirror puzzle, shooting it does nothing. Three failed rounds lock it. Off: shoot the rack.",
	language = "Automatic follows the game's language. Select to change.",
	key_reset = "Back to the keys in the settings file.",
	reset_all = "Everything on this page back to default, keys and language too. Your drill, charges and robbed banks stay.",
	guide = "Shows the short guide from the first start again.",
}
for _, sl in SLOW.SLOTS do SLOW.MENU_HELP["key_" .. sl.id] = "Select, close the menu, then hold the new key or controller button for 1 second (10 s to do it)." end
function SLOW.lang_label(): string
	return TR.f("Language: %s", TR.force and TR.names[TR.force] or TR.f("automatic (%s)", TR.names[TR.game]))
end
function SLOW.lang_set(): ()
	TR.lang = TR.force or TR.game
	SLOW.ptext_n = -999
	for slot, P in WP do if P.id then wp_drop(slot) end end
	for _, k in { "take", "buy" } do
		if YAS[k] then pcall(function() YAS[k]:hide() end) YAS[k] = nil end
	end
	if YAS.packs then pcall(yas_shop_close) YAS.packs = nil end
	SLOW.relabel()
	SLOW.words_new = true
end
function SLOW.lang_tick(dt: number): ()
	TR.t0 -= dt
	if TR.t0 > 0 then return end
	TR.t0 = 5.0
	local g = TR.read()
	local okf, font = pcall(function() return UI.draw.font_source() end)
	local fold = okf and font == "kit"
	if g == TR.game and fold == TR.fold and TR.known then return end
	TR.game, TR.fold, TR.known = g, fold, true
	SLOW.lang_set()
	log_(string.format("language: the game says %s = %s, showing %s, font %s", tostring(TR.raw), g, TR.lang, okf and tostring(font) or "?"))
end
function SLOW.menu_fresh(id: string?): ()
	local pg = SLOW.page
	if not pg or type(pg._items) ~= "table" then return end
	if not SLOW.menu_n then
		local ok, n = pcall(vise.storage.get, "menu_n")
		SLOW.menu_n = ok and tonumber(n) or 0
	end
	SLOW.menu_n = (SLOW.menu_n + 1) % 100000
	pcall(vise.storage.set, "menu_n", SLOW.menu_n)
	for _, it in pg._items do
		if it.kind == "toggle" then
			it.base = it.base or it.id
			if id == nil or it.base == id then
				it.id = it.base .. "." .. SLOW.menu_n
				pg._items_by_id[it.id] = it
				SLOW.bridge._dirty = true
			end
		end
	end
end
function SLOW.game_on(what: string): boolean
	return UI ~= nil and CFG["minigame_" .. what] == true
end
do
	local okd, saved = pcall(vise.storage.get, "settings")
	if okd and type(saved) == "table" then
		if saved.story_skip == true then STORY.done = true end
		if type(saved.drill_volume) == "number" then CFG.drill_sound_volume = math.clamp(saved.drill_volume, 0, 1) end
		if type(saved.keys) == "table" then SLOW.load_keys(saved.keys) end
		if type(saved.language) == "string" and TR.names[saved.language] then TR.force = saved.language TR.lang = saved.language end
		if type(saved.mg_easy) == "boolean" then CFG.mg_easy_mode = saved.mg_easy end
		if type(saved.real_sound) == "boolean" then CFG.drill_sound_realistic = saved.real_sound end
		if type(saved.mg_alarm) == "boolean" then CFG.minigame_alarm = saved.mg_alarm end
		if type(saved.jason) == "boolean" then CFG.jason_can_drill = saved.jason end
		if type(saved.big_bag) == "boolean" then CFG.big_bag = saved.big_bag end
		if type(saved.big_heist) == "boolean" then CFG.big_heist = saved.big_heist end
		if type(saved.music) == "table" and saved.music.file == SLOW.DEF_MUSIC and type(saved.music.v) == "boolean" then CFG.vault_music = saved.music.v end
		if type(saved.mg_cctv) == "boolean" then CFG.minigame_cctv = saved.mg_cctv end
		SLOW.bind_extra()
		SLOW.rebind = true
	end
	(CFG :: any).heist_on = CFG.big_heist
	local okm, MB = pcall(require, "menu_bridge")
	if okm and type(MB) == "table" and type((vise :: any).menu) == "table" then
		local okb, err = pcall(function()
			local bridge = MB.new()
			local page = bridge:add_menu("bank_heist_mod", "Bank Heist Mod", "Bank Heist Mod " .. MOD_VERSION .. " settings")
			SLOW.bridge, SLOW.page = bridge, page
			local okl, last = pcall(MB.parse_command, bridge._last_raw or "")
			if okl and type(last) == "table" then bridge._session, bridge._last_seq = last.session, last.seq end
			page:add_toggle("story_done", "Skip the mission check (VCIA Takedown done)",
				"On: Yasmani texts you without waiting for VCIA Takedown, and the Sinfrontera heist is open. For saves past it, or with the story finished.",
				STORY.done, function(on: boolean)
					STORY.done, STORY.auto, STORY.t, STORY.clear = on, nil, 10.0, 0
					SLOW.save_settings()
					log_("settings: mission check skipped = " .. tostring(on))
					local G = SLOW.GUIDE
					if on then G.warn, G.want, G.calm = true, 4.0, 0.0
					elseif G.warn then G.warn, G.want, G.on = nil, nil, false end
				end)
			page:add_action("give_kit", "Give me the vault kit now",
				"Skips Yasmani: the drill and " .. CFG.kit_gift_charges .. " charges, right now.", function()
					if KIT.drill then
						notice("Bank Heist Mod", TR.f("You already have the vault kit (%d charges).", KIT.charges))
						return
					end
					YAS.at_counter = false
					yas_give()
					log_("settings: vault kit given from the menu")
				end)
			page:add_action("drill_volume", SLOW.vol_label(), "Select to change: 100, 75, 50, 35, 25, 10 %, off.", function()
				local nxt = SLOW.vols[1]
				for i, v in ipairs(SLOW.vols) do
					if CFG.drill_sound_volume > v + 0.001 then
						nxt = v
						break
					end
					if i == #SLOW.vols then nxt = SLOW.vols[1] end
				end
				CFG.drill_sound_volume = nxt
				page:set_label("drill_volume", SLOW.vol_label())
				SLOW.save_settings()
			end)
			page:add_toggle("mg_easy", "Easier vault drilling", SLOW.MENU_HELP.mg_easy, CFG.mg_easy_mode, function(on: boolean)
				CFG.mg_easy_mode = on
				SLOW.save_settings()
				log_("settings: easier drilling = " .. tostring(on))
			end)
			page:add_toggle("real_sound", "Realistic drill sounds", SLOW.MENU_HELP.real_sound, CFG.drill_sound_realistic, function(on: boolean)
				CFG.drill_sound_realistic = on
				snd_stop()
				SLOW.save_settings()
				log_("settings: realistic drill sounds = " .. tostring(on))
			end)
			for _, g in { { "mg_alarm", "alarm", "Minigame: vault alarm" }, { "mg_cctv", "cctv", "Minigame: camera recordings" } } do
				page:add_toggle(g[1], g[3], SLOW.MENU_HELP[g[1]], CFG["minigame_" .. g[2]], function(on: boolean)
					CFG["minigame_" .. g[2]] = on
					SLOW.save_settings()
					log_("settings: minigame " .. g[2] .. " = " .. tostring(on))
				end)
			end
			page:add_toggle("jason", "Jason can drill too", SLOW.MENU_HELP.jason, CFG.jason_can_drill, function(on: boolean)
				CFG.jason_can_drill = on
				SLOW.save_settings()
				log_("settings: Jason can drill = " .. tostring(on))
			end)
			page:add_toggle("big_heist", "Sinfrontera bank heist", SLOW.MENU_HELP.big_heist, CFG.big_heist, function(on: boolean)
				CFG.big_heist = on
				SLOW.save_settings()
				log_("settings: Sinfrontera heist = " .. tostring(on))
				if on ~= (CFG :: any).heist_on then
					notice("Bank Heist Mod", on and "The Sinfrontera heist is on. Restart the game to use it." or "The Sinfrontera heist is off. Restart the game to remove it.")
				else notice("Bank Heist Mod", "No restart needed, nothing has changed.") end
			end)
			page:add_toggle("big_bag", "Bigger bag at the Sinfrontera bank", SLOW.MENU_HELP.big_bag, CFG.big_bag, function(on: boolean)
				CFG.big_bag = on
				SLOW.save_settings()
				log_("settings: bigger bag = " .. tostring(on))
			end)
			page:add_toggle("music", "Music in the big vault", SLOW.MENU_HELP.music, CFG.vault_music, function(on: boolean)
				CFG.vault_music = on
				SLOW.save_settings()
				log_("settings: vault music = " .. tostring(on))
				if not on then SLOW.song_stop()
				elseif not SLOW.song_there() then notice("Bank Heist Mod", "There is no song yet. Run Install.bat again and choose your music file.") end
			end)
			page:add_action("language", SLOW.lang_label(), SLOW.MENU_HELP.language, function()
				local n = TR.force and table.find(TR.order, TR.force) or 0
				TR.force = TR.order[n + 1]
				SLOW.lang_set()
				SLOW.save_settings()
				log_("settings: language = " .. tostring(TR.force or "automatic"))
			end)
			for _, sl in SLOW.SLOTS do
				page:add_action("key_" .. sl.id, SLOW.key_label(sl),
					"Select, close the menu, then hold the new key or controller button for 1 second (10 s to do it).",
					function()
						SLOW.cap = { slot = sl, t = 12.0, hold = 0.0, cand = nil :: string?, pad = false }
						SLOW.relabel()
						notice("Bank Heist Mod", TR.f("Close the menu, then hold the new key or button for %s for 1 second.", TR.t(sl.name)))
					end)
			end
			page:add_action("key_reset", "Reset keys and buttons", "Back to the keys in the settings file.", function()
				for k, v in SLOW.DEF do CFG[k] = v end
				SLOW.cap, SLOW.rebind = nil, true
				SLOW.relabel()
				SLOW.save_settings()
			end)
			page:add_action("reset_all", "Reset all settings", SLOW.MENU_HELP.reset_all, function() SLOW.reset_all() end)
			page:add_action("guide", "How this mod works", SLOW.MENU_HELP.guide, function()
				SLOW.GUIDE.want, SLOW.GUIDE.calm = 4.0, 0.0
				notice("Bank Heist Mod", "Close the menu, the guide opens in a moment.")
			end)
			SLOW.relabel()
			SLOW.menu_fresh(nil)
			bridge:sync(true)
		end)
		if not okb then
			SLOW.bridge, SLOW.page = nil, nil
			log_("settings menu not available: " .. tostring(err))
		end
	end
end
function SLOW.capture_tick(dt: number): ()
	local c = SLOW.cap
	if not c then return end
	c.t -= dt
	if c.t <= 0 then
		SLOW.cap = nil
		SLOW.relabel()
		notice("Bank Heist Mod", TR.f("No new key for %s: it stays %s / %s.", TR.t(c.slot.name), tostring(CFG["key_" .. c.slot.id]), tostring(CFG["pad_" .. c.slot.id])))
		return
	end
	local found, pad = nil :: string?, false
	for _, k in SLOW.KEYS do
		if key_name(k) then
			found = k
			break
		end
	end
	if not found and pad_on() then
		for _, b in SLOW.PADS do
			if SLOW.pad_val(b) > 0.5 then
				found, pad = b, true
				break
			end
		end
	end
	if found and found == c.cand and pad == c.pad then
		c.hold += dt
	else
		c.cand, c.pad, c.hold = found, pad, 0.0
	end
	if found and c.hold >= 1.0 then
		CFG[(pad and "pad_" or "key_") .. c.slot.id] = found
		SLOW.cap, SLOW.rebind = nil, true
		SLOW.relabel()
		SLOW.save_settings()
		log_("settings: " .. c.slot.name .. " = " .. found)
		notice("Bank Heist Mod", TR.f("%s is now %s.", TR.t(c.slot.name), found))
	end
end
function SLOW.menu_show(id: string, on: boolean): ()
	local pg = SLOW.page
	local it = pg and pg._items_by_id[id]
	if not it or it.value == on then return end
	pg:set_toggle(id, on)
	SLOW.menu_fresh(id)
end
function SLOW.menu_poll(b: any): ()
	local ses, seq = b._session, b._last_seq
	b:poll()
	if ses ~= nil and b._session == ses and type(seq) == "number" and b._last_seq > seq + 1 then
		SLOW.menu_fresh(nil)
		log_("menu: a click got lost, the switches show again what is really on")
	end
end
function SLOW.menu_tick(dt: number): ()
	local b = SLOW.bridge
	if not b then return end
	SLOW.poll_t = (SLOW.poll_t or 0) + dt
	if SLOW.poll_t >= 0.1 then
		SLOW.poll_t = 0.0
		pcall(SLOW.menu_poll, b)
	end
	SLOW.capture_tick(dt)
	SLOW.bind_extra()
	SLOW.menu_t += dt
	if SLOW.menu_t < 1.0 then return end
	SLOW.menu_t = 0.0
	pcall(function()
		SLOW.menu_show("story_done", STORY.done)
		SLOW.menu_show("mg_easy", CFG.mg_easy_mode)
		SLOW.menu_show("real_sound", CFG.drill_sound_realistic)
		SLOW.menu_show("mg_alarm", CFG.minigame_alarm)
		SLOW.menu_show("mg_cctv", CFG.minigame_cctv)
		SLOW.menu_show("music", CFG.vault_music)
		b:sync()
	end)
end
SLOW.KEEP_SKIP = { ["0x35B017BFD2270403"] = true }
function SLOW.heist_doors(px: number, py: number, pz: number): ()
	SLOW.door_marks_t = (SLOW.door_marks_t or 0) - 1
	if not SLOW.door_marks or SLOW.door_marks_t <= 0 then
		local okm, marks = SLOW.heist_data("heist_marks")
		SLOW.door_marks = {}
		SLOW.door_marks_t = 5
		if okm and type(marks) == "table" then
			for _, m in marks do
				if type(m) == "table" and m.kind == "door_obj" and type(m.model) == "string" and m.model ~= "nil"
					and not SLOW.KEEP_SKIP[m.model] and m.action ~= "lock" and not SLOW.CARD_NAME[m.role or ""]
					and type(m.x) == "number" then
					table.insert(SLOW.door_marks, m)
				end
			end
		end
	end
	SLOW.door_seen = SLOW.door_seen or {}
	SLOW.door_ids = SLOW.door_ids or {}
	SLOW.door_reray = (SLOW.door_reray or 0) - 1
	if SLOW.door_reray <= 0 then
		SLOW.door_reray = 30
		SLOW.door_ids = {}
	end
	local ped = player()
	for n, m in SLOW.door_marks do
		if dist(px, py, pz, m.x, m.y, m.z) < 60 then
			local id = SLOW.door_ids[n]
			local state
			if not id then
				DOOR_RAY_FLAGS = -1
				local ent = find_door(ped, { x = m.x, y = m.y, z = m.z, h = type(m.h) == "number" and m.h or 0 })
				DOOR_RAY_FLAGS = nil
				if ent then
					local did = nat(N.DOOR_FROM_ENTITY, ent)
					if type(did) == "string" and did ~= "0x0000000000000000" then
						id = did
						SLOW.door_ids[n] = id
					else
						state = "found, but no door id (" .. tostring(did) .. ")"
					end
				else
					state = "NOT FOUND by the ray from the mark"
				end
			end
			local fx, fy = px + 966.0, py + 1242.0
			local inside = math.abs(fx * 0.940 - fy * 0.342) < 28.0 and math.abs(fx * 0.342 + fy * 0.940) < 30.0
			if id and SLOW.REST.closed and not inside and m.z > 4.0 and m.z < 8.0 then
				if nat(N.DOOR_IS_LOCKED, id) ~= true then nat(N.DOOR_SET_RATIO, id, 0.0, false, 2) end
				nat(N.DOOR_LOCK_STATE, id, 1)
				nat(N.DOOR_FLAGS, id, true, 1, 1, 0)
				state = "bank closed, locked: " .. tostring(nat(N.DOOR_IS_LOCKED, id))
			elseif id then
				local locked = nat(N.DOOR_IS_LOCKED, id)
				nat(N.DOOR_LOCK_STATE, id, 0)
				nat(N.DOOR_FLAGS, id, true, 1, 0, 0)
				state = string.format("id %s, was locked: %s", id, tostring(locked))
			end
			if SLOW.door_seen[n] ~= state then
				SLOW.door_seen[n] = state
				log_(string.format("heist doors: mark %d (%.1f, %.1f): %s", n, m.x, m.y, state))
			end
		end
	end
end
function SLOW.pad_log(): ()
	local inp = vise.input :: any
	local okc, c = pcall(inp.pad_connected)
	local function q(f: any): string
		if type(f) ~= "function" then return "?" end
		local ok, v = pcall(f)
		return ok and tostring(v) or "?"
	end
	SLOW.pad_seen = okc and c == true
	log_(string.format("controller: connected=%s backend=%s type=%s name=%s", tostring(okc and c), q(inp.pad_backend),
		q(inp.pad_type), q(inp.pad_name)))
end
pcall(SLOW.pad_log)

function SLOW.heist_near(x: number, y: number): boolean
	return (x + 960) ^ 2 + (y + 1240) ^ 2 < 160000
end
SLOW.HEIST = { err = {}, calm = 0.0 } :: any
function SLOW.heist_try(what: string, f: any, ...): boolean
	local ok, err = pcall(f, ...)
	if not ok and SLOW.HEIST.err[what] ~= tostring(err) then
		SLOW.HEIST.err[what] = tostring(err)
		LOGN.n = 0
		log_(what .. ": " .. tostring(err))
	end
	return ok
end
function SLOW.heist_tick(ped, x: number, y: number, z: number, dt: number): ()
	local H, go = SLOW.HEIST, SLOW.heist_try
	pcall(SLOW.mark_tick, dt)
	go("plugin talk", SLOW.nat_tick, dt, x, y, z)
	if SLOW.heist_near(x, y) then H.calm = 8.0 else H.calm = math.max(0.0, H.calm - dt) end
	if H.calm <= 0 then return end
	go("garage", SLOW.gar_tick, ped, x, y, z)
	go("cards", SLOW.card_tick, ped, x, y, z)
	if not go("wire game", SLOW.wire_tick, ped, x, y, z, dt) then SLOW.WIRE.on = false end
	pcall(SLOW.reader_lights, x, y, z)
	go("elevator", SLOW.lift_tick, ped, x, y, z)
	if not go("breach", SLOW.bang_tick, ped, x, y, z, dt) then SLOW.BANG.busy = nil end
	pcall(SLOW.song_tick, x, y, z)
	go("eyes", SLOW.eye_tick, ped, x, y, z, dt)
	pcall(SLOW.closed_tip, x, y)
	if SLOW.sg and #SLOW.sg > 0 then go("stacks", SLOW.stack_tick) end
	SLOW.door_t = (SLOW.door_t or 0) + dt
	if SLOW.door_t >= 2.0 then
		SLOW.door_t = 0.0
		go("heist doors", SLOW.heist_doors, x, y, z)
		go("hide", SLOW.hide_tick, ped, x, y, z)
		if not SLOW.vm_adj then go("vault money", SLOW.vm_tick, ped, x, y, z) end
	end
end
function SLOW.heist_pack(ped, doors: boolean): ()
	if SLOW.NPC.react and SLOW.eye_dirty() then pcall(SLOW.eye_reset, "the heist is put away") end
	for n in table.clone(SLOW.NPC.live) do pcall(SLOW.npc_drop, n) end
	for kind in SLOW.CARD_KIND do pcall(SLOW.card_drop, kind) end
	pcall(SLOW.bang_remove, ped)
	pcall(SLOW.song_stop)
	for _, P in SLOW.cards.pad do
		pcall(SLOW.keypad_drop, P)
		pcall(SLOW.keypad_show, ped, P, true)
	end
	for e in SLOW.HID do
		if vise.native.handle_valid(e) and nat(N.ENTITY_EXISTS, e) == true then
			nat(N.SET_VISIBLE, e, true)
			nat(N.SET_COLLISION, e, true, true, false)
		end
	end
	table.clear(SLOW.HID)
	if SLOW.LIFT.set == false then pcall(SLOW.lift_floors, true) end
	if not doors then return end
	for id in SLOW.cards.shut do
		nat(N.DOOR_LOCK_STATE, id, 0)
		nat(N.DOOR_FLAGS, id, true, 1, 0, 0)
	end
	SLOW.cards.shut = {}
	for _, s in SLOW.vm_spots() do
		if SLOW.vm_base[s.id] then
			pcall(SLOW.vm_wipe, ped, s)
			if SLOW.vm_done then SLOW.vm_done[s.id] = nil end
			SLOW.vm_chk[s.id] = nil
		end
	end
	SLOW.stack_save()
	pcall(SLOW.nat_say, 0, false)
end
SLOW.GUIDE = { on = false, page = 1, wait = 0.0, calm = 0.0, stale = 0, chk = 0.0, ok = false } :: any
do
	local ok, v = pcall(vise.storage.get, "guide_seen")
	SLOW.GUIDE.seen = ok and v == 1
end
function SLOW.guide_pages(): any
	local P = {
		{ "YASMANI'S VAULT KIT", "Finish the story mission VCIA Takedown.", "Yasmani texts you. Pick up the drill at his store.", "No text? Take the kit from VISE's menu (F4)." },
		{ "THE 8 BANKS + 9 NEW ONES", "Cut the alarm at the security PC.", CFG.minigame_cctv and "Wipe the recordings at the server rack." or "Shoot the server rack to wipe the recordings.",
			"Drill the vault door as Lucia.", "Take the cash and get away." },
	}
	if CFG.heist_on then
		P[3] = { "THE SINFRONTERA BANK", "Get away with a drilled vault first. Yasmani then has a breaching charge for you.", "Find the security card and cut the alarm on the roof.",
			"Make a server card from the blank card and wipe the recordings.", "Blow open the vault in the basement and get away." }
	end
	P[#P + 1] = { "SETTINGS", "VISE's menu (F4) > Extensions & Custom Menus > Bank Heist Mod", "Turn minigames, music and the Sinfrontera heist on or off there.", "You can read this guide again there." }
	return P
end
function SLOW.skip_page(): any
	return { { "THE MISSION CHECK IS OFF", "This mod is made for the time after VCIA Takedown. Before that, some things might not work properly.",
		"The Sinfrontera bank can be wrecked and dark, and the game can crash there.", "Save your game before you try it.",
		"Something goes wrong? Turn it off again in VISE's menu (F4)." } }
end
function SLOW.guide_calm(ped): boolean
	local function ask(name: string, sig: string, ...): any
		local ok, v = pcall(vise.native.call, name, sig, ...)
		return ok and v or ok and false or nil
	end
	local st = (vise :: any).story
	if type(st) == "table" and type(st.is_mission_active) == "function" then
		local ok, on = pcall(st.is_mission_active)
		if ok and on == true then return false end
	end
	if ask("DLC::GET_IS_LOADING_SCREEN_ACTIVE", "->b") == true or ask("ANIMSCENE::_IS_CUTSCENE_PLAYING", "->b") == true then return false end
	if ask("CAMERA::IS_SCREEN_FADED_OUT", "->b") == true or ask("PED::IS_PED_IN_ANY_VEHICLE", "h,b->b", ped, false) == true then return false end
	if (tonumber(nat(N.GET_WANTED, ped)) or 0) > 0 or S.mode ~= "idle" or HACK.on or MAP.on or SLOW.cap then return false end
	return not (SLOW.CODE.on or SLOW.MIR.on or SLOW.WIRE.on or SLOW.BANG.on)
end
function SLOW.guide_tick(ped, dt: number): ()
	local G = SLOW.GUIDE
	if not UI or (G.seen and not G.on and not G.want) then return end
	G.stale = 0
	G.chk -= dt
	if G.chk <= 0 then G.chk, G.ok = 0.25, SLOW.guide_calm(ped) end
	if not G.on then
		G.calm = G.ok and G.calm + dt or 0.0
		if G.calm < (G.want or 8.0) then return end
		G.on, G.page, G.wait, G.want, G.pages = true, 1, 0.4, nil, G.warn and SLOW.skip_page() or SLOW.guide_pages()
		log_(G.warn and "guide: the warning about the mission check" or "guide: shown")
	end
	UI_KEEP.t = math.max(UI_KEEP.t, 1.0)
	if not G.ok then
		G.on, G.calm = false, 0.0
		if G.warn then G.want = 4.0 end
		log_("guide: put away, something else is going on")
		return
	end
	for _, c in { "INPUT_PHONE", "INPUT_ATTACK", "INPUT_AIM", "INPUT_JUMP", "INPUT_ENTER", "INPUT_RELOAD", "INPUT_COVER", "INPUT_SELECT_WEAPON" } do
		SLOW.gar_call("0xF863094301664992", "i32,u32,b->", 0, j32(c), true)
	end
	if G.wait > 0 then G.wait -= dt return end
	local function kp(k: string, b: string): boolean return vise.input.just_pressed(k) == true or pad_just(b) end
	local quit = kp("X", "B")
	if not quit and kp("ENTER", "A") then
		G.page += 1
		G.wait = 0.15
	end
	if quit or G.page > #G.pages then
		G.on, G.calm = false, 0.0
		if G.warn then G.warn = nil
		else
			G.seen = true
			pcall(vise.storage.set, "guide_seen", 1)
		end
		log_("guide: closed")
	end
end
function SLOW.guide_draw(Draw: any): ()
	local G = SLOW.GUIDE
	if not G.on then return end
	G.stale += 1
	if G.stale > 30 then return end
	local P = G.pages[G.page]
	if not P then return end
	local W, H = 860, 560
	local x0, y0 = Draw.width() / 2 - W / 2, 1080 / 2 - H / 2
	local INK, DIM, LINE = { 240, 244, 248, 1 }, { 150, 164, 180, 1 }, { 90, 200, 210, 1 }
	Draw.rect(x0, y0, W, H, { 9, 14, 22, 0.94 })
	Draw.rect(x0, y0, W, 4, LINE)
	Draw.text(TR.lang == "zh" and "银行劫案模组" or "BANK HEIST MOD", x0 + 44, y0 + 34, { size = 12 / 0.7, face = "condensed", capline = true, color = DIM })
	Draw.text(TR.t(P[1]), x0 + 44, y0 + 62, { size = 26 / 0.7, face = "heavy", capline = true, color = INK })
	for i = 1, #G.pages do Draw.rect(x0 + W - 44 - (#G.pages - i + 1) * 40 + 8, y0 + 38, 32, 6, i <= G.page and LINE or { 62, 68, 80, 1 }) end
	local y = y0 + 128
	for i = 2, #P do
		Draw.rect(x0 + 44, y, 46, 46, { 30, 42, 58, 1 })
		Draw.text(tostring(i - 1), x0 + 67, y + 14, { size = 18 / 0.7, face = "heavy", capline = true, color = LINE, align = "center" })
		local str = TR.t(P[i])
		local size = 16 / 0.7
		local two = Draw.measure ~= nil and (tonumber(Draw.measure(str, size, "condensed")) or 0) > W - 160
		Draw.text(str, x0 + 112, y + (two and 1 or 15), { size = size, face = "condensed", capline = true, color = INK, wrap = W - 160 })
		y += 82
	end
	local last = G.page == #G.pages
	local items = { { key = "ENTER", pad = "A", text = last and "DONE" or "NEXT" } }
	if not last then items[2] = { key = "X", pad = "B", text = "CLOSE" } end
	SLOW.hints(Draw, x0 + W / 2, y0 + H - 58, items)
end
SLOW.SW = {} :: any
function SLOW.stay(ped, x: number, y: number, z: number, dt: number): (number, number, number, boolean)
	local W = SLOW.SW
	if ped ~= W.ped then SLOW.jn = 0 end
	local him = is_jason(ped)
	if W.him ~= nil and W.him ~= him then
		local old = W.ped
		if not (vise.native.handle_valid(old) and nat(N.ENTITY_EXISTS, old) == true) then old = nil end
		LOGN.n = 0
		log_(string.format("switch: now %s, the other one at %.1f, %.1f, %.1f (%s)", him and "Jason" or "Lucia", W.x, W.y, W.z, S.mode))
		if S.mode == "drilling" then stop_drilling(old, "Drilling stopped - you switched.") end
		if SLOW.CODE.on then pcall(SLOW.code_stop, old) end
		if SLOW.MIR.on then pcall(SLOW.mir_stop, old) end
		W.mate = { e = old, x = W.x, y = W.y, z = W.z, t = 0.0 }
	end
	W.ped, W.him, W.x, W.y, W.z = ped, him, x, y, z
	local m = W.mate
	if not m then return x, y, z, false end
	if next(S.robbed) == nil and next(S.alarm_off) == nil and next(S.footage_off) == nil then W.mate = nil return x, y, z, false end
	if m.e and vise.native.handle_valid(m.e) and nat(N.ENTITY_EXISTS, m.e) == true then
		local mx, my, mz = nat(N.GET_ENTITY_COORDS, m.e, true)
		if type(mx) == "number" then m.x, m.y, m.z = mx, my, mz end
	end
	local mv, _, md = nearest_vault(m.x, m.y, m.z, CFG.leave_radius)
	if not mv then return x, y, z, false end
	local d = dist(x, y, z, mv.door.x, mv.door.y, mv.door.z)
	if d <= md then return x, y, z, false end
	if d > CFG.leave_radius then
		if m.t == 0 then log_("switch: the other one is still at the bank, the robbery waits") end
		m.t += math.max(dt, 0.001)
		if m.t > 180.0 then
			W.mate = nil
			log_("switch: 3 minutes away, the robbery ends")
			return x, y, z, false
		end
	end
	return m.x, m.y, m.z, true
end
vise.on_tick(function(dt: number)
	LOGN.n = 0
	WP.kit.want, WP.buy.want = false, false
	if S.toast_t > 0 then S.toast_t = S.toast_t - (dt or 0) end
	if (S.obj_t or 0) > 0 then S.obj_t -= (dt or 0) end
	SLOW.menu_tick(dt or 0)
	if not SLOW.pad_seen and SLOW.menu_t == 0.0 and pad_on() then pcall(SLOW.pad_log) end
	if not vise.native.available() then return end
	local ped = player()
	if not ped then return end
	local x, y, z = nat(N.GET_ENTITY_COORDS, ped, true)
	if type(x) ~= "number" then return end
	pcall(SLOW.lang_tick, dt or 0)

	if not FREED_ON_LOAD then
		FREED_ON_LOAD = true
		local dh = j32(DRILL_DICT)
		for _, c in ipairs({ DRILL_ENTER, DRILL_EXIT, DRILL_CLIPS[1], DRILL_CLIPS[2], DRILL_CLIPS[3] }) do
			if nat(N.IS_PLAYING_ANIM, ped, dh, j32(c), 3) == true then
				nat(N.CLEAR_TASKS, ped, false, false)
				log_("freed Lucia from a drill clip left over from before the reload")
				break
			end
		end
	end
	if not NAMES_RESOLVED then pcall(resolve_names) end
	local okg, errg = pcall(SLOW.guide_tick, ped, dt or 0)
	if not okg then
		SLOW.GUIDE.on, SLOW.GUIDE.seen, SLOW.GUIDE.want = false, true, nil
		log_("guide: " .. tostring(errg))
	end
	if SLOW.mission_pause(dt or 0) then return end
	if next(SLOW.close) then SLOW.close_tick(dt or 0) end
	local lx, ly, lz, waits = SLOW.stay(ped, x, y, z, dt or 0)
	FAR.t = FAR.t + (dt or 0)
	if FAR.t >= 0.5 then
		FAR.t = 0.0
		local was = FAR.on
		FAR.on = quiet_here(x, y, z)
		if FAR.on and not was then
			for slot, P in WP do if P.id then wp_drop(slot) end end
			pcall(yas_tick, false, false, false)
			S.hud_lines, STATUS.lines, STATUS.badges = EMPTY_LINES, EMPTY_LINES, nil
			UI_KEEP.t = math.max(UI_KEEP.t, 1.0)
		end
	end
	if SLOW.CODE.on or SLOW.MIR.on or CFG.minigame_alarm or CFG.minigame_cctv or not RELEASE then pcall(SLOW.dev_tick) end
	local okq, errq = pcall(SLOW.code_tick, ped, x, y, z, dt or 0)
	if not okq then
		SLOW.CODE.on = false
		if SLOW.code_err ~= tostring(errq) then SLOW.code_err = tostring(errq) log_("code game: " .. tostring(errq)) end
	end
	local okm, errm = pcall(SLOW.mir_tick, ped, x, y, z, dt or 0)
	if not okm then
		SLOW.MIR.on = false
		if SLOW.mir_err ~= tostring(errm) then SLOW.mir_err = tostring(errm) log_("mirror game: " .. tostring(errm)) end
	end
	if CFG.heist_on and SLOW.big_open(ped, x, y, dt or 0) then SLOW.heist_tick(ped, x, y, z, dt or 0) end
	SLOW.heist_try("vault cash", SLOW.cash_tick, ped, x, y, z, dt or 0)
	if FAR.on then
		kit_text_tick(dt or 0)
		if not MAP.on then return end
		FAR.on, FAR.t = false, 0.0
	end
	MAP.fire = nil

	if SLOW.words_new then SLOW.words_new = nil PHONE_LABEL_DONE = false end
	phone_relabel()
	if SLOW.PH.lang ~= TR.lang then SLOW.PH.lang = TR.lang SLOW.phone_words() end
	if CFG.kit_required then
		kit_text_tick(dt or 0)
		local near_shop = SHOP ~= nil and S.mode == "idle"
			and dist(x, y, z, SHOP.x, SHOP.y, SHOP.z) <= (SHOP.sign and 12.0 or CFG.shop_radius)
		if UI then
			local lies = KIT.texted and not KIT.drill and "drill" or nil
			if CFG.heist_on and KIT.drill and ((KIT :: any).order or 0) > 0 then lies = "charge" end
			if lies and not YAS.pick and not HAND.grab then COUNTER.use(lies) end
			local want_drill = lies ~= nil and PICK_SPOT ~= nil
				and dist(x, y, z, PICK_SPOT.x, PICK_SPOT.y, PICK_SPOT.z) <= 40.0
			COUNTER.retry = math.max(0, COUNTER.retry - (dt or 0))
			if COUNTER.ent and not (vise.native.handle_valid(COUNTER.ent) and nat(N.ENTITY_EXISTS, COUNTER.ent) == true) then
				COUNTER.ent, COUNTER.kit = nil, false
			end
			if want_drill and not COUNTER.ent and not HAND.ent and COUNTER.retry <= 0 and (COUNTER.fails or 0) < 30 then
				if not COUNTER.spawn(ped) then COUNTER.retry = 1.0 end
			elseif not want_drill and COUNTER.kit and not YAS.pick then
				counter_remove()
			end
			YAS.at_counter = COUNTER.kit and COUNTER.ent ~= nil
			if YAS.at_counter and near_shop and lies and not YAS.pick then
				if world_prompt("kit", 1, PICK_SPOT, COUNTER.fit.fwd, COUNTER.fit.up + 0.15, lies == "charge" and "TAKE THE BREACHING CHARGE" or "TAKE THE VAULT KIT", dt or 0) then
					if lies == "drill" then yas_give() end
					if lies == "charge" then SLOW.breach_take() end
				end
			end
			if lies == "charge" and near_shop and (COUNTER.fails or 0) >= 30 and YAS.list == nil and not YAS.pick then
				SLOW.breach_take()
			end
			if near_shop and KIT.drill and not lies and YAS.list == nil and not YAS.pick and ACQ.t <= 0 and PICK_SPOT then
				if world_prompt("buy", 1, PICK_SPOT, COUNTER.fit.fwd, COUNTER.fit.up + 0.15, CFG.heist_on and (KIT :: any).big and "BUY CHARGES" or "BUY DRILL CHARGES", dt or 0) then
					yas_open_list()
				end
			end
			local placing = want_drill and not YAS.at_counter and (COUNTER.fails or 0) < 30
			local at_spot = (not YAS.at_counter and not placing)
				or (YAS.at_counter and not WP.kit.id and dist(x, y, z, PICK_SPOT.x, PICK_SPOT.y, PICK_SPOT.z) <= 1.5)
			yas_tick(near_shop, at_spot, not WP.buy.id and not lies)
			if YAS.pick then
				YAS.pick = false
				wp_drop("kit")
				if YAS.take then YAS.take:hide() end
				if YAS.buy then YAS.buy:hide() end
				local ok, done = pcall(COUNTER.pickup, ped)
				if not (ok and done) then
					log_("pickup: did not play through (" .. tostring(done) .. ")")
					pcall(hand_remove)
					pcall(counter_remove)
				end
				if HAND.thing then SLOW.breach_taken() end
				if not HAND.thing then
					yas_say("Drill's yours to keep. The charges run out - you come back to me for more.")
					ACQ.title, ACQ.sub = TR.t("VAULT KIT ACQUIRED"), TR.f("DRILL + %d CHARGES", CFG.kit_gift_charges)
					ACQ.t = ACQ.len
				end
			end
		elseif near_shop then
				if not KIT.drill then
					shop_line = TR.f("Press %s: take Yasmani's vault kit (drill + %d charges)", btn(CFG.key_interact, CFG.pad_interact), CFG.kit_gift_charges)
					if (SLOW.key_just(CFG.key_interact) or pad_just(CFG.pad_interact)) then
						KIT.drill = true
						KIT.charges = KIT.charges + CFG.kit_gift_charges
						KIT.texted = true
						save_kit()
						notice("Yasmani", "Here. The drill stays yours. Charges run out - come back for more.")
					end
				else
					shop_line = TR.f("Press %s: buy %d drill charges for $%d  (you have %d)", btn(CFG.key_interact, CFG.pad_interact),
						CFG.charges_per_pack, CFG.charge_price, KIT.charges)
					if (SLOW.key_just(CFG.key_interact) or pad_just(CFG.pad_interact)) then
						local bal = nat(N.ADD_CASH, WALLET, 0)
						if type(bal) ~= "number" or bal < 0 then
							toast("Could not read your cash.")
						elseif bal < CFG.charge_price then
							toast(TR.f("Not enough cash: $%d needed.", CFG.charge_price))
						else
							local after = nat(N.ADD_CASH, WALLET, -CFG.charge_price)
							if type(after) == "number" and after >= 0 then
								KIT.charges = KIT.charges + CFG.charges_per_pack
								save_kit()
								toast(TR.f("Bought %d charges. You have %d.", CFG.charges_per_pack, KIT.charges))
							else
								toast("The purchase did not go through.")
							end
						end
					end
				end
			end
		end

	DOOR_KEEP_T = DOOR_KEEP_T + 1
	for i = 1, #OPENED do
		local r = OPENED[i]
		if r.door_id and r.sign and DOOR_KEEP_T % 20 == 0 then
			nat(N.DOOR_SET_RATIO, r.door_id, r.sign * 1.0, false, 2)
		end
		if r.hold and r.target then
			local step = (CFG.rot_radians and math.rad(CFG.door_swing_deg) or CFG.door_swing_deg) / CFG.door_swing_seconds * (dt or 0)
			local d = r.target - r.hold[3]
			if math.abs(d) <= step then r.hold[3] = r.target else r.hold[3] = r.hold[3] + (d > 0 and step or -step) end
		end
		if r.hold then
			pcall(vise.native.call, N.SET_ROT[1], N.SET_ROT[2], r.ent, r.hold[1], r.hold[2], r.hold[3], 2, true)
		end
	end
	for i = #OPENED, 1, -1 do
		local r = OPENED[i]
		if r.closing and r.hold and r.hold[3] == r.target then
			nat(N.SET_COLLISION, r.ent, true, true, true)
			table.remove(OPENED, i)
		end
	end

	if S.pending_open and S.mode == "idle" then
		local pv = VAULTS[S.pending_open]
		if not pv then
			S.pending_open = nil
		else
			local hd = pv.door.h
			local fx, fy = -math.sin(hd), math.cos(hd)
			local rx, ry = math.cos(hd), math.sin(hd)
			local dx, dy = x - pv.door.x, y - pv.door.y
			local ahead, side = dx * fx + dy * fy, dx * rx + dy * ry
			if ahead <= -CFG.open_step_back or math.abs(side) >= 1.3 or dist(x, y, z, pv.door.x, pv.door.y, pv.door.z) > 4 then
				S.pending_open = nil
				local opened = open_door(ped, pv.door, pv)
				if (not opened) and CFG.teleport_fallback and pv.inside then
					nat(N.SET_COORDS, ped, pv.inside.x, pv.inside.y, pv.inside.z, false, false, false, 0.0)
					nat(N.SET_ENTITY_HEADING, ped, pv.inside.h)
				end
			end
		end
	end

	local lines = SLOW.lines
	table.clear(lines)
	STATUS.badges = nil
	WP.drill.want, WP.pc.want, WP.box.want, WP.rack.want = false, false, false, false
	if shop_line then lines[#lines + 1] = shop_line end
	shop_line = nil
	local v, vi, vd = nearest_vault(x, y, z, CFG.alarm_link_radius)

	local at_pc = v and v.pc and not S.alarm_off[vi] and S.mode == "idle" and not SLOW.CODE.on and not SLOW.MIR.on and not MAP.on
		and dist(x, y, z, v.pc.x, v.pc.y, v.pc.z) <= (v.pc.r or CFG.pc_radius) + (HACK.on and 0.8 or 0)
	local at_rack = v and v.server and SLOW.game_on("cctv") and not S.footage_off[vi] and S.mode == "idle" and not HACK.on
		and not SLOW.CODE.on and not SLOW.MIR.on and not MAP.on and math.abs(z - v.server.z) < 1.5
		and dist(x, y, z, v.server.x, v.server.y, v.server.z) <= 1.4
	if at_rack and at_pc and dist(x, y, z, v.pc.x, v.pc.y, v.pc.z) <= dist(x, y, z, v.server.x, v.server.y, v.server.z) + 0.3 then at_rack = false end
	if at_rack then
		at_pc = false
		if world_prompt("rack", vi, v.server, v.server.auto and 0 or 0.6, 0.3, SLOW.try_locked("cctv" .. vi) and "SYSTEM LOCKED" or "WIPE THE RECORDINGS", dt or 0) and not SLOW.try_locked("cctv" .. vi) then
			wp_drop("rack")
			local r = v.server
			if not r.auto then
				nat(N.SET_COORDS, ped, r.x, r.y, r.z, false, false, false, 0.0)
				nat(N.SET_ENTITY_HEADING, ped, r.h or 0.0)
			end
			SLOW.mir_start(ped, { x = r.x, y = r.y, z = r.z, key = "cctv" .. vi }, function()
				S.footage_off[vi] = true
				save_state()
				ACQ.tell("Recordings destroyed", "Cloud CCTV wiped", false, "Recordings destroyed.")
				log_("recordings: wiped with the mirror game, vault " .. vi)
			end)
		end
	end
	if at_pc and HACK.on then
		HACK.t = HACK.t + (dt or 0) / CFG.pc_seconds
		if HACK.t >= 1 then
			HACK.on, HACK.t, HACK.done = false, 0.0, 1.6
			SLOW.type_off(ped)
			S.alarm_off[vi] = true
			save_state()
			log_("alarm disabled at the security PC, vault " .. vi)
		end
	elseif at_pc then
		local locked = SLOW.game_on("alarm") and SLOW.try_locked("alarm" .. vi)
		local pressed = world_prompt("pc", vi, v.pc, v.pc.auto and 0 or 0.5, v.pc.auto and 1.0 or 0.3, locked and "SYSTEM LOCKED" or "DISABLE THE VAULT ALARM", dt or 0)
		if SLOW.game_on("alarm") then
			if not locked and (pressed or (not WP.pc.id and (SLOW.key_just(CFG.key_interact) or pad_just(CFG.pad_interact)))) then
				wp_drop("pc")
				local d = v.pc
				if not d.auto and type(d.h) == "number" then
					nat(N.SET_COORDS, ped, d.x, d.y, d.z, false, false, false, 0.0)
					nat(N.SET_ENTITY_HEADING, ped, d.h)
				end
				SLOW.code_start(ped, { x = d.x, y = d.y, z = d.z, key = "alarm" .. vi }, function()
					S.alarm_off[vi] = true
					save_state()
					HACK.done = 1.6
					log_("alarm disabled with the code game, vault " .. vi)
				end, function()
					nat(N.SET_WANTED, ped, CFG.wanted_on_alarm)
					ACQ.say("Alarm", "Too many failed tries", true)
					log_("code game: three rounds lost, the alarm went off, vault " .. vi)
				end)
			end
		elseif pressed then
			HACK.on, HACK.t, HACK.done = true, 0.0, 0.0
			SLOW.type_on(ped, v.pc)
		elseif not WP.pc.id then
			if (key_name(CFG.key_interact) or pad_down(CFG.pad_interact)) then
				HACK.on, HACK.t, HACK.done = true, 0.0, 0.0
				SLOW.type_on(ped, v.pc)
			else
				lines[#lines + 1] = TR.f("Hold %s: cut the alarm", btn(CFG.key_interact, CFG.pad_interact))
			end
		end
	elseif HACK.on then
		HACK.on, HACK.t = false, 0.0
		SLOW.type_off(ped)
		ACQ.tell("Hack interrupted", "Stay at the desk", true, "Alarm hack interrupted.")
	end

	if SLOW.typing then SLOW.type_tick(ped, dt or 0) end

	if S.mode == "idle" then
		if v and vd <= (v.auto_door and 2.2 or CFG.door_radius) then
			if S.robbed[vi] then
				lines[#lines + 1] = "Vault is open."
			elseif v.money and SLOW.cash_resting(v) then
				lines[#lines + 1] = "This vault is empty. Come back in a few days."
			elseif SLOW.door_open(ped, vi, v, dt or 0) then
				lines[#lines + 1] = "The vault is already open."
			elseif is_jason(ped) and not CFG.jason_can_drill then
				lines[#lines + 1] = "Only Lucia can drill."
			elseif CFG.kit_required and not KIT.drill then
				lines[#lines + 1] = "No drill - see Yasmani"
			elseif CFG.kit_required and KIT.charges < 1 then
				lines[#lines + 1] = "No charges - see Yasmani"
			else
				local pn = CFG.kit_required and KIT.charges or -1
				if pn ~= SLOW.ptext_n then
					SLOW.ptext_n = pn
					SLOW.ptext = CFG.kit_required and TR.n("DRILL THE VAULT (1 CHARGE)", "DRILL THE VAULT (%d CHARGES)", KIT.charges) or TR.t("DRILL THE VAULT")
				end
				local ptext = SLOW.ptext
				local ppressed = drill_prompt(vi, v.door, ptext, dt or 0)
				if not DRILL_P.id then
					lines[#lines + 1] = TR.f("Press %s: drill the vault", btn(CFG.key_drill, CFG.pad_drill))
						.. (CFG.kit_required and "  [" .. KIT.charges .. "]" or "")
				end
				if (ppressed or key_name(CFG.key_drill) or SLOW.pad_val(CFG.pad_drill) > 0.5) then
					if v.auto_door then
						v.door = { x = x, y = y, z = z, h = nat(N.GET_ENTITY_HEADING, ped) or 0.0 }
						v.auto_door = nil
						save_vaults()
					end
					if v.door.z then
						nat(N.SET_COORDS, ped, v.door.x, v.door.y, v.door.z, false, false, false, 0.0)
					end
					nat(N.SET_ENTITY_HEADING, ped, v.door.h)
					local placed_start = false
					do
						local sx, sy, sz = nat(N.GET_ENTITY_COORDS, ped, true)
						if type(sx) == "number" then
							LAST_HIT = nil
							DOOR_RAY_FLAGS = -1
							find_door(ped, { x = sx, y = sy, z = sz, h = v.door.h })
							DOOR_RAY_FLAGS = nil
							local hp = LAST_HIT
							if hp and (hp[1] ~= 0 or hp[2] ~= 0) then
								local dx, dy = hp[1] - sx, hp[2] - sy
								local d = math.sqrt(dx * dx + dy * dy)
								log_(string.format("start: door surface %.2f m ahead", d))
								if d > 0.05 and d < 3.0 then
									local want = (CFG.kneel_dist or 0.5) + (is_jason(ped) and 1.14 or CFG.walk_in)
									local k = want / d
									nat(N.SET_COORDS, ped, hp[1] - dx * k, hp[2] - dy * k, sz, false, false, false, 0.0)
									nat(N.SET_ENTITY_HEADING, ped, v.door.h)
									placed_start = true
								end
							end
						end
					end
					do
						local before = nat(N.GET_SELECTED_WEAPON, ped)
						local unarmed = nat(N.UNARMED_HASH, ped)
						if type(unarmed) ~= "number" or unarmed == 0 then unarmed = 0xA2719263 end
						if type(before) == "number" and before ~= unarmed then
							nat(N.SET_CURRENT_WEAPON, ped, unarmed, true, 0, false, false, 0)
							log_(string.format("holster: weapon 0x%08X -> 0x%08X", before,
								tonumber(nat(N.GET_SELECTED_WEAPON, ped)) or 0))
						end
					end
					S.mode = "drilling"
					S.vault = vi
					use_drill_fit(v)
					mg_reset()
					if S.progress_vi ~= vi then S.progress, S.progress_vi = 0.0, vi end
					if CFG.drill_anim and CFG.anim_back ~= 0 and not placed_start then
						local bx, by, bz = nat(N.OFFSET_IN_WORLD, ped, 0.0, -CFG.anim_back, 0.0)
						if type(bx) == "number" then
							nat(N.SET_COORDS, ped, bx, by, bz, false, false, false, 0.0)
							nat(N.SET_ENTITY_HEADING, ped, v.door.h)
						end
					end
					do
						local ax, ay, az = nat(N.GET_ENTITY_COORDS, ped, true)
						ANCHOR = type(ax) == "number" and { x = ax, y = ay, z = az, h = v.door.h } or nil
					end
					if play_drill_anim(ped) then
						spawn_drill_prop(ped)
					else
						nat(N.SCENARIO, ped, CFG.weld_scenario, -1, true, 0, v.door.h, false)
					end
					log_(string.format("drilling started at vault %d (anim=%s)", vi, tostring(ANIM_STATE.playing)))
				end
			end
		end
	elseif S.mode == "drilling" then
		local cur = VAULTS[S.vault]
		local lh = ANCHOR and ANCHOR.h or ANIM_STATE.heading
		if CFG.lock_heading and lh and ANIM_STATE.playing then
			local now = nat(N.GET_ENTITY_HEADING, ped)
			if type(now) == "number" then
				local d = math.abs((now - lh + math.pi) % (2 * math.pi) - math.pi)
				if d > 0.05 then
					nat(N.SET_ENTITY_HEADING, ped, lh)
					ANIM_STATE.drift_n = (ANIM_STATE.drift_n or 0) + 1
					if ANIM_STATE.drift_n % 60 == 1 then
						local back = nat(N.GET_ENTITY_HEADING, ped)
						log_(string.format("lucia heading: drifted %d deg, after reset %s", math.floor(math.deg(d) + 0.5),
							type(back) == "number" and string.format("%d deg off", math.floor(math.deg(math.abs((back - lh + math.pi) % (2 * math.pi) - math.pi)) + 0.5)) or "?"))
					end
				end
			end
		end
		if not cur or dist(x, y, z, cur.door.x, cur.door.y, cur.door.z) > CFG.cancel_radius then
			stop_drilling(ped, "Drilling stopped - you moved away.")
		elseif key_name("BACK") or key_name(CFG.key_stop) or pad_just(CFG.pad_stop) then
			stop_drilling(ped, "Drilling stopped.")
		elseif CFG.drill_minigame then
			local mg_line = mg_tick(dt or 0)
			if not (UI and CFG.native_gauges) then lines[#lines + 1] = mg_line end
			snd_listener()
			PROP.fresh = nil
			if MG.jammed_now then
				MG.jammed_now = false
				snd_stop()
				snd_once("drill_jam")
			end
			local inside = MG.ina and MG.inb
			local want = inside and "drill_run" or "drill_strain"
			if want == SND.want then
				SND.hold = (SND.hold or 0) + (dt or 0)
			else
				SND.want, SND.hold = want, 0
			end
			if MG.jam > 0 then
				snd_loop("")
			elseif SND.cur == "" then
				snd_loop("drill_run")
			elseif SND.hold >= CFG.sound_switch_delay then
				snd_loop(want)
			else
				snd_loop(SND.cur)
			end
			shake_drill(MG.jam <= 0)
			if S.progress >= 1.0 then open_vault(ped, S.vault) end
		elseif (key_name(CFG.key_interact) or pad_down(CFG.pad_interact)) then
			S.progress = math.min(1.0, S.progress + (dt or 0) / (CFG.drill_seconds * (CFG.mg_easy_mode and 0.6 or 1)))
			SLOW.hold_paused, SLOW.hold_t = false, 0.3
			snd_listener()
			PROP.fresh = nil
			snd_loop("drill_run")
			shake_drill(true)
			if S.progress >= 1.0 then open_vault(ped, S.vault) end
		else
			SLOW.hold_paused, SLOW.hold_t = true, 0.3
			snd_loop("")
		end
	end

	local bv, bvi, bd = nearest_vault(x, y, z, CFG.leave_radius)
	local hold_now = false
	do
		local want = bv ~= nil and bd <= CFG.bank_radius and S.alarm_off[bvi] == true
		GUARD.t = GUARD.t + (dt or 0)
		if want and (not GUARD.on or GUARD.t >= 2.0) then
			GUARD.on, GUARD.t, GUARD.n = true, 0.0, GUARD.n + 1
			pcall(vise.storage.set, "alarm_guard", GUARD.n)
		elseif not want and GUARD.on then
			GUARD.on = false
			pcall(vise.storage.set, "alarm_guard", 0)
		end
	end
	if bv and bd <= CFG.bank_radius then
		if bv.server and not S.footage_off[bvi] and not SLOW.game_on("cctv") and SCAN_ACC + (dt or 0) >= 0.5 then
			local ent = S.server_ent[bvi]
			if not bv.server.auto and not S.server_looked[bvi] and not (ent and vise.native.handle_valid(ent)) then
				S.server_looked[bvi] = true
				ent = find_server(ped, bv)
				S.server_ent[bvi] = ent
			end
			if ent and nat(N.DAMAGED_BY_PED, ent) == true then
				S.footage_off[bvi] = true
				save_state()
				ACQ.tell("Recordings destroyed", "Cloud CCTV wiped", false, "Recordings destroyed.")
				log_("recordings: server entity damaged")
			end
		end
		if not S.footage_off[bvi] and not SLOW.game_on("cctv") and nat(N.SHOOTING, ped) == true then
			local m, hp = aim_ray(ped)
			local ms = type(m) == "string" and ("0x" .. string.upper(string.sub(m, 3))) or nil
			local is_rack = false
			for _, k in ipairs(RACK_KEYS) do if ms == k then is_rack = true end end
			local sv = bv.server
			if not is_rack and hp and sv and sv.hit and not sv.auto
				and dist(hp.x, hp.y, hp.z, sv.hit.x, sv.hit.y, sv.hit.z) <= 1.0 then is_rack = true end
			if (S.shot_log_t or 0) <= 0 then
				S.shot_log_t = 1.0
				log_(string.format("shot in bank: hit model %s at (%s)", tostring(ms),
					hp and string.format("%.1f, %.1f, %.1f", hp.x, hp.y, hp.z) or "-"))
			end
			if is_rack then
				S.footage_off[bvi] = true
				save_state()
				ACQ.tell("Recordings destroyed", "Cloud CCTV wiped", false, "Recordings destroyed.")
				log_("recordings: shot the server rack (" .. tostring(ms) .. ")")
			end
		end
		S.shot_log_t = (S.shot_log_t or 0) - (dt or 0)
		if S.robbed[bvi] and CFG.locker_fill > 0 then
			SLOW.fill_shot_t = (SLOW.fill_shot_t or 0) - (dt or 0)
			if SLOW.fill_shot_t <= 0 and nat(N.SHOOTING, ped) == true then
				SLOW.fill_shot_t = 0.1
				local m, hp = aim_ray(ped)
				if hp and type(m) == "string" and "0x" .. string.upper(string.sub(m, 3)) == SLOW.FILL.wall then SLOW.fill_shot(hp) end
			end
			SLOW.fill_tick(ped, x, y, z, dt or 0)
		end
		local w = nat(N.GET_WANTED, ped)
		local wit = nat(N.WITNESSES, ped) == true
		if type(w) == "number" and (w ~= S.last_wanted or wit ~= S.last_wit) then
			log_(string.format("bank: wanted %s -> %d, witnesses active=%s, score=%s, alarm %s",
				tostring(S.last_wanted), w, tostring(wit), tostring(nat(N.WANTED_SCORE, ped)),
				S.alarm_off[bvi] and "cut" or "armed"))
			S.last_wanted, S.last_wit = w, wit
		end
		if S.alarm_off[bvi] and not wit and CFG.hold_wanted then
			if not GUARD.hold then
				local m = nat(N.GET_MAX_WANTED)
				GUARD.max = (type(m) == "number" and m > 0) and m or 5
				GUARD.hold = true
				log_(string.format("bank: wanted cap held at 0 (was %d)", GUARD.max))
			end
			nat(N.SET_MAX_WANTED, 0)
			hold_now = true
			if not bv.big then
				GUARD.c = (GUARD.c or 0) - (dt or 0)
				if GUARD.c <= 0 then
					GUARD.c = 2.0
					SLOW.LOGQ = true
					pcall(SLOW.clean_crimes, ped, "the alarm is cut")
					SLOW.LOGQ = nil
				end
			end
		end
		if S.alarm_off[bvi] and type(w) == "number" and w > 0 and not wit then
			nat(N.CLEAR_WANTED, ped)
			if not S.cleared_once then
				S.cleared_once = true
				log_("the alarm is cut - nobody could raise it (cleared)")
			end
		elseif wit then
			S.cleared_once = false
		end
		if in_bank_interior(bvi, bv, x, y, z) then
			if CFG.status_badges and UI then
				SLOW.badges.alarm = not S.alarm_off[bvi]
				SLOW.badges.cctv = (not S.footage_off[bvi]) and bv.server ~= nil
				SLOW.badges.drill = CFG.kit_required and (KIT.drill and KIT.charges or -1) or nil
				STATUS.stars = type(w) == "number" and w > 0
				STATUS.badges = SLOW.badges
			else
				lines[#lines + 1] = { "Alarm", S.alarm_off[bvi] and "Cut" or "Armed", not S.alarm_off[bvi] }
				lines[#lines + 1] = { "Cloud CCTV", S.footage_off[bvi] and "Wiped" or (bv.server and "Recording" or "Not mapped"),
					not S.footage_off[bvi] }
				if CFG.kit_required then
					lines[#lines + 1] = KIT.drill and { "Drill charges", tostring(KIT.charges), KIT.charges < 1 }
						or { "Drill", "None", true }
				end
			end
		end
	end
	SLOW.t += (dt or 0)
	local slow = SLOW.t >= 0.25
	if slow then
		SLOW.t = 0.0
		if #OPENED > 0 then SLOW.shut_far(lx, ly, lz) end
		if next(SLOW.TRY) then SLOW.try_far(x, y, z) end
		if vi and SLOW.shut[vi] and vd < 40 then SLOW.shut_near(vi, vd) end
	end
	for pass = 1, slow and 2 or 0 do
		local tbl = pass == 1 and S.alarm_off or S.footage_off
		for i, on in pairs(tbl) do
			local fv = VAULTS[i]
			if on and fv and dist(lx, ly, lz, fv.door.x, fv.door.y, fv.door.z) > CFG.leave_radius * 2 then
				tbl[i] = nil
				save_state()
			end
		end
	end
	for i, done in pairs(slow and S.robbed or EMPTY_LINES) do
		local rv = VAULTS[i]
		if done and rv and dist(lx, ly, lz, rv.door.x, rv.door.y, rv.door.z) > CFG.leave_radius then
			S.robbed[i] = nil
			if CFG.heist_on then SLOW.breach_soon() end
			SLOW.fill_clear()
			if S.footage_off[i] then
				SLOW.absolve_wait = true
				SLOW.close_bank(i)
				ACQ.tell("Clean getaway", "The cameras have nothing on you", false, "Clean getaway - the cameras have nothing on you.")
			else
				ACQ.tell("Getaway", "But the cameras recorded you", true, "Getaway - but the cameras recorded you.")
			end
		end
	end

	if SLOW.absolve_wait and slow then SLOW.absolve_tick(ped) end
	if (SLOW.clean_left or 0) > 0 then SLOW.clean_again(ped, dt or 0) end

	SCAN_ACC = SCAN_ACC + (dt or 0)
	if SCAN_ACC >= 0.5 then
		SCAN_ACC = 0.0
	end

	if GUARD.hold and not hold_now and not waits then
		GUARD.hold = false
		if next(S.footage_off) ~= nil and nat(N.WITNESSES, ped) ~= true then
			SLOW.clean_crimes(ped, "leaving the bank")
			SLOW.clean_left = 15
		end
		nat(N.SET_MAX_WANTED, GUARD.max)
		log_(string.format("bank: wanted cap back to %d", GUARD.max))
	end
	if CFG.heist_on and SLOW.BIG.open and SLOW.heist_near(x, y) then pcall(SLOW.big_badges, x, y, z) end
	S.hud_lines = lines
	STATUS.lines = lines
	for slot, P in WP do
		if not P.want and P.id then wp_drop(slot) end
	end
end)

if UI then pcall(function() UI.hud(function(_dt: number) SLOW.guide_draw(UI.draw) SLOW.code_draw(UI.draw) SLOW.mir_draw(UI.draw) if CFG.heist_on then SLOW.wire_draw(UI.draw) SLOW.bang_draw(UI.draw) end end) end) end

load_vaults()
load_state()
pcall(vise.storage.set, "alarm_guard", 0)
load_kit()
load_drill_fit()
vise.on_unload(function(reason)
	if GUARD.hold and vise.native.available() then
		pcall(vise.native.call, N.SET_MAX_WANTED[1], N.SET_MAX_WANTED[2], GUARD.max)
	end
	if vise.native.available() then
		for i = 1, #OPENED do
			local r = OPENED[i]
			if r.hidden or r.hold then
				pcall(vise.native.call, N.SET_COLLISION[1], N.SET_COLLISION[2], r.ent, true, true, true)
				pcall(vise.native.call, N.SET_VISIBLE[1], N.SET_VISIBLE[2], r.ent, true)
			end
		end
	end
	if CFG.heist_on and vise.native.available() then
		pcall(SLOW.mark_drop)
		pcall(SLOW.nat_say, 0, false)
		local lucia = player()
		if lucia then pcall(SLOW.heist_pack, lucia, false) end
	end
	if PROP.ent and vise.native.available() then
		pcall(SLOW.kill, PROP.ent)
	end
	if vise.native.available() then
		local busy = HAND.ent ~= nil
		for _, h in ipairs({ COUNTER.ent, HAND.ent }) do
			pcall(SLOW.kill, h)
		end
		local ped = busy and player() or nil
		if ped then pcall(vise.native.call, N.CLEAR_TASKS[1], N.CLEAR_TASKS[2], ped, false, false) end
	end
	if S.mode == "drilling" and vise.native.available() then
		local ped = player()
		if ped then pcall(vise.native.call, N.CLEAR_TASKS[1], N.CLEAR_TASKS[2], ped, false, false) end
	end
end)
vise.log(string.format("[bhm] Bank Heist Mod v%s loaded (%s build). %d vault(s).%s%s", MOD_VERSION,
	RELEASE and "public" or "dev", #VAULTS, CFG.mapping_menu and (" " .. CFG.map_key .. ": mapping menu.") or "",
	CFG.dev_keys and " Ctrl+Numpad7 save door spot, 8 save server spot, 1 save security PC spot, 6 find alarm box, 3 flip swing, 9 forget, 0 reset this bank, + Yasmani counter, - test kit, * reset robbery cooldown." or ""))
