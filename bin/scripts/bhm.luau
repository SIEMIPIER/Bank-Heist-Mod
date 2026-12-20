-- bhm.luau — Bank Heist Mod: rob the 8 bank vaults of Leonida yourself (VISE Luau script, GTA VI 1.0.2.1, single player)
-- Copyright (c) 2026 the Bank Heist Mod authors. MIT License (see LICENSE). Needs VISE 0.6.0; the vault alarm hook is bhm-alarm-guard.asi.

local RELEASE = true
local MOD_VERSION = "1.0.1"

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
	drill_minigame = true,         -- the drill minigame; false = just hold E
	mg_seconds = 40.0,             -- drilling time with both needles in their zones the whole time
	mg_zone = 0.34,                -- size of the pink zones (part of the gauge)
	mg_drift = 0.05,               -- how fast the zones wander
	mg_rise = 0.40,                -- needle speed up while its button is held
	mg_fall = 0.28,                -- needle speed down while it is not
	mg_heat_up = 0.15,             -- heat per second for each needle outside its zone
	mg_heat_down = 0.20,           -- cooling per second while both needles are inside
	mg_jam_seconds = 3.0,          -- full heat jams the drill this long and costs 10 % progress
	status_badges = true,          -- bank status as round badges at the top right (they go away when done); false = the old rows
	badge_dx = 0,                  -- move the badge row left (+) / right (-) in screen units
	badge_dy = 0,                  -- move the badge row down (+) / up (-) in screen units
	native_gauges = true,          -- drill gauges in the game's own HUD style (game glow + buttons); false = the old dials
	mg_mouse = false,              -- also use the mouse buttons (off: the left button would fire a weapon in hand)
	key_ring_left = "Q",           -- presses the left drill ring
	key_ring_right = "E",          -- presses the right drill ring
	key_stop = "X",                -- stops drilling (Backspace always works too)
	key_drill = "F",               -- starts the drill at the door (the game's prompt works as well)
	mg_pad_follow = 3.0,           -- how fast a needle follows its controller trigger
	drill_sound = true,            -- drill sounds (scripts\bhm_sounds\)
	drill_sound_volume = 1.0,      -- drill sound volume
	sound_switch_delay = 0.6,      -- seconds in / out of the pink zone before the drill sound changes
	drill_shake = 0.004,           -- how much the drill vibrates while it runs, in metres (0 = off)
	hold_wanted = true,            -- in a bank whose alarm you cut, no wanted stars at all (unless a witness calls)
	jason_can_drill = false,       -- true lets Jason drill the vault too (UNTESTED: the drill clips are made for Lucia)
	kit_required = true,           -- drilling needs Yasmani's vault kit and one charge per vault
	kit_after_story = true,        -- Yasmani only gets in touch once the story mission VCIA Takedown is done
	kit_gift_charges = 2,          -- charges that come with the kit
	charge_price = 2500,           -- price of one pack of charges
	charges_per_pack = 2,          -- charges in one pack
	charge_packs = { { 2, 2500 }, { 4, 4800 }, { 8, 9000 } }, -- Yasmani's list: { charges, price }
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
for _, k in ipairs({ "key_ring_left", "key_ring_right", "key_stop", "key_drill" }) do
	CFG[k] = string.upper(tostring(CFG[k] or ""))
end

local CASH_KEYS = {
	"0x4AC0C875D0CA22B7", "0x6AEB78E1D02E5460", "0x7B6FEE9FCA26241B", "0x8670CFF00E6A21A2",
	"0x12607DC663ABA62B", "0x553E0B96439B7133", "0xA58F01EEDEA115E1", "0x36B249628227C613",
	"0x835467D409DEC45F", "0xA696888355E27D7A",
}
local ALARM_KEY = "0x27BFB245D173436E"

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
	ADD_CASH = { "VISE::_ADD_CASH", "u32,i64->i64" },
	CREATE_OBJECT = { "VISE::_CREATE_OBJECT", "u64,v3,b->i32" },
	REQ_MODEL = { "0x9DB903CF05D701C5", "u64,b->" },
	MODEL_LOADED = { "0x622A2E49ED7C4747", "u64->b" },
	OFFSET_IN_WORLD = { "ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS", "h,v3->v3" },
	DELETE_OBJECT = { "OBJECT::DELETE_OBJECT", "buf->" },
	ENTITY_EXISTS = { "ENTITY::DOES_ENTITY_EXIST", "h->b" },
	NEAREST_SITE = { "0x9CC1940246AC4957", "v3,f32,b,b->u32" },
	RESET_SITE = { "0xEF59D745E01C1081", "u32->" },
	SET_VISIBLE = { "0x37B27ED0E86B4B03", "h,b->" },
	SET_COLLISION = { "0xF6BAC47309907DF6", "h,b,b,b->" },
}

local LOGN = 0
local function log_(msg: string): ()
	LOGN = LOGN + 1
	if LOGN > 8 then return end
	vise.log("[bhm] " .. msg)
end

local function nat(entry, ...)
	local ok, a, b, c = pcall(vise.native.call, entry[1], entry[2], ...)
	if not ok then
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

local function load_vaults(): ()
	local ok, saved = pcall(vise.storage.get, "vaults")
	saved = (ok and type(saved) == "table") and saved or {}
	VAULTS = {}
	for _, b in ipairs(BUILTIN) do VAULTS[#VAULTS + 1] = b end
	for _, sv in ipairs(saved) do
		local merged = false
		if type(sv) == "table" and sv.door then
			for i, b in ipairs(VAULTS) do
				if dist(sv.door.x, sv.door.y, sv.door.z, b.door.x, b.door.y, b.door.z) < 10 then
					for k, val in pairs(b) do if sv[k] == nil then sv[k] = val end end
					VAULTS[i] = sv
					merged = true
					break
				end
			end
			if not merged then VAULTS[#VAULTS + 1] = sv end
		end
	end
end

local function save_vaults(): ()
	pcall(vise.storage.set, "vaults", VAULTS)
end

local function nearest_vault(x: number, y: number, z: number, maxd: number)
	local best, bi, bd = nil, nil, maxd
	for i = 1, #VAULTS do
		local d = VAULTS[i].door
		local dd = dist(x, y, z, d.x, d.y, d.z)
		if dd < bd then best, bi, bd = VAULTS[i], i, dd end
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
		pcall(UI.input.bind, "extra", { "E" }, { "Y" }, "E", "Y")
	end
end
local OBJ: any = nil
local PANEL: any = nil
local STATUS = { lines = {} :: { any }, badges = nil :: any, badge_h = 0, preview = false }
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
					text, warn = tostring(r[1]) .. "   " .. tostring(r[2]), r[3]
				else
					text, warn = tostring(r), false
				end
				text = string.gsub(text, "%.$", "")
				local o = { size = size, face = "condensed", capline = true, tracking = 1.1, align = "right",
					color = warn and C.pink or { 240, 240, 244, 1 } }
				local sh = table.clone(o)
				sh.color = { 0, 0, 0, 0.6 }
				UI.text(string.upper(text), right + 1.5, ry + 1.5, sh)
				UI.text(string.upper(text), right, ry, o)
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
		UI.hud(function(dt: number)
			local st = STATUS.badges
			if STATUS.preview then st = { alarm = true, cctv = true, drill = 2 } end
			local want = {
				alarm = st ~= nil and st.alarm == true,
				cctv = st ~= nil and st.cctv == true,
				drill = st ~= nil and st.drill ~= nil,
			}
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
			for _, k in { "drill", "cctv", "alarm" } do
				local a = B.a[k]
				if a > 0.01 then
					local charges = st and st.drill
					local disc = (k == "drill" and type(charges) == "number" and charges > 0) and GREY or RED
					local function fa(c: any): any return { c[1], c[2], c[3], (c[4] or 1) * a } end
					Draw.shape("circle", x, y, size, size, fa(RIM))
					Draw.shape("circle", x + 2, y + 2, size - 4, size - 4, fa(disc))
					local gs = size * 0.78
					if p then
						local u, v = (CELL[k] % 2) / 2, (CELL[k] // 2) / 2
						Draw.image(p, x + (size - gs) / 2, y + (size - gs) / 2, gs, gs, fa(WHITE), { u, v, u + 0.5, v + 0.5 })
					end
					if k == "drill" and type(charges) == "number" then
						local cs = 14
						local chx, chy = x + size - cs + 3, y + size - cs + 3
						Draw.shape("circle", chx, chy, cs, cs, fa(RIM))
						Draw.shape("circle", chx + 1.5, chy + 1.5, cs - 3, cs - 3, fa(WHITE))
						Draw.text(charges < 0 and "-" or tostring(charges), chx + cs / 2, chy + cs / 2 - 4.5,
							{ size = 9 / 0.7, face = "heavy", align = "center", capline = true, color = fa(RIM) })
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
local WP: { [string]: any } = {
	drill = { id = nil, vi = 0, text = "", want = false, failed = 0.0 },
	pc = { id = nil, vi = 0, text = "", want = false, failed = 0.0 },
	kit = { id = nil, vi = 0, text = "", want = false, failed = 0.0 },
	box = { id = nil, vi = 0, text = "", want = false, failed = 0.0, pos = nil :: any },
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
	ACQ.m.title, ACQ.m.sub, ACQ.m.warn = string.upper(title), sub and string.upper(sub) or "", warn == true
	ACQ.m.t = ACQ.m.len
end

local function toast(msg: string): ()
	log_(msg)
	if UI then
		local ok = pcall(function()
			if OBJ then OBJ:set(msg, 5) else OBJ = UI.objective(msg, { time = 5 }) end
		end)
		if ok then return end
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
local SHOP_SIGN_KEY = "0xD16EBA59C87C85CD"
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
	end
	local ok2, sh = pcall(vise.storage.get, "shop")
	if ok2 and type(sh) == "table" and type(sh.x) == "number" then SHOP = sh end
	if SHOP == nil or SHOP.sign then SHOP = { x = -1220.53, y = 84.14, z = 1.06 } end
end

local function notice(title: string, text: string): ()
	local shown = false
	if UI then
		local okn, id = pcall(UI.notify, text, { title = title, seconds = 8 })
		shown = okn and id ~= false and id ~= nil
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
			vise.audio.play_at("bhm_sounds/drill_start.wav", px, py, pz, { near = 2, far = 20, volume = 0.8 })
		end
	end)
	if UI then
		ACQ.title, ACQ.sub = "VAULT KIT ACQUIRED", string.format("DRILL + %d CHARGES", CFG.kit_gift_charges)
		ACQ.t = ACQ.len
	else
		toast(string.format("Got the **vault drill** and **%d charges**.", CFG.kit_gift_charges))
	end
end

local function yas_buy(i: number): ()
	local pack = CFG.charge_packs[i]
	if not pack then return end
	local n, price = pack[1], pack[2]
	local bal = nat(N.ADD_CASH, WALLET, 0)
	if type(bal) ~= "number" or bal < 0 then
		ACQ.tell("Purchase failed", "Could not read your cash", true, "Could not read your cash.")
	elseif bal < price then
		yas_say("That's " .. money(price) .. ". Come back when you got it.")
		ACQ.tell("Not enough cash", money(price) .. " needed", true, "Not enough cash: " .. money(price) .. " needed.")
	else
		local after = nat(N.ADD_CASH, WALLET, -price)
		if type(after) == "number" and after >= 0 then
			KIT.charges = KIT.charges + n
			save_kit()
			yas_say("Pleasure doing business.")
			ACQ.tell(string.format("%d drill charges bought", n), string.format("You have %d", KIT.charges), false,
				string.format("Bought %d charges. You have %d.", n, KIT.charges))
		else
			ACQ.tell("Purchase failed", nil, true, "The purchase did not go through.")
		end
	end
end

local function yas_shop_close(): ()
	if YAS.packs then
		for _, h in ipairs(YAS.packs) do pcall(function() h:hide() end) end
	end
	YAS.list = nil
end

local function yas_game_list(): boolean
	local rows = {}
	for _, pk in ipairs(CFG.charge_packs) do
		rows[#rows + 1] = string.format("%d Drill Charges   %s", pk[1], money(pk[2]))
	end
	rows[#rows + 1] = "Leave"
	local g = (vise :: any).gameui
	if type(g) == "table" and type(g.text_set) == "function" then
		local hashed, all = {}, true
		for i, words in ipairs(rows) do
			local hsh = vise.joaat("bhm_charge_row_" .. i)
			local okt, set = pcall(g.text_set, hsh, string.upper(words))
			if okt and set ~= false and set ~= nil then hashed[i] = hsh else all = false break end
		end
		if all then
			rows = hashed
		else
			log_("charges list: text_set refused - trying the label route")
		end
	end
	local ok, h, why = pcall(UI.list, {
		rows = rows,
		on_select = function(i: number)
			YAS.list = nil
			if i <= #CFG.charge_packs then yas_buy(i) end
		end,
		on_back = function() YAS.list = nil end,
	})
	if ok and h then
		YAS.list = h
		return true
	end
	log_("charges list: the game's list did not open (" .. tostring(ok and why or h) .. ") - using the hint rows")
	return false
end

local function yas_open_list(): ()
	if not UI or YAS.list then return end
	if yas_game_list() then
		yas_say(string.format("What you need? You got %d charge%s left.", KIT.charges, KIT.charges == 1 and "" or "s"))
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
				YAS.packs[i] = UI.hold(act, string.format("%d Drill Charges   %s", pk[1], money(pk[2])), {
					time = 0.5, block = true, cap_top = up - (n - i + 1) * gap,
					on_done = function()
						yas_shop_close()
						yas_buy(i)
					end,
				})
			end
			YAS.packs[n + 1] = UI.hold("back", "Leave", { time = 0.3, block = true, cap_top = up, on_done = yas_shop_close })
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
	yas_say(string.format("What you need? You got %d charge%s left.", KIT.charges, KIT.charges == 1 and "" or "s"))
end

local function yas_tick(near: boolean, at_spot: boolean, buy_hold: boolean): ()
	if not UI then return end
	pcall(function()
		local up = (UI.look.hints.cap_top or 991) - 220
		YAS.take = YAS.take or UI.hold("extra", "Take the Vault Kit", { time = 1.0, on_done = yas_give, cap_top = up })
		YAS.buy = YAS.buy or UI.hold("extra", "Buy Drill Charges", { time = 0.6, on_done = yas_open_list, cap_top = up })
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
		if not near and YAS.list == "packs" then yas_shop_close() end
	end)
end

local PHONE_CANDIDATES = { 0x7F8BA80D, 0x86F5101F, 0x03731E31, 0x810F3C3C }

local function phone_words(hash: number): boolean
	local ok, shown = pcall(vise.native.call, "VISE::_SET_TEXT_LABEL", "u32,str->b", hash, CFG.yasmani_words)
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

local function is_jason(ped): boolean
	local m = nat(N.GET_ENTITY_MODEL, ped)
	return type(m) == "string" and string.upper(string.sub(m, 3)) == string.upper(string.sub(CFG.jason_model, 3))
end

local function cash_nearby(x: number, y: number, z: number): boolean
	for i = 1, #CASH_KEYS do
		if nat(N.OBJ_EXISTS, x, y, z, CFG.vault_scan_radius, CASH_KEYS[i], false) == true then return true end
	end
	return false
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
	local rad = door.h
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

local DOOR_MODELS = {
	{ "am_door_garage", "0x9C37E9F4E5833557" },
	{ "am_door_roller", "0x86FE967535285182" },
	{ "am_door_sliding", "0xCE7FC20A759FC5E7" },
	{ "am_door_standard", "0xD6959CDA0DD448C6" },
	{ "am_gates", "0x4AA759E6320D4498" },
	{ "am_ld_doors", "0xE2DE0DB948AC249F" },
	{ "am_outdoor_market", "0x62CAA7FDAB7F86D1" },
	{ "beltattachmentoutdoors_mr1_000_large_ws02_full", "0x11375730C467A530" },
	{ "beltattachmentoutdoors_mr1_001_regular_ws02_full", "0x0FC243A97C8DB2E4" },
	{ "char_birdbounds_frigatebird_magnificent_m_fullbody", "0x899A7013642EEBDB" },
	{ "cover_prop_am_door_com_22a_r", "0xF9B720DF9E27E5BE" },
	{ "cover_prop_am_door_com_25a_l", "0x2BB6727E757760D8" },
	{ "cover_prop_am_door_com_25a_r", "0x947B638FCC867D7C" },
	{ "cover_prop_am_door_tw4_26_01a_l", "0xFEDAF0B449BC04DC" },
	{ "cover_prop_am_door_tw4_26_01a_r", "0x080469D123C04919" },
	{ "cover_tailgater2", "0x0409D7C85B8BBD85" },
	{ "crb_frigatebird_magnificent_m_00", "0xC5B27CA43A97C6F4" },
	{ "cti_cbn_vault", "0x87AA89B752FE822E" },
	{ "des_bhf_lobby_door", "0xEDB5809441D49D3F" },
	{ "des_bhf_vault_door", "0x6EC44BB10AD2565C" },
	{ "des_bhf_vault_door_01", "0x8D06F37491CEF0E8" },
	{ "des_ctb_lobby_door_exp", "0xC0F9D71BEFB523C9" },
	{ "int_doors", "0x6C42E5530901C884" },
	{ "mint_bk04_elevator_door_01c", "0xE08AD6F1C16DE187" },
	{ "mint_door_17a_1m1_xx_b", "0x252D2BF31E12FA63" },
	{ "mint_door_18a_1m1_xx_b", "0x4BFF2391B9657820" },
	{ "mint_door_26a_1m1_xx_b", "0x70B74A41EA47B688" },
	{ "mint_door_36a_1m1_ba_l", "0x08E1F158169DC630" },
	{ "mint_door_36a_1m1_ba_r", "0x9F389B8A69AD32E7" },
	{ "mint_door_44a_1m1_xx_b", "0x94D6BAA013909836" },
	{ "mint_door_refrigeration_02b_1m1_xx", "0x4F6ADF30E319945A" },
	{ "mint_door_shutter_tw7_12_bnk_1_gf", "0x4CB8ABF988FFE865" },
	{ "mint_elevator_door_modern_02b", "0x01B8BC8CA5326679" },
	{ "modular_doorframes", "0x2E346E66CAD0562D" },
	{ "modular_doors", "0x8784FCE1785FE5E5" },
	{ "p_trapdoor01x", "0xDA27C88883F52A49" },
	{ "prefab_am_cargo_ship_door_dyn_01", "0xFF8B3C49FAA991E9" },
	{ "prop_am_animal_dog_cagedoor_01a", "0xE9754CAF9C2B2D95" },
	{ "prop_am_beach_bars_dip_01d", "0x06156833817CD77B" },
	{ "prop_am_beach_bars_dip_01e", "0x895EB0F76EC7B87E" },
	{ "prop_am_beach_bars_high_01a", "0x24E0E71D551E14E7" },
	{ "prop_am_beach_bars_mid_01a", "0x71CA11CA651AEFE5" },
	{ "prop_am_bk04_elevator_door_02a", "0xA36586E7B3F15B5E" },
	{ "prop_am_door_com_02a_l", "0xCF0F0610626FD0A9" },
	{ "prop_am_door_com_02a_r", "0xF25EB6A343133AA9" },
	{ "prop_am_door_com_03f_l", "0xCE3B32D4ED27E198" },
	{ "prop_am_door_com_03g_r", "0x6A4FE27D79DD3E99" },
	{ "prop_am_door_com_06c_l", "0x7B6E08300AED684D" },
	{ "prop_am_door_comind_06a_l", "0x54494278F1494936" },
	{ "prop_am_door_gar_03a_3m5x3mx4m5_break", "0x585DF4406F501061" },
	{ "prop_am_door_gasstation_01a_l", "0x62A06E0825339F3C" },
	{ "prop_am_door_gasstation_01a_r", "0xCA37643376C69D5A" },
	{ "prop_am_door_gasstation_02a_l", "0x14AA7EB5DB91F924" },
	{ "prop_am_door_gasstation_02a_r", "0xAF62263A2CE1DAFE" },
	{ "prop_am_door_hangar_02a_l", "0x3685F787CC17C26D" },
	{ "prop_am_door_hangar_02a_r", "0xA71D764C1D1A2EF1" },
	{ "prop_am_door_hangar_03a_l", "0xBB30E8034B39C5D2" },
	{ "prop_am_door_hangar_04a_l", "0x0B9A2CBB6BDA8AE3" },
	{ "prop_am_door_hangar_04a_r", "0xDF673116CE4CCA2D" },
	{ "prop_am_door_ind_01a_5mx3m5x4m", "0x7309DD609E69DE25" },
	{ "prop_am_door_jason_slidingrear_01a_frame", "0x7959EB5E944C4D8D" },
	{ "prop_am_door_res_07a_l", "0x4FD0B9CBD823A381" },
	{ "prop_am_door_res_11a_l", "0x4D53FCDD84539A68" },
	{ "prop_am_door_res_11a_r", "0x3496632E0A5568FA" },
	{ "prop_am_door_res_16a_l", "0x91104864D77BEF96" },
	{ "prop_am_door_rollerswitch_01a", "0x776E58FB11B76E15" },
	{ "prop_am_door_slidingc_01a_l", "0x3D67043AD276FBD5" },
	{ "prop_am_door_slidingc_01a_r", "0xA054B50BF8B62DE9" },
	{ "prop_am_door_slidingd_01a_l", "0x9B7B72FB6EB8DBD0" },
	{ "prop_am_door_slidingd_01a_r", "0x3E4CCEF994E09B86" },
	{ "prop_am_door_tr_abi_18_hangar_01a_l", "0x1A0E0867692C3BCC" },
	{ "prop_am_door_tr_abi_18_hangar_01a_r", "0xB5B1F10E31EA793F" },
	{ "prop_am_door_tr_mari_hangar_01a_l", "0x2310AAF3CC25A857" },
	{ "prop_am_door_tr_mari_hangar_01a_r", "0x6F3C741726091560" },
	{ "prop_am_excon_hatch_door_01a", "0x87158C198ED5847D" },
	{ "prop_am_excon_outdoor_movie_screen_01a", "0xE0E79A942FE47901" },
	{ "prop_am_gate_farm_01c", "0x682F8D82E698BB9C" },
	{ "prop_am_gate_farm_01c_post", "0xAE8AFFFEB25949BE" },
	{ "prop_am_gate_heavy_tw10_01a", "0xE76D6A37583D0EC5" },
	{ "prop_am_grocery_protein_bars_row_01a", "0x69B0A7D8C8B37242" },
	{ "prop_am_grocery_protein_bars_row_01b", "0x4D1506D6500892D3" },
	{ "prop_am_ld_tw2_cabinet_door_01a", "0x82DC336C47648170" },
	{ "prop_am_rob_vault_practice_01c", "0x0F031376A07EB81A" },
	{ "prop_am_turnstile_02a_door", "0xC59A9BD382E2D4FF" },
	{ "prop_am_wall_fridge_combo_04a_door", "0xCDEF0204D641AD4B" },
	{ "psp_downtownnorth_perschars_places_vault", "0xEC97763A8AF898BE" },
	{ "psp_northbeach_perschars_peds_bars", "0xF69A12D523F1BC45" },
	{ "tailgater2", "0x973E6181F0D879DD" },
	{ "taskmotiondoorinteraction", "0x74D5336C21A427FD" },
	{ "taskmotionhumanlocoupperbody_fallbackdoor", "0xF37CB45EB68B2C6A" },
	{ "taskvaulthuman", "0x76275C5F539EBE64" },
}

local function scan_door_models(px: number, py: number, pz: number): ()
	local found = 0
	for i = 1, #DOOR_MODELS do
		local m = DOOR_MODELS[i]
		if nat(N.OBJ_EXISTS, px, py, pz, 2.5, m[2], false) == true then
			found = found + 1
			vise.log("[bhm] door scan: PRESENT " .. m[1] .. " " .. m[2])
		end
		if i % 8 == 0 then vise.wait(0) end
	end
	vise.log(string.format("[bhm] door scan done: %d of %d models present within 2.5 m of the hit point", found, #DOOR_MODELS))
end

local OPENED = {}

local function load_vault_interior(v): ()
	local ix, iy, iz
	if v.inside then
		ix, iy, iz = v.inside.x, v.inside.y, v.inside.z
	else
		local rad = v.door.h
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

local LOCATE: any = nil

local function open_door(ped, door, v): boolean
	local sign = (v and v.swing) or SWING_DEFAULT
	DOOR_RAY_FLAGS = -1
	local ent, model = find_door(ped, door)
	DOOR_RAY_FLAGS = nil
	if not ent then
		if v then load_vault_interior(v) end
		ent, model = find_door_by_model(door)
	end
	if not ent and LOCATE then
		local px, py, pz = nat(N.GET_ENTITY_COORDS, ped, true)
		for _, k in ipairs(DOOR_KEYS) do
			local hp = LOCATE(k, door.x, door.y, door.z, 8.0)
			if hp and type(px) == "number" then
				local base = math.deg(math.atan2(-(hp.x - px), hp.y - py))
				for _, off in ipairs({ 0, 15, -15, 30, -30, 45, -45 }) do
					DOOR_RAY_FLAGS = -1
					ent, model = find_door(ped, { x = px, y = py, z = pz, h = math.rad(base + off) })
					DOOR_RAY_FLAGS = nil
					if ent then
						log_(string.format("door found by sweeping towards its hinge (offset %d)", off))
						break
					end
				end
				if ent then break end
			end
		end
	end
	if not ent then
		ACQ.tell("No vault door found", "In front of the door spot", true, "Could not find the vault door in front of the door spot.")
		return false
	end
	local rx, ry, rz = nat(N.GET_ROT, ent, 2)
	if type(rx) ~= "number" then rx, ry, rz = 0.0, 0.0, 0.0 end
	local rec = { ent = ent, rot = { rx, ry, rz }, hidden = false }
	OPENED[#OPENED + 1] = rec

	if CFG.door_system then
		local id = nat(N.DOOR_FROM_ENTITY, ent)
		if type(id) == "string" and id ~= "0x0000000000000000" and id ~= "0" then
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
	LOGN = 0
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
	if nat(N.CREATE_OBJECT, DRILL_PROP_KEY, px, py, pz, false) ~= 1 then
		log_("drill prop: spawn request refused")
		return
	end
	for _ = 1, 180 do
		vise.wait(0)
		local h = nat(N.CLOSEST_OBJ, px, py, pz, 0.3, DRILL_PROP_KEY, "0x0000000000000000", true)
			or nat(N.CLOSEST_OBJ, px, py, pz, 0.3, DRILL_PROP_KEY, "0x0000000000000000", false)
		if h and vise.native.handle_valid(h) then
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
end

local function nudge_drill_prop(ped, dside: number, dup: number, dfwd: number, dyaw: number, dpitch: number, droll: number): ()
	local h = PROP.ent
	if not (h and PROP.at) then return end
	local hd = ANCHOR and ANCHOR.h or (nat(N.GET_ENTITY_HEADING, ped) or 0.0)
	local fx, fy = -math.sin(hd), math.cos(hd)
	local rx, ry = math.cos(hd), math.sin(hd)
	local p = PROP.at
	p[1] = p[1] + rx * dside + fx * dfwd
	p[2] = p[2] + ry * dside + fy * dfwd
	p[3] = p[3] + dup
	nat(N.SET_COORDS, h, p[1], p[2], p[3], false, false, false, 0.0)
	if dyaw ~= 0 or dpitch ~= 0 or droll ~= 0 then
		CFG.drill_yaw = (CFG.drill_yaw + dyaw) % 360
		CFG.drill_pitch = (CFG.drill_pitch + dpitch) % 360
		CFG.drill_roll = (CFG.drill_roll + droll) % 360
		apply_drill_rot(h, hd)
	end
	CFG.drill_side = CFG.drill_side + dside
	CFG.drill_up = CFG.drill_up + dup
	CFG.drill_gap = CFG.drill_gap - dfwd
	local cv = S.vault and VAULTS[S.vault]
	if cv then
		cv.fit = { side = CFG.drill_side, up = CFG.drill_up, gap = CFG.drill_gap, yaw = CFG.drill_yaw, pitch = CFG.drill_pitch, roll = CFG.drill_roll }
		save_vaults()
	end
end

local function remove_drill_prop(): ()
	local h = PROP.ent
	PROP.ent = nil
	if h and vise.native.handle_valid(h) and nat(N.ENTITY_EXISTS, h) == true then
		nat(N.DELETE_OBJECT, buffer.fromstring(h))
	end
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
local function btn(key: string, pad: string): string
	return pad_on() and pad or key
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
	pcall(vise.audio.play_at, "bhm_sounds/" .. name .. ".wav", x, y, z, { near = 3, far = 35, volume = CFG.drill_sound_volume })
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
	local okp, id = pcall(vise.audio.play_at, "bhm_sounds/" .. name .. ".wav", x, y, z,
		{ near = 3, far = 35, volume = CFG.drill_sound_volume })
	if okp and id then
		SND.id, SND.cur = id, name
	else
		if SND.ok ~= false then log_("drill sound: could not play bhm_sounds/" .. name .. ".wav (copied the folder?)") end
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
	local half = CFG.mg_zone / 2
	local left = key_name(CFG.key_ring_left) or (CFG.mg_mouse and key_vk(0x02))
	local right = key_name(CFG.key_ring_right) or (CFG.mg_mouse and key_vk(0x01))
	local lt, rt = math.clamp(pad_axis("LT"), 0, 1), math.clamp(pad_axis("RT"), 0, 1)
	local function follow(cur: number, target: number): number
		local d = target - cur
		local st = CFG.mg_pad_follow * dt
		if math.abs(d) <= st then return target end
		return cur + (d > 0 and st or -st)
	end
	if lt > 0.02 and not left then MG.a = follow(MG.a, lt)
	else MG.a = math.clamp(MG.a + (left and CFG.mg_rise or -CFG.mg_fall) * dt, 0, 1) end
	if rt > 0.02 and not right then MG.b = follow(MG.b, rt)
	else MG.b = math.clamp(MG.b + (right and CFG.mg_rise or -CFG.mg_fall) * dt, 0, 1) end
	MG.pressing = left or right or lt > 0.02 or rt > 0.02
	if left or right then MG.pad = false elseif lt > 0.02 or rt > 0.02 then MG.pad = true end
	MG.za = MG.za + MG.da * CFG.mg_drift * dt
	MG.zb = MG.zb + MG.db * CFG.mg_drift * 1.3 * dt
	if MG.za < half or MG.za > 1 - half or rnd() < 0.15 * dt then MG.da = -MG.da end
	if MG.zb < half or MG.zb > 1 - half or rnd() < 0.15 * dt then MG.db = -MG.db end
	MG.za = math.clamp(MG.za, half, 1 - half)
	MG.zb = math.clamp(MG.zb, half, 1 - half)
	MG.ina = math.abs(MG.a - MG.za) <= half
	MG.inb = math.abs(MG.b - MG.zb) <= half
	if MG.jam > 0 then
		MG.jam = MG.jam - dt
		return "The drill jammed - wait for it to cool down."
	end
	if MG.ina and MG.inb then
		S.progress = math.min(1.0, S.progress + dt / CFG.mg_seconds)
		MG.heat = math.max(0, MG.heat - CFG.mg_heat_down * dt)
	else
		local out = (MG.ina and 0 or 1) + (MG.inb and 0 or 1)
		MG.heat = MG.heat + CFG.mg_heat_up * out * dt
		if MG.heat >= 1 then
			MG.heat = 0
			MG.jam = CFG.mg_jam_seconds
			MG.jammed_now = true
			S.progress = math.max(0, S.progress - 0.10)
			if not (UI and CFG.native_gauges) then toast("The drill jammed!") else log_("the drill jammed") end
		end
	end
	return string.format("Drilling %d%%   %s/%s   %s: stop", math.floor(S.progress * 100),
		btn(CFG.key_ring_left, "LT"), btn(CFG.key_ring_right, "RT"), btn(CFG.key_stop, "B"))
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
		local function ring_quarter(pic: any, cx: number, cy: number, R: number, q: number, anchor: number, len: number, c: any)
			local n = GRING.steps
			local f = len * n
			local k = math.floor(f)
			local frac = f - k
			local x = (q == 2 or q == 3) and cx - R or cx
			local y = (q == 0 or q == 3) and cy - R or cy
			local function cell(kk: number, a: number)
				if kk < 1 then return end
				local idx = (q * 2 + anchor) * n + (kk - 1)
				local u1, v1 = ((idx % 16) * 128 + 2) / 2048, ((idx // 16) * 128 + 2) / 2048
				Draw.image(pic, x, y, R, R, { c[1], c[2], c[3], (c[4] or 1) * a }, { u1, v1, u1 + 124 / 2048, v1 + 124 / 2048 })
			end
			cell(math.min(k, n), 1)
			if frac > 0.01 and k < n then cell(k + 1, frac) end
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
		local function gauge(cx: number, cy: number, val: number, zc: number, inside: boolean, btn_name: string, key: string)
			local D = 104
			local T = D * 5 / 64
			local B = T * 0.8
			if inside and GAUGE.set then
				local gw = D * 1.45
				Draw.image({ key = GAME_HUD_SET, name = "hud_i8d3" }, cx - gw / 2, cy - gw / 2, gw, gw, { 255, 140, 200, 0.4 })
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
			if use_pad then
				local bw, bh = 34, 20
				if Draw.button_size then
					local ok, w, h = pcall(Draw.button_size, btn_name, 30)
					if ok and type(w) == "number" and type(h) == "number" then bw, bh = w, h end
				end
				Draw.icon(btn_name, cx - bw / 2, cy - bh / 2, bw, bh, WHITE)
			else
				local k, cap = 30, 14
				Draw.round_rect(cx - k / 2, cy - k / 2, k, k, 5, { 28, 28, 33, 1 })
				Draw.round_rect(cx - k / 2 + 2, cy - k / 2 + 2, k - 4, k - 4, 4, { 249, 249, 249, 1 })
				local size = cap / 0.7
				if Draw.cap_size then
					local ok, sz = pcall(Draw.cap_size, cap, "heavy")
					if ok and type(sz) == "number" then size = sz end
				end
				Draw.text(key, cx, cy - cap / 2, { size = size, face = "heavy", align = "center", capline = true,
					color = { 28, 28, 33, 1 } })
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
		local function shadowed(text: string, x: number, y: number, o: any)
			local sh = table.clone(o)
			sh.color = { 0, 0, 0, SHADOW[4] * ((o.color and o.color[4]) or 1) }
			Draw.text(text, x + 1.5, y + 1.5, sh)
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
				shadowed(jam and "DRILL JAMMED" or "DRILLING", cx - bw / 2, by - cap - 10,
					{ size = size, face = "condensed", capline = true, tracking = 1.2, color = jam and PINK or WHITE })
				shadowed(string.format("%d%%", math.floor(p * 100)), cx + bw / 2, by - cap - 10,
					{ size = size, face = "condensed", capline = true, tracking = 1.2, align = "right", color = WHITE })
				Draw.rect(cx - bw / 2, by, bw, 5, { 60, 58, 66, 0.85 })
				if p > 0 then Draw.rect(cx - bw / 2, by, bw * p, 5, jam and { 150, 60, 100, 1 } or PINK) end
				if not GAUGE.bound then
					GAUGE.bound = true
					pcall(UI.input.bind, "bhm_stop", { CFG.key_stop }, { "B" }, CFG.key_stop, "B")
				end
				pcall(UI.hints, { { "bhm_stop", "Stop drilling" } })
			end
			gauge(cx - 78, cy, MG.a, MG.za, MG.ina, "btn_lt", CFG.key_ring_left)
			gauge(cx + 78, cy, MG.b, MG.zb, MG.inb, "btn_rt", CFG.key_ring_right)
			local heat = math.clamp(MG.heat, 0, 1)
			if GRING.drill then
				GRING.t = GRING.t + (dt or 0)
				local function mix(a: any, b: any, f: number): any
					return { a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f, a[3] + (b[3] - a[3]) * f, 1 }
				end
				local COOL, WARM, HOT = { 236, 236, 240, 1 }, { 255, 150, 60, 1 }, { 240, 40, 30, 1 }
				local col = heat < 0.5 and mix(COOL, WARM, heat / 0.5) or mix(WARM, HOT, (heat - 0.5) / 0.5)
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
					Draw.image({ key = GAME_HUD_SET, name = "hud_i8d3" }, cx - gw / 2, dy - gw / 2, gw, gw,
						{ col[1], col[2] * 0.8, col[3] * 0.6, glow })
				end
				Draw.image(GRING.drill, cx - ds / 2, dy - ds / 2, ds, ds, col)
			else
				local hw, hy = 240, cy + 80
				Draw.rect(cx - hw / 2, hy, hw, 8, { 44, 44, 52, 0.75 })
				Draw.rect(cx - hw / 2, hy, hw * heat, 8, MG.jam > 0 and PINK or { 240, 110, 60, 1 })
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
	S.pending_open = vi
	S.mode = "idle"
	S.vault = nil
	S.progress = 0.0
end

local ALARM_POS = nil
local function obj_distance(key: string, px: number, py: number, pz: number, maxr: number): number?
	if nat(N.OBJ_EXISTS, px, py, pz, maxr, key, false) ~= true then return nil end
	local lo, hi = 0.0, maxr
	for _ = 1, 14 do
		local mid = (lo + hi) / 2
		if nat(N.OBJ_EXISTS, px, py, pz, mid, key, false) == true then hi = mid else lo = mid end
	end
	return hi
end
local function locate(key: string, x: number, y: number, z: number, R: number)
	local D = 3.0
	local r0 = obj_distance(key, x, y, z, R)
	if not r0 then return nil end
	local rx = obj_distance(key, x + D, y, z, R + D)
	local ry = obj_distance(key, x, y + D, z, R + D)
	local rz = obj_distance(key, x, y, z + D, R + D)
	if not (rx and ry and rz) then return nil, r0 end
	return {
		x = x + (r0 * r0 - rx * rx + D * D) / (2 * D),
		y = y + (r0 * r0 - ry * ry + D * D) / (2 * D),
		z = z + (r0 * r0 - rz * rz + D * D) / (2 * D),
	}, r0
end
local function find_alarm_box(x: number, y: number, z: number, quiet: boolean?): ()
	local pos, r0 = locate(ALARM_KEY, x, y, z, 80.0)
	ALARM_POS = pos
	if pos then
		log_(string.format("alarm box at about (%.1f, %.1f, %.1f), %.1f m from you", pos.x, pos.y, pos.z, r0))
		if not quiet then toast(string.format("Alarm box found, %.0f m away - follow the hint line.", r0)) end
	elseif not quiet then
		toast(r0 and string.format("Alarm box about %.0f m away (direction unknown).", r0) or "No alarm box within 80 m.")
	end
end

LOCATE = locate
local TV_KEY = "0xD7D2BDD6378113FE"
local RACK_KEYS = { "0x1D76C3A09945F3A7" }
local function auto_setup(x: number, y: number, z: number): ()
	local v = nearest_vault(x, y, z, 60.0)
	if not v then
		for _, k in ipairs(DOOR_KEYS) do
			local pos = locate(k, x, y, z, 50.0)
			if pos then
				v = { door = { x = pos.x, y = pos.y, z = pos.z, h = nil }, auto_door = true }
				VAULTS[#VAULTS + 1] = v
				save_vaults()
				log_(string.format("auto: vault door %s at (%.1f, %.1f, %.1f)", k, pos.x, pos.y, pos.z))
				break
			end
		end
	end
	if v and v.server and v.server.auto and not v.pc then
		v.pc = { x = v.server.x, y = v.server.y, z = v.server.z, h = 0, r = 2.5, auto = true }
		save_vaults()
	end
	if v and not v.server and not v.server_tried then
		v.server_tried = true
		local pos = locate(TV_KEY, v.door.x, v.door.y, v.door.z, 45.0)
		if pos then
			v.server = { x = pos.x, y = pos.y, z = pos.z, h = 0, hit = pos, r = 2.0, auto = true }
			if not v.pc then v.pc = { x = pos.x, y = pos.y, z = pos.z, h = 0, r = 2.5, auto = true } end
			save_vaults()
			log_(string.format("auto: server (security TV) at (%.1f, %.1f, %.1f)", pos.x, pos.y, pos.z))
		end
	end
end

local function ctrl_num(n: number): boolean
	return vise.input.is_key_down(0x11) == true and vise.input.just_pressed("NUMPAD" .. n) == true
end
local function ctrl_key(name: string): boolean
	if vise.input.is_key_down(0x11) ~= true then return false end
	local ok, pressed = pcall(vise.input.just_pressed, name)
	return ok and pressed == true
end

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

local MAP_ITEMS = {
	{ id = "door", label = "Save DOOR spot  (stand where Lucia should start, face the middle of the door)" },
	{ id = "test", label = "Open this vault door" },
	{ id = "flip", label = "Flip the swing direction  (door must be open)" },
	{ id = "close", label = "Close the door" },
	{ id = "server", label = "Save SERVER RACK spot  (stand in front of the rack, face it)" },
	{ id = "pc", label = "Save SECURITY PC spot  (stand at the desk, face the PC)" },
	{ id = "corner", label = "Add a CORNER of the bank  (stand in a corner inside, go round the walls in order)" },
	{ id = "corner_undo", label = "Remove the last corner" },
	{ id = "corner_clear", label = "Forget this bank's outline" },
	{ id = "reset", label = "Reset this bank  (alarm, recordings, robbed)" },
	{ id = "forget", label = "Forget this vault" },
	{ id = "shop", label = "Save YASMANI counter spot  (stand at his counter)" },
	{ id = "badge_move", label = "MOVE THE BADGES  (Enter, then the arrow keys / D-pad; Enter again to finish)" },
	{ id = "badge_reset", label = "Badges: back to the default spot" },
}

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
	HAND.mode = mode
	HAND.fit = HAND.fits[mode]
	hand_attach(ped)
end
local function hand_remove(): ()
	local h = HAND.ent
	HAND.ent = nil
	if h and vise.native.handle_valid(h) and nat(N.ENTITY_EXISTS, h) == true then
		nat(N.DELETE_OBJECT, buffer.fromstring(h))
	end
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
	if h and vise.native.handle_valid(h) and nat(N.ENTITY_EXISTS, h) == true then
		nat(N.DELETE_OBJECT, buffer.fromstring(h))
	end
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
		local h = nat(N.CLOSEST_OBJ, x, y, z, r, DRILL_PROP_KEY, "0x0000000000000000", false)
			or nat(N.CLOSEST_OBJ, x, y, z, r, DRILL_PROP_KEY, "0x0000000000000000", true)
		if not (h and vise.native.handle_valid(h) and nat(N.ENTITY_EXISTS, h) == true) then break end
		nat(N.DELETE_OBJECT, buffer.fromstring(h))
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
	nat(N.REQ_MODEL, DRILL_PROP_KEY, false)
	for _ = 1, 120 do
		if nat(N.MODEL_LOADED, DRILL_PROP_KEY) == true then break end
		vise.wait(0)
	end
	local r = nat(N.CREATE_OBJECT, DRILL_PROP_KEY, p.x, p.y, p.z + 1.0, false)
	if r ~= 1 then
		COUNTER.fails = (COUNTER.fails or 0) + 1
		if COUNTER.fails == 1 or COUNTER.fails % 20 == 0 then
			log_(string.format("pickup: VISE refused the counter drill spawn (%s), try %d", tostring(r), COUNTER.fails))
		end
		return false
	end
	for _ = 1, 180 do
		vise.wait(0)
		local h = nat(N.CLOSEST_OBJ, p.x, p.y, p.z + 1.0, 1.5, DRILL_PROP_KEY, "0x0000000000000000", true)
			or nat(N.CLOSEST_OBJ, p.x, p.y, p.z + 1.0, 1.5, DRILL_PROP_KEY, "0x0000000000000000", false)
		if h and vise.native.handle_valid(h) then
			COUNTER.ent = h
			COUNTER.kit = true
			COUNTER.base = p
			nat(N.SET_COLLISION, h, false, false, false)
			nat(N.FREEZE, h, true)
			counter_pose(ped)
			log_("pickup: the drill is on Yasmani's counter")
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
	yas_say("There it is. Careful, it's heavier than it looks.")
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
		local px, py, pz = nat(N.GET_ENTITY_COORDS, ped, true)
		if type(px) == "number" and type(vise.audio) == "table" then
			pcall(vise.audio.play_at, "bhm_sounds/drill_start.wav", px, py, pz + 1.0, { near = 2, far = 20, volume = 0.8 })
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
local function act(id: string, n: number): boolean
	return MAP.fire == id or ctrl_num(n)
end
local function map_input(): ()
	if not CFG.mapping_menu then MAP.on = false return end
	if MAP.on and MAP.grab then
		STATUS.preview = true
		local function kp(k: string, b: string): boolean return vise.input.just_pressed(k) == true or pad_just(b) end
		local dx = (kp("RIGHT", "DPAD_RIGHT") and 1 or 0) - (kp("LEFT", "DPAD_LEFT") and 1 or 0)
		local dy = (kp("DOWN", "DPAD_DOWN") and 1 or 0) - (kp("UP", "DPAD_UP") and 1 or 0)
		if dx ~= 0 or dy ~= 0 then
			local step = (vise.input.is_key_down(0x10) == true) and 1 or 4
			CFG.badge_dx = (CFG.badge_dx or 0) - dx * step
			CFG.badge_dy = (CFG.badge_dy or 0) + dy * step
			pcall(vise.storage.set, "badges", { dx = CFG.badge_dx, dy = CFG.badge_dy })
		end
		if kp("ENTER", "A") or kp("ESC", "B") then
			MAP.grab = false
			toast("Badges placed.")
		end
		return
	end
	local okk, kp = pcall(vise.input.just_pressed, CFG.map_key)
	local toggle = (okk and kp == true) or (pad_down("VIEW") and pad_just("DPAD_DOWN"))
	if MAP.on and ((vise.input.just_pressed("ESC") == true) or pad_just("B")) then toggle = true end
	if toggle then
		MAP.on = not MAP.on
		STATUS.preview = false
		toast(MAP.on and "Mapping mode ON" or "Mapping mode off")
		return
	end
	if not MAP.on then STATUS.preview = false return end
	local items = MAP_ITEMS
	if vise.input.just_pressed("UP") == true or pad_just("DPAD_UP") then MAP.sel = (MAP.sel - 2) % #items + 1 end
	if vise.input.just_pressed("DOWN") == true or (pad_just("DPAD_DOWN") and not pad_down("VIEW")) then MAP.sel = MAP.sel % #items + 1 end
	local it = items[MAP.sel]
	STATUS.preview = it ~= nil and (it.id == "badge_move" or it.id == "badge_reset")
	if it and it.values then
		local d = ((vise.input.just_pressed("RIGHT") == true or pad_just("DPAD_RIGHT")) and 1 or 0)
			- ((vise.input.just_pressed("LEFT") == true or pad_just("DPAD_LEFT")) and 1 or 0)
		if d ~= 0 then it.vi = (it.vi - 1 + d) % #it.values + 1 end
	end
	if vise.input.just_pressed("ENTER") == true or pad_just("A") then MAP.fire = it and it.id or nil end
	if MAP.fire == "badge_move" then
		MAP.fire, MAP.grab = nil, true
		toast("Arrow keys / D-pad move the badges (Shift: fine). Enter or Esc when done.")
	end
end
local function map_status(x: number, y: number, z: number): ()
	local v, vi = nearest_vault(x, y, z, CFG.bank_radius)
	local st = {}
	if v then
		st.door = v.door and "saved" or "missing"
		st.server = (v.server and v.server.hit) and "saved" or ((v.server and "saved, ray hit nothing") or "missing")
		st.pc = v.pc and "saved" or "missing"
		do
			local n = v.area and #v.area or 0
			local inside
			if n >= 3 then
				inside = in_area(v.area, x, y, z)
			else
				local pi = nat(N.INTERIOR_AT, x, y, z)
				local di = nat(N.INTERIOR_AT, v.door.x, v.door.y, v.door.z)
				inside = type(pi) == "number" and pi ~= 0 and pi == di
			end
			st.corner = string.format("%d corner%s%s - you are %s", n, n == 1 and "" or "s",
				n >= 3 and "" or " (game's room check)", inside and "INSIDE" or "OUTSIDE")
		end
		st.flip = v.swing and (v.swing > 0 and "+1" or "-1") or "default"
		MAP.bank = string.format("Vault %d  (%.0f m away)", vi, dist(x, y, z, v.door.x, v.door.y, v.door.z))
	else
		MAP.bank = "No vault within 45 m - start with Save DOOR spot"
	end
	st.shop = SHOP and (SHOP.sign and "found by his sign" or "saved") or "missing"
	st.badge_move = string.format("%s%d right, %d down", MAP.grab and "MOVING: " or "", -(CFG.badge_dx or 0), CFG.badge_dy or 0)
	MAP.status = st
end

local function calibrate(ped, x: number, y: number, z: number): ()
	if MAP.fire == "corner" or MAP.fire == "corner_undo" or MAP.fire == "corner_clear" then
		local which = MAP.fire
		MAP.fire = nil
		local v = nearest_vault(x, y, z, CFG.bank_radius)
		if not v then toast("No vault within 45 m - this is not a mapped bank.") return end
		if which == "corner_clear" then
			v.area = nil
			toast("Bank outline forgotten - back to the game's room check.")
		elseif which == "corner_undo" then
			if v.area and #v.area > 0 then table.remove(v.area) end
			if v.area and #v.area == 0 then v.area = nil end
			toast(string.format("Last corner removed (%d left).", v.area and #v.area or 0))
		else
			v.area = v.area or {}
			table.insert(v.area, { x = math.floor(x * 100 + 0.5) / 100, y = math.floor(y * 100 + 0.5) / 100,
				z = math.floor(z * 100 + 0.5) / 100 })
			local n = #v.area
			toast(n < 3 and string.format("Corner %d saved - %d more for an outline.", n, 3 - n)
				or string.format("Corner %d saved - the outline is active.", n))
			log_(string.format("bank outline: corner %d at (%.2f, %.2f, %.2f)", n, x, y, z))
		end
		save_vaults()
		INB.n = 29
		return
	end
	if MAP.fire == "badge_reset" then
		MAP.fire = nil
		CFG.badge_dx, CFG.badge_dy = 0, 0
		pcall(vise.storage.set, "badges", { dx = 0, dy = 0 })
		toast("Badges are back in their default spot.")
		return
	end
	if ctrl_key("ADD") or MAP.fire == "shop" then
		SHOP = { x = x, y = y, z = z }
		save_kit()
		toast("Yasmani's counter spot saved.")
		return
	end
	if act("door", 7) then
		local h = nat(N.GET_ENTITY_HEADING, ped) or 0.0
		local v, vi = nearest_vault(x, y, z, 30.0)
		if v then
			v.door = { x = x, y = y, z = z, h = h }
		else
			VAULTS[#VAULTS + 1] = { door = { x = x, y = y, z = z, h = h } }
		end
		save_vaults()
		local spot = { x = x, y = y, z = z, h = h }
		local saved_ok = false
		DOOR_RAY_FLAGS = -1
		local ent, model = find_door(ped, spot)
		DOOR_RAY_FLAGS = nil
		if ent then saved_ok = true end
		toast(saved_ok and string.format("Door spot saved - door found (model %s). %d vault(s) known.", tostring(model), #VAULTS)
			or "Door spot saved, but the ray hits no object (only wall): face the MIDDLE of the door and press Ctrl+Numpad7 again.")
	elseif act("server", 8) then
		local h = nat(N.GET_ENTITY_HEADING, ped) or 0.0
		local v, vi = nearest_vault(x, y, z, CFG.bank_radius)
		if v then
			v.server = { x = x, y = y, z = z, h = h }
			LAST_HIT = nil
			local ent = find_server(ped, v)
			S.server_ent[vi] = ent
			if LAST_HIT and (LAST_HIT[1] ~= 0 or LAST_HIT[2] ~= 0) then
				v.server.hit = { x = LAST_HIT[1], y = LAST_HIT[2], z = LAST_HIT[3] }
			end
			save_vaults()
			toast(v.server.hit and "Server spot saved. Shoot the server to destroy the recordings."
				or "Server spot saved, but the ray hit nothing: stand closer, face the server, press Ctrl+Numpad8 again.")
		else
			toast("No vault door spot within 45 m - save the door first (Ctrl+Numpad7).")
		end
	elseif act("pc", 1) then
		local h = nat(N.GET_ENTITY_HEADING, ped) or 0.0
		local v = nearest_vault(x, y, z, CFG.bank_radius)
		if v then
			v.pc = { x = x, y = y, z = z, h = h }
			save_vaults()
			toast("Security PC spot saved. Hold E there to disable the vault alarm.")
		else
			toast("No vault door spot within 45 m - save the door first (Ctrl+Numpad7).")
		end
	elseif act("reset", 0) then
		local _, vi = nearest_vault(x, y, z, CFG.leave_radius)
		if vi then
			S.alarm_off[vi], S.footage_off[vi], S.robbed[vi] = nil, nil, nil
			if S.pending_open == vi then S.pending_open = nil end
			save_state()
			toast("This bank is reset: alarm armed, recordings intact.")
		end
	elseif ctrl_num(6) then
		find_alarm_box(x, y, z)
	elseif act("test", 5) then
		local tv = nearest_vault(x, y, z, 30.0)
		local h = nat(N.GET_ENTITY_HEADING, ped) or 0.0
		open_door(ped, (tv and tv.door) or { x = x, y = y, z = z, h = h }, tv)
	elseif act("close", 2) then
		local function release(ent)
			nat(N.FREEZE, ent, false)
			nat(N.SET_COLLISION, ent, true, true, true)
			nat(N.SET_VISIBLE, ent, true)
		end
		local swinging = 0
		for i = #OPENED, 1, -1 do
			local r = OPENED[i]
			if r.door_id then
				nat(N.DOOR_SET_RATIO, r.door_id, 0.0, false, 2)
				table.remove(OPENED, i)
				swinging = swinging + 1
			elseif r.hold and r.base then
				r.target = r.base
				r.closing = true
				swinging = swinging + 1
			else
				release(r.ent)
				table.remove(OPENED, i)
			end
		end
		if swinging > 0 then
			toast("Closing the vault door...")
			return
		end
		local h = nat(N.GET_ENTITY_HEADING, ped) or 0.0
		DOOR_RAY_FLAGS = -1
		local aimed = find_door(ped, { x = x, y = y, z = z, h = h })
		DOOR_RAY_FLAGS = nil
		if aimed then release(aimed) end
		LAST_DOOR_REC = nil
		toast("Vault door(s) closed.")
	elseif act("flip", 3) then
		local r = LAST_DOOR_REC
		if r and r.door_id then
			r.sign = -(r.sign or SWING_DEFAULT)
			nat(N.DOOR_SET_RATIO, r.door_id, r.sign * 1.0, false, 2)
			local nv = (r.vault) or nearest_vault(x, y, z, 30.0)
			if nv then
				nv.swing = r.sign
				save_vaults()
			end
			toast("Door swing direction flipped" .. (nv and " and saved for this vault." or "."))
		elseif r and r.hold then
			local cur = (r.target or r.hold[3]) - r.base
			r.target = r.base - cur
			local nv = (r.vault) or nearest_vault(x, y, z, 30.0)
			if nv then
				nv.swing = (cur > 0) and -1 or 1
				save_vaults()
			end
			toast("Door swing direction flipped" .. (nv and " and saved for this vault." or "."))
		else
			toast("No held-open door to flip - open one first (Ctrl+Numpad5 or drill).")
		end
	elseif act("forget", 9) then
		local _, vi = nearest_vault(x, y, z, 30.0)
		if vi then
			table.remove(VAULTS, vi)
			save_vaults()
			toast("This vault was forgotten.")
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
local AUTO_ACC = 1.5
local STORY = { done = false, t = 10.0, after = nil :: any, said = false }
function STORY.past(dt: number): boolean
	if STORY.done then return true end
	STORY.t += dt
	if STORY.t < 10.0 then return false end
	STORY.t = 0.0
	local st = (vise :: any).story
	local function give_up(why: string): boolean
		if not STORY.said then
			STORY.said = true
			log_("story check off (" .. why .. "): Yasmani gets in touch on the timer")
		end
		STORY.done = true
		return true
	end
	if type(st) ~= "table" or type(st.list_missions) ~= "function" or type(st.flow_active_count) ~= "function" then
		return give_up("this VISE has no story reading")
	end
	if not STORY.after then
		local ok, list = pcall(st.list_missions)
		if not ok or type(list) ~= "table" then return give_up("no mission list") end
		local after, n = {}, 0
		for _, e in ipairs(list) do
			if type(e) == "table" and type(e.node) == "number" and type(e.chapter) == "number"
				and (e.chapter >= 5 or e.title == "Sunset" or e.title == "Starting From Zero") then
				after[e.node] = true
				n += 1
			end
		end
		if n == 0 then return give_up("VCIA Takedown's later missions not found") end
		STORY.after = after
	end
	local okc, count = pcall(st.flow_active_count)
	if not okc or type(count) ~= "number" then return false end
	for i = 0, count - 1 do
		local okn, h = pcall(st.flow_active_node, i)
		if okn and STORY.after[h] then
			STORY.done = true
			log_(string.format("story: past VCIA Takedown (active node 0x%08X) - Yasmani gets in touch in %d s", h,
				math.floor(CFG.yasmani_text_after)))
			return true
		end
	end
	return false
end

local FREED_ON_LOAD = false
local SHOP_ACC = 4.0
local shop_line: string? = nil

if UI then
	vise.on_tick(function(dt: number)
		pcall(UI.tick, dt)
	end)
end

vise.on_tick(function(dt: number)
	LOGN = 0
	WP.kit.want, WP.buy.want = false, false
	if S.toast_t > 0 then S.toast_t = S.toast_t - (dt or 0) end
	if not vise.native.available() then return end
	local ped = player()
	if not ped then return end
	local x, y, z = nat(N.GET_ENTITY_COORDS, ped, true)
	if type(x) ~= "number" then return end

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
	map_input()
	if MAP.on then map_status(x, y, z) end
	if CFG.dev_keys or MAP.on then calibrate(ped, x, y, z) end
	MAP.fire = nil

	phone_relabel()
	if CFG.kit_required then
		if not KIT.texted and not KIT.drill and (not CFG.kit_after_story or STORY.past(dt or 0)) then
			KIT_T = KIT_T + (dt or 0)
			if KIT_T >= CFG.yasmani_text_after then
				KIT.texted = true
				save_kit()
				if CFG.phone_text then phone_text() end
				notice("Yasmani", CFG.yasmani_words)
			end
		end
		SHOP_ACC = SHOP_ACC + (dt or 0)
		if SHOP == nil and SHOP_ACC >= 5.0 then
			SHOP_ACC = 0.0
			local pos = locate(SHOP_SIGN_KEY, x, y, z, 150.0)
			if pos then
				SHOP = { x = pos.x, y = pos.y, z = pos.z, sign = true }
				save_kit()
				log_(string.format("Yasmani's store (sign) at (%.1f, %.1f, %.1f)", pos.x, pos.y, pos.z))
			end
		end
		local near_shop = SHOP ~= nil and S.mode == "idle"
			and dist(x, y, z, SHOP.x, SHOP.y, SHOP.z) <= (SHOP.sign and 12.0 or CFG.shop_radius)
		if UI then
			local want_drill = KIT.texted and not KIT.drill and PICK_SPOT ~= nil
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
			if YAS.at_counter and near_shop and KIT.texted and not KIT.drill and not YAS.pick then
				if world_prompt("kit", 1, PICK_SPOT, COUNTER.fit.fwd, COUNTER.fit.up + 0.15, "TAKE THE VAULT KIT", dt or 0) then
					yas_give()
				end
			end
			if near_shop and KIT.drill and YAS.list == nil and not YAS.pick and ACQ.t <= 0 and PICK_SPOT then
				if world_prompt("buy", 1, PICK_SPOT, COUNTER.fit.fwd, COUNTER.fit.up + 0.15, "BUY DRILL CHARGES", dt or 0) then
					yas_open_list()
				end
			end
			local placing = want_drill and not YAS.at_counter and (COUNTER.fails or 0) < 30
			local at_spot = (not YAS.at_counter and not placing)
				or (YAS.at_counter and not WP.kit.id and dist(x, y, z, PICK_SPOT.x, PICK_SPOT.y, PICK_SPOT.z) <= 1.5)
			yas_tick(near_shop, at_spot, not WP.buy.id)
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
				yas_say("Drill's yours to keep. The charges run out - you come back to me for more.")
				ACQ.title, ACQ.sub = "VAULT KIT ACQUIRED", string.format("DRILL + %d CHARGES", CFG.kit_gift_charges)
				ACQ.t = ACQ.len
			end
		elseif near_shop then
				if not KIT.drill then
					shop_line = "Press " .. btn("E", "Y") .. ": take Yasmani's vault kit (drill + " .. CFG.kit_gift_charges .. " charges)"
					if (vise.input.just_pressed("E") == true or pad_just("Y")) then
						KIT.drill = true
						KIT.charges = KIT.charges + CFG.kit_gift_charges
						KIT.texted = true
						save_kit()
						notice("Yasmani", "Here. The drill stays yours. Charges run out - come back for more.")
					end
				else
					shop_line = string.format("Press " .. btn("E", "Y") .. ": buy %d drill charges for $%d  (you have %d)",
						CFG.charges_per_pack, CFG.charge_price, KIT.charges)
					if (vise.input.just_pressed("E") == true or pad_just("Y")) then
						local bal = nat(N.ADD_CASH, WALLET, 0)
						if type(bal) ~= "number" or bal < 0 then
							toast("Could not read your cash.")
						elseif bal < CFG.charge_price then
							toast(string.format("Not enough cash: $%d needed.", CFG.charge_price))
						else
							local after = nat(N.ADD_CASH, WALLET, -CFG.charge_price)
							if type(after) == "number" and after >= 0 then
								KIT.charges = KIT.charges + CFG.charges_per_pack
								save_kit()
								toast(string.format("Bought %d charges. You have %d.", CFG.charges_per_pack, KIT.charges))
							else
								toast("The purchase did not go through.")
							end
						end
					end
				end
			end
		end

	AUTO_ACC = AUTO_ACC + (dt or 0)
	if AUTO_ACC >= 2.0 then
		AUTO_ACC = 0.0
		auto_setup(x, y, z)
		local av, avi, ad = nearest_vault(x, y, z, CFG.bank_radius)
		if av and not S.alarm_off[avi] and S.alarm_scanned ~= avi then
			S.alarm_scanned = avi
			find_alarm_box(x, y, z, true)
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

	local lines = {}
	STATUS.badges = nil
	WP.drill.want, WP.pc.want, WP.box.want = false, false, false
	if shop_line then lines[#lines + 1] = shop_line end
	shop_line = nil
	local v, vi, vd = nearest_vault(x, y, z, CFG.alarm_link_radius)

	local at_pc = v and v.pc and not S.alarm_off[vi] and S.mode == "idle"
		and dist(x, y, z, v.pc.x, v.pc.y, v.pc.z) <= (v.pc.r or CFG.pc_radius) + (HACK.on and 0.8 or 0)
	if at_pc and HACK.on then
		HACK.t = HACK.t + (dt or 0) / CFG.pc_seconds
		if HACK.t >= 1 then
			HACK.on, HACK.t, HACK.done = false, 0.0, 1.6
			S.alarm_off[vi] = true
			save_state()
			log_("alarm disabled at the security PC, vault " .. vi)
		end
	elseif at_pc then
		local pressed = world_prompt("pc", vi, v.pc, v.pc.auto and 0 or 0.5, v.pc.auto and 1.0 or 0.3, "DISABLE THE VAULT ALARM", dt or 0)
		if pressed then
			HACK.on, HACK.t, HACK.done = true, 0.0, 0.0
		elseif not WP.pc.id then
			if (vise.input.is_down("E") == true or pad_down("Y")) then
				HACK.on, HACK.t, HACK.done = true, 0.0, 0.0
			else
				lines[#lines + 1] = "Hold " .. btn("E", "Y") .. ": cut the alarm"
			end
		end
	elseif HACK.on then
		HACK.on, HACK.t = false, 0.0
		ACQ.tell("Hack interrupted", "Stay at the desk", true, "Alarm hack interrupted.")
	end

	if v and not S.alarm_off[vi] and S.mode == "idle" and in_bank_interior(vi, v, x, y, z) then
		if nat(N.OBJ_EXISTS, x, y, z, CFG.alarm_radius, ALARM_KEY, false) == true then
			local B = WP.box
			if not B.pos or B.pos.vi ~= vi then
				local pos = LOCATE(ALARM_KEY, x, y, z, CFG.alarm_radius + 1.0)
				if pos then B.pos = { x = pos.x, y = pos.y, z = pos.z, h = 0.0, vi = vi } end
			end
			local pressed = B.pos and world_prompt("box", vi, B.pos, 0.0, 0.0, "CUT THE VAULT ALARM", dt or 0) or false
			if not B.id then
				lines[#lines + 1] = "Press " .. btn("E", "Y") .. ": cut the alarm"
				pressed = pressed or vise.input.just_pressed("E") == true or pad_just("Y")
			end
			if pressed then
				S.alarm_off[vi] = true
				save_state()
				wp_drop("box")
				ACQ.tell("Vault alarm cut", "The vault stays silent", false, "Vault alarm cut.")
			end
		end
	end

	if S.mode == "idle" then
		if v and vd <= (v.auto_door and 2.2 or CFG.door_radius) then
			if S.robbed[vi] then
				lines[#lines + 1] = "Vault is open."
			elseif is_jason(ped) and not CFG.jason_can_drill then
				lines[#lines + 1] = "Only Lucia can drill."
			elseif CFG.kit_required and not KIT.drill then
				lines[#lines + 1] = "No drill - see Yasmani"
			elseif CFG.kit_required and KIT.charges < 1 then
				lines[#lines + 1] = "No charges - see Yasmani"
			else
				local ptext = "DRILL THE VAULT" .. (CFG.kit_required
					and string.format(" (%d CHARGE%s)", KIT.charges, KIT.charges == 1 and "" or "S") or "")
				local ppressed = drill_prompt(vi, v.door, ptext, dt or 0)
				if not DRILL_P.id then
					lines[#lines + 1] = (pad_on() and "Press Y" or ("Press " .. CFG.key_drill)) .. ": drill the vault"
						.. (CFG.kit_required and string.format("  [%d charge%s]", KIT.charges, KIT.charges == 1 and "" or "s") or "")
				end
				if (ppressed or key_name(CFG.key_drill) or pad_down("Y")) then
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
									local want = (CFG.kneel_dist or 0.5) + CFG.walk_in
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
		elseif PROP.ent and (CFG.dev_keys or MAP.on) and vise.input.is_key_down(0x11) == true and (ctrl_key("LEFT") or ctrl_key("RIGHT")
			or ctrl_key("UP") or ctrl_key("DOWN") or ctrl_key("PAGEUP") or ctrl_key("PAGEDOWN")
			or ctrl_key("HOME") or ctrl_key("END")) then
			local st = 0.02
			local ds = (key_name("RIGHT") and st or 0) - (key_name("LEFT") and st or 0)
			local du = (key_name("UP") and st or 0) - (key_name("DOWN") and st or 0)
			local df = (key_name("PAGEUP") and st or 0) - (key_name("PAGEDOWN") and st or 0)
			local dy = (key_name("HOME") and 5 or 0) - (key_name("END") and 5 or 0)
			local dp, dr = 0, 0
			if vise.input.is_key_down(0x10) == true then
				dp, dr = (du > 0 and 5 or 0) - (du < 0 and 5 or 0), (ds > 0 and 5 or 0) - (ds < 0 and 5 or 0)
				ds, du = 0, 0
			end
			nudge_drill_prop(ped, ds, du, df, dy, dp, dr)
			lines[#lines + 1] = "Drill position saved"
			log_(string.format("drill_fit: side=%.2f up=%.2f gap=%.2f yaw=%d pitch=%d roll=%d",
				CFG.drill_side, CFG.drill_up, CFG.drill_gap, CFG.drill_yaw, CFG.drill_pitch, CFG.drill_roll))
		elseif key_name("BACK") or key_name(CFG.key_stop) or pad_just("B") then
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
		elseif (vise.input.is_down("E") == true or pad_down("Y")) then
			S.progress = math.min(1.0, S.progress + (dt or 0) / CFG.drill_seconds)
			lines[#lines + 1] = string.format("Drilling... %d%%", math.floor(S.progress * 100))
			if S.progress >= 1.0 then open_vault(ped, S.vault) end
		else
			lines[#lines + 1] = string.format("Paused %d%% - hold E", math.floor(S.progress * 100))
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
		if bv.server and not S.footage_off[bvi] and SCAN_ACC + (dt or 0) >= 0.5 then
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
		if not S.footage_off[bvi] and nat(N.SHOOTING, ped) == true then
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
				STATUS.badges = {
					alarm = not S.alarm_off[bvi],
					cctv = (not S.footage_off[bvi]) and bv.server ~= nil,
					drill = CFG.kit_required and (KIT.drill and KIT.charges or -1) or nil,
				}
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
	if false and ALARM_POS and not (bv and S.alarm_off[bvi]) then
		local ad = dist(x, y, z, ALARM_POS.x, ALARM_POS.y, ALARM_POS.z)
		local h = nat(N.GET_ENTITY_HEADING, ped) or 0.0
		local ang = math.deg(math.atan2(-(ALARM_POS.x - x), ALARM_POS.y - y)) - math.deg(h)
		ang = (ang + 540) % 360 - 180
		local dir = math.abs(ang) < 30 and "ahead" or (math.abs(ang) > 150 and "behind") or (ang > 0 and "to your left" or "to your right")
		local up = ALARM_POS.z - z
		lines[#lines + 1] = string.format("Alarm box: %.0f m %s%s", ad, dir,
			up > 2.5 and ", upstairs" or (up < -2.5 and ", downstairs" or ""))
		if ad > 100 then ALARM_POS = nil end
	end
	for _, tbl in ipairs({ S.alarm_off, S.footage_off }) do
		for i, on in pairs(tbl) do
			local fv = VAULTS[i]
			if on and fv and dist(x, y, z, fv.door.x, fv.door.y, fv.door.z) > CFG.leave_radius * 2 then
				tbl[i] = nil
				save_state()
			end
		end
	end
	for i, done in pairs(S.robbed) do
		local rv = VAULTS[i]
		if done and rv and dist(x, y, z, rv.door.x, rv.door.y, rv.door.z) > CFG.leave_radius then
			S.robbed[i] = nil
			if S.footage_off[i] then
				nat(N.ABSOLVE, ped, 0, false)
				ACQ.tell("Clean getaway", "The cameras have nothing on you", false, "Clean getaway - the cameras have nothing on you.")
			else
				ACQ.tell("Getaway", "But the cameras recorded you", true, "Getaway - but the cameras recorded you.")
			end
		end
	end

	SCAN_ACC = SCAN_ACC + (dt or 0)
	if SCAN_ACC >= 0.5 then
		SCAN_ACC = 0.0
		S.near_cash = (v == nil and MAP.on) and cash_nearby(x, y, z) or false
	end
	if S.near_cash and MAP.on then
		lines[#lines + 1] = "Vault not mapped (F9)"
	end

	if GUARD.hold and not hold_now then
		GUARD.hold = false
		nat(N.SET_MAX_WANTED, GUARD.max)
		log_(string.format("bank: wanted cap back to %d", GUARD.max))
	end
	S.hud_lines = lines
	STATUS.lines = lines
	for slot, P in WP do
		if not P.want and P.id then wp_drop(slot) end
	end
end)

if vise.ui.available() then
	vise.ui.on_hud(function()
		local y = 260
		local lines = UI and {} or S.hud_lines
		for i = 1, #lines do
			if type(lines[i]) == "table" then lines[i] = tostring(lines[i][1]) .. ": " .. tostring(lines[i][2]) end
			local tw = vise.ui.measure_text(lines[i])
			vise.ui.draw_rect(56, y - 6, tw + 24, 30, 0, 0, 0, 0.67, 4)
			vise.ui.draw_text(68, y, lines[i], 1, 1, 1, 1)
			y = y + 36
		end
		if S.mode == "drilling" and not (CFG.native_gauges and UI) then
			vise.ui.draw_rect(56, y, 320, 14, 0.16, 0.16, 0.16, 0.8, 3)
			vise.ui.draw_rect(56, y, 320 * S.progress, 14, 0.9, 0.67, 0.16, 1, 3)
			y = y + 30
			if CFG.drill_minigame then
				local R = 62
				local zone = CFG.mg_zone
				local function pt(cx: number, cy: number, v: number, r: number): (number, number)
					local ang = math.rad(225 - 270 * v)
					return cx + r * math.cos(ang), cy - r * math.sin(ang)
				end
				local function arc(cx: number, cy: number, v0: number, v1: number, r: number, cr: number, cg: number, cb: number, ca: number, th: number)
					local n = math.max(2, math.floor((v1 - v0) * 40))
					local px, py = pt(cx, cy, v0, r)
					for k = 1, n do
						local qx, qy = pt(cx, cy, v0 + (v1 - v0) * k / n, r)
						vise.ui.draw_line(px, py, qx, qy, cr, cg, cb, ca, th)
						px, py = qx, qy
					end
				end
				local function gauge(cx: number, cy: number, val: number, zc: number, inside: boolean, label: string)
					vise.ui.draw_rect(cx - R - 14, cy - R - 14, 2 * R + 28, 2 * R + 40, 0.05, 0.05, 0.06, 0.75, 10)
					arc(cx, cy, 0, 1, R, 0.25, 0.25, 0.28, 1, 9)
					local z0, z1 = math.clamp(zc - zone / 2, 0, 1), math.clamp(zc + zone / 2, 0, 1)
					arc(cx, cy, z0, z1, R, 1.0, 0.35, 0.7, inside and 1 or 0.6, 11)
					for k = 0, 10 do
						local ax, ay = pt(cx, cy, k / 10, R - 12)
						local bx2, by2 = pt(cx, cy, k / 10, R - 6)
						vise.ui.draw_line(ax, ay, bx2, by2, 0.8, 0.8, 0.8, 0.8, 2)
					end
					local nx, ny = pt(cx, cy, val, R - 4)
					vise.ui.draw_line(cx, cy, nx, ny, 1, 1, 1, 1, 4)
					vise.ui.draw_rect(cx - 6, cy - 6, 12, 12, 0.9, 0.9, 0.9, 1, 6)
					local tw = vise.ui.measure_text(label)
					vise.ui.draw_text(cx - tw / 2, cy + R - 4, label, 1, 1, 1, inside and 1 or 0.7)
				end
				local cy = y + R + 16
				gauge(56 + R + 14, cy, MG.a, MG.za, MG.ina, "Q / LT")
				gauge(56 + 3 * R + 50, cy, MG.b, MG.zb, MG.inb, "E / RT")
				local hy = cy + R + 34
				local hw = 4 * R + 64
				vise.ui.draw_rect(56, hy, hw, 10, 0.1, 0.1, 0.1, 0.8, 3)
				vise.ui.draw_rect(56, hy, hw * math.clamp(MG.heat, 0, 1), 10, 0.95, 0.3, 0.15, 1, 3)
				y = hy + 26
			end
		end
		if MAP.on then
			local st = MAP.status
			local px, pw = 56, 780
			local items = MAP_ITEMS
			local title = "MAPPING  -  " .. MAP.bank
			local rows = #items + 3
			vise.ui.draw_rect(px, y, pw, rows * 30 + 16, 0.04, 0.05, 0.08, 0.88, 8)
			vise.ui.draw_text(px + 14, y + 10, title, 1, 0.85, 0.3, 1)
			local yy = y + 44
			for i, it in ipairs(items) do
				local sel = i == MAP.sel
				if sel then vise.ui.draw_rect(px + 6, yy - 5, pw - 12, 28, 0.25, 0.45, 0.9, 0.55, 4) end
				local tag = st[it.id]
				local txt = it.label .. (tag and ("   [" .. tag .. "]") or "")
				if it.values then
					local v = it.values[it.vi]
					txt = string.format("%s:   <  %s  >", it.label, v and v[1] or "?")
				end
				local ok = tag == "saved"
				vise.ui.draw_text(px + 14, yy, txt, ok and 0.55 or 1, 1, ok and 0.55 or 1, sel and 1 or 0.8)
				yy = yy + 30
			end
			vise.ui.draw_text(px + 14, yy + 4, "Up / Down: choose    Left / Right: change    Enter (A): do it    " .. CFG.map_key .. " / Esc (B): close", 0.75, 0.75, 0.8, 1)
			y = yy + 46
		end
		if S.toast and S.toast_t > 0 then
			local tw = vise.ui.measure_text(S.toast)
			vise.ui.draw_rect(56, y, tw + 24, 30, 0.08, 0.24, 0.08, 0.85, 4)
			vise.ui.draw_text(68, y + 6, S.toast, 1, 1, 1, 1)
		end
	end)
end

load_vaults()
do
	local ok, b = pcall(vise.storage.get, "badges")
	if ok and type(b) == "table" then
		CFG.badge_dx, CFG.badge_dy = tonumber(b.dx) or CFG.badge_dx, tonumber(b.dy) or CFG.badge_dy
	end
end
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
	if PROP.ent and vise.native.available() then
		pcall(vise.native.call, N.DELETE_OBJECT[1], N.DELETE_OBJECT[2], buffer.fromstring(PROP.ent))
	end
	if vise.native.available() then
		local busy = HAND.ent ~= nil
		for _, h in ipairs({ COUNTER.ent, HAND.ent }) do
			if h then pcall(vise.native.call, N.DELETE_OBJECT[1], N.DELETE_OBJECT[2], buffer.fromstring(h)) end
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
