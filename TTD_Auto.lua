--[[
	DITZYY HUB  -  Toilet Tower Defense (EP 83), macro player

	Join Toilet Tower Defense, stay in the lobby, execute this script, then import a macro by link in the Macro panel.
	Webhook: paste the link in WEBHOOK_URL near the top of this file.
	Other settings:  workspace/TTD Auto/config.json  (shared by every account on this device).

	FARM: the script teleports into a lift, plays the match (places, upgrades, skips,
	speeds up) and replays over and over.
	The script has to run again after each teleport. Do one of these:
	  * put this file at  workspace/TTD Auto/TTD_Auto.lua, or
	  * set ScriptUrl below to a raw link of this script, or
	  * put this file in your executor's autoexec folder.

	The CONFIG below is only the starting settings for an account that has never run the
	script.
]]

-- >>> TEMPEL LINK WEBHOOK DISCORD DI SINI (di antara tanda kutip) <<<
local WEBHOOK_URL = ""
local GIFT_WEBHOOK_URL = ""

local CONFIG = {
	Macro = "",                 -- the imported macro (filled by the panel)
	Enabled = true,
	Macros = {},                -- imported macros { name, body } (filled by the panel)
	Active = 1,                 -- the picked macro
	Rotate = false,             -- play the macros in turn, one match each
	Eco = true,                 -- FPS 10, no 3D rendering behind the dashboard
	Dashboard = true,           -- full screen dashboard
	Shop = {                    -- lobby, before queueing
		Users = "", Summon = true, MailRare = false, Sell = true, Gift = true, Trc = true,
		KeepCoin = 100000, SummonEvent = "", Version = 0,
	},
	RoundDelay = 30,            -- seconds between lobby rounds (when Farm is off)
	ScriptUrl = "",             -- optional raw link to this script, used to run it again after a teleport

	-- FARM: play matches
	Farm = {
		Enabled = true,            -- play matches (off: lobby jobs only)
		Map = "Christmas",         -- Christmas (Gift Factory), ToiletCity, Desert, CameramanHQ, ToiletHQ, PalmParadise, ToiletLab, ToiletFortress
		ChristmasDifficulty = "Nightmare", -- Auto (most Presents an hour it can win), Easy, Medium, Hard, Nightmare
		Mode = "Auto",             -- other maps: Auto (best pay an hour it can win), Easy, Medium, Hard, Nightmare
		Replay = true,             -- play again after a match instead of going back to the lobby each time
		LobbyEvery = 200,          -- with Replay on, back to the lobby after this many matches
		PrivateLobby = true,       -- started in your private server: come back to it after matches
		SkipMode = "Always",        -- Smart, Always, Off
		SkipMaxAlive = 6,          -- Smart skip: most toilets on the map (0 to 100)
		Speed = "Fastest",         -- Fastest (2x, else 1.5x), "1.5" (1.5x) or Normal
		EquipMode = "Best",        -- Best, Picked, Off
		EquipUnits = {},           -- unit ids for Picked, e.g. { "TitanCameraman" }
		Claim = true,              -- daily, playtime, level rewards and the free code
		UseBoosts = true,
	},

	-- AUTO BUY CRATES: turn on, then set the crates you want to true (price is for 1)
	AutoBuyCrates = {
		Enabled = false,
		MaxPerRound = 10,          -- how many of each crate to buy every round
		KeepGems = 0,              -- never spend below this many Gems
		KeepPresents = 0,          -- never spend below this many Presents
		Crates = {
			SnowCrate = false,            -- 100 Presents
			KrampusCrate = true,          -- 500 Presents
			ChaoticCrate = false,         -- 50 Gems
			FrozenClocklandsCrate = false, -- 150 Gems
			ClassicCrate = false,         -- 200 Gems
			MafiaCrate = false,           -- 200 Gems
			CorruptedCrate = false,       -- 250 Gems
			RuinedCrate = false,          -- 250 Gems
			GadgetCrate = false,          -- 250 Gems
			ItalianCrate = false,         -- 300 Gems
			ItalianCrate2 = false,        -- 300 Gems
			WastelandsCrate = false,      -- 300 Gems
			InfectedCrate = false,        -- 500 Gems
			SpeakerArmadaCrate = false,   -- 500 Gems
			HotSummerCrate = false,       -- 8 Summer Tokens
			RaidCrate = false,            -- 25 Raid Tickets
			GladiatorCrate = false,       -- 25 Ranked Coins
			GoldenGladiatorCrate = false, -- 100 Ranked Coins
			OGCameraCrate = false,        -- 200 OG Coins
		},
	},

	-- AUTO OPEN CRATES: OpenAll = true opens every crate you own, else only the ones set to true
	AutoOpenCrates = {
		Enabled = false,
		OpenAll = false,
		Crates = {
			SnowCrate = true,             -- 100 Presents
			KrampusCrate = true,          -- 500 Presents
			ChaoticCrate = false,         -- 50 Gems
			FrozenClocklandsCrate = false, -- 150 Gems
			ClassicCrate = false,         -- 200 Gems
			MafiaCrate = false,           -- 200 Gems
			CorruptedCrate = false,       -- 250 Gems
			RuinedCrate = false,          -- 250 Gems
			GadgetCrate = false,          -- 250 Gems
			ItalianCrate = false,         -- 300 Gems
			ItalianCrate2 = false,        -- 300 Gems
			WastelandsCrate = false,      -- 300 Gems
			InfectedCrate = false,        -- 500 Gems
			SpeakerArmadaCrate = false,   -- 500 Gems
			HotSummerCrate = false,       -- 8 Summer Tokens
			RaidCrate = false,            -- 25 Raid Tickets
			GladiatorCrate = false,       -- 25 Ranked Coins
			GoldenGladiatorCrate = false, -- 100 Ranked Coins
			OGCameraCrate = false,        -- 200 OG Coins
		},
	},

	-- AUTO SELL: rarities set to true get sold
	-- (equipped, locked and shiny units, and anything Auto mail sends, are never sold)
	AutoSell = {
		Enabled = false,
		KeepShiny = true,
		KeepUnits = {},          -- unit names never sold, e.g. { "TitanCameraman" }
		Rarities = {
			Basic = true,
			Uncommon = true,
			Rare = true,
			Epic = false,
			Legendary = false,
			Mythic = false,
			Godly = false,
			Ultimate = false,
			Celestial = false,
			Exclusive = false,
		},
	},

	-- AUTO MAIL: rarities set to true are sent to SendTo
	AutoMail = {
		Enabled = false,
		SendTo = "",               -- username of the account that gets the units
		Shiny = false,             -- also send every shiny unit
		Units = {},              -- extra unit names to always send, e.g. { "TitanKrampus" }
		Message = "",
		Rarities = {
			Basic = false,
			Uncommon = false,
			Rare = false,
			Epic = false,
			Legendary = false,
			Mythic = false,
			Godly = false,
			Ultimate = true,
			Celestial = true,
			Exclusive = false,
		},
	},

	-- DISCORD WEBHOOK: paste your webhook link in Url
	Webhook = {
		GiftUrl = "",              -- webhook for mail / gift / summon
		Url = "",
		Ping = "",                 -- e.g. "<@123456789012345678>" to get pinged
		OnSend = true,             -- message when units are mailed
		OnGet = true,              -- message when a unit of a rarity below drops
		GetRarities = {
			Basic = false,
			Uncommon = false,
			Rare = false,
			Epic = false,
			Legendary = false,
			Mythic = false,
			Godly = false,
			Ultimate = true,
			Celestial = true,
			Exclusive = false,
		},
	},

	-- AUTO CLAIM
	AutoClaim = {
		ChristmasPassTiers = true,
		ChristmasPassQuests = true,
		DailyWeeklyQuests = true,
		AllQuestsBonus = true,     -- the "complete all daily / weekly" reward
		ChristmasTreeQuests = true,
		AdventCalendar = true,
	},
}

--================================================================================================--
--                                  DO NOT EDIT BELOW THIS LINE                                   --
--================================================================================================--
--[[
	How it talks to the game: the game's own Network.Fire/Invoke checks who calls it and, from an
	executor, sends "please ban me" to the server instead. This script never calls it. It sends the
	same raw DataRemote packets the game builds ({identifier, args...}), with identifiers read from
	ReplicatedStorage.IdentifiersContainer. Player data and item info are only READ from the game's
	framework (PlrDataHandler / Inventory), which sends nothing.
]]

------------------------------------------------------------------------ services
-- autoexec / queue_on_teleport run this before the game has loaded
if not game:IsLoaded() then game.Loaded:Wait() end
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
while not Players.LocalPlayer do task.wait(0.1) end
local LP = Players.LocalPlayer
local LOBBY_PLACE, MATCH_PLACE = 13775256536, 14082129854

-- run again after a teleport started by the farm: a copy started by autoexec is already running here
local env = (type(getgenv) == "function" and getgenv()) or _G
if env.TTD_AUTO_FROM_TELEPORT then
	env.TTD_AUTO_FROM_TELEPORT = nil
	task.wait(3)
	if LP:GetAttribute("TTDAutoRun") ~= nil then return end
end

-- console + the last lines for the menu's Activity box
local recent = {}
local onLog -- set by the menu
local function remember(line)
	table.insert(recent, os.date("%H:%M:%S") .. "  " .. line)
	while #recent > 8 do table.remove(recent, 1) end
	if onLog then pcall(onLog) end
end
local function log(...)
	print("[TTD]", ...)
	local parts = {}
	for i = 1, select("#", ...) do parts[i] = tostring((select(i, ...))) end
	remember(table.concat(parts, " "))
end
local function warnf(...)
	warn("[TTD]", ...)
	local parts = {}
	for i = 1, select("#", ...) do parts[i] = tostring((select(i, ...))) end
	remember("! " .. table.concat(parts, " "))
end
-- session counters shown in the menu
local stats = { bought = 0, opened = 0, sold = 0, mailed = 0, claimed = 0, matches = 0, won = 0, lost = 0 }

-- one copy at a time: a new run takes the token, the old loop sees it changed and stops
local RUN = HttpService:GenerateGUID(false)
LP:SetAttribute("TTDAutoRun", RUN)
local function alive()
	return LP:GetAttribute("TTDAutoRun") == RUN
end

------------------------------------------------------------------------ executor functions
-- the HTTP function has different names on different executors
local httpRequest = (syn and syn.request) or (http and http.request) or http_request or request
	or (fluxus and fluxus.request)

-- crate id -> { currency key in Currencies, price of 1 } (from the EP 83 shop scripts)
-- buy order = this order
local CRATE_ORDER = { "SnowCrate", "KrampusCrate", "ChaoticCrate", "FrozenClocklandsCrate", "ClassicCrate", "MafiaCrate",
	"CorruptedCrate", "RuinedCrate", "GadgetCrate", "ItalianCrate", "ItalianCrate2", "WastelandsCrate", "InfectedCrate",
	"SpeakerArmadaCrate", "HotSummerCrate", "RaidCrate", "GladiatorCrate", "GoldenGladiatorCrate", "OGCameraCrate" }
local CRATES = {
	SnowCrate = { "Present_Christmas2026", 100 },
	KrampusCrate = { "Present_Christmas2026", 500 },
	ChaoticCrate = { "Gems", 50 },
	FrozenClocklandsCrate = { "Gems", 150 },
	ClassicCrate = { "Gems", 200 },
	MafiaCrate = { "Gems", 200 },
	CorruptedCrate = { "Gems", 250 },
	RuinedCrate = { "Gems", 250 },
	GadgetCrate = { "Gems", 250 },
	ItalianCrate = { "Gems", 300 },
	ItalianCrate2 = { "Gems", 300 },
	WastelandsCrate = { "Gems", 300 },
	InfectedCrate = { "Gems", 500 },
	SpeakerArmadaCrate = { "Gems", 500 },
	HotSummerCrate = { "SummerTokens", 8 },
	RaidCrate = { "RaidTickets", 25 },
	GladiatorCrate = { "RankedCoins", 25 },
	GoldenGladiatorCrate = { "RankedCoins", 100 },
	OGCameraCrate = { "OG_Coins_OGEvent_2025", 200 },
}

------------------------------------------------------------------------ settings + auto save
-- CONFIG above holds the defaults. Every change in the menu is saved to
-- workspace/TTD Auto/config.json, shared by every account on this device.
local SAVE_FOLDER = "TTD Auto"
local SAVE_FILE = SAVE_FOLDER .. "/config.json" -- one config for every account on this device
local OLD_SAVE_FILE = SAVE_FOLDER .. "/" .. LP.Name .. ".json" -- read once if there is no shared config yet
local canSave = type(readfile) == "function" and type(writefile) == "function"

local function isList(t)
	return type(t) == "table" and (next(t) == nil or t[1] ~= nil)
end
local function copy(v)
	if type(v) ~= "table" then return v end
	local t = {}
	for k, x in pairs(v) do t[k] = copy(x) end
	return t
end
-- saved values over the defaults; keys the defaults do not know are dropped, new defaults are kept
local function overlay(def, saved)
	local out = {}
	for k, v in pairs(def) do
		local s = type(saved) == "table" and saved[k]
		if type(v) == "table" then
			if isList(v) then
				out[k] = isList(s) and copy(s) or copy(v)
			else
				out[k] = overlay(v, s)
			end
		elseif s ~= nil and type(s) == type(v) then
			out[k] = s
		else
			out[k] = v
		end
	end
	return out
end

local cfg = copy(CONFIG)
if canSave then
	local ok, saved = pcall(function()
		local hasFile = (type(isfile) == "function" and isfile(SAVE_FILE)) or (type(isfile) ~= "function" and pcall(readfile, SAVE_FILE))
		if hasFile then return HttpService:JSONDecode(readfile(SAVE_FILE)) end
		local old = HttpService:JSONDecode(readfile(OLD_SAVE_FILE)) -- errors when there is none
		return old
	end)
	if ok and type(saved) == "table" then
		cfg = overlay(CONFIG, saved)
	end
end

-- terkunci untuk macro: menimpa setelan lama yang tersimpan
cfg.Farm.SkipMode, cfg.Farm.Speed, cfg.Farm.Replay = "Always", "Fastest", true

-- no menu: the script always runs
cfg.Enabled, cfg.Farm.Enabled = true, true
-- the link saved from the panel wins; the one at the top of this file is used when the panel has none
if cfg.Webhook.Url == "" then cfg.Webhook.Url = WEBHOOK_URL end
if cfg.Webhook.GiftUrl == "" then cfg.Webhook.GiftUrl = GIFT_WEBHOOK_URL end
if cfg.Shop.SummonEvent == "" then cfg.Shop.SummonEvent = "RE_a6f64958171e802ba276283d9b105de22f011184f7c93a4c88f2345441f479e7" end
if cfg.Shop.Version < 3 then -- once: a config saved before these defaults had everything off
	local shop = cfg.Shop
	shop.Summon, shop.MailRare, shop.Sell, shop.Gift, shop.Trc = true, false, true, true, true
	shop.KeepCoin, shop.Version = 100000, 3
end
cfg.Farm.Claim = true
cfg.AutoClaim = cfg.AutoClaim or {}
for _, key in ipairs({ "ChristmasPassTiers", "ChristmasPassQuests", "DailyWeeklyQuests", "AllQuestsBonus", "ChristmasTreeQuests" }) do
	cfg.AutoClaim[key] = true
end
cfg.AutoClaim.AdventCalendar = false

if cfg.Shop.Version < 4 then -- once: kaitun returns to the lobby every 200 matches
	cfg.Farm.LobbyEvery, cfg.Shop.Version = 200, 4
end

-- kaitun: a loader may set getgenv().TTD_KAITUN before running this; it wins over saved settings
local kaitun = type(env.TTD_KAITUN) == "table" and env.TTD_KAITUN or {}
for _, part in ipairs({ "Shop", "Farm", "Webhook" }) do
	for k, v in pairs(kaitun[part] or {}) do cfg[part][k] = v end
end
for _, k in ipairs({ "Rotate", "Eco", "Dashboard" }) do
	if kaitun[k] ~= nil then cfg[k] = kaitun[k] end
end

local dirty = canSave -- write the file once, so new defaults are saved
local function markDirty() dirty = true end
local function saveNow()
	if not canSave then return end
	dirty = false
	pcall(function()
		if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder(SAVE_FOLDER) then
			makefolder(SAVE_FOLDER)
		end
		writefile(SAVE_FILE, HttpService:JSONEncode(cfg))
	end)
end

------------------------------------------------------------------------ macro (imported by link, kept in the config)
local Macro = { actions = {}, units = {}, info = nil }

-- returns { actions, units, info } or nil, reason
function Macro.parse(text)
	local ok, d = pcall(HttpService.JSONDecode, HttpService, text)
	if not ok or type(d) ~= "table" or type(d.Actions) ~= "table" then return nil, "isi link bukan file macro" end
	local speed = tonumber(type(d.Audit) == "table" and d.Audit.Speed) or 1
	local actions, units, seen, handleUnit, skipped = {}, {}, {}, {}, 0
	for _, a in ipairs(d.Actions) do
		local kind = type(a) == "table" and string.lower(tostring(a.Kind)) or ""
		local at = type(a) == "table" and (tonumber(a.GameWaveTime) or (tonumber(a.WaveTime) or 0) * speed)
		local item = { kind = kind, wave = type(a) == "table" and tonumber(a.Wave), at = at, h = type(a) == "table" and a.Handle }
		if kind == "place" and item.wave and item.h and type(a.Name) == "string" and type(a.Position) == "table" then
			local x, y, z = tonumber(a.Position[1]), tonumber(a.Position[2]), tonumber(a.Position[3])
			if not (x and y and z) then return nil, "posisi unit rusak" end
			item.unit, item.pos, item.param = a.Name, Vector3.new(x, y, z), a.Param or 1
			handleUnit[item.h] = a.Name
			if not seen[a.Name] then
				seen[a.Name] = true
				table.insert(units, a.Name)
			end
			table.insert(actions, item)
		elseif (kind == "upgrade" or kind == "sell") and item.wave and handleUnit[item.h] then
			item.unit, item.level = handleUnit[item.h], tonumber(a.Level)
			if kind == "sell" or item.level then table.insert(actions, item) else skipped += 1 end
		elseif kind ~= "speed" then -- the script always uses the fastest speed
			skipped += 1
		end
	end
	if #units == 0 then return nil, "macro tidak berisi unit" end
	-- "ChristmasNightmare" -> Christmas, Nightmare; a map with no tier in its name plays Nightmare
	local name = tostring(d.Map or "")
	local diff = tostring(type(d.Audit) == "table" and d.Audit.Difficulty or name)
	if name == "" then return nil, "macro tidak punya nama map" end
	local tier = "Nightmare"
	for _, t in ipairs({ "Easy", "Medium", "Hard", "Nightmare" }) do
		if string.sub(name, -#t) == t then
			name, tier = string.sub(name, 1, -#t - 1), t
			break
		elseif string.find(diff, t, 1, true) then
			tier = t
		end
	end
	return { actions = actions, units = units, info = { map = name, tier = tier, steps = #actions, skipped = skipped } }
end

function Macro.use(m)
	Macro.actions, Macro.units, Macro.info = m and m.actions or {}, m and m.units or {}, m and m.info or nil
	if m then
		cfg.Farm.Map, cfg.Farm.ChristmasDifficulty, cfg.Farm.Mode = m.info.map, m.info.tier, m.info.tier
	end
end

function Macro.describe()
	local i = Macro.info
	if not i then return "Belum ada macro. Tempel link lalu tekan Import." end
	return string.format("Total step: %d\nMap: %s (%s)\nUnit: %s%s", i.steps, i.map, i.tier, table.concat(Macro.units, ", "),
		i.skipped > 0 and ("\nDilewati (tidak didukung): " .. i.skipped) or "")
end

------------------------------------------------------------------------ hub: macro list, session stats
local Hub = { loaded = "", uptime = os.clock() }
do
	if cfg.Macro ~= "" then
		local m = Macro.parse(cfg.Macro)
		if m and #cfg.Macros == 0 then
			table.insert(cfg.Macros, { name = m.info.map .. " " .. m.info.tier, body = cfg.Macro })
		end
		cfg.Macro = ""
		markDirty()
	end
	function Hub.index()
		local i = tonumber(cfg.Rotate and Hub.rot or cfg.Active) or 1
		return cfg.Macros[i] and i or 1
	end
	-- kaitun macro links: downloaded each run, same name replaces the old copy
	for _, url in ipairs(kaitun.MacroUrls or {}) do
		local ok, body = pcall(function() return game:HttpGet(url) end)
		local m = ok and Macro.parse(body)
		if m then
			local name, at = m.info.map .. " " .. m.info.tier, #cfg.Macros + 1
			for i, e in ipairs(cfg.Macros) do
				if e.name == name then at = i end
			end
			cfg.Macros[at] = { name = name, body = body }
			markDirty()
		else
			warnf("macro gagal diambil: " .. tostring(url))
		end
	end

	function Hub.apply()
		local entry = cfg.Macros[Hub.index()]
		local body = entry and entry.body or ""
		if body == Hub.loaded then return end
		Hub.loaded = body
		Macro.use(body ~= "" and (Macro.parse(body)) or nil)
	end
end


------------------------------------------------------------------------ helpers
local function num(v) return tonumber(v) or 0 end
-- accepts a list { "A", "B" } or switches { A = true, B = false }
local function setOf(list)
	local s = {}
	if type(list) ~= "table" then return s end
	for k, v in pairs(list) do
		if type(k) == "number" then
			s[string.lower(tostring(v))] = true
		elseif v == true then
			s[string.lower(tostring(k))] = true
		end
	end
	return s
end
local function inSet(set, v) return v ~= nil and set[string.lower(tostring(v))] == true end
local function waitFor(fn, timeout)
	local t0 = os.clock()
	while os.clock() - t0 < timeout do
		if fn() then return true end
		task.wait(0.25)
	end
	return fn() and true or false
end

------------------------------------------------------------------------ raw network
-- sha512/256 of each network name (IdentifiersContainer["RE_"..hash] / ["RF_"..hash.."_S" / "_R"])
local HASH = {
	GiftCrates = "568aa1290c312f898edaff1a0e3ad1a8d5116b426fbf12d7d2f90b60f83d39ad",
	RewindShopBuy = "2b642fd2f8ff4205682a611082ba5e4cbe57992018b138bc68675090bf2f81f7",
	SellTroops = "a0e455bacc8e733fc688948302e8c887df8cb99f43a78b2d20c57fe549aec5fc",
	PurchaseCrates = "06fdd317a18e569c62de985989a764b84176e222b86d20f1fdf878d309ca1823",
	OpenCrates = "36c24ca0c15be2f6dafac27b984ad32fb18425eda49e23c153df96804dbbbfb9",
	PostOffice_SendGift = "711df440021ecfdd746fdd61925d59482955df21a13d3386d2ed11567fbf6847",
	ClaimQuestReward = "97616fefac05d11d9b8b27c14573e6282e885922e14b4c609dd2e3341bad60d9",
	ClaimQuestsAllCompletedReward = "376d9beb02ea73319402f475264da199df2a6217c8b91b1b8a6c7f931a464b08",
	-- farm: lobby
	QueueLeaderChanged = "d36c98c8c084d532f9b5eb110d5b1e6d549685242939be1e879ff7dff58a5d89",
	SetLiftDifficulty = "6d6d11837ab07a74de60b1a5dcef3e7842a3e25a18d963dfa59e5258efc3e2d1",
	StartTeleport = "c2807b4aed32ee0b8118bbb4bd6d43a3bc9d5c0a688e06cde52f3f4e1f2b50c3",
	ToggleEquipTroop = "3becfe855dbdfda9b2d7daeadbeaf7b7247743142c5b392cc7153259ef97cb50",
	UnequipAllTroops = "1edda84065d0e3995be0bad774e389c1c947efd6e8b9ffe02bf915e2bff72494",
	UseTimedBoost = "391aead9e69a2515ad15d39d4041b29860df1c6d5abe42979f4dbf0b086bec80",
	Daily_Rewards_Try_Claim = "ed7a8caa512339024743d4e02667fd0f6dd94f2ef354822c10b1ee38d5616c8d",
	PlayTimeRewards_Try_Claim = "98a59e4d90bdb07157573747c16da466bec3f73d8c5c072ebdbbf36ccf569252",
	Codes_Redeem = "885b409e0f0ef0688297210157a1ec0d0da59a5f3516a75947ac61c88a4561c3",
	-- farm: match
	SellTroop = "a0351b315c12b46fd2d7b8c2b008e19700201495f63ae407434e027d735cbcff",
	TryPlaceTroop = "61be1b53ca512c4feac6a8c0555080b92dfbeb030726e473dc1b130ef5d2463b",
	UpgradeTroop = "807555be05f1ec173b4f88d8fddb49136c981240ee14f40e28b3d696c929aab3",
	VoteSkipWave = "f8ee0dbd9752ddf23ffe5d090ae2798a97f10fcbfb4c5935d8cc7a2b4556116a",
	VoteMap = "d86c8563b85f2c459fd18b9a35d3a74fb127e4bd224aaa73d4ffce93f52ca88a",
	SetMapDifficulties = "6b884c0451dd17bd7df6ae641ffb82252e0257a8319fb52d58c07d5c1b4d3333",
	ShowMatchFinishStat = "88c83bc86e8f4f4fc712470f1c22409abe57c54dfab3cbc26af2e1438729f34a",
	PlayMatchAgain = "0c911ec31911c72ec93be71925e7ff69e60553031e1efce16eb50ac8271853e5",
	TeleportToLobby = "6f24347c70e194d58f85ebe8188a41e9acdde9d995bfec522f0c994e5bcdacd7",
}

local Net = {}
do
	local container = RS:WaitForChild("IdentifiersContainer", 60)
	local nc = RS:WaitForChild("NetworkingContainer", 60)
	local dataRemote = nc and nc:WaitForChild("DataRemote", 60)
	assert(container and dataRemote, "[TTD] network not found (are you in Toilet Tower Defense?)")

	local byName = {}
	local function idOf(key)
		local v = byName[key]
		if v then return v end
		local child = container:FindFirstChild(key) or container:WaitForChild(key, 5)
		if child and child:IsA("StringValue") then
			byName[key] = child.Value
			return child.Value
		end
		return nil
	end

	local NIL = idOf("NilIdentifier")
	local OK = idOf("NetworkFunc_Success")
	assert(NIL and OK, "[TTD] network identifiers missing")

	local pending = {}
	local handlers = {} -- event id -> { fn = true }
	dataRemote.OnClientEvent:Connect(function(items)
		if type(items) ~= "table" then return end
		for _, item in ipairs(items) do
			if type(item) == "table" then
				local slot = type(item[2]) == "string" and pending[item[2]]
				local list = handlers[item[1]]
				if list and not (slot and item[1] == slot.rID) then
					-- a server -> client event we listen to: {id, args...}
					local n = #item
					local a = {}
					for i = 2, n do
						local v = item[i]
						if v == NIL then v = nil end
						a[i - 1] = v
					end
					for fn in pairs(list) do
						task.spawn(function()
							local ok, err = pcall(fn, table.unpack(a, 1, math.max(0, n - 1)))
							if not ok then warnf("event handler: " .. tostring(err)) end
						end)
					end
				end
				if slot and item[1] == slot.rID then
					local n = #item
					local out = {}
					for i = 4, n do
						local v = item[i]
						if v == NIL then v = nil end
						out[i - 3] = v
					end
					slot.ok = item[3] == OK
					slot.results, slot.n = out, math.max(0, n - 3)
					slot.done = true
				end
			end
		end
	end)

	local function pack(t, n)
		for i = 1, n do
			if t[i] == nil then t[i] = NIL end
		end
		return t
	end

	function Net.fire(name, ...)
		local h = HASH[name]
		local id = h and idOf("RE_" .. h)
		if not id then
			warnf("no game event " .. tostring(name) .. " on this server")
			return false
		end
		local n = select("#", ...)
		dataRemote:FireServer({ pack({ id, ... }, n + 1) })
		return true
	end

	-- listen to a server -> client event; returns a function that stops listening
	function Net.on(name, fn)
		local h = HASH[name]
		local id = h and idOf("RE_" .. h)
		if not id then
			warnf("no game event " .. tostring(name) .. " on this server")
			return function() end
		end
		handlers[id] = handlers[id] or {}
		handlers[id][fn] = true
		return function()
			if handlers[id] then handlers[id][fn] = nil end
		end
	end

	local function uuid()
		local b = table.create(16)
		for i = 1, 16 do b[i] = string.char(math.random(48, 122)) end
		return table.concat(b)
	end

	-- (true, results...) or (false, reason)
	function Net.invoke(name, timeout, ...)
		local h = HASH[name]
		local sID, rID = h and idOf("RF_" .. h .. "_S"), h and idOf("RF_" .. h .. "_R")
		if not (sID and rID) then return false, "no function " .. tostring(name) end
		local tag = uuid()
		local slot = { done = false, rID = rID, ok = false, results = {}, n = 0 }
		pending[tag] = slot
		local n = select("#", ...)
		dataRemote:FireServer({ pack({ sID, tag, ... }, n + 2) })
		local t0 = os.clock()
		while not slot.done and os.clock() - t0 < (timeout or 15) do task.wait(0.1) end
		pending[tag] = nil
		if not slot.done then return false, "timeout" end
		if not slot.ok then return false, "error" end
		return true, table.unpack(slot.results, 1, slot.n)
	end
end

------------------------------------------------------------------------ game data (read only)
local MF = require(RS:WaitForChild("MultiboxFramework"))
while not MF.Loaded do task.wait(0.5) end
local PlrData = MF.PlrDataHandler
local Inventory = MF.Inventory

local function data()
	local ok, d = pcall(function() return PlrData:GetLocalPlayerData() end)
	return ok and type(d) == "table" and d or {}
end
local function currency(key)
	local c = data().Currencies
	return num(type(c) == "table" and c[key])
end

local function rarityOf(unitId)
	local ok, conf = pcall(Inventory.GetItemConfig, "Troops", unitId)
	return ok and type(conf) == "table" and conf.Rarity or "Unknown"
end
local function displayName(category, id)
	local ok, conf = pcall(Inventory.GetItemConfig, category, id)
	return ok and type(conf) == "table" and conf.DisplayName or tostring(id)
end

-- InventoryItems[category][itemId][uid] = copy data { L, DL, T, SH, ... }
local function copies(category)
	local out = {}
	local inv = data().InventoryItems
	local cat = type(inv) == "table" and inv[category]
	for itemId, uids in pairs(type(cat) == "table" and cat or {}) do
		if type(uids) == "table" then
			for uid, c in pairs(uids) do
				table.insert(out, { id = itemId, uid = uid, c = type(c) == "table" and c or {} })
			end
		end
	end
	return out
end
local function locked(c) return c.L == true or c.DL == true end
local function equippedSet()
	local s = {}
	for k, v in pairs(data().EquippedTroopIds or {}) do
		s[k] = true
		if type(v) == "string" then s[v] = true end
	end
	return s
end
local function crateCount(id)
	local inv = data().InventoryItems
	local t = type(inv) == "table" and type(inv.Crates) == "table" and inv.Crates[id]
	local n = 0
	for _ in pairs(type(t) == "table" and t or {}) do n += 1 end
	return n
end
-- where are we: EP 83 dropped the old ReplicatedStorage.IsLobby flag, so look at what the place holds.
-- A match has ReplicatedStorage.MatchData; the lobby has Workspace.Worlds.Lobby (no MatchData)
local function flag(name)
	local v = RS:FindFirstChild(name)
	return v ~= nil and v:IsA("BoolValue") and v.Value == true
end
local function isMatch()
	return flag("IsMainGame") or game.PlaceId == MATCH_PLACE or RS:FindFirstChild("MatchData") ~= nil
end
local function isLobby()
	if isMatch() or flag("IsTradingPlaza") then return false end
	if flag("IsLobby") or game.PlaceId == LOBBY_PLACE then return true end
	for _, name in ipairs({ "Worlds", "NewWorlds" }) do
		local w = workspace:FindFirstChild(name)
		if w and w:FindFirstChild("Lobby") then return true end
	end
	return false
end

------------------------------------------------------------------------ webhook
local function webhook(title, lines, color, to)
	local w = cfg.Webhook
	local url = type(w) == "table" and w.Url or ""
	if type(to) == "string" and to ~= "" then url = to end
	if type(url) ~= "string" or not string.find(url, "^https://") then return end
	local body = {
		username = "TTD Auto",
				embeds = { {
			title = title,
			description = table.concat(lines, "\n"):sub(1, 4000),
			color = color or 0x5865F2,
			footer = { text = "Ditzyy Hub  |  " .. os.date("!%Y-%m-%d %H:%M UTC") },
		} },
	}
	if not httpRequest then
		warnf("this executor has no HTTP request function: webhook off")
		return
	end
	task.spawn(function()
		local ok, err = pcall(httpRequest, {
			Url = url,
			Method = "POST",
			Headers = { ["Content-Type"] = "application/json" },
			Body = HttpService:JSONEncode(body),
		})
		if not ok then warnf("webhook failed: " .. tostring(err)) end
	end)
end

------------------------------------------------------------------------ mail picks
local function mailWanted(unitId, copy)
	local m = cfg.AutoMail
	if not (m and m.Enabled) then return false end
	if inSet(setOf(m.Units), unitId) then return true end
	if inSet(setOf(m.Rarities), rarityOf(unitId)) then return true end
	return m.Shiny == true and copy.SH == true
end

------------------------------------------------------------------------ jobs
local function claimAll()
	local c = cfg.AutoClaim or {}
	-- Christmas pass (real RemoteEvents in ReplicatedStorage.ChristmasPass)
	local cp = RS:FindFirstChild("ChristmasPass")
	if cp and (c.ChristmasPassTiers or c.ChristmasPassQuests) then
		local ok, st = pcall(function() return cp.GetState:InvokeServer() end)
		if ok and type(st) == "table" then
			if c.ChristmasPassQuests then
				for kind, list in pairs({ Daily = st.DailyQuests, Weekly = st.WeeklyQuests }) do
					for _, q in ipairs(type(list) == "table" and list or {}) do
						if type(q) == "table" and not q.Claimed and q.Id and num(q.Progress) >= num(q.Goal) then
							cp.ClaimQuest:FireServer(kind, q.Id)
							stats.claimed += 1
							log("pass quest claimed: " .. kind .. " " .. tostring(q.Id))
							task.wait(0.5)
						end
					end
				end
			end
			if c.ChristmasPassTiers then
				local level, claimed = num(st.Level), type(st.ClaimedTiers) == "table" and st.ClaimedTiers or {}
				for i = 1, level do
					if claimed["T" .. i] ~= true then
						cp.ClaimAll:FireServer()
						stats.claimed += 1
						log("pass tiers claimed (level " .. level .. ")")
						task.wait(0.5)
						break
					end
				end
			end
		end
	end

	-- daily / weekly quests: done when progress >= Requirements[2] and not claimed (q[2])
	if c.DailyWeeklyQuests or c.AllQuestsBonus then
		local okQ, qdata = pcall(function() return MF:WaitForModule("SharedData").QuestsData.Quests end)
		local quests = data().Quests
		if okQ and type(qdata) == "table" and type(quests) == "table" then
			for kind, flag in pairs({ Daily = false, Weekly = true }) do
				local bucket = quests[kind]
				local list = type(bucket) == "table" and bucket.Quests
				local total, claimed = 0, 0
				for id, q in pairs(type(list) == "table" and list or {}) do
					local conf = qdata[id]
					local need = conf and conf.Requirements and num(conf.Requirements[2])
					if type(q) == "table" and need then
						total += 1
						if q[2] == true then
							claimed += 1
						elseif num(q[1]) >= need and c.DailyWeeklyQuests then
							Net.fire("ClaimQuestReward", kind, id)
							stats.claimed += 1
							log("quest claimed: " .. kind .. " " .. tostring(id))
							task.wait(0.4)
						end
					end
				end
				-- once a reset period, after the server shows every quest claimed: the "all done" reward
				local key = "TTDAll" .. kind .. tostring(type(bucket) == "table" and bucket.LastResetTime)
				if c.AllQuestsBonus and total > 0 and claimed >= total and not LP:GetAttribute(key) then
					Net.fire("ClaimQuestsAllCompletedReward", flag)
					LP:SetAttribute(key, true)
					stats.claimed += 1
					log("all " .. kind .. " quests reward claimed")
				end
			end
		end
	end

	-- Christmas tree quests: claim the finished one, start the next
	local tq = RS:FindFirstChild("ChristmasTreeQuests")
	if tq and c.ChristmasTreeQuests then
		local okC, conf = pcall(require, RS:FindFirstChild("ChristmasTreeQuestConfig"))
		local ok, st = pcall(function() return tq.GetState:InvokeServer() end)
		if ok and type(st) == "table" and st.ActiveQuest and not st.QuestsEnded then
			local quest = okC and type(conf) == "table" and conf.Quests and conf.Quests[st.ActiveQuest]
			if not st.Started then
				tq.Action:FireServer("SeenIntro", st.ActiveQuest)
				task.wait(0.5)
				tq.Action:FireServer("StartQuest")
				stats.claimed += 1
				log("tree quest " .. tostring(st.ActiveQuest) .. " started")
			elseif quest and num(st.Progress) >= num(quest.Goal) then
				tq.Action:FireServer("ClaimQuest")
				stats.claimed += 1
				log("tree quest " .. tostring(st.ActiveQuest) .. " claimed")
			end
		end
	end

	-- advent calendar: today's free gift
	local ac = RS:FindFirstChild("AdventCalendar")
	if ac and c.AdventCalendar then
		local ok, st = pcall(function() return ac.GetState:InvokeServer() end)
		if ok and type(st) == "table" and num(st.Day) > 0 then
			local got = false
			for _, d in pairs(type(st.Free) == "table" and st.Free or {}) do
				if num(d) == num(st.Day) then got = true end
			end
			if not got then
				ac.Claim:FireServer(st.Day)
				stats.claimed += 1
				log("advent day " .. tostring(st.Day) .. " claimed")
			end
		end
	end
end

local unsold = {} -- crate id -> os.clock() until which it is skipped (shop did not sell it)
local function buyCrates()
	local b = cfg.AutoBuyCrates
	if not (b and b.Enabled) then return end
	local picked, list = setOf(b.Crates), {}
	for _, id in ipairs(CRATE_ORDER) do
		if picked[string.lower(id)] then table.insert(list, id) end
	end
	for name in pairs(picked) do
		local known = false
		for _, id in ipairs(CRATE_ORDER) do if string.lower(id) == name then known = true end end
		if not known then
			for k, v in pairs(b.Crates) do
				local id = type(k) == "number" and v or k
				if string.lower(tostring(id)) == name then table.insert(list, tostring(id)) end
			end
		end
	end
	for _, id in ipairs(list) do
		if not alive() then return end
		if (unsold[id] or 0) > os.clock() then continue end
		local info = CRATES[id]
		local cur, price = info and info[1], info and info[2]
		local keep = (cur == "Gems" and num(b.KeepGems)) or (cur == "Present_Christmas2026" and num(b.KeepPresents)) or 0
		local left = math.max(1, num(b.MaxPerRound))
		while left > 0 and alive() do
			local option
			if price then
				local spare = currency(cur) - keep
				local n = math.floor(spare / price)
				option = (n >= 10 and left >= 10 and "Buy10") or (n >= 3 and left >= 3 and "Buy3") or (n >= 1 and "Buy1")
			else
				option = "Buy1" -- unknown price: try one, see if it lands
			end
			if not option then break end
			local before, money = crateCount(id), cur and currency(cur)
			Net.fire("PurchaseCrates", id, option)
			local took = waitFor(function()
				return crateCount(id) > before or (money and currency(cur) < money)
			end, 4)
			if not took then
				unsold[id] = os.clock() + 300
				log("could not buy " .. id .. " (not in the shop or not enough currency): retry in 5 min")
				break
			end
			local n = tonumber(string.match(option, "%d+")) or 1
			left -= n
			stats.bought += n
			log("bought " .. n .. "x " .. id)
			task.wait(1.2)
		end
	end
end

local function openCrates()
	local o = cfg.AutoOpenCrates
	if not (o and o.Enabled) then return end
	local want, failed = setOf(o.Crates), {}
	for _ = 1, 60 do
		if not alive() then return end
		-- one crate type at a time: OpenCrates(uid of one copy, how many of that type, max 8)
		local byId = {}
		for _, c in ipairs(copies("Crates")) do
			if not locked(c.c) and not failed[c.id] and (o.OpenAll or inSet(want, c.id)) then
				byId[c.id] = byId[c.id] or {}
				table.insert(byId[c.id], c.uid)
			end
		end
		local id, uids = next(byId)
		if not id then return end
		local n = math.min(8, #uids)
		local before = crateCount(id)
		Net.fire("OpenCrates", uids[1], n)
		local opened = waitFor(function() return crateCount(id) < before end, 6)
		if not opened then
			log("opening " .. id .. " did nothing: skipping it this round")
			failed[id] = true
			continue
		end
		stats.opened += before - crateCount(id)
		log("opened " .. (before - crateCount(id)) .. "x " .. id)
		task.wait(2.5) -- the game plays the opening; give it time before the next one
	end
end

local userIdCache = {}
local mailFullWarned = false
local function autoMail()
	local m = cfg.AutoMail
	if not (m and m.Enabled) then return end
	local to = tostring(m.SendTo or "")
	if to == "" then return end
	if string.lower(to) == string.lower(LP.Name) then return end -- this is the receiver
	if num(LP:GetAttribute("TradeAccess")) == 2 then
		log("mail: the game does not let this account send mail yet (TradeAccess 2)")
		return
	end
	local uid = userIdCache[string.lower(to)]
	if not uid then
		local ok, res = pcall(Players.GetUserIdFromNameAsync, Players, to)
		if not ok or not res then
			warnf("mail: no Roblox account named " .. to)
			return
		end
		uid = res
		userIdCache[string.lower(to)] = uid
	end
	local eq = equippedSet()
	local sent, refused = {}, 0
	for _, c in ipairs(copies("Troops")) do
		if not alive() then break end
		if not eq[c.uid] and not locked(c.c) and c.c.T ~= false and mailWanted(c.id, c.c) then
			local ok, res, why = Net.invoke("PostOffice_SendGift", 20, uid, "Troops", c.uid, 0, tostring(m.Message or ""))
			if ok and res == true then
				table.insert(sent, string.format("**%s** (%s)%s", displayName("Troops", c.id), rarityOf(c.id), c.c.SH and " ✨Shiny" or ""))
				stats.mailed += 1
				log("mailed " .. c.id .. " to " .. to)
				mailFullWarned = false
			else
				local reason = tostring(why or res)
				refused += 1
				warnf("mail refused for " .. c.id .. ": " .. reason)
				if reason == "TooManyPackages" then
					if not mailFullWarned then
						mailFullWarned = true
						webhook("Mail inbox full", { to .. " has 100 packages waiting: claim them in the Post Office." }, 0xED4245)
					end
					break
				end
				if refused >= 5 then break end
			end
			if #sent >= 100 then break end
			task.wait(math.max(1, num(m.DelayBetween)))
		end
	end
	if #sent > 0 and cfg.Webhook and cfg.Webhook.OnSend then
		table.insert(sent, 1, "Sent to **" .. to .. "**:")
		webhook("Mailed " .. (#sent - 1) .. " unit(s)", sent, 0x57F287)
	end
end

local function autoSell()
	local s = cfg.AutoSell
	if not (s and s.Enabled) then return end
	local rar, keep = setOf(s.Rarities), setOf(s.KeepUnits)
	if next(rar) == nil then return end
	local eq, list = equippedSet(), {}
	for _, c in ipairs(copies("Troops")) do
		if inSet(rar, rarityOf(c.id)) and not eq[c.uid] and not locked(c.c) and not inSet(keep, c.id)
			and not (s.KeepShiny ~= false and c.c.SH == true) and not mailWanted(c.id, c.c) then
			table.insert(list, c.uid)
			if #list >= 100 then break end
		end
	end
	if #list > 0 then
		Net.fire("SellTroops", list)
		stats.sold += #list
		log("sold " .. #list .. " units")
	end
end

-- webhook when a unit of a picked rarity shows up (crates, rewards, mail, anything)
local seen
local function watchNewUnits()
	local w = cfg.Webhook
	local now = {}
	for _, c in ipairs(copies("Troops")) do now[c.uid] = c end
	if seen == nil then
		seen = now -- first look: what we already have does not count
		return
	end
	local want = setOf(w and w.GetRarities)
	local lines = {}
	for uid, c in pairs(now) do
		if not seen[uid] and inSet(want, rarityOf(c.id)) then
			table.insert(lines, string.format("**%s** (%s)%s", displayName("Troops", c.id), rarityOf(c.id), c.c.SH and " ✨Shiny" or ""))
		end
	end
	seen = now
	if #lines > 0 and w and w.OnGet then
		webhook("Got " .. #lines .. " unit(s)", lines, 0xFEE75C)
		log("got: " .. table.concat(lines, ", "))
	end
end

------------------------------------------------------------------------ farm: run again after a teleport
-- the farm teleports between the lobby and match servers; the script must start again on the other side
local SCRIPT_FILE = SAVE_FOLDER .. "/TTD_Auto.lua"
local queueTeleport = queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport)
	or (fluxus and fluxus.queue_on_teleport)
local rerunHow = "none"
local armed = false
local function armRerun()
	-- once a server: some executors run every queued copy
	if armed or type(queueTeleport) ~= "function" then return end
	if env.TTD_AUTO_QUEUED == game.JobId then -- an earlier run on this server already queued one
		armed, rerunHow = true, env.TTD_AUTO_RERUN or "file"
		return
	end
	local loader
	if type(isfile) == "function" and type(readfile) == "function" and pcall(isfile, SCRIPT_FILE) and isfile(SCRIPT_FILE) then
		loader = string.format("loadstring(readfile(%q))()", SCRIPT_FILE)
		rerunHow = "file"
	elseif type(cfg.ScriptUrl) == "string" and string.find(cfg.ScriptUrl, "^https://") then
		loader = string.format("loadstring(game:HttpGet(%q))()", cfg.ScriptUrl)
		rerunHow = "url"
	end
	if loader then
		armed = pcall(queueTeleport, "local e = (getgenv and getgenv()) or _G; e.TTD_AUTO_FROM_TELEPORT = true; " .. loader)
		if armed then env.TTD_AUTO_QUEUED, env.TTD_AUTO_RERUN = game.JobId, rerunHow end
	end
end

------------------------------------------------------------------------ farm: saved state per account
-- workspace/TTD Auto/<Username>_farm.json: Auto difficulty results, matches since the lobby, one-time claims
local FARM_FILE = SAVE_FOLDER .. "/" .. LP.Name .. "_farm.json"
local farm = { auto = {}, sinceLobby = 0, matches = 0 }
if canSave then
	pcall(function()
		local has = (type(isfile) == "function" and isfile(FARM_FILE)) or (type(isfile) ~= "function" and pcall(readfile, FARM_FILE))
		if not has then return end
		local t = HttpService:JSONDecode(readfile(FARM_FILE))
		if type(t) == "table" then
			for k, v in pairs(t) do farm[k] = v end
			if type(farm.auto) ~= "table" then farm.auto = {} end
		end
	end)
end
local function saveFarm()
	if not canSave then return end
	pcall(function()
		if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder(SAVE_FOLDER) then
			makefolder(SAVE_FOLDER)
		end
		writefile(FARM_FILE, HttpService:JSONEncode(farm))
	end)
end

------------------------------------------------------------------------ farm: unit info (read only)
-- Inventory.GetItemConfig("Troops", id) is the unit's TroopBuilder data: Price, Rarity,
-- GetNextLevelPrice(level), GetAttackRadius(level). A range of 0 is a money unit (attacks nothing).
local RANK = { Basic = 1, Uncommon = 2, Rare = 3, Epic = 4, Legendary = 5, Mythic = 6, Godly = 7, Ultimate = 8, Celestial = 9, Exclusive = 6 }
-- how many of a unit one player may place (TroopsLimitGroups); others default to the server's check
local LIMITS = {
	BeretCameraman = 4, BunnyRiderSpeakerman = 3, CageScientistClockman = 2, CameraCornucopia = 3, CameraDrone = 1,
	CameraDropship = 2, CameraHelicopter = 2, CameraMothership = 3, CameramanCommander = 2, CarrotFarmerBunnyman = 5,
	ChiefDrillman = 4, CornFarmer = 2, CreatorPencilman = 4, DarkPrinterMan = 5, DrillHelicopter = 2, EmperorCameraman = 3,
	EngineerCameraman = 4, EternalClockTitan = 3, GingerbreadHouse = 4, GoldenTitanSpeakerman = 2, GreenLaserCameraman = 4,
	HealerTVWoman = 2, HotCocoaSpeakerwoman = 3, InfluencerCameraman = 5, KingpinTitanCameraman = 4, LargePrinterMan = 3,
	LargeScientistCameraman = 1, MedicCameraman = 2, MysticalTitan = 4, OctopusVIP = 3, POVCameraman = 40, PencilHelicopter = 2,
	PresentSpeakerman = 5, PrinterHenchman = 2, PrinterMan = 5, PumpkinFarmer = 5, SantaTVMan = 3, ScientistCameraman = 4,
	ScientistCameraman1337 = 3, ScientistClockman = 3, ScientistDrillman = 5, ScientistTVMan = 2, SeagullCameraman = 4,
	SecretAgent = 1, SpeakerRepairDrone = 2, SpeakerVan = 4, SpeakerwomansRoseFarm = 5, StreamerCameraman = 3, TitanAlienMan = 5,
	TitanClockmaker = 5, TitanMotherboard = 5, TitanPrinterMan = 2, TitanSandMan = 3, TitanSantaTVMan = 3, TitanSwatCameraman = 5,
	TrickorTreatCameraman = 5, TurkeyHerderSpeakerman = 4, UpgradedScientistClockman = 3, ZombieHordeCameraman = 3,
}
local unitCache = {}
-- unit prices for the match server, where the game strips its unit data (GetItemConfig fails there).
-- name|rarity letter|cost|upgrade costs|range, from the W Service farm (TTD/script/data/troops.lua)
local TROOP_LETTER = { B = "Basic", U = "Uncommon", R = "Rare", E = "Epic", L = "Legendary", M = "Mythic", G = "Godly", X = "Ultimate", C = "Celestial", Z = "Exclusive" }
local TROOP_TABLE
do
	local S = [[
AirplaneToiletUnit|L|1000|1500,3000|18
AlarmClockman|L|400|500,1500,3000|15
AlphaSpeakerman|E|500|600,1500|15
AmericanSpeakerman|M|650|1000,1650,2500,3500|20
AmplifierMicrophoneMan|Z|300|600,2500,4300,6500|12
AngelicGuardian|X|3000|3500,6000,15000,28000,30000|50
AnnouncerCameraman|Z|300|600,1400,2700|10
AquatitanSpeakerman|G|4000|8000,12000,18000,24000|30
ArachnidMilitantToilet|M|500|2500,10000|15
ArmoredDrillman|M|2000|4000,5000,6000|40
AssassinDrillman|M|800|1500,1750,6000,8000|20
AstroGunCameraman|M|500|1600,2750,5500,6000|30
AstroLargeTVMan|Z|1000|5000,25000,40000|40
AstroUpgradedTitanCameraman|Z|2500|3000,3750,6250,8500,15000|20
AxeUpgradedTitanSpeakerman|G|1000|2000,3000,4000,8000,10000,12000|60
Backman|Z|1000|3000,8000,15000,26000|45
BaldToilet|M|400|875,2000,4750,7500,15500|25
BalloonPopTVMan|Z|800|1000,1750,300,5000,11000|40
BarbarianLargeTVMan|M|600|1500,3000,6000,9000,11000|25
BassMicrophoneMan|Z|300|1000,3500,7000|30
BatSpeakerman|E|100|150,250,400,500|8
BeachCameraman|E|300|200,350,825,875|15
BeretCameraman|Z|400|1600,4000,8000,12000,10000|20
BladeSpeakerman|Z|200|300,550,950|9
BladestormBrute|M|500|1000,2000,3500,5750|17
BombClockman|E|300|325,675,1250|20
BombardiroCrocodilo|Z|1300|1750,4000,8500,11500,15000|
BombombiniGusini|Z|850|1400,2500,4500,6000|45
BonecaAmbalabu|Z|800|1200,1500,1800,2100,2400,2700|12
BossToilet5|Z|600|900,2500,11500,18000|15
BossToiletUnit|G|1000|5000,20000,35000|30
BrownSuitCameraman|R|150|200,400,500|10
BrrBrrPatapim|Z|1800|1500,2000,4000,6000,8000,9000,10000|12
BrutusTheBound|Z|1200|2600,5000,9000,14000,20000,27000|32
BubbleBlasterTVMan|M|500|1000,2000,3500,5000|20
BuffMutantToilet|M|600|3000,9000,13000|25
BunnyRiderSpeakerman|E|300|400,650,1250|26
BurgalarTVMan|L|400|650,1750,2750|20
BuzzsawSkibidiMutant|L|450|500,850,1500,2500|9
CageScientistClockman|Z|500|1500,5000,12000,30000|
CalendarSpeakerman|E|100|250,350,600,1250|20
CameraAttackHelicopter|E|200|200,400,625|10
CameraCornucopia|M|800|2200,4000,6000,9000|
CameraDrone|Z|300|400,800,3000|10
CameraDropship|M|700|100,3000,6000|
CameraHelicopter|E|200|300,500,800,1500|0
CameraHenchman|L|300|400,800,1500,2000|20
CameraMothership|G|400|600,2500,12500,17000,22000,25000|
CameraSpider|Z|300|1000,2000,4000,6750|10
CameraTurkey|G|1000|2500,4000,6500,9500,13500|12
CameramanCar|L|500|1500,2000|30
CameramanCommander|Z|400||
Cameraman|U|100|200,400|9
Camerawoman|B|80|150,300|8
CamoToiletUnit|U|100|150,275,425|12
CandyCaneCameraman|E|300|250,725,1250|20
CandyLauncherSpeakerman|R|200|150,600,1250|20
CappuccinoAssassino|Z|1000|1600,3500,6500,8500|50
CarSpeakerman|U|150|250,500|10
CarnivalBassBlasterSpeakerman|Z|900|1200,2000,3000,7000,12000|40
CarrotCameraman|L|300|400,800,1500,2000|27
CarrotFarmerBunnyman|M|200|200,500,800,1100,2200|
CatToilet|E|300|325,675,1250|20
ChainedWatchmanOfDoom|C|1650|3000,5000,8500,16000,22500,29000,34000|52
Chair|Z|600|800,4000,6000,12000|40
ChaoticCameraman|E|300|200,400,725,950|20
ChariotCameraman|L|250|300,350,1750,2750|20
CheeseDrillman|M|2000|3000,4000,9000|20
ChefTVMan|M|350|400,1000,2500,4000,8500|15
ChickenstormDrillman|G|1200|3000,7000,16000,25000|30
ChiefClockman|G|1500|2500,6000,8000,12000,15000|30
ChiefDrillman|G|1500|2500,4000,8000,10000,14000|
ChillClockGuy|G|2700|4200,7800,13000,21000|50
ChimpanziniBananini|Z|700|1250,2250,3000,4500|
ChocolateCameraman|E|600|650,1250|15
ChristmasLightsSpeakerman|L|450|500,850,1500,2500|20
ChristmasTreeMan|M|700|1250,2500,4500,8000|20
ChronoClockman|X|1350|2500,5000,10000,15000,22500,27500,31500|25
ChronoSkull|Z|1500|2500,5000,8000,13000,20000,28500|
ClassicCameraman|L|600|400,1250,3000|12
ClockClockman|M|500|1000,2000,5000,8000,14000|20
ClockSpider|L|700|650,1500,2500|30
Clockwoman|Z|600|1500,3000,9000|25
CloneTitanCameraman|G|1300|3000,5000,8000,11500,15000,19500|35
CloneTitanSpeakerman|M|1000|2000,3500,5000,7500,12000|16
CloneTitanTVMan|X|1500|3500,6500,10500,15000,22000,30000|30
CoalCameraman|M|700|1250,2500,4500,8000|25
CoconutCameraman|L|800|650,1000,2750|15
ComputerSpeakerman|E|400|675,1500|20
CopCameraman|G|2500|4500,8000,13000,22000|50
CornFarmer|Z|150|250,500,1000,2000,3500|
CorporalDrillman|L|400|1000,2000,3000|10
CorruptBombardiroCrocodilo|Z|1500|2250,6500,10000,15000,20000|
CorruptedCameraman|M|600|400,750,1500,3000,5000,10000|15
CorruptedTitanClockMan|Z|2000|2500,4000,6000,7500,20000|20
CrabCameraman|Z|700|3200,7000|30
CreatorPencilman|M|200|600,1200,2000,3000,8000|
CrossSpeakerwoman|G|1100|3500,5250,10000,16000|30
CuckooClockman|E|300|325,650,1250|15
CupidCamerawoman|L|100|250,1750,3250|20
CyberTitanCameraman|Z|1200|2200,4500,8500,15000|44
DJSpeakerman|Z|200|1000,3000|8
DJTVMan|Z|300|500,1500,3000,4500|12
DJToilet|L|500|2000,3000|25
DancingSpeakerwoman|L|300|475,975,1250|8
DarkBlueSuitCameraman|R|300|250,400,1000|12
DarkCamerawoman|E|200|300,500,700|20
DarkDrillman|L|750|400,1750,2500|45
DarkPrinterMan|Z|200|600,1000,2000,3000|
DarkSpeakerman|L|150|275,575,850,1250|8
DarkTVMan|L|450|500,850,1500,2500|9
DementedTitanCameraman|Z|4000||
DetectiveCameraman|E|400|150,250,600,1250|13
DiceCameraman|Z|800||
DisasterScientistMech|Z|1000|2000,3500,5000,7000,9500|35
DrillHelicopter|L|400|600,750,1500|
Drillman|B|200|225,325|12
Drillwoman|Z|1500|6000,15000,25000|50
DualBatSpeakerman|L|200|425,525,775,1000|10
DualBladeBunnyman|L|300|1200,2500|15
DualBladeSamuraiCameraman|Z|4000|9000,13000,19000,24000|30
EasterSpeakerman|E|300|325,875,1000|15
EggLauncherCameraman|M|600|1200,4000,6000|15
ElectricTVMan|M|500|1200,3500,6000,10000|35
ElfCamerawoman|L|100|200,300,400,1500,2000|10
EmperorCameraman|G|250|700,1500,5000,8000|
EngineerCameraman|Z|200|300,400,600,2000,7500,20000|
EscortTVMan|E|250|500,750,1250|7
EternalClockTitan|G|700|2500,5000,10000,17500|
EvilSpeakerman|B|100|150,300|6
EvilTvMan|L|400|150,500,750,1500,2000|25
ExecutionerTitanSpeakerman|C|2350|2000,3750,10500,19000,25500,35000,41500|20
FallenClockman|G|2500|5500,9000,15000,25000|20
Fanman|Z|200|750,1250,4000|15
FestiveSpeakerman|L|450|600,1000,1500,2250|18
FireworkCameraman|R|100|125,300,1500|10
FlamethrowerCameraman|Z|400|600,1400,2600,5000|15
FlamethrowerToiletUnit|E|500|2000|20
ForcefieldCameraman|Z|400|1000,1500,4000,7500|24
ForcefieldSpeakerman|Z|300|600,900,2600,5000|16
FrostDJSpeakerman|L|400|375,750,1250,2750|15
FrostTitanSpeakerman|X|2000|2500,5000,15000,30000,40000|50
FrostedClockGearling|M|1000|1250,2750,5000,8250,12500|25
FrozenSpeakerman|M|300|800,2000,9000,17500|25
FutureCameraman|L|300|200,600,1750,2500|20
FutureLargeClockman|M|1500|2500,5000,8000,10000|40
FuturisticG-Man|C|1500|2500,4500,9000,17000,21000,27000,32000|52
FuturisticJuggernaut|M|700|1100,1500,2600,3750|20
FuturisticScientist|G|1000|2000,3750,6250,9500,13500|52
FuturisticTitanCameraman|X|1000|2000,4000,8000,12000,18000,26500|35
FuturisticTitanSpeakerman|X|1250|2400,4500,7000,12000,18000,24500|35
FuturisticTitanTVMan|G|900|2250,4000,6250,9000,13500|52
GalaxyTungTung|Z|2000|1000,4000,8000,10000|45
GammaRaySniper|Z|1300|2250,4000,8500,12500,19000,26000|60
GhostCameraman|Z|1000|2250,3500,5250,10500,17000|10
GingerbreadHouse|G|200|525,1250,2000,2750,5250,8000,16000|
GiraffaMeloniera|Z|1800|2500,5000,10000,15000,22500,30000|45
GladiatorSpeakerman|E|200|375,750,1250|18
GlitchCameraman|M|500|600,1000,6000|15
GlitchedTVMan|M|400|3000,5000,9000,13000|40
GoldenFutureLargeClockman|G|2500|4000,7500,12000,20000|50
GoldenTitanSpeakerman|X|550|4500,18000,36000|
GravityGunCameraman|Z|2500|3000,4500,5000,6000|40
GreenLaserCameraman|Z|150|250,600,1500,4000|20
GrimReaperman|M|400|450,4500,5250,9250,10500|25
GuardianClockman|M|1200|4000,8000,14000|40
GunPencilman|R|250|550,800|20
HackedJuggernautTitan|X|2000|2500,9000,12000,16000,23000|45
HamburgerTVMan|Z|400|3000,6500|40
HammerPencilman|M|750||
HazmatOperator|M|850|1300,3000,6000,7500,9000|25
HeadlessCamerawoman|M|900|1500,3000,6500,9000|20
HeadlessSpeakerman|E|450|150,175,825,975|30
HeadlessTVMan|M|850|1200,1500,3000,5000|45
HealerTVWoman|M|1200|6500,12500|25
HeartbrokenTVMan|M|400|650,1750,2750,4250,5250,6500,9250|20
HotCocoaSpeakerwoman|E|100|150,300,600,1200|
HotDogSpeakerman|Z|300|600,900,3000|20
HourglassSpeakerman|L|100|600,2250|12
HunterAstroMutant|Z|2150|5000,12500,16000,22000,31500|50
HunterCameraman|L|200|400,800,1250,2750|30
HyperUpgradedTitanSpeakerman|Z|2000|3750,5750,14000,33000|35
IceCreamSpeakerman|E|150|600,900|15
InfectedFutureClockman|Z|600|1000,2500,4500,6100,8500|30
InfectedPlungerMan|Z|500|1200,2800,4000|22
InfectedToilet|Z|400|3200,8500,13000,23000|40
InfluencerCameraman|L|100|300,1200,4800|
IrradiatedCameraman|M|800|1250,2750,4500,7500,8500|25
Jeffrey|X|1500|3000,6000,10000,15000,22500,30000|30
JetpackCameraman|Z|300|200,500,1000,1500,4000|15
JetpackMaceCameraman|Z|300|600,1200,2500,6500|20
JetpackSpeakerman|L|250|150,300,775,975,3000|15
JollyCameraman|E|350|350,600,900,1250|22
JuggernautTitanTVMan|Z|400|1000,2500,5500,9000,11000,20000|35
KaijuTitanSpeakerman|X|1100|1800,3500,7500,12500,17000,27000|35
KatanaSpeakerwoman|M|100|350,775,1000,1750,3000|10
KingDrillman|G|200|750,900,1000,1500,3000,4500,6000,7500,10500|12
KingpinTitanCameraman|Z|250|500,1500,2500,3100,4200|
KneeSurgeryClockman|M|1000|4000,9000,13000|20
KnifeUpgradedTitanSpeakerman|M|1500|2500,4000,6500,9000|25
KrampusCameraman|G|1250|2500,4500,7500,12000,17000|18
LargeBunnyman|L|600|1500,3250|15
LargeCameraman|E|200|300,600,800|12
LargeClockman|M|500|1000,2000,5000,10000|15
LargeDrillman|E|350|275,300,425,1250|20
LargeFanman|Z|400|600,1200,2800,4000,6000|15
LargeFireworkCameraman|M|400|600,1500,2500,6000,12000|14
LargeForcefieldCameraman|Z|400|1000,2200,3800,8000,16000|30
LargeHeartSpeakerman|U|100|150,200,250|15
LargeLaserCameraman|M|450|1500,2500,5000|30
LargePrinterMan|Z|300|1000,2000,3000|
LargeScientistCameraman|Z|300|350,500,650|14
LargeSpeakerman|R|180|225,450,600|8
LargeTVMan|E|400|275,450,575,850|9
LargeTurkeySpeakerman|L|400|600,1500,2500,4000|15
Larry|G|1250|2250,4500,7500,10000,14000,18000|12
LaserCameramanCar|L|300|375,775,1500,2500|15
LaserGunCameraman|L|250|300,750,1200,2200|20
LaserPlungerwoman|M|750|1250,2500,4500,7500,12000|12
LayeredDrillman|E|400|600,1500|30
LeprechaunCameraman|L|777|650,1000,2750|30
LifeguardSpeakerman|L|800|900,1750,2000|20
LoveBladeCameraman|G|600|900,1750,2750,8250,11000,13000,16500,19000,22500|45
LowFlowTVMan|G|1300|2250,3250,5500,10000,13500|30
Lucky3DPrinterman|Z|600|2000,4000,9000,14000,20000|45
LuckyCameraman|L|400|325,475,800,1500,2000|20
LuckySpeakerman|U|177|300,475|15
MaceCameraman|Z|200|400,800,1400,5000|14
MaceCamerawoman|M|250|500,1000,4000,7000|12
MafiaBossCameraman|G|1000|5000,10000,18000,25000|50
MafiaMutant|M|1100|1500,2750,5000,7750|42
MafiaToiletUnit|R|1000|1500|14
MageCameraman|M|1000|2250,4250,10000,13000|35
MagicianSpeakerman|E|800|700,1000|40
MechBunnyTitan|G|2500|3500,6000,15000,25000|25
MechCameraman|L|400|300,500,800,1000|10
MedicCameraman|E|300|500,1000,4000|6
MewingTVMan|L|500|300,750,1500,2250|20
MicrophoneMan|Z|300|600,2500|30
MicrowaveMan|E|300|150,525,1500|15
MilitaryMutantToiletGirl|M|900|2500,6500,12000|30
MinigunCamerawoman|L|150|300,475,725,1250|15
MobBossToilet|M|700|1900,5250,7500,13000|35
MonsterSpeakerman|R|300|225,475,950|18
MutantToiletUnit|M|500|7000,12000|15
MysticalCamerawoman|L|600|975,1500,2250|25
MysticalTitan|G|400|2000,4750,9500,19000|30
NinjaCameraman|L|200|375,550,725,1000|10
NorthernTitanClockman|Z|1200|2000,3500,6000,9000,13000,18000|24
NukeTVMan|X|2000|2650,7500,13500,24000|45
NutcrackerCameraman|G|1200|2200,4200,7000,11000,16000|18
OctopusCameraman|Z|400|700,1500,3500,8000|20
OctopusTVMan|Z|800|3000,8000|50
OctopusVIP|Z|250|200,500,800,1200,2100,3300,6500|
OhioCameraman|R|100|1500,300|15
OmegaReactorOverlord|C|1800|2500,5500,9000,14000,20000,27000,33000|30
OracleSpeakerman|G|1350|2000,3000,5750,9750,14000|30
OrbitalCamera|E|200|400,600,800|20
OwnerCameraman|X|3000|5000,8000,12000,18000|20
POVCameraman|G|1000|8000,16000,22000|200
PencilHelicopter|L|250|750,1500,4000|
PencilMech|E|400|500,625,1000|25
Pencilman|U|150|250,400|10
PendulumClockman|R|250|575,1250|10
PieSpeakerman|R|150|350,600,900|16
PilgrimCameraman|E|400|400,600,800,1000|25
PineappleSpeakerman|E|200|250,2000|15
PlasmaTitanCameraman|C|1900|2750,6000,9500,15000,22000,29000,35000|46
PlumberCameraman|M|600|1200,2100,3600,4500|20
Pool|Z|300|400,800,1500,2000|20
PotOGoldCameraman|L|400|325,475,800,1500,2000|17
PresentSpeakerman|L|300|200,850,1500,2500|
PrinterHenchman|Z|400|1500,8250,14000,21000|40
PrinterMan|Z|100|300,750,1000,1250|
ProcessorCameraman|M|750|1200,2500,4500,7500,9500|24
PumpkinFarmer|E|200|250,500,750,1500|0
PuppetMasterTVMan|C|1300|2500,4500,9000,12000,18000,23000,30000|52
QTX6700Speakerman|L|400|450,800,1400,2400|10
QuantumCameraman|X|2000|2500,5000,20000,40000|50
RAMTVMan|G|1200|1800,3200,5500,8500,12000,16000|16
RainbowFutureLargeClockman|G|2700|4500,8000,13000,22000|50
RamenChefTVMan|M|200|500,600,700,1000,2000|25
RedLaserCameraman|M|550|650,1000,1800,7000|22
RefinedDrillman|U|250|300,400|15
ReindeerSpeakerman|E|500|325,650,1000|15
RingmasterCameraman|Z|800|1800,3000,5000,8000,11000|52
RobberCameraman|E|400|775,1500|20
RobotCameraman|L|300|650,1500,2750|20
RocketCameraman|E|250|325,800,1250|10
RocketLauncherToiletUnit|L|1000|500,1000,1500,2500|30
SaberMutantToilet|Z|500|1000,3000,4000,8000|50
SamuraiCameraman|Z|4000|9000,13000,19000,24000|30
SamuraiSpeakerman|Z|300|1000,2400,5000|20
SamuraiTVMan|L|500|800,1100,2000|20
SandIsles_Sandcastle|M|200|200,500,2000,5000|
SandWizardCameraman|L|1200|1500,2750|8
SandshieldSoldier|L|750|450,925,1250,1750|25
SantaTVMan|M|200|200,500,800,1000,2000,3000,6000|
SawUpgradedTitanCameraman|Z|1750|1500,1750,3750,6000,4500|20
ScarecrowCameraman|L|500|700,1000,1300,1750|18
ScarfTVMan|R|225|325,600,1000|8
ScarySpeakerman|U|200|300,400,600|15
ScientistCameraman1337|Z|450|1750,4000,8250,13000,20000|40
ScientistCameraman|Z|100|300,600,1000,2000,5000|0
ScientistClockman|M|450|1000,2000,5000,15000|
ScientistDrillman|M|200|800,1500,2000,2500,4000|
ScientistMech|Z|1500|4500,12000|30
ScientistSpeakerman|Z|400|600,1200,2000|12
ScientistTVMan|Z|200|200,400,600,1500,3000,6000|0
ScientistToiletUnit|R|600|350,1000|12
SeagullCameraman|L|700|2500,6000|
SecretAgent|L|1000|1250,3000|8
SergeantDrillman|G|200|2000,5750,12000,16500|12
ShadowTVMan|M|1200|1800,2500,4000,9000|20
ShamrockShieldSpeakerman|E|300|200,400,725,925|15
ShellSpeakerman|M|1000|3300,7000|25
ShieldCameraman|Z|250|300,600,1500,3500|10
ShieldMicrophoneMan|Z|300|1200,3200,5000|30
ShogunCameraman|Z|300|1000,2400,5000,5000|22
ShotgunCameraman|M|150|900,1250,1750,3000|15
ShrimpSpeakerman|Z|400|1000,2500|20
SigmaDrillman|Z|300|500,2500,5000,8000,18000,25000|20
SinisterCameraman|L|400|150,325,625,1250,2500|20
SinisterTitanClockman|X|2000|2500,5000,20000,28000,40000|65
SinisterTitanTVMan|M|1500|1250,2000,4000,6000,7000,9000|20
SkeletonCameraman|L|200|525,2000,2750|20
SkibidiClaus|G|1000|3000,5000,6500,9000,18000,22000|
SledgehammerSpeakerman|Z|400|500,1000,2000,3500|12
SmoothToilet|M|4000|27000|25
SneakySpeakerman|U|150|200,250,300|10
SniperCameraman|M|1000|2000,5000,8000|60
SnowboardCameraman|M|700|1250,2500,4500,8000|18
SnowglobeTVMan|G|1100|2000,4000,7000,11000,16000|18
SolarFlareTVMan|M|5000|3750,7250,14500|25
SparklerCameraman|U|100|200,650|15
SpeakerDrillPencilClockTVCameraman|Z|1000|3000,6000,10000,14000,16000|20
SpeakerHelicopter|R|150|150,300,500|10
SpeakerHenchman|E|300|400,650,1250|22
SpeakerLargeTVMan|L|500|1000,2500|20
SpeakerRepairDrone|Z|200|300,600,1000,2000,4000|5
SpeakerShip|L|1000|225,675,1500,2000|45
SpeakerSpider|Z|200|675,1750,3500,4500|10
SpeakerVan|L|600|650,1500,2500|
Speakerman|B|100|150,300|6
SpeakerwomansRoseFarm|R|150|200,400,600,1000|
SpearSpeakerman|L|100|475,2500|15
SpeedySpeakerman|L|300|1100,2200|20
SpiderTV|Z|400|1000,1500,2000,5250,15500,31000|15
StarfallTVMan|M|1000|3000,7750,19000|45
StaticSpeakerman|Z|300|600,2500,6000|30
StockingSpeakerman|L|450|500,850,1500,2500|22
StopwatchCameraman|L|200|300,500,1500,2500|20
StreamerCameraman|Z|800|1000,2000,4000|
StriderToiletUnit|M|400|1250,4750,11500,13000|40
SummerJuggernaut|C|1650|3000,5000,8500,16000,22500,29000,34500|52
SummonerPencilman|Z|1500|6000,12500|20
SunglassesSpeakerman|R|150|400,1200|8
SurferTVMan|L|700|550,1500,2500|6
SushiSpeakerman|E|300|250,350,650,1000|18
SwatMutantToilet|Z|500|1000,3000,10000,30000|10
SwatToilet|M|800|1250,2400,3500,5000|52
SwordClockman|M|300|500,1000,3000,5000|20
SwordLargeCameraman|Z|1500|3000,7500,10000|70
TVHenchman|M|300|650,1250,2500,2500|35
TVMan|R|200|200,400,600|6
TVWoman|Z|300|450,850,1250|8
TeddyBearSpeakerman|L|300|275,550,1000,1500,1750|20
TelanthricTitan|X|2000|3000,8000,15000,31000,42000|40
Telanthric|Z|400|1000,1300,2800,3400,9000,17000|30
TheGoldenSkibidi|Z|1500|3000,4500,9000,22000,30000|30
ThumbUpSpeakerMan|R|200|250,675,825|20
TimewornClockWatcher|M|800|1000,1500,2000,2500,3000|
TitanAbomination|C|1650|3000,5000,8500,16000,22500,29000,34500|52
TitanAdminCameraman|Z|4000|6000,9000,14000,20000|30
TitanAlienMan|Z|200|400,700,1500,9000,11000,20000|
TitanAngelicCameraman|Z|800|1500,2000,4000,6000,8000,10000,12000,15000,19000|20
TitanAstroDuchess|X|1450|2600,5000,8000,15000,22000,28500|42
TitanBasketman|G|1500|5000,9000,18000,28000|45
TitanBeachBallMan|Z|3000||
TitanBoomboxMan|M|2200|2000,4000,7750,15000|20
TitanBucketHeadSpeakerWoman|X|3000|5000,9000,15000,20000,26000,32000|45
TitanBunnyCameraman|M|600|1800,7500,14500|35
TitanCH4DCameraman|G|1250|2750,4750,7000,9250,11000|42
TitanCactusMan|Z|4000|6000,10000,25000,35000|30
TitanCameraStrider|G|1500|3000,7000,12000,18000,22000,28000|45
TitanCameraman|Z|750|600,1200,1500,3000|30
TitanCenturionSpeakerman|G|400|600,3000,9000,12000,15000|30
TitanChimneyMan|Z|300|1200,2900,5100,8900,16000,19000|30
TitanCinemaman|M|2000|1750,3500,4250,6750,12500|15
TitanClockMan|Z|2000|2250,3750,5500,7000,18500|20
TitanClockmaker|X|1600|3000,5500,9000,14000,20000,28000|30
TitanCloverMan|M|1777|2250,3000,4500,6000,13500|20
TitanColosseusMaximus|C|1500|2500,6000,10000,16500,22000,29000,35000|22
TitanCrocodileSpeakerman|Z|200|800,1500,3500|52
TitanCryoClockStriker|X|1250|2000,4000,7500,12000,18000,24000|50
TitanDiceMan|G|800|4000,6500,12000,16000|30
TitanDoomspeaker|G|1000|2500,3500,9000,11000,20000|35
TitanDrillMan|Z|750|1250,3000,5000|20
TitanEggreaper|Z|1500|2500,5000,13000,23000|40
TitanFanman|Z|750|1250,2000,5000,10000,30000|35
TitanFastArmoredCameraman|G|700|2000,9000,14000,22000,22000|50
TitanFireworkMan|G|2500|7500,14000,16000,20000|25
TitanForcefieldMan|Z|600|1200,3000,5200,9000,16500,20000|50
TitanForcefieldWoman|Z|600|1200,3000,5200,9000,16500,20000|50
TitanFreedomSpeakerman|G|1000|2000,3750,6250,9500,13500|52
TitanGardeningCameraman|X|1200|2200,3500,5000,9000,12000,17500|30
TitanGlacierTVMan|X|1000|1250,3250,8000,12500,15500,17000,18000,19500,21500|32
TitanGrillTVMan|G|1000|3500,6750,10000,14500|52
TitanHeartMan|M|900|875,3250,6500,8000,11000|20
TitanInfectedSpeakerman|Z|2500|5000,10000,14000,21000,30000|50
TitanKrakenSpeakerman|Z|1300|2000,5000,8000,12000,15000,18000|52
TitanKrampus|C|1800|3000,5000,8500,16000,22500,29000,34000|30
TitanLeviathanSpeakerman|Z|1300|2000,5000,8000,12000,15000,20000|52
TitanLuckbringerDrillman|G|400|1000,5000,9000,12000,15000,19000,21000|50
TitanMafiaToilet|C|1200|1800,4000,8500,16000,22500,32000|52
TitanMeatballMan|Z|1500|10000,40000|50
TitanMicrophoneMan|Z|300|1000,5000,9000,13000,18000|28
TitanMogman|M|3500|6500,8250,12500|25
TitanMotherboard|M|450|1000,2500,4000,9000,12000|30
TitanOctopusMan|Z|700|2000,9000,14000,22000|45
TitanOrcaSpeakerman|Z|1000|1500,2500,6000,9000,14000|52
TitanParadoxDrillman|G|300|3000,6000,11500,15000|50
TitanPencilWoman|G|1000|1500,2500,5000,10000,20000|25
TitanPilgrimCameraman|X|1250|2000,4000,7500,12000,18000,24000|50
TitanPlungerCameraman|X|3000|6000,10000,18000,22000,28000,30000|40
TitanPresentMan|G|1000|5000,40000|20
TitanPrinterMan|Z|450|7250,24000|
TitanRainbowClockman|M|300|400,1000,2500,5000,7000,13000|40
TitanReaperCameraman|X|1450|2600,5000,8000,15000,22000,28500|25
TitanReaperSpeakerman|G|1250|2500,3750,6250,9750,12500|25
TitanReaperTVMan|Z|1100|2000,3500,5000,7500,10000|25
TitanSamuraiCameraman|Z|300|1000,2400,5000,5000|22
TitanSamuraiSpeakerwoman|Z|300|1000,2400,5000,5000,5000,5000,5000|45
TitanSandMan|M|600|1500,2500,16000|
TitanSantaCameraman|Z|500|2000,7000,14000,20000|30
TitanSantaTVMan|Z|300|700,1500,3000,5000,8500|
TitanSharkSpeakerman|Z|1000|1200,3000,5500,8500|52
TitanShiverguardClockman|G|1250|2000,4000,7500,12000,16000,26500|12
TitanSigmaMan|M|1000|1500,3000,7500,14500|25
TitanSnowman|M|600|1250,2500,5000,7750,13500|30
TitanSpeakerStrider|Z|1250|2500,4500,7000,10000,14000,18000|30
TitanSpeakerman3|C|2000|4000,7500,11000,15000,19000,24000,30000|30
TitanSpeakerman|L|500|450,600,900,1500|15
TitanSwatCameraman|G|1500|2500,6000,8000,12000,15000|10
TitanTVMan|L|1000|400,525,800,1000,1500|10
TitanTitanMan|Z|2000|4000,9000,20000,30000|30
TitanTrapMan|Z|1300|3000,7000,15000|35
TitanTurkeyMan|G|400|1000,2500,4200,7000,12000,17000,23000|30
TitanWarlordClockman|X|1200|1300,3500,8500,15500,17500,18500,19500|20
TitanWatchmanOfDoom|C|1650|3000,5000,8500,16000,22500,29000,34000|52
TitanYetiTVMan|X|1500|3000,5500,9000,14000,20000,28000|28
ToiletMan|Z|2000|5000,17000,28000|45
ToiletUnit|B|50|100,300|8
TorchTVMan|M|2000|3000,7500,18500|15
ToxicUpgradedTitanCameraman|Z|2000|1750,3000,4000,4750,8750|20
ToyClockman|L|600|1750,3000|10
TracksuitCameraman|M|1400|4400,8500,14000|40
Tralala|Z|600|1000,1500,2000,2500,3000|
TranslatorCameraman|L|500|1000,2000,3000,4000,5000|10
TrapMan|Z|500|3000,5000,6500,10000|15
TrickorTreatCameraman|U|200|500,1000,1500,2000|
TungTung|Z|300|600,1200,2000,2400|20
TurkeyCameraman|E|250|125,250,750,1250|15
TurkeyClockman|L|400|275,475,1250,1750,3000|19
TurkeyDrillman|E|250|250,450,700,1000|15
TurkeyHerderSpeakerman|M|200|200,600,1000,3000,5000,10000|
TurkeySpeakerman|R|150|350,575,875|12
TurkeyTVMan|R|400|175,450,925|20
UnstableSpeakerman|R|200|175,275,500,825|20
UpgradedCameraSpider|Z|400|700,1500,3000,14500|20
UpgradedCamerawoman|M|600|900,1500,3000,5000|50
UpgradedLargeLaserCameraman|Z|700|2000,3000,7500,12000|35
UpgradedMafiaToilet|L|300|350,675,1250,2750|25
UpgradedMechCameraman|M|600|1200,1800,3000,4500,6000|15
UpgradedRefinedDrillman|R|300|375,550,725|15
UpgradedScientistClockman|Z|550|1100,2200,5500,16000|
UpgradedStriderToilet|G|700|1500,3250,6500,9500,12500,15000|50
UpgradedTitanCameraman|M|1500|650,1500,2000,3750,5250,6500,9750|20
UpgradedTitanCinemaman|G|3000|3000,4000,6000,8000,10000,15000,20000|20
UpgradedTitanClockman|X|3500|5000,10000,15000,20000,25000,30000|50
UpgradedTitanDrillMan|X|4000|8000,12000,20000,40000|30
UpgradedTitanDrilldragon|X|6000|8000,12000,18000,20000,25000|60
UpgradedTitanSpeakerman|M|1000|1000,2000,4000,6000|20
UpgradedToiletScientist|L|900|475,1250,2500|35
VIPCameraman|Z|800|800,3000,4000|20
VampireCameraman|M|600|1000,3000,4500,6000,7000|35
VeryImportantTitan|Z|300|500,1200,2400,3600,8000,10000|20
VolcanicTitan|G|3000|5000,10000,20000,30000|20
VolleyballSpeakerman|E|500|525,700,850|15
WastelandEnforcer|G|1250|1750,2500,5000,7500,10000,15000|
WitchCamerawoman|G|5000|19000,72000|
WreathCamerawoman|M|700|1250,2500,4500,8000|26
Z1MPCameraman|M|1050|2000,3000,5000,9000,11000|30
ZombieHordeCameraman|Z|400|1600,8000,10000,25000|
ZombieTitanTVMan|Z|300|400,800,1500,1500,2000|50
ZombieToilet|M|1400|4200,8600,15000|40
iamEvan|Z|700|1300,4000,6000,8000,10000|15
]]
	TROOP_TABLE = {}
	for line in string.gmatch(S, "[^\n]+") do
		local name, r, c, ups, a = string.match(line, "^([^|]*)|([^|]*)|([^|]*)|([^|]*)|([^|]*)$")
		if name then
			local list = {}
			for x in string.gmatch(ups, "[^,]+") do table.insert(list, tonumber(x)) end
			TROOP_TABLE[name] = { rarity = TROOP_LETTER[r] or r, cost = tonumber(c), ups = list, range = tonumber(a) or 0 }
		end
	end
end
local function tableUnit(id)
	local d = TROOP_TABLE[id]
	if not d then return nil end
	return { id = id, cost = d.cost, rarity = d.rarity, rank = RANK[d.rarity] or 0, range = d.range, atk = d.range > 0, ups = d.ups }
end

local function unitInfo(id)
	local u = unitCache[id]
	if u ~= nil then return u or nil end
	local ok, conf = pcall(Inventory.GetItemConfig, "Troops", id)
	if not ok or type(conf) ~= "table" or tonumber(conf.Price) == nil then
		u = tableUnit(id)
		unitCache[id] = u or false
		return u
	end
	local range = 0
	if type(conf.GetAttackRadius) == "function" then
		local okR, r = pcall(conf.GetAttackRadius, 1)
		range = okR and tonumber(r) or 0
	elseif type(conf.Levels) == "table" and type(conf.Levels[1]) == "table" then
		range = tonumber(conf.Levels[1].AttackRadius) or 0 -- the older unit format
	end
	u = {
		id = id,
		cost = tonumber(conf.Price),
		rarity = conf.Rarity or "Unknown",
		rank = RANK[conf.Rarity] or 0,
		range = range or 0,
		atk = (range or 0) > 0,
		conf = conf,
	}
	unitCache[id] = u
	return u
end
local function upgradeCost(id, level)
	local u = unitInfo(id)
	if not u then return nil end
	if u.ups then return u.ups[level] end
	local conf = u.conf
	if type(conf.GetNextLevelPrice) == "function" then
		local ok, c = pcall(conf.GetNextLevelPrice, level)
		return ok and tonumber(c) or nil
	end
	if type(conf.Levels) == "table" and type(conf.Levels[level]) == "table" then
		return tonumber(conf.Levels[level].NextLevelPrice)
	end
	return nil
end

------------------------------------------------------------------------ farm: Auto difficulty
-- Play the mode with the most pay an hour that this account can win:
--   pay x p / (p x win time + (1 - p) x loss time + 1 min lobby),  p = win rate
-- Easy is always open; the next mode opens after `need` wins in a row on the one below (3 to start); a lost
-- mode needs `need` wins in a row below again, and each further loss in a row doubles it (3, 6, 12, 24).
-- A stronger team resets need to 3. Christmas (Presents) and the other maps (Coins) keep separate results.
local TIERS = { "Easy", "Medium", "Hard", "Nightmare" }
local PAY = {
	Christmas = { Easy = 100, Medium = 200, Hard = 350, Nightmare = 600 },
	Maps = { Easy = 50, Medium = 200, Hard = 400, Nightmare = 600 },
}
local WAVES = { Easy = 20, Medium = 30, Hard = 40, Nightmare = 50 }
local EASY_GUESS_MIN, OVERHEAD_MIN = 14, 1

local function autoState(kind)
	local t = farm.auto[kind]
	local b = { tiers = {}, need = {}, tw = 0, tl = 0 }
	for i, n in ipairs(TIERS) do
		local s = type(t) == "table" and type(t.tiers) == "table" and type(t.tiers[n]) == "table" and t.tiers[n] or {}
		b.tiers[n] = {}
		for _, k in ipairs({ "w", "l", "ws", "ls", "secs", "timed", "lsecs", "ltimed" }) do b.tiers[n][k] = tonumber(s[k]) or 0 end
		if i > 1 then b.need[n] = tonumber(type(t) == "table" and type(t.need) == "table" and t.need[n]) or 3 end
	end
	b.tw = tonumber(type(t) == "table" and t.tw) or 0
	b.tl = tonumber(type(t) == "table" and t.tl) or 0
	farm.auto[kind] = b
	return b
end
local function kindOf(diff) return string.find(tostring(diff), "Christmas", 1, true) and "Christmas" or "Maps" end
local function tierOf(diff)
	local d = tostring(diff)
	for i = #TIERS, 1, -1 do
		if string.find(d, TIERS[i], 1, true) then return TIERS[i] end
	end
	return nil
end
local function needOf(s, n)
	local t = s.tiers[n]
	if t.w < 0.5 and t.l >= 5 then return math.max(s.need[n], 24) end
	return s.need[n]
end
local function retry(s, i)
	if i == 1 then return false end
	return s.tiers[TIERS[i]].ls >= 1 and s.tiers[TIERS[i - 1]].ws >= needOf(s, TIERS[i])
end
local function open(s, i)
	if i == 1 then return true end
	local n, below = TIERS[i], s.tiers[TIERS[i - 1]]
	local t = s.tiers[n]
	if t.ls >= 1 then return retry(s, i) end
	return t.w > 0 or below.ws >= needOf(s, n) or t.ws > 0
end
local function winMins(s, n)
	local t = s.tiers[n]
	if t.timed > 0 then return t.secs / t.timed / 60 end
	local e = s.tiers.Easy
	local easy = e.timed > 0 and (e.secs / e.timed / 60) or EASY_GUESS_MIN
	return easy * WAVES[n] / WAVES.Easy
end
local function lossMins(s, n)
	local t = s.tiers[n]
	if t.ltimed > 0 then return t.lsecs / t.ltimed / 60 end
	return winMins(s, n) * 0.4
end
local function rate(kind, s, n)
	local t = s.tiers[n]
	local p = retry(s, table.find(TIERS, n)) and 1 or math.min(1, (t.w + 1) / (t.w + t.l + 1))
	local mins = p * winMins(s, n) + (1 - p) * lossMins(s, n) + OVERHEAD_MIN
	return PAY[kind][n] * p * 60 / mins
end
local function autoBest(kind)
	local s = autoState(kind)
	local pick, top = "Easy", -1
	for i, n in ipairs(TIERS) do
		if open(s, i) then
			local r = rate(kind, s, n)
			if r > top then pick, top = n, r end
		end
	end
	return pick, top
end
-- the difficulty to play for a setting ("Auto", "Easy", ...)
local function autoPick(kind, setting)
	if setting and setting ~= "Auto" then return setting end
	return (autoBest(kind))
end
local function autoRecord(diff, won, secs)
	local n = tierOf(diff)
	if not n then return end
	local kind = kindOf(diff)
	local s = autoState(kind)
	local t = s.tiers[n]
	secs = tonumber(secs)
	if won then
		s.tw += 1
		t.w += 1
		t.ws += 1
		t.ls = 0
		if secs and secs > 60 and secs < 3600 then
			t.secs += secs
			t.timed += 1
			if t.timed > 10 then t.secs, t.timed = t.secs / 2, t.timed / 2 end
		end
	else
		s.tl += 1
		t.l += 1
		t.ls += 1
		t.ws = 0
		if secs and secs > 30 and secs < 3600 then
			t.lsecs += secs
			t.ltimed += 1
			if t.ltimed > 10 then t.lsecs, t.ltimed = t.lsecs / 2, t.ltimed / 2 end
		end
		local i = table.find(TIERS, n)
		if i > 1 then
			s.tiers[TIERS[i - 1]].ws = 0
			if t.ls >= 2 then s.need[n] = math.min(s.need[n] * 2, 24) end
		end
	end
	if t.w + t.l > 20 then t.w, t.l = t.w / 2, t.l / 2 end
	saveFarm()
end
local function autoTeamChanged()
	for _, kind in ipairs({ "Christmas", "Maps" }) do
		local s = autoState(kind)
		for n, v in pairs(s.need) do
			if v > 3 then s.need[n] = 3 end
		end
	end
	saveFarm()
end
local function autoDescribe(kind)
	local s = autoState(kind)
	local parts = {}
	for i, n in ipairs(TIERS) do
		local t = s.tiers[n]
		if t.w + t.l > 0 or open(s, i) then
			table.insert(parts, string.format("%s %d-%d %.0fmin%s", n, math.floor(t.w + 0.5), math.floor(t.l + 0.5),
				winMins(s, n), open(s, i) and "" or " (closed)"))
		end
	end
	return "playing " .. (autoBest(kind)) .. " | " .. table.concat(parts, ", ")
end

-- the lift to queue and its lift difficulty: map lifts offer Easy (Easy or Medium is voted in the match) and
-- Hard (Hard or Nightmare)
local function farmTarget()
	local f = cfg.Farm
	if (f.Map or "Christmas") == "Christmas" then
		return "Christmas" .. autoPick("Christmas", f.ChristmasDifficulty), nil, autoPick("Christmas", f.ChristmasDifficulty)
	end
	local d = autoPick("Maps", f.Mode)
	return f.Map, ((d == "Hard" or d == "Nightmare") and "Hard" or "Easy"), d
end
-- the difficulty to vote for in this match
local function wantedTier(diff)
	local f = cfg.Farm
	if kindOf(diff) == "Christmas" then return autoPick("Christmas", f.ChristmasDifficulty) end
	return autoPick("Maps", f.Mode)
end

------------------------------------------------------------------------ farm: lobby jobs
local PLAYTIME = { 300, 600, 1800, 3600, 7200, 10800, 14400, 18000, 21600 }
local function has(list, x)
	for _, v in pairs(type(list) == "table" and list or {}) do if v == x then return true end end
	return false
end

local function farmClaims()
	if not cfg.Farm.Claim then return end
	local d = data()
	if num(d.NextDailyClaimTime) <= os.time() then
		Net.fire("Daily_Rewards_Try_Claim")
		task.wait(0.5)
	end
	local played = num(LP:GetAttribute("PLAYTIME_REWARDS_TIME_PLAYED"))
	local claimed = d.ClaimedTimedRewards or {}
	for i, need in ipairs(PLAYTIME) do
		if played >= need and not has(claimed, i) and not (type(claimed) == "table" and claimed[tostring(i)]) then
			Net.fire("PlayTimeRewards_Try_Claim", i)
			stats.claimed += 1
			task.wait(0.5)
		end
	end
	-- level rewards claim the next one in order; one try a lobby visit
	local lr = RS:FindFirstChild("LevelRewards")
	if lr and lr:IsA("RemoteEvent") then pcall(lr.FireServer, lr, "Claim") end
	-- the free code, once per account
	if not farm.codeREBALANCE then
		local ok = Net.invoke("Codes_Redeem", 10, "REBALANCE")
		farm.codeREBALANCE = ok and 1 or 0
		saveFarm()
	end
end

local function farmBoosts()
	if not cfg.Farm.UseBoosts then return end
	local d = data()
	local inv, active = type(d.BoostInv) == "table" and d.BoostInv or {}, type(d.Boosts) == "table" and d.Boosts or {}
	for id, n in pairs(inv) do
		if not alive() then return end
		if num(n) > 0 and num(active[id]) <= 0 then
			Net.fire("UseTimedBoost", id)
			log("boost used: " .. tostring(id))
			task.wait(0.6)
		end
	end
end

-- "Best": strongest units it owns (rarity, then place cost), plus one attacker the starting $300 can buy.
-- "Picked": the picked units first, the best of the rest in the free slots. "Off": the account's own team.
-- Units Auto mail sends are never equipped unless picked, so they go out the same visit.
-- uid of every macro unit this account owns (shiny first), and the names it does not own
local function macroTeam()
	local owned = {}
	for _, c in ipairs(copies("Troops")) do
		if not owned[c.id] or c.c.SH == true then owned[c.id] = c.uid end
	end
	local team, missing = {}, {}
	for _, name in ipairs(Macro.units) do
		if owned[name] then table.insert(team, { name = name, uid = owned[name] }) else table.insert(missing, name) end
	end
	return team, missing
end

local function farmEquip()
	if not Macro.info then return end
	local d = data()
	local team, missing = macroTeam()
	if #missing > 0 then
		warnf("akun belum punya: " .. table.concat(missing, ", "))
		return
	end
	local equipped, count = {}, 0
	for _, src in ipairs({ d.EquippedTroops or {}, d.EquippedTroopIds or {} }) do
		local n = 0
		for k, v in pairs(type(src) == "table" and src or {}) do
			n += 1
			equipped[k] = true
			if type(v) == "string" then equipped[v] = true end
		end
		count = math.max(count, n)
	end
	local same = count == #team
	for _, w in ipairs(team) do if not (equipped[w.uid] or equipped[w.name]) then same = false end end
	if same then return end
	Net.fire("UnequipAllTroops")
	task.wait(0.8)
	for _, w in ipairs(team) do
		Net.fire("ToggleEquipTroop", w.uid)
		task.wait(0.5)
	end
	log("equip: " .. table.concat(Macro.units, ", "))
end

------------------------------------------------------------------------ farm: lift queue (lobby)
-- stand in a lift's Area, wait for QueueLeaderChanged {queueId, mapId, readyMode, difficulty, queueLeader,
-- playersInArea, inAreaUserIds}, set the lift difficulty on map lifts, then StartTeleport(queueId) as the leader
local CHRISTMAS_LIFTS = {
	ChristmasEasy = Vector3.new(422, 4.8, 59.5),
	ChristmasMedium = Vector3.new(422, 4.8, 77.5),
	ChristmasHard = Vector3.new(422, 4.8, 95.5),
	ChristmasNightmare = Vector3.new(422, 4.8, 113.5),
}
local function liftAreas(map)
	local out = {}
	for _, rootName in ipairs({ "Worlds", "NewWorlds" }) do
		local w = workspace:FindFirstChild(rootName)
		local lb = w and w:FindFirstChild("Lobby")
		if lb then
			for _, d in ipairs(lb:GetDescendants()) do
				if d:IsA("Model") and d:GetAttribute("Map") == map then
					local a = d:FindFirstChild("Area")
					-- the floor in the middle of the lift's Area box
					if a and a:IsA("BasePart") then table.insert(out, a.Position - Vector3.new(0, a.Size.Y / 2 - 1, 0)) end
				end
			end
		end
	end
	return out
end

local farmStatus = "-"
local function status(text)
	if farmStatus ~= text then
		farmStatus = text
		if onLog then pcall(onLog) end
	end
end

local function rootAndHumanoid()
	local char = LP.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	return root, hum
end

-- teleport to the lift. `pos` is a point on the floor
local function walkTo(pos)
	local root, hum = rootAndHumanoid()
	if not (root and hum and hum.Health > 0) then
		task.wait(1)
		return false
	end
	root.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
	task.wait(0.5)
	return true
end

local function jump()
	local _, hum = rootAndHumanoid()
	if hum then hum.Jump = true end
end

local function joinQueue(map, liftDiff)
	local spots = liftAreas(map)
	if #spots == 0 and CHRISTMAS_LIFTS[map] then spots = { CHRISTMAS_LIFTS[map] } end
	if #spots == 0 then return false, "no lift for " .. tostring(map) end
	local leader, lastInfo
	local off = Net.on("QueueLeaderChanged", function(info)
		if type(info) ~= "table" then return end
		local mine = type(info.inAreaUserIds) == "table" and table.find(info.inAreaUserIds, LP.UserId) ~= nil
		if mine then lastInfo = info end
		-- only ever alone in the lift
		if mine and tonumber(info.playersInArea) == 1 and (info.queueLeader == nil or info.queueLeader == LP) then
			leader = info
		elseif leader and info.queueId == leader.queueId then
			leader = nil
		end
	end)
	for attempt = 1, math.max(6, #spots * 3) do
		if not alive() then break end
		local area = spots[(attempt - 1) % #spots + 1]
		lastInfo = nil
		status("teleport to lift " .. map)
		walkTo(area)
		local t0 = os.clock()
		while alive() and os.clock() - t0 < 15 and not leader do
			if lastInfo and (tonumber(lastInfo.playersInArea) or 0) > 1 then break end
			local root = rootAndHumanoid()
			if root and (Vector3.new(area.X, root.Position.Y, area.Z) - root.Position).Magnitude > 5 then
				walkTo(area)
			elseif os.clock() - t0 > 4 then
				jump() -- the lift did not register us
			end
			task.wait(0.7)
		end
		if leader then break end
		status("lift " .. map .. " tidak solo: pindah")
		local root = rootAndHumanoid()
		if root then walkTo(Vector3.new(area.X - 16, root.Position.Y, area.Z)) end
		task.wait(4)
	end
	if not leader then
		off()
		return false, "no solo lift"
	end
	if liftDiff and leader.difficulty ~= nil and leader.difficulty ~= liftDiff then
		Net.fire("SetLiftDifficulty", leader.queueId, liftDiff)
		task.wait(0.8)
	end
	log(string.format("queue %s (%s) %s", tostring(leader.mapId), tostring(leader.difficulty or "-"), tostring(leader.readyMode)))
	status("in lift " .. map)
	local t0, lastStart = os.clock(), -100
	while alive() and os.clock() - t0 < 90 do
		if not leader then break end
		if leader.readyMode == "Teleport" and os.clock() - lastStart > 8 then
			Net.fire("StartTeleport", leader.queueId)
			lastStart = os.clock()
		end
		if os.clock() - t0 > 30 then jump() end
		task.wait(1)
	end
	off()
	if not leader then
		local root = rootAndHumanoid()
		if root then walkTo(root.Position + Vector3.new(-16, -3, 0)) end
		return false, "lift tidak solo lagi"
	end
	return false, "no teleport"
end

------------------------------------------------------------------------ farm: back to the lobby
local function goLobby(why)
	log("back to the lobby" .. (why and (": " .. why) or ""))
	status("back to the lobby")
	armRerun()
	local home = type(farm.home) == "table" and farm.home or nil
	if cfg.Farm.PrivateLobby and home and type(home.job) == "string" then
		-- the private server this account started in; a refused teleport falls back to the game's own
		local failed = false
		local conn = TeleportService.TeleportInitFailed:Connect(function(plr)
			if plr == LP then failed = true end
		end)
		pcall(TeleportService.TeleportToPlaceInstance, TeleportService, LOBBY_PLACE, home.job, LP)
		local t0 = os.clock()
		while alive() and not failed and os.clock() - t0 < 25 do task.wait(0.5) end
		conn:Disconnect()
		if failed then log("your private server did not take the teleport: public lobby instead") end
	end
	Net.fire("TeleportToLobby")
	local t0 = os.clock()
	while alive() and os.clock() - t0 < 60 do task.wait(1) end
	pcall(TeleportService.Teleport, TeleportService, LOBBY_PLACE, LP)
	task.wait(60)
end

-- from the match: go back to the lobby instead of Play Again? Only when this server cannot run the macro
local function wantLobby(diff)
	if not cfg.Farm.Enabled or cfg.Enabled == false then return true end
	if num(farm.sinceLobby) >= math.max(1, num(cfg.Farm.LobbyEvery)) then return true end
	local info = Macro.info
	if not info then return false end
	local md = RS:FindFirstChild("MatchData")
	local mapV = md and md:FindFirstChild("MapId")
	local id = tostring(mapV and mapV.Value or "") .. " " .. diff
	local tier = tierOf(diff)
	if tier and tier ~= info.tier then return true end
	return diff ~= "?" and not string.find(id, info.map, 1, true)
end

------------------------------------------------------------------------ match report
local function commas(n)
	local t = tostring(math.floor(n))
	repeat
		local k
		t, k = string.gsub(t, "^(%d+)(%d%d%d)", "%1,%2")
	until k == 0
	return t
end
local function balances()
	local out = {}
	for k, v in pairs(type(data().Currencies) == "table" and data().Currencies or {}) do out[k] = tonumber(v) end
	return out
end
-- the game's reward table has no documented shape: read { Name = amount } and { Name/Type, Amount } entries
-- every reward is listed, whatever its name, so new event maps (RewindCores, RewindTickets, ...) show too
local REWARD_NAMES = { coin = "Coin", coins = "Coin", present = "Presents", presents = "Presents",
	present_christmas2026 = "Presents" }
local REWARD_ICONS = { Coin = "🪙", Presents = "🎁", RewindCores = "🔮", RewindTickets = "🎟️" }
local REWARD_RANK = { Coin = 1, RewindTickets = 2, RewindCores = 3 }
local NOT_REWARD = { order = true, total = true, layoutorder = true, multiplier = true }
local function rewardLines(rewards, before)
	local found, amounts = {}, {}
	local function add(name, amount)
		if not amount or amount <= 0 or NOT_REWARD[string.lower(tostring(name))] then return end
		local label = REWARD_NAMES[string.lower(tostring(name))] or tostring(name)
		found[label], amounts[amount] = amount, true
	end
	local function walk(t, key, depth)
		if type(t) ~= "table" or depth > 4 then return end
		local name = t.Name or t.Type or t.Id or t.Currency or t.CurrencyName or t.Item or t.Stat
		if type(name) ~= "string" then name = type(key) == "string" and key or nil end
		local amount = tonumber(t.Total or t.Amount or t.Value or t.Count or t.Quantity)
		if name and amount then
			add(name, amount)
			return
		end
		for k, v in pairs(t) do
			if type(k) == "string" and type(v) == "number" then add(k, v) else walk(v, k, depth + 1) end
		end
	end
	walk(rewards, nil, 1)
	-- currencies that grew and are not in the table (an equal amount is taken as the same reward, other key)
	local fromTable = table.clone(amounts)
	for k, v in pairs(balances()) do
		local label = REWARD_NAMES[string.lower(k)] or k
		local gain = before[k] and v - before[k] or 0
		if gain > 0 and not found[label] and not fromTable[gain] then found[label] = gain end
	end
	local labels = {}
	for label in pairs(found) do table.insert(labels, label) end
	table.sort(labels, function(x, y)
		local i, j = REWARD_RANK[x] or 9, REWARD_RANK[y] or 9
		if i ~= j then return i < j end
		return x < y
	end)
	local out = {}
	for _, label in ipairs(labels) do
		table.insert(out, (REWARD_ICONS[label] or "📦") .. " " .. label .. ": +" .. commas(found[label]))
	end
	if #out == 0 then out[1] = "(tidak ada / tidak terbaca)" end
	-- the raw table, to fix the reading if a reward is missing
	if canSave then
		pcall(function() writefile(SAVE_FOLDER .. "/last_rewards.json", HttpService:JSONEncode(rewards)) end)
	end
	return out
end
local function matchReport(won, map, diff, wave, secs, rewards, before)
	local lines = {
		"**Result:** " .. (won and "Victory" or "Defeat"),
		"**Stage:** " .. (string.find(map .. diff, "Christmas") and "Gift Factory" or map),
		"**Mode:** " .. (tierOf(diff) or (cfg.Farm.Mode ~= "Auto" and cfg.Farm.Mode) or diff),
		"**Nama:** `" .. LP.Name .. "`",
		"**Wave:** " .. wave,
		string.format("**Waktu:** %02d:%02d", math.floor(secs / 60), math.floor(secs % 60)),
	}
	table.insert(lines, "")
	table.insert(lines, "**Match Rewards**")
	for _, l in ipairs(rewardLines(rewards, before)) do table.insert(lines, l) end
	webhook("Toilet Tower Defense Match Report", lines, won and 0x00FF00 or 0xED4245)
end

------------------------------------------------------------------------ farm: session stats
do
	local CURRENCY_KEYS = {
		Gems = { "Gems" }, Coin = { "Coins", "Coin" }, Present = { "Present_Christmas2026", "Presents" },
		RewindTickets = { "RewindTickets" }, RewindCores = { "RewindCores" },
	}
	function Hub.balance(t, label)
		for _, k in ipairs(CURRENCY_KEYS[label]) do
			if tonumber(t[k]) then return tonumber(t[k]) end
		end
		return nil
	end

	local s = type(farm.session) == "table" and farm.session or nil
	if not s or os.time() - num(s.last) > 900 then
		s = { start = os.time(), earned = {}, won = 0, lost = 0 }
	end
	s.earned = type(s.earned) == "table" and s.earned or {}
	s.last = os.time()
	farm.session = s
	Hub.session = s
	Hub.rot = tonumber(farm.rot) or tonumber(cfg.Active) or 1

	function Hub.select(i)
		cfg.Active, Hub.rot, farm.rot = i, i, i
		markDirty()
		saveFarm()
		Hub.apply()
	end
	Hub.apply()

	function Hub.matchDone(won, finished, before)
		s.last = os.time()
		if won then s.won += 1 else s.lost += 1 end
		if finished then
			local now = balances()
			for label in pairs(CURRENCY_KEYS) do
				local a, b = Hub.balance(before, label), Hub.balance(now, label)
				if a and b and b > a then s.earned[label] = num(s.earned[label]) + b - a end
			end
			if cfg.Rotate and #cfg.Macros > 1 then
				Hub.rot = Hub.index() % #cfg.Macros + 1
				farm.rot = Hub.rot
				Hub.apply()
			end
		end
		saveFarm()
	end
end

------------------------------------------------------------------------ shop: summon / mail / sell / gift before queueing
do
	local TRC = "TitanRewindClockman"
	local SEND = { Godly = true, Celestial = true, Ultimate = true }
	local SELL = { Basic = true, Uncommon = true, Rare = true, Epic = true, Legendary = true, Mythic = true }
	local ids, giftOff = {}, false

	local function notify(title, lines, color) webhook(title, lines, color, cfg.Webhook.GiftUrl) end

	-- the summon event's name is learned from one manual summon (its value differs between servers)
	local function container() return RS:FindFirstChild("IdentifiersContainer") end
	local function remote()
		local nc = RS:FindFirstChild("NetworkingContainer")
		return nc and nc:FindFirstChild("DataRemote")
	end
	local function summonValue()
		local c = container()
		local v = c and cfg.Shop.SummonEvent ~= "" and c:FindFirstChild(cfg.Shop.SummonEvent)
		return v and v.Value or nil
	end
	local function learn(value)
		if cfg.Shop.SummonEvent ~= "" then return end
		for _, v in ipairs(container():GetChildren()) do
			if v:IsA("StringValue") and v.Value == value and string.sub(v.Name, 1, 3) == "RE_" then
				cfg.Shop.SummonEvent = v.Name
				saveNow()
				log("summon event dipelajari: " .. v.Name)
				return
			end
		end
	end
	env.TTD_SUMMON_LEARN = learn
	if cfg.Shop.SummonEvent == "" and not env.TTD_SUMMON_HOOK
		and type(hookmetamethod) == "function" and type(getnamecallmethod) == "function" then
		env.TTD_SUMMON_HOOK = true
		local target, old = remote(), nil
		old = hookmetamethod(game, "__namecall", function(self, ...)
			if self == target and getnamecallmethod() == "FireServer" then
				local packets = ...
				if type(packets) == "table" then
					for _, p in ipairs(packets) do
						if type(p) == "table" and p[2] == "GodlyCrate" and type(p[3]) == "table" then
							task.defer(env.TTD_SUMMON_LEARN, p[1])
						end
					end
				end
			end
			return old(self, ...)
		end)
	end

	-- one copy (shiny first) of every unit any saved macro needs is never sold or mailed
	local need
	local function keepSet()
		if not need then
			need = {}
			for _, entry in ipairs(cfg.Macros) do
				local m = Macro.parse(entry.body)
				for _, name in ipairs(m and m.units or {}) do need[name] = true end
			end
		end
		local best = {}
		for _, c in ipairs(copies("Troops")) do
			if need[c.id] and (not best[c.id] or c.c.SH == true) then best[c.id] = c.uid end
		end
		local keep = {}
		for _, uid in pairs(best) do keep[uid] = true end
		return keep
	end

	local function targets()
		local out = {}
		for name in string.gmatch(tostring(cfg.Shop.Users), "[%w_]+") do
			if string.lower(name) ~= string.lower(LP.Name) then
				if not ids[name] then
					local ok, id = pcall(Players.GetUserIdFromNameAsync, Players, name)
					if ok then ids[name] = id else warnf("username tidak ada: " .. name) end
				end
				if ids[name] then table.insert(out, { name = name, id = ids[name] }) end
			end
		end
		return out
	end

	local function tap()
		pcall(function()
			local view = workspace.CurrentCamera.ViewportSize
			local vim = game:GetService("VirtualInputManager")
			vim:SendMouseButtonEvent(view.X * 0.5, view.Y * 0.93, 0, true, game, 0)
			task.wait()
			vim:SendMouseButtonEvent(view.X * 0.5, view.Y * 0.93, 0, false, game, 0)
		end)
	end

	-- mail every Godly / Celestial / Ultimate (and TRC). Returns how many went out, and how many are left
	local function mail()
		local list = targets()
		if #list == 0 then return 0, 0 end
		if num(LP:GetAttribute("TradeAccess")) == 2 then
			warnf("akun ini belum boleh kirim mail")
			return 0, 0
		end
		local keep, send = keepSet(), {}
		for _, c in ipairs(copies("Troops")) do
			local wanted = (cfg.Shop.MailRare and SEND[rarityOf(c.id)]) or (cfg.Shop.Trc and c.id == TRC)
			if wanted and not keep[c.uid] and not locked(c.c) and c.c.T ~= false then table.insert(send, c) end
		end
		if #send == 0 then return 0, 0 end
		local eq = equippedSet()
		for _, c in ipairs(send) do
			if eq[c.uid] then
				Net.fire("UnequipAllTroops")
				task.wait(1.5)
				break
			end
		end
		local sent, refused, per, turn = 0, 0, {}, num(farm.mailTurn)
		local bad, why_ = {}, {}
		for _, c in ipairs(send) do
			-- take turns; a refusal passes the same unit to the next user
			local tries, waits = 0, 0
			while tries < #list and waits < 10 do
				if not alive() or not isLobby() then break end
				local open = {}
				for _, t in ipairs(list) do
					if num(bad[t.name]) < 3 then table.insert(open, t) end
				end
				if #open == 0 then break end
				local to = open[turn % #open + 1]
				turn += 1
				status(string.format("mail %d/%d ke %s", sent + 1, #send, to.name))
				local ok, res, why = Net.invoke("PostOffice_SendGift", 20, to.id, "Troops", c.uid, 0, "")
				task.wait(3)
				if ok and res == true then
					sent += 1
					bad[to.name] = 0
					local key = displayName("Troops", c.id) .. " -> " .. to.name
					per[key] = num(per[key]) + 1
					break
				end
				local reason = tostring(why or res)
				if string.find(string.lower(reason), "cooldown") then
					-- not a refusal: wait, then send the same unit to the same user
					waits += 1
					turn -= 1
					task.wait(3)
				else
					tries += 1
					refused += 1
					bad[to.name] = num(bad[to.name]) + 1
					why_[to.name] = reason
					warnf("mail ke " .. to.name .. " ditolak: " .. reason)
				end
			end
		end
		farm.mailTurn = turn
		saveFarm()
		if sent > 0 or refused > 0 then
			local lines = { "Dari: " .. LP.Name, "Terkirim: " .. sent, "Ditolak: " .. refused }
			for key, n in pairs(per) do table.insert(lines, key .. " x" .. n) end
			for name, why in pairs(why_) do table.insert(lines, "Ditolak " .. name .. ": " .. why) end
			table.insert(lines, "Penerima terbaca: " .. #list)
			notify(sent > 0 and "Mail terkirim" or "Mail gagal", lines, sent > 0 and 0x57F287 or 0xED4245)
		end
		return sent, #send - sent
	end

	local function sell()
		if not cfg.Shop.Sell then return end
		while alive() and isLobby() do
			local keep, eq, list = keepSet(), equippedSet(), {}
			for _, c in ipairs(copies("Troops")) do
				if SELL[rarityOf(c.id)] and c.id ~= TRC and not keep[c.uid] and not eq[c.uid]
					and not locked(c.c) and c.c.SH ~= true then
					table.insert(list, c.uid)
					if #list >= 100 then break end
				end
			end
			if #list == 0 then return end
			local before = #copies("Troops")
			status("jual " .. #list .. " unit")
			Net.fire("SellTroops", list)
			if not waitFor(function() return #copies("Troops") < before end, 6) then return end
			log("jual " .. #list .. " unit")
			task.wait(0.5)
		end
	end

	-- summon until the coins would drop below KeepCoin, or the game stops charging
	local function summon()
		if not cfg.Shop.Summon then return end
		if summonValue() == nil and env.TTD_SUMMON_HOOK then
			-- wait here (dashboard hidden) for one manual summon
			status("summon GodlyCrate manual 1x")
			if Hub.gui then Hub.gui.Enabled = false end
			pcall(function()
				game:GetService("StarterGui"):SetCore("SendNotification",
					{ Title = "Ditzyy Hub", Text = "Summon GodlyCrate manual 1x (2 menit)", Duration = 15 })
			end)
			waitFor(function() return summonValue() ~= nil or not alive() end, 120)
			task.wait(3)
			if Hub.gui then Hub.gui.Enabled = true end
		end
		local value, rem = summonValue(), remote()
		if not (value and rem) then
			warnf("summon: summon manual GodlyCrate sekali supaya event-nya dipelajari")
			return
		end
		local fails = 0
		Hub.price = 4500
		local running, working = true, true
		local seen = {}
		for _, c in ipairs(copies("Troops")) do seen[c.uid] = true end
		-- beside the summons: report rare units, mail them, sell the rest
		local function report()
			for _, c in ipairs(copies("Troops")) do
				if not seen[c.uid] then
					seen[c.uid] = true
					local rarity = rarityOf(c.id)
					if SEND[rarity] then
						notify("Summon dapat " .. rarity, { "Akun: " .. LP.Name, "Unit: " .. displayName("Troops", c.id) }, 0xFEE75C)
					end
				end
			end
		end
		task.spawn(function()
			while running and alive() do
				for _, step in ipairs({ report, mail, sell }) do
					local ok, err = pcall(step)
					if not ok then warnf("shop: " .. tostring(err)) end
				end
				task.wait(0.5)
			end
			working = false
		end)
		if Hub.gui then Hub.gui.Enabled = false end
		local results = LP.PlayerGui:FindFirstChild("ResultsGui")
		local function showing()
			local frame = results and results:FindFirstChild("TroopResultsFrame")
			return frame ~= nil and frame.Visible
		end
		task.spawn(function() -- slow tap to skip the summon animation
			while running and alive() do
				if showing() then tap() end
				task.wait(1.5)
			end
		end)
		local PRICE, spent = 4500, 0
		local fails, unit = 0, nil
		local item = { value, "GodlyCrate", { Basic = true, Uncommon = true, Rare = true, Epic = true,
			Legendary = true, Mythic = true, Godly = false } }
		local ok, err = pcall(function()
			while alive() and isLobby() and cfg.Shop.Summon and fails < 20 do
				local coin, keep = Hub.balance(balances(), "Coin"), math.max(num(cfg.Shop.KeepCoin), 0)
				if not coin then break end
				-- one packet holds as many summons as add up to one 10x press
				local n = 1
				if unit then
					n = math.min(math.max(1, math.floor(PRICE / unit)), math.floor((coin - keep) / unit))
				elseif coin - keep < PRICE then
					break
				end
				if n < 1 then break end
				rem:FireServer(table.create(n, item))
				local t0, now = os.clock(), coin
				repeat
					task.wait()
					now = Hub.balance(balances(), "Coin") or coin
				until now < coin or os.clock() - t0 > 1.5
				if now < coin then
					task.wait(0.1)
					now = Hub.balance(balances(), "Coin") or now
					fails = 0
					unit = unit or (coin - now)
					spent += coin - now
				else
					fails += 1
					task.wait(0.3)
				end
			end
		end)
		running = false
		task.wait()
		for _ = 1, 5 do
			if not showing() then break end
			tap()
			task.wait(1.5)
		end
		if Hub.gui then Hub.gui.Enabled = true end
		if not ok then warnf("summon: " .. tostring(err)) end
		while working and alive() do task.wait(0.2) end
		report()
		log(string.format("summon selesai: coin terpakai %d, sisa %s", spent,
			tostring(Hub.balance(balances(), "Coin"))))
	end

	local function gift()
		if not cfg.Shop.Gift or giftOff then return end
		local list = targets()
		while #list > 0 and alive() and isLobby() do
			local paid = currency("Present_Christmas2026")
			local size = (paid >= 5000 and 10) or (paid >= 1500 and 3) or (paid >= 500 and 1)
			if not size then return end
			local turn = num(farm.giftTurn)
			local to, own = list[turn % #list + 1], crateCount("KrampusCrate")
			status("gift ke " .. to.name)
			if not Net.fire("GiftCrates", "KrampusCrate", "Buy" .. size, to.id) then return end
			local took = waitFor(function() return currency("Present_Christmas2026") <= paid - size * 500 end, 12)
			if not took or crateCount("KrampusCrate") > own then
				giftOff = true -- never resend an unconfirmed gift
				notify("Gift gagal", { "Akun: " .. LP.Name, "Tujuan: " .. to.name, "Tidak terkonfirmasi, gift dihentikan." }, 0xED4245)
				return
			end
			farm.giftTurn = turn + 1
			saveFarm()
			notify("Gift terkirim", { "Dari: " .. LP.Name, "Ke: " .. to.name, "KrampusCrate x" .. size }, 0xA855F7)
			task.wait(1.5)
		end
	end

	-- buy and mail in turns (the shop may hold only a few copies at once), until nothing is left to do
	local function trcAndMail()
		for _ = 1, 60 do
			if not alive() or not isLobby() then return end
			local bought = 0
			while cfg.Shop.Trc and currency("RewindTickets") >= 100 and bought < 50 do
				local n = #copies("Troops")
				status("beli " .. TRC)
				Net.invoke("RewindShopBuy", 10, TRC)
				if not waitFor(function() return #copies("Troops") > n end, 5) then break end
				bought += 1
			end
			local sent, left = mail()
			if sent == 0 and (bought == 0 or left > 0) then return end
		end
	end

	function Hub.busy()
		local s = cfg.Shop
		return s.Summon or s.Gift or s.Trc or s.MailRare or s.Sell
	end

	-- true when the coins are down to KeepCoin and the Presents are gifted: only then is a match joined
	function Hub.ready()
		local s = cfg.Shop
		if s.Summon then
			local coin = Hub.balance(balances(), "Coin")
			if coin and coin - math.max(num(s.KeepCoin), 0) >= 4500 then return false, "coin masih " .. commas(coin) end
		end
		if s.Gift and not giftOff and #targets() > 0 and currency("Present_Christmas2026") >= 500 then
			return false, "present belum habis di-gift"
		end
		return true
	end

	-- a lobby job: the queue is joined only after this returns
	function Hub.shop()
		need = nil
		for _, step in ipairs({ summon, sell, gift, trcAndMail }) do
			if not alive() or not isLobby() then return end
			local ok, err = pcall(step)
			if not ok then warnf("shop: " .. tostring(err)) end
		end
	end
end

------------------------------------------------------------------------ farm: match play
local farmInfo = { map = "-", diff = "-", wave = 0, money = 0, units = 0, onMap = 0 }

local function routes()
	local out = {}
	for _, f in ipairs(workspace:GetChildren()) do
		if string.match(f.Name, "^Route%d*$") then
			local pts = {}
			local function add(p) if p and p:IsA("BasePart") then table.insert(pts, p.Position) end end
			add(f:FindFirstChild("Start"))
			local i = 1
			while true do
				local p = f:FindFirstChild("Point" .. i)
				if not p then break end
				add(p)
				i += 1
			end
			add(f:FindFirstChild("End"))
			if #pts >= 2 then table.insert(out, pts) end
		end
	end
	return out
end
local function valueOf(inst)
	if inst and inst:IsA("ValueBase") then return inst.Value end
	return nil
end

-- game speed: MatchSpeedControl:FireServer("SetSpeed", x) as the party leader. Runs for the whole match: the
-- first request can be ignored while the server is loading, and the speed can drop back after Play Again
local function setSpeed(isOver)
	local remote = RS:WaitForChild("MatchSpeedControl", 60)
	if not (remote and remote:IsA("RemoteEvent")) then return end
	local reply, claimed15, lockedUntil = nil, false, {}
	local conn = remote.OnClientEvent:Connect(function(kind, a, b) reply = { tostring(kind), tostring(a), tostring(b) } end)
	local function current() return tonumber(valueOf(RS:FindFirstChild("SpeedMultiplier"))) or 1 end
	local function closePopup()
		local mf = LP:FindFirstChild("PlayerGui") and LP.PlayerGui:FindFirstChild("MainFrames")
		local pop = mf and mf:FindFirstChild("SpeedUnlockFrame")
		if pop and pop:IsA("GuiObject") then pop.Visible = false end
	end
	local function request(x)
		reply = nil
		remote:FireServer("SetSpeed", x)
		local t0 = os.clock()
		while os.clock() - t0 < 3 and current() < x and not reply do task.wait(0.2) end
		task.wait(0.3)
		return current() >= x
	end
	while alive() and not isOver() do
		for _, x in ipairs({ 2, 1.5 }) do
			if current() >= x then break end
			if os.clock() >= (lockedUntil[x] or 0) then
				local ok = request(x)
				if not ok and reply and reply[1] == "Locked" and reply[3] == "Speed15" and not claimed15 then
					claimed15 = true
					remote:FireServer("ClaimSpeed15")
					task.wait(2)
					ok = request(x)
				end
				if ok then
					log("speed " .. x .. "x")
					break
				end
				if reply and reply[1] == "Locked" then
					lockedUntil[x] = os.clock() + 60
					log("speed " .. x .. "x terkunci: " .. table.concat(reply, " "))
					closePopup()
				end
			end
		end
		task.wait(2)
	end
	conn:Disconnect()
end

-- one match; returns when it ended and the next step was sent: "again" when Play Again restarts this server
local function runMatch()
	local md = RS:WaitForChild("MatchData", 60)
	local troops = workspace:WaitForChild("Troops", 60)
	local ls = LP:WaitForChild("leaderstats", 60)
	local moneyV = ls and ls:WaitForChild("Money", 30)
	if not (md and troops and moneyV) then
		warnf("match: no MatchData / Money found")
		goLobby("no match data")
		return "lobby"
	end
	local d0 = tostring(valueOf(md:WaitForChild("DifficultyId", 15)) or "?")
	Hub.apply()
	if wantLobby(d0) then
		goLobby("map tidak sesuai macro")
		return "lobby"
	end
	local matchBody, matchActions = Hub.loaded, Macro.actions
	local conns, offs = {}, {}
	local own, ownCount, placedSpots, badSpots, placedTick = {}, 0, {}, {}, 0
	local finished, won = false, false
	local rewards, before = nil, {}
	task.spawn(function()
		waitFor(function() return next(balances()) ~= nil end, 45)
		before = balances()
	end)

	local function track(model)
		local ov = model:WaitForChild("TroopOwner", 5)
		if ov and ov.Value == LP and not own[model] then
			own[model] = model.Name
			ownCount += 1
			placedTick += 1
		end
	end
	for _, m in ipairs(troops:GetChildren()) do task.spawn(track, m) end
	table.insert(conns, troops.ChildAdded:Connect(function(m) task.spawn(track, m) end))
	table.insert(conns, troops.ChildRemoved:Connect(function(m)
		if own[m] then
			own[m] = nil
			ownCount -= 1
		end
	end))
	local function levelOf(model) return tonumber(valueOf(model:FindFirstChild("TroopLevel"))) or 1 end
	local function countOf(name)
		local n = 0
		for _, nm in pairs(own) do if nm == name then n += 1 end end
		return n
	end
	local function ownAttackers()
		local n = 0
		for _, nm in pairs(own) do
			local u = unitInfo(nm)
			if u and u.atk then n += 1 end
		end
		return n
	end
	local function maxSlots() return tonumber(LP:GetAttribute("MAX_PLACEMENT_SLOTS")) or 15 end

	-- ShowMatchFinishStat(mapName, image, rewards, outcome (true/false or "Win"/"Lost"), ...)
	table.insert(offs, Net.on("ShowMatchFinishStat", function(_, _, matchRewards, outcome)
		rewards = matchRewards
		finished = true
		won = outcome == true or outcome == "Win"
	end))
	local voted = false
	local function vote(list)
		if voted then return end
		local want = wantedTier(valueOf(md:FindFirstChild("DifficultyId")) or valueOf(md:FindFirstChild("MapId")) or "")
		local pick
		for _, n in ipairs(type(list) == "table" and list or {}) do
			if n == want or string.find(tostring(n), want, 1, true) then pick = n; break end
		end
		if not pick and type(list) == "table" then pick = list[1] end
		if not pick then return end
		voted = true
		Net.fire("VoteMap", pick)
		log("voted " .. tostring(pick))
	end
	table.insert(offs, Net.on("SetMapDifficulties", function(list)
		if type(list) == "table" and #list > 0 then
			task.wait(1 + math.random() * 1.5)
			vote(list)
		end
	end))

	local map = tostring(valueOf(md:FindFirstChild("MapId")) or "?")
	local diff = d0
	farmInfo.map, farmInfo.diff, farmInfo.own = map, diff, own
	local waveV = md:WaitForChild("CurrentWave", 30)

	-- game-time clock per wave (same base as the recording's GameWaveTime) and instant skip
	local curWave, gameWaveTime, matchOver = -1, 0, false
	local canSkipV
	local skippedWave, skipTries, skipAt = -1, 0, 0
	local firstWaveAt
	local function trySkip()
		if matchOver or finished or not alive() or cfg.Enabled == false or valueOf(canSkipV) ~= true then return end
		local w = tonumber(valueOf(waveV)) or 0
		if w ~= skippedWave then
			skippedWave, skipTries = w, 0
		elseif skipTries >= 3 or os.clock() - skipAt < 1.5 then
			return
		end
		skipTries += 1
		skipAt = os.clock()
		Net.fire("VoteSkipWave")
	end
	task.spawn(function()
		local skip = md:WaitForChild("Skip", 30)
		canSkipV = skip and skip:WaitForChild("CanSkip", 30)
		if canSkipV then table.insert(conns, canSkipV.Changed:Connect(trySkip)) end
	end)
	task.spawn(function()
		local last = os.clock()
		while alive() and not matchOver and not finished do
			local now = os.clock()
			local w = tonumber(valueOf(waveV)) or 0
			if w ~= curWave then
				curWave, gameWaveTime = w, 0
				if w >= 1 then firstWaveAt = firstWaveAt or now end
			else
				gameWaveTime += (now - last) * (tonumber(valueOf(RS:FindFirstChild("SpeedMultiplier"))) or 1)
			end
			last = now
			trySkip()
			task.wait(0.1)
		end
	end)

	task.spawn(setSpeed, function() return matchOver or finished end)

	-- the map is built into Workspace about a minute after the server starts
	status("menunggu map")
	local t0 = os.clock()
	while alive() and os.clock() - t0 < 150 and not finished do
		local g = workspace:FindFirstChild("Ground")
		if #routes() > 0 and g and #g:GetChildren() > 0 then break end
		task.wait(0.5)
	end
	-- and for the player's data
	waitFor(function() return type(data().InventoryItems) == "table" end, 45)

	------------------------------------------------------------ macro replay
	local pending = {}
	for i, a in ipairs(matchActions) do
		pending[i] = table.clone(a)
		pending[i].fails = 0
	end
	local handles, claimed = {}, {}
	local function register(a, model)
		handles[a.h], claimed[model] = model, a.h
		return "done"
	end
	local function newModel(unit, before)
		for model, name in pairs(own) do
			if name == unit and not claimed[model] and not before[model] and model.Parent then return model end
		end
	end
	local function place(a, money)
		-- a late answer to an earlier try, or a unit already standing there (script restarted): never place twice
		local m = a.before and newModel(a.unit, a.before)
		if m then return register(a, m) end
		for model, name in pairs(own) do
			if name == a.unit and not claimed[model] and model.Parent then
				local ok, p = pcall(function() return model:GetPivot().Position end)
				if ok and (Vector3.new(p.X, a.pos.Y, p.Z) - a.pos).Magnitude < 1.5 then return register(a, model) end
			end
		end
		local info = unitInfo(a.unit)
		if info and info.cost and money < info.cost then return "money" end
		a.before = a.before or {}
		for model in pairs(own) do a.before[model] = true end
		Net.fire("TryPlaceTroop", a.unit, a.pos, a.param)
		local deadline = os.clock() + 2.5
		while os.clock() < deadline do
			m = newModel(a.unit, a.before)
			if m then return register(a, m) end
			task.wait(0.1)
		end
		return "fail"
	end
	-- upgrade method of the old script
	local function upgrade(model)
		local lv0 = levelOf(model)
		Net.fire("UpgradeTroop", model)
		local deadline = os.clock() + 2
		while levelOf(model) <= lv0 and os.clock() < deadline do task.wait(0.2) end
		return levelOf(model) > lv0
	end
	local learned = {}
	local function upgradeAction(a, money)
		local model = handles[a.h]
		if not model.Parent then return "done" end
		local lv = levelOf(model)
		if lv >= a.level then return "done" end
		local cost = upgradeCost(a.unit, lv)
		if cost and money < math.max(cost, learned[a] or 0) then return "money" end
		if upgrade(model) then return levelOf(model) >= a.level and "done" or "fail" end
		learned[a] = money + 50
		if a.fails >= 3 then learned[a] = nil end
		return "fail"
	end
	local function sell(a)
		local model = handles[a.h]
		if not model.Parent then return "done" end
		if not Net.fire("SellTroop", model) then return "fail" end
		local deadline = os.clock() + 2
		while model.Parent and os.clock() < deadline do task.wait(0.1) end
		return model.Parent and "fail" or "done"
	end
	-- the first action in recorded order that is due and can run now
	local function nextAction()
		for i, a in ipairs(pending) do
			if not (curWave > a.wave or (curWave == a.wave and gameWaveTime >= a.at)) then return nil end
			if a.retryAt and os.clock() < a.retryAt then
				if a.fails >= 6 then continue end -- stuck: let the others go on, keep retrying this one
				return nil
			end
			if a.kind ~= "place" then
				local model = handles[a.h]
				if not model then continue end -- its placement has not succeeded yet
				if a.kind == "upgrade" and model.Parent and levelOf(model) < a.level - 1 then continue end
			end
			return i, a
		end
		return nil
	end
	log("macro siap: " .. #pending .. " aksi")

	local started = os.clock()
	local lastWave = -1
	while alive() and not finished do
		local wave = tonumber(valueOf(waveV)) or 0
		if lastWave > 1 and wave < lastWave then
			finished, won = true, false
			break
		end
		lastWave = math.max(wave, lastWave)
		local money = tonumber(moneyV.Value) or 0
		local acted = false
		local i, a = nextAction()
		if a and cfg.Enabled ~= false then
			local ok, result = pcall(a.kind == "place" and place or (a.kind == "upgrade" and upgradeAction or sell), a, money)
			if not ok then
				warnf("macro " .. a.kind .. " " .. a.h .. ": " .. tostring(result))
				result = "fail"
			end
			if result == "done" then
				table.remove(pending, i)
				acted = true
			elseif result == "fail" then
				a.fails += 1
				a.retryAt = os.clock() + math.min(a.fails, 5)
				if a.fails == 6 then warnf("macro " .. a.kind .. " " .. a.h .. " gagal terus: tetap dicoba lagi") end
			end
		end
		farmInfo.wave, farmInfo.money, farmInfo.units = wave, money, ownCount
		status(string.format("wave %d  $%d  unit %d  sisa aksi %d", wave, money, ownCount, #pending))
		if os.clock() - started > 3600 then
			log("match lebih dari 1 jam: keluar")
			break
		end
		task.wait(acted and 0.1 or 0.25)
	end
	matchOver = true
	for _, c in ipairs(conns) do c:Disconnect() end
	for _, o in ipairs(offs) do o() end
	if not alive() then return "stop" end

	local secs = os.clock() - started
	farm.matches = num(farm.matches) + 1
	farm.sinceLobby = num(farm.sinceLobby) + 1
	stats.matches += 1
	if won then stats.won += 1 else stats.lost += 1 end
	autoRecord(diff, won, secs)
	if finished then
		task.wait(2) -- the new balances arrive a moment after the result
		matchReport(won, map, diff, math.max(lastWave, 0), os.clock() - 2 - (firstWaveAt or started), rewards, before)
	end
	Hub.matchDone(won, finished, before)
	log(string.format("match %s: %s %s wave %d in %d min; %s", won and "won" or "lost", map, diff, lastWave,
		math.floor(secs / 60 + 0.5), autoDescribe(kindOf(diff))))
	task.wait(4)
	-- other players here: Play Again would keep the shared party, so queue alone from the lobby
	local shared = #Players:GetPlayers() > 1
	if shared or Hub.loaded ~= matchBody or wantLobby(diff) then
		goLobby(shared and "shared match" or nil)
		return "lobby"
	end
	status("play again")
	armRerun()
	Net.fire("PlayMatchAgain")
	-- Play Again either teleports to a new match server (this script ends there) or restarts this one
	local t1, sentAt = os.clock(), os.clock()
	while alive() and os.clock() - t1 < 120 do
		if os.clock() - sentAt > 30 then
			sentAt = os.clock()
			armRerun()
			Net.fire("PlayMatchAgain")
		end
		local w = tonumber(valueOf(waveV)) or 0
		local mine = 0
		for _, m in ipairs(troops:GetChildren()) do
			local ov = m:FindFirstChild("TroopOwner")
			if ov and ov.Value == LP then mine += 1 end
		end
		if w < lastWave and w <= 1 and mine == 0 then return "again" end
		task.wait(1)
	end
	goLobby("Play Again did nothing")
	return "lobby"
end

------------------------------------------------------------------------ dashboard
local function buildPanel()
	local RunService = game:GetService("RunService")
	local function new(class, props, parent)
		local o = Instance.new(class)
		for k, v in pairs(props) do o[k] = v end
		o.Parent = parent
		return o
	end
	local rgb = Color3.fromRGB
	local BG, CARD, BLUE, DIM, WHITE = rgb(9, 14, 27), rgb(19, 28, 50), rgb(47, 110, 240), rgb(130, 146, 180), rgb(240, 244, 255)
	local GREEN, RED, GOLD = rgb(74, 210, 140), rgb(240, 90, 100), rgb(255, 196, 80)

	local gui = new("ScreenGui", { Name = "DitzyyHub", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 999999 }, nil)
	if not pcall(function()
		local parent = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui")
		local old = parent:FindFirstChild("DitzyyHub")
		if old then old:Destroy() end
		gui.Parent = parent
	end) then gui.Parent = LP:WaitForChild("PlayerGui") end
	Hub.gui = gui

	local back = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BG, BorderSizePixel = 0, Active = true }, gui)
	local root = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(720, 400), BackgroundTransparency = 1 }, gui)
	local scale = new("UIScale", {}, root)

	local function label(parent, x, y, w, h, text, size, color, bold)
		return new("TextLabel", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1,
			Text = text, TextSize = size or 12, TextColor3 = color or WHITE, Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
			TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true }, parent)
	end
	local function card(parent, x, y, w, h)
		local f = new("Frame", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = CARD, BorderSizePixel = 0 }, parent)
		new("UICorner", { CornerRadius = UDim.new(0, 8) }, f)
		return f
	end
	local function button(parent, x, y, w, h, text, color)
		local b = new("TextButton", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = color or CARD,
			Text = text, TextSize = 12, TextColor3 = WHITE, Font = Enum.Font.GothamMedium, BorderSizePixel = 0 }, parent)
		new("UICorner", { CornerRadius = UDim.new(0, 8) }, b)
		return b
	end
	local function input(parent, x, y, w, text, hint)
		local t = new("TextBox", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, 34), BackgroundColor3 = CARD, Text = text,
			PlaceholderText = hint, TextSize = 12, TextColor3 = WHITE, Font = Enum.Font.Gotham, BorderSizePixel = 0,
			ClearTextOnFocus = false, ClipsDescendants = true }, parent)
		new("UICorner", { CornerRadius = UDim.new(0, 8) }, t)
		return t
	end

	-- header + menu
	local header = card(root, 16, 10, 688, 36)
	local arrow = button(header, 6, 4, 28, 28, ">", BLUE)
	arrow.TextSize, arrow.Rotation = 18, 90
	label(header, 46, 0, 110, 36, "Ditzyy Hub", 15, WHITE, true)
	label(header, 164, 0, 300, 36, LP.Name, 13, DIM)
	local uptime = label(header, 556, 0, 124, 36, "", 13, WHITE, true)
	uptime.TextXAlignment = Enum.TextXAlignment.Right

	local menu = card(root, 16, 54, 120, 190)
	menu.Visible = false
	local pages, tabs, current = {}, {}, "Dashboard"
	local function show(name)
		current = name
		for n, p in pairs(pages) do
			p.Visible = n == name
			tabs[n].BackgroundColor3 = n == name and BLUE or CARD
		end
	end
	local function place()
		for _, p in pairs(pages) do p.Position = UDim2.fromOffset(menu.Visible and 146 or 81, 54) end
	end
	for i, name in ipairs({ "Dashboard", "Macro", "Fitur", "Mail/Gift", "Webhook" }) do
		pages[name] = new("Frame", { Size = UDim2.fromOffset(558, 340), BackgroundTransparency = 1 }, root)
		tabs[name] = button(menu, 8, 8 + (i - 1) * 36, 104, 30, name)
		tabs[name].Activated:Connect(function() show(name) end)
	end
	arrow.Activated:Connect(function()
		menu.Visible = not menu.Visible
		arrow.Rotation = menu.Visible and -90 or 90
		place()
	end)

	local function applyView()
		local full = cfg.Dashboard == true
		back.Visible = full
		for n, p in pairs(pages) do p.Visible = n == current and (full or n ~= "Dashboard") end
		if type(setfpscap) == "function" then pcall(setfpscap, cfg.Eco and 10 or 60) end
		pcall(RunService.Set3dRenderingEnabled, RunService, not (cfg.Eco and full))
	end

	-- dashboard page
	local d = pages.Dashboard
	local c1 = card(d, 0, 0, 330, 62)
	label(c1, 12, 6, 200, 16, "SEDANG", 10, DIM)
	local doing = label(c1, 12, 22, 310, 34, "-", 14, WHITE, true)
	local function stat(parent, x, y, w, title, color)
		local f = card(parent, x, y, w, 48)
		label(f, 10, 5, w - 14, 14, title, 10, DIM)
		return label(f, 10, 21, w - 14, 22, "-", 14, color, true)
	end
	local vMap = stat(d, 0, 68, 162, "MAP")
	local vStage = stat(d, 168, 68, 162, "STAGE")
	local vWave = stat(d, 0, 122, 106, "WAVE")
	local vUnit = stat(d, 112, 122, 106, "UNIT DITARUH")
	local vMoney = stat(d, 224, 122, 106, "UANG MATCH", GOLD)
	local c2 = card(d, 0, 176, 330, 108)
	label(c2, 12, 6, 200, 16, "UNIT DI MAP", 10, DIM)
	local names = label(c2, 12, 24, 310, 80, "-", 12)
	names.TextYAlignment = Enum.TextYAlignment.Top
	local money = {}
	for i, n in ipairs({ "Gems", "Coin", "Present", "RewindTickets", "RewindCores" }) do
		local f = card(d, 338, (i - 1) * 57, 220, 52)
		label(f, 10, 6, 140, 14, n, 10, DIM)
		money[n] = { label(f, 10, 23, 120, 22, "-", 15, WHITE, true), label(f, 130, 23, 84, 22, "", 12, GREEN, true) }
		money[n][2].TextXAlignment = Enum.TextXAlignment.Right
	end
	local vWon = stat(d, 0, 290, 106, "MENANG", GREEN)
	local vLost = stat(d, 112, 290, 106, "KALAH", RED)
	local vRate = stat(d, 224, 290, 106, "WIN RATE")

	-- macro page
	local m = pages.Macro
	local link = input(m, 0, 0, 448, "", "Tempel link macro")
	local import = button(m, 456, 0, 102, 34, "Import", BLUE)
	local info = label(m, 0, 40, 558, 60, "", 12, DIM)
	local list = new("ScrollingFrame", { Position = UDim2.fromOffset(0, 104), Size = UDim2.fromOffset(558, 236), BackgroundTransparency = 1,
		BorderSizePixel = 0, ScrollBarThickness = 4, CanvasSize = UDim2.new() }, m)
	local drawnFor
	local function drawList()
		drawnFor = Hub.index()
		list:ClearAllChildren()
		for i, e in ipairs(cfg.Macros) do
			local on = i == drawnFor
			local pick = button(list, 0, (i - 1) * 38, 500, 32, (on and "[AKTIF]  " or "") .. tostring(e.name), on and BLUE or CARD)
			local del = button(list, 506, (i - 1) * 38, 44, 32, "X", RED)
			pick.Activated:Connect(function()
				Hub.select(i)
				drawList()
			end)
			del.Activated:Connect(function()
				table.remove(cfg.Macros, i)
				Hub.select(1)
				drawList()
			end)
		end
		list.CanvasSize = UDim2.fromOffset(0, #cfg.Macros * 38)
		info.Text = Macro.describe()
	end
	local busy = false
	import.Activated:Connect(function()
		local url = string.match(link.Text, "https://%S+")
		if busy then return end
		if not url then info.Text = "Link tidak valid." return end
		busy, info.Text = true, "Mengunduh..."
		task.spawn(function()
			local ok, body = pcall(function() return game:HttpGet(url) end)
			local parsed, why
			if ok then parsed, why = Macro.parse(body) end
			if parsed then
				local name = parsed.info.map .. " " .. parsed.info.tier
				local at
				for i, e in ipairs(cfg.Macros) do if e.name == name then at = i end end
				at = at or #cfg.Macros + 1
				cfg.Macros[at] = { name = name, body = body }
				Hub.select(at)
				drawList()
				saveNow()
				link.Text = ""
				LP:SetAttribute("TTDAutoNow", os.clock())
			else
				info.Text = "Gagal: " .. (why or "link tidak bisa diunduh")
			end
			task.wait()
			busy = false
		end)
	end)

	-- toggles
	local function toggle(parent, y, title, tbl, key, after)
		local b = button(parent, 0, y, 558, 34, "")
		local function draw()
			b.Text = title .. ":  " .. (tbl[key] and "ON" or "OFF")
			b.BackgroundColor3 = tbl[key] and BLUE or CARD
		end
		draw()
		b.Activated:Connect(function()
			tbl[key] = not tbl[key]
			draw()
			markDirty()
			if after then after() end
		end)
	end
	local f = pages.Fitur
	toggle(f, 0, "Mode hemat (FPS 10, render 3D mati)", cfg, "Eco", applyView)
	toggle(f, 40, "Dashboard selayar", cfg, "Dashboard", applyView)
	toggle(f, 80, "Rotasi map bergiliran", cfg, "Rotate", function()
		Hub.rot = tonumber(cfg.Active) or 1
		Hub.apply()
		drawList()
	end)
	label(f, 0, 122, 558, 60, "Lift selalu solo (1 pemain). Unit diganti sesuai macro sebelum masuk lift. Ganti macro di tengah match berlaku setelah match selesai.", 12, DIM)

	local g = pages["Mail/Gift"]
	local users = input(g, 0, 0, 558, cfg.Shop.Users, "Username tujuan: user1, user2, user3")
	users:GetPropertyChangedSignal("Text"):Connect(function()
		cfg.Shop.Users = users.Text
		markDirty()
	end)
	toggle(g, 38, "Auto summon GodlyCrate", cfg.Shop, "Summon")
	toggle(g, 76, "Auto mail Godly / Celestial / Ultimate", cfg.Shop, "MailRare")
	toggle(g, 114, "Auto sell di bawah Godly (Basic - Mythic)", cfg.Shop, "Sell")
	toggle(g, 152, "Auto gift KrampusCrate", cfg.Shop, "Gift")
	toggle(g, 190, "Beli + mail TitanRewindClockman", cfg.Shop, "Trc")
	local function number(y, title, tbl, key, min)
		label(g, 0, y, 200, 30, title, 12, DIM)
		local box = input(g, 200, y, 358, tostring(tbl[key]), tostring(min))
		box.Size = UDim2.fromOffset(358, 30)
		box.FocusLost:Connect(function()
			tbl[key] = math.max(min, math.floor(tonumber((string.gsub(box.Text, "[%.,%s]", ""))) or tbl[key]))
			box.Text = tostring(tbl[key])
			markDirty()
		end)
	end
	number(230, "Sisakan coin (0 = habiskan)", cfg.Shop, "KeepCoin", 0)
	number(264, "Balik lobby tiap ... match", cfg.Farm, "LobbyEvery", 1)
	local learned = label(g, 0, 300, 558, 34, "", 11, DIM)
	task.spawn(function()
		while alive() and gui.Parent do
			learned.Text = cfg.Shop.SummonEvent ~= "" and "Event summon: sudah dipelajari"
				or "Event summon: belum. Di lobby nanti diminta summon manual 1x."
			task.wait(2)
		end
	end)

	local w = pages.Webhook
	local function hook(y, title, key)
		label(w, 0, y, 400, 16, title, 12, DIM)
		local box = input(w, 0, y + 20, 448, cfg.Webhook[key], "Tempel link webhook")
		local test = button(w, 456, y + 20, 102, 34, "Tes", BLUE)
		local function keep()
			cfg.Webhook[key] = string.match(box.Text, "https://%S+") or ""
			box.Text = cfg.Webhook[key]
			saveNow()
		end
		box.FocusLost:Connect(keep)
		test.Activated:Connect(function()
			keep()
			webhook("Test", { title .. " aktif." }, nil, cfg.Webhook[key])
		end)
	end
	hook(0, "Webhook reward match", "Url")
	hook(68, "Webhook mail / gift / summon", "GiftUrl")

	show("Dashboard")
	place()
	drawList()
	applyView()

	local function commaText(n) return n and commas(n) or "-" end
	task.spawn(function()
		local ticks = 0
		while alive() and gui.Parent do
			local view = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
			if view then scale.Scale = math.min(view.X / 720, view.Y / 400) end
			local up = os.time() - num(Hub.session.start)
			uptime.Text = string.format("%02d:%02d:%02d", up // 3600, up // 60 % 60, up % 60)
			local inMatch = isMatch()
			doing.Text = farmStatus
			vMap.Text = inMatch and farmInfo.map or (Macro.info and Macro.info.map or "-")
			vStage.Text = inMatch and tostring(tierOf(farmInfo.diff) or farmInfo.diff) or (Macro.info and Macro.info.tier or "-")
			vWave.Text = inMatch and tostring(farmInfo.wave) or "-"
			vMoney.Text = inMatch and "$" .. commas(farmInfo.money) or "-"
			local count, total, parts = {}, 0, {}
			for _, name in pairs(farmInfo.own or {}) do
				count[name] = (count[name] or 0) + 1
				total += 1
			end
			for name, n in pairs(count) do table.insert(parts, displayName("Troops", name) .. " x" .. n) end
			table.sort(parts)
			vUnit.Text = tostring(total)
			names.Text = #parts > 0 and table.concat(parts, "\n") or "-"
			local now = balances()
			for n, l in pairs(money) do
				l[1].Text = commaText(Hub.balance(now, n))
				l[2].Text = "+" .. commas(num(Hub.session.earned[n]))
			end
			local won, lost = num(Hub.session.won), num(Hub.session.lost)
			vWon.Text, vLost.Text = tostring(won), tostring(lost)
			vRate.Text = won + lost > 0 and string.format("%.1f%%", won / (won + lost) * 100) or "-"
			if drawnFor ~= Hub.index() then drawList() end
			ticks += 1
			Hub.session.last = os.time()
			if ticks % 30 == 0 then saveFarm() end
			task.wait(1)
		end
	end)
end

------------------------------------------------------------------------ main loop
waitFor(function() return isMatch() or isLobby() end, 20)
-- and for the player's data (it arrives a few seconds after a teleport)
waitFor(function() local d = data(); return type(d.InventoryItems) == "table" and (d.EquippedTroops ~= nil or d.EquippedTroopIds ~= nil) end, 30)
log("running as " .. LP.Name .. " in place " .. tostring(game.PlaceId) .. (isMatch() and " (match)" or (isLobby() and " (lobby)" or " (not lobby or match)")))
armRerun()
do
	local ok, err = pcall(buildPanel)
	if not ok then warnf("panel error: " .. tostring(err)) end
end
if rerunHow == "none" and cfg.Farm.Enabled then
	warnf("farm: put this script in workspace/" .. SCRIPT_FILE .. " or autoexec, or it stops after the first teleport")
end

-- auto save: write the settings a second after the last change
task.spawn(function()
	while alive() do
		if dirty then saveNow() end
		task.wait(1)
	end
	if dirty then saveNow() end
end)

local JOBS = {
	{ "claims", claimAll },
	{ "farm claims", farmClaims },
	{ "boosts", farmBoosts },
	{ "shop", function() Hub.shop() end },
	-- the team before mail: units picked for mail are taken off the team, so they go out now
	{ "team", farmEquip },
}

-- in a match: play it, replay, back to the lobby
if isMatch() then
	local needLobby = false
	while alive() do
		if cfg.Enabled == false then
			status("script paused")
			task.wait(2)
		elseif needLobby or not cfg.Farm.Enabled then
			-- this match is over (or Farm is off): keep trying to leave
			goLobby(needLobby and "still in the match server" or "Farm is off")
		elseif not Macro.info then
			status("belum ada macro")
			task.wait(1)
		else
			local ok, res = pcall(runMatch)
			if not ok then
				warnf("match failed: " .. tostring(res))
				task.wait(5)
				needLobby = true
			elseif res ~= "again" then
				needLobby = true
			end
		end
	end
end

-- the private server this account started in: come back to it after matches
if isLobby() then
	local okP, psid = pcall(function() return game.PrivateServerId end)
	local okO, owner = pcall(function() return game.PrivateServerOwnerId end)
	if (okP and type(psid) == "string" and psid ~= "") or (okO and num(owner) > 0) then
		farm.home = { job = game.JobId, at = os.time() }
		saveFarm()
	end
end

local lastNow = LP:GetAttribute("TTDAutoNow")
local waits = 0
while alive() do
	local queued = false
	if cfg.Enabled ~= false and isLobby() then
		status("lobby jobs")
		for _, job in ipairs(JOBS) do
			if not alive() then break end
			local ok, err = pcall(job[2])
			if not ok then warnf(job[1] .. " failed: " .. tostring(err)) end
			task.wait(0.5)
		end
		farm.sinceLobby = 0
		saveFarm()
		Hub.apply()
		local ready, why = Hub.ready()
		if not ready then waits += 1 else waits = 0 end
		if waits == 5 then
			webhook("Shop belum selesai", { "Akun: " .. LP.Name, tostring(why), "Tetap join match." }, 0xED4245, cfg.Webhook.GiftUrl)
		end
		if not ready and waits < 5 then
			status("shop belum selesai: " .. tostring(why))
			queued = "shop" -- go on at once, not after the round delay
		elseif alive() and cfg.Farm.Enabled and cfg.Enabled ~= false and Macro.info and #select(2, macroTeam()) == 0 then
			local map, liftDiff, tier = farmTarget()
			log("lobby jobs done: queue " .. tostring(map) .. (liftDiff and (" " .. liftDiff) or "") .. " (" .. tostring(tier) .. ")")
			armRerun()
			for attempt = 1, 3 do
				if not alive() or not cfg.Farm.Enabled then break end
				status("queue " .. map .. " try " .. attempt)
				local ok, res, why = pcall(joinQueue, map, liftDiff)
				if not ok then warnf("queue failed: " .. tostring(res)) else log("queue: " .. tostring(why)) end
				task.wait(3)
			end
			queued = true
			status("could not queue: trying again")
		else
			status("lobby: waiting")
		end
	elseif cfg.Enabled ~= false then
		remember("waiting for the lobby (place " .. tostring(game.PlaceId) .. ")")
	end
	if queued then
		task.wait(queued == "shop" and 2 or 20)
		continue
	end
	-- wait for the next round, or for "Run a round now"
	local t0 = os.clock()
	while alive() and os.clock() - t0 < math.max(10, num(cfg.RoundDelay)) do
		local now = LP:GetAttribute("TTDAutoNow")
		if now ~= lastNow then
			lastNow = now
			break
		end
		task.wait(1)
	end
end
log("stopped")
