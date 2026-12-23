--[[
	TTD AUTO  -  Toilet Tower Defense (EP 83)

	Join Toilet Tower Defense, stay in the lobby, execute this script. A menu opens
	(RightCtrl hides / shows it). Every change you make there saves by itself for this
	account and loads again next time.

	FARM (Farm tab): the script walks into a lift, plays the match (places, upgrades, skips,
	speeds up), replays, and comes back to the lobby every few matches for the lobby jobs.
	The script has to run again after each teleport. Do one of these:
	  * put this file at  workspace/TTD Auto/TTD_Auto.lua  (unzip "TTD Auto.zip" into workspace), or
	  * set ScriptUrl below to a raw link of this script, or
	  * put this file in your executor's autoexec folder.

	The CONFIG below is only the starting settings for an account that has never run the
	script. Closing the menu (the red button) stops the script; running it again restarts it.
]]

local CONFIG = {
	Enabled = false,
	RoundDelay = 30,            -- seconds between lobby rounds (when Farm is off)
	ScriptUrl = "",             -- optional raw link to this script, used to run it again after a teleport

	-- FARM: play matches
	Farm = {
		Enabled = false,            -- play matches (off: lobby jobs only)
		Map = "Christmas",         -- Christmas (Gift Factory), ToiletCity, Desert, CameramanHQ, ToiletHQ, PalmParadise, ToiletLab, ToiletFortress
		ChristmasDifficulty = "Auto", -- Auto (most Presents an hour it can win), Easy, Medium, Hard, Nightmare
		Mode = "Auto",             -- other maps: Auto (best pay an hour it can win), Easy, Medium, Hard, Nightmare
		Replay = false,             -- play again after a match instead of going back to the lobby each time
		LobbyEvery = 1,           -- with Replay on, back to the lobby after this many matches (1 to 50)
		PrivateLobby = true,       -- started in your private server: come back to it after matches
		SkipMode = "Always",        -- Smart, Always, Off
		SkipMaxAlive = 6,          -- Smart skip: most toilets on the map (0 to 100)
		Speed = "Fastest",         -- Fastest (2x, else 1.5x), "1.5" (1.5x) or Normal
		EquipMode = "Off",        -- legacy setting; auto equip removed
		EquipUnits = { "ForcefieldCameraman" },           -- unit ids for Picked, e.g. { "TitanCameraman" }
		Claim = false,              -- daily, playtime, level rewards and the free code
		UseBoosts = false,
	},

	-- AUTO BUY CRATES: turn on, then set the crates you want to true (price is for 1)
	AutoBuyCrates = {
		Enabled = false,
		MaxPerRound = 500,          -- how many of each crate to buy every round
		KeepGems = 0,              -- never spend below this many Gems
		KeepPresents = 0,          -- never spend below this many Presents
		Crates = {
			SnowCrate = false,            -- 100 Presents
			KrampusCrate = false,          -- 500 Presents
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

	-- AUTO OPEN CRATES: OpenAll = false opens every crate you own, else only the ones set to true
	AutoOpenCrates = {
		Enabled = false,
		OpenAll = false,
		Crates = {
			SnowCrate = false,             -- 100 Presents
			KrampusCrate = false,          -- 500 Presents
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
			Basic = false,
			Uncommon = false,
			Rare = false,
			Epic = false,
			Legendary = false,
			Mythic = false,
			Godly = false,
			Ultimate = false,
			Celestial = false,
			Exclusive = false,
		},
	},

	-- Christmas shop gifts use Presents. A saved toggle belongs to the account that enabled it.
	AutoGift = {
		Enabled = false,
		SendTo = "",             -- Roblox username
		Crate = "KrampusCrate",  -- KrampusCrate (500) or SnowCrate (100)
		BatchSize = 10,           -- 1, 3 or 10 per gift
		SenderId = 0,            -- filled in automatically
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
			Ultimate = false,
			Celestial = false,
			Exclusive = false,
		},
	},

	-- DISCORD WEBHOOK: paste your webhook link in Url
	Webhook = {
		Url = "",
		ResultUrl = "",
		ResultEnabled = false,
		Ping = "",                 -- e.g. "<@123456789012345678>" to get pinged
		OnSend = false,             -- message when units are mailed
		OnGet = false,              -- message when a unit of a rarity below drops
		GetRarities = {
			Basic = false,
			Uncommon = false,
			Rare = false,
			Epic = false,
			Legendary = false,
			Mythic = false,
			Godly = false,
			Ultimate = false,
			Celestial = false,
			Exclusive = false,
		},
	},

	-- AUTO CLAIM
	AutoClaim = {
		ChristmasPassTiers = false,
		ChristmasPassQuests = false,
		DailyWeeklyQuests = false,
		AllQuestsBonus = false,     -- the "complete all daily / weekly" reward
		ChristmasTreeQuests = false,
		AdventCalendar = false,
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
-- workspace/TTD Auto/<Username>.json and loaded again on the next run.
local SAVE_FOLDER = "RamzHub_DefaultOff"
local SAVE_FILE = SAVE_FOLDER .. "/config.json"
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
		if not hasFile then return nil end
		return HttpService:JSONDecode(readfile(SAVE_FILE))
	end)
	if ok and type(saved) == "table" then
		cfg = overlay(CONFIG, saved)
	end
end

local dirty = false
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
local function webhook(title, lines, color, result)
	local w = cfg.Webhook
	local url = type(w) == "table" and (result and w.ResultUrl or w.Url) or ""
	if type(url) ~= "string" or not string.find(url, "^https://") then return end
	local body = {
		username = "TTD Auto",
		content = (w.Ping ~= "" and w.Ping) or nil,
		embeds = { {
			title = title,
			description = table.concat(lines, "\n"):sub(1, 4000),
			color = color or 0x5865F2,
			footer = { text = LP.Name .. "  |  " .. os.date("!%Y-%m-%d %H:%M UTC") },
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
			task.wait(2)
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

-- BEGIN AUTO GIFT
local autoGift
do
	-- The hub shares config.json across accounts. Never start sending for a different player.
	local settings = cfg.AutoGift
	if settings.SenderId ~= 0 and settings.SenderId ~= LP.UserId then
		settings.Enabled, settings.SendTo = false, ""
	end
	settings.SenderId = LP.UserId
	local pending
	local PRESENTS = "Present_Christmas2026"
	local giftNames = { KrampusCrate = "Peti Krampus", SnowCrate = "Peti Salju" }
	local function recipient(value)
		return (tostring(value or ""):match("^%s*@?([%w_]+)%s*$"))
	end
	local slots = { [1] = 1, [3] = 2, [10] = 3 }
	local function giftPrice(id, size)
		local item = giftNames[id] and CRATES[id]
		if item and slots[size] and item[1] == PRESENTS then return item[2] * size end
	end
	local function titleMatches(text, id)
		return giftNames[id] ~= nil and (text == giftNames[id] or text == displayName("Crates", id))
	end
	local function avatarMatches(image, uid)
		local link = tostring(image or ""):lower()
		local n = link:match("[?&]userid=(%d+)") or link:match("rbxthumb://type=avatarheadshot&id=(%d+)")
		return tonumber(n) == uid
	end
	local function optionMatches(text, order)
		local action, n, amount, unit = tostring(text or ""):match("^(%a+)%s+(%d+)%s*%(([%d.,]+)%s+(%a+)%)$")
		if (action ~= "Gift" and action ~= "Hadiah") or tonumber(n) ~= order.size
			or (unit ~= "Presents" and unit ~= "Hadiah") then return false end
		local plain = tostring(order.price)
		local grouped = plain:gsub("^(%d+)(%d%d%d)$", "%1,%2")
		return amount == plain or amount == grouped or amount == grouped:gsub(",", ".")
	end
	-- GiftLogs.Out rows are {recipientId, timestamp, category, itemId, count}.
	-- Count equal timestamps too, since the log may roll over at a fixed length.
	local function giftReceipt(d, order)
		local rows = type(d.GiftLogs) == "table" and d.GiftLogs.Out
		local latest, count = 0, 0
		for _, row in pairs(type(rows) == "table" and rows or {}) do
			if type(row) == "table" and row[1] == order.uid and row[3] == "Crates" and row[4] == order.id
				and row[5] == order.size and type(row[2]) == "number" then
				if row[2] > latest then latest, count = row[2], 1
				elseif row[2] == latest then count += 1 end
			end
		end
		return latest, count
	end
	local function confirmed(d, order)
		local stamp, count = giftReceipt(d, order)
		local paid = d.Currencies and tonumber(d.Currencies[PRESENTS])
		return paid == order.balance - order.price and
			(stamp > order.stamp or (stamp == order.stamp and count > order.count))
	end
	-- The shop supplies its own gift options. Use player data for the balance and receipt.
	local function shopSender(current)
		local ui = LP:FindFirstChildOfClass("PlayerGui")
		local lobby = ui.Lobby
		local event = lobby.ChristmasPass
		local holder = event.EventPassHolder
		local shop = holder.ContentFrame.ShopView
		local form = lobby.GiftItemFrame
		local info = form.GiftMain.Frame.LogInfo
		local alert = ui.MainFrames.NotificationFrame
		local UIS = game:GetService("UserInputService")
		local Gui = game:GetService("GuiService")
		local device = UIS:CreateVirtualInput()
		local function waitUntil(test, seconds)
			local limit = os.clock() + seconds
			repeat
				if not current() then return false end
				if test() then return true end
				task.wait(.12)
			until os.clock() >= limit
			return false
		end
		local function visible(o)
			if not o then return false end
			while o and o ~= ui do
				if o:IsA("GuiObject") and not o.Visible or o:IsA("ScreenGui") and not o.Enabled then return false end
				o = o.Parent
			end
			return o == ui
		end
		local function selectedButton(info, order)
			if not visible(info) or not titleMatches(info.GiftItemText.Text, order.id) then return end
			local box = info.ReceipentUsername
			if box.Text:lower() ~= order.name:lower() or not avatarMatches(box.PlayerImage.Image, order.uid) then return end
			local match
			for _, button in ipairs(info.GiftOptions:GetChildren()) do
				if button.Name == "GiftButton" and button:IsA("TextButton") and visible(button)
					and button.LayoutOrder == slots[order.size] and optionMatches(button.Text, order)
					and not visible(button:FindFirstChild("Price")) then
					if match then return end
					match = button
				end
			end
			return match
		end
		local function tap(target, valid)
			if not target or not target:IsA("GuiButton") then return false end
			local function usable()
				return current() and visible(target) and target.Active and target.Interactable
					and not UIS:GetFocusedTextBox() and not visible(alert)
			end
			local function center()
				return target.AbsolutePosition + target.AbsoluteSize/2 + Gui:GetGuiInset()
			end
			local point
			for _ = 1, 18 do
				if not usable() then return false end
				local pos = center()
				if point and (pos - point).Magnitude < 2 and target.GuiState == Enum.GuiState.Hover then
					if valid and not valid() then return false end
					if not usable() or (center() - point).Magnitude >= 2 or target.GuiState ~= Enum.GuiState.Hover then return false end
					device:SendMouseButton(point, Enum.UserInputType.MouseButton1, true, 0)
					task.wait(.07)
					device:SendMouseButton(point, Enum.UserInputType.MouseButton1, false, 0)
					return true
				end
				point = pos
				device:SendMousePosition(point)
				task.wait(.1)
			end
			return false
		end
		local function openForm(order)
			if visible(alert) or UIS:GetFocusedTextBox() then return false end
			if visible(form) then
				local entered = info.ReceipentUsername.Text
				return visible(info) and titleMatches(info.GiftItemText.Text, order.id)
					and (entered == "" or entered:lower() == order.name:lower())
			end
			if not visible(event) then
				if not tap(lobby.RightSideFrame.SeasonPass.Button)
					or not waitUntil(function() return visible(event) end, 3) then return false end
				task.wait(.6)
			end
			if not visible(shop) then
				if not tap(holder.Tabs.ShopTab) or not waitUntil(function() return visible(shop) end, 3) then return false end
				task.wait(.4)
			end
			local row = shop[order.id .. "Wrapper"][order.id].CrateInfo
			local icon = row.BuyCrates.Gift
			if not current() or not visible(icon) or not titleMatches(row.ExclusiveCrateName.Text, order.id) then return false end
			local y = shop.CanvasPosition.Y + icon.AbsolutePosition.Y - shop.AbsolutePosition.Y
				- (shop.AbsoluteWindowSize.Y - icon.AbsoluteSize.Y)/2
			shop.CanvasPosition = Vector2.new(0, math.clamp(y, 0, math.max(0, shop.AbsoluteCanvasSize.Y - shop.AbsoluteWindowSize.Y)))
			task.wait(.25)
			if not tap(icon) or not waitUntil(function() return visible(info) end, 3) then return false end
			task.wait(.4)
			return current() and visible(info) and titleMatches(info.GiftItemText.Text, order.id)
		end
		return function(order)
			if not openForm(order) or visible(alert) or UIS:GetFocusedTextBox() then
				return false, "hide the hub and close any open prompts or gift forms"
			end
			local box = info.ReceipentUsername
			box:CaptureFocus()
			task.wait(.12)
			if not box:IsFocused() then return false, "username field unavailable" end
			if not current() or not visible(box) or visible(alert) then box:ReleaseFocus(false) return false, "stopped" end
			box.Text = order.name
			box:ReleaseFocus(false)
			if not waitUntil(function() return selectedButton(info, order) end, 6) then
				return false, "could not verify the recipient, crate, quantity and price"
			end
			task.wait(.25)
			local button = selectedButton(info, order)
			local pressed = tap(button, function()
				local d = data()
				if selectedButton(info, order) ~= button or not d.Currencies
					or tonumber(d.Currencies[PRESENTS]) ~= order.balance then return false end
				order.stamp, order.count = giftReceipt(d, order)
				pending = order
				return true
			end)
			if not pressed then
				pending = nil
				return false, "form, settings or balance changed before sending"
			end
			return true
		end
	end
	local function runGifts()
		if not settings.Enabled or not cfg.Enabled or not alive() or not isLobby() then return end
		if pending then
			if not confirmed(data(), pending) then
				warnf("gift: previous batch unconfirmed. Check outgoing gifts before restarting.")
				return
			end
			pending = nil
		end
		local name, id, size = recipient(settings.SendTo), settings.Crate, settings.BatchSize
		local price = giftPrice(id, size)
		if not name or #name > 20 or name:lower() == LP.Name:lower() then
			warnf("gift: enter another player's Roblox username")
			return
		end
		if not price then warnf("gift: choose a Christmas crate and a size of 1, 3 or 10") return end
		local function current()
			return alive() and cfg.Enabled and settings.Enabled and isLobby()
				and settings.Crate == id and settings.BatchSize == size and recipient(settings.SendTo) == name
		end
		local pass = require(RS:WaitForChild("ChristmasPassConfig", 5))
		if pass.PRESENT_CURRENCY_ID ~= PRESENTS then warnf("gift: Christmas shop currency changed") return end
		if LP.AccountAge < pass.CRATE_GIFT_MIN_AGE_DAYS then
			warnf("gift: this account must be at least " .. pass.CRATE_GIFT_MIN_AGE_DAYS .. " days old")
			return
		end
		if currency(PRESENTS) < price then log("gift: waiting for " .. price .. " Presents") return end
		local ok, uid = pcall(Players.GetUserIdFromNameAsync, Players, name)
		if not ok or type(uid) ~= "number" or uid <= 0 or uid == LP.UserId then
			warnf("gift: could not verify the recipient") return
		end
		local resolved, username = pcall(Players.GetNameFromUserIdAsync, Players, uid)
		if not resolved or username:lower() ~= name:lower() then warnf("gift: check the recipient username") return end
		local send = shopSender(current)
		while current() do
			local balance = currency(PRESENTS)
			if balance < price then
				log("gift: " .. balance .. " Presents left, need " .. price .. " for the next batch")
				return
			end
			local order = { name = username, uid = uid, id = id, size = size, price = price, balance = balance }
			local pressed, reason = send(order)
			if not pressed then
				if current() then warnf("gift: " .. reason) end
				return
			end
			local deadline = os.clock() + 12
			repeat
				if confirmed(data(), order) then
					pending = nil
					log("gift: sent " .. size .. "x " .. giftNames[id] .. " to " .. username .. " for " .. price .. " Presents")
					break
				end
				task.wait(.2)
			until not current() or os.clock() >= deadline
			if pending then
				warnf("gift: no matching receipt yet. Stopped before sending another batch.")
				return
			end
			task.wait(1.5)
		end
	end
	autoGift = function()
		local ok = pcall(runGifts)
		if not ok then warnf("gift: check the Christmas shop and virtual input support before retrying") end
	end
end
-- END AUTO GIFT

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

local lastSell = -math.huge
local function autoSell()
	local s = cfg.AutoSell
	if not (s and s.Enabled) then return end
	if os.clock() - lastSell < 5 then return end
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
		lastSell = os.clock()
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

-- walk (never teleport: a long jump across the lobby gets the account kicked). Pathfinding around the
-- lobby's walls; a straight walk when no path is found. `pos` is a point on the floor.
local PathfindingService = game:GetService("PathfindingService")
local function walkTo(pos, timeout)
	local t0 = os.clock()
	local stuck = 0
	local function near(root) return (Vector3.new(pos.X, root.Position.Y, pos.Z) - root.Position).Magnitude < 3 end
	while alive() and os.clock() - t0 < timeout do
		local root, hum = rootAndHumanoid()
		if not (root and hum and hum.Health > 0) then
			task.wait(1)
			continue
		end
		if near(root) then return true end
		local path = PathfindingService:CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = true, WaypointSpacing = 8 })
		local ok = pcall(path.ComputeAsync, path, root.Position, pos)
		if ok and path.Status == Enum.PathStatus.Success then
			local points = path:GetWaypoints()
			for i = 2, #points do
				if not alive() or os.clock() - t0 > timeout then break end
				local wp = points[i]
				if wp.Action == Enum.PathWaypointAction.Jump then hum.Jump = true end
				hum:MoveTo(wp.Position)
				local done = false
				local conn = hum.MoveToFinished:Connect(function() done = true end)
				local w0, last, slow = os.clock(), root.Position, 0
				while not done and os.clock() - w0 < 6 do
					task.wait(0.25)
					if (root.Position - last).Magnitude < 0.3 then
						slow += 1
						if slow == 4 then hum.Jump = true end
					else
						slow = 0
					end
					last = root.Position
				end
				conn:Disconnect()
				if not done or slow >= 8 then break end -- blocked: compute a new path
			end
			if near(root) then return true end
		else
			hum:MoveTo(Vector3.new(pos.X, root.Position.Y, pos.Z))
			local before = root.Position
			task.wait(1)
			if (root.Position - before).Magnitude < 1.5 then
				stuck += 1
				hum.Jump = true
				if stuck >= 8 then return false end
			else
				stuck = 0
			end
		end
	end
	return false
end

local function joinQueue(map, liftDiff)
	local spots = liftAreas(map)
	if #spots == 0 and CHRISTMAS_LIFTS[map] then spots = { CHRISTMAS_LIFTS[map] } end
	if #spots == 0 then return false, "no lift for " .. tostring(map) end
	local leader, lastInfo
	local off = Net.on("QueueLeaderChanged", function(info)
		if type(info) ~= "table" then return end
		lastInfo = info
		local mine = type(info.inAreaUserIds) == "table" and table.find(info.inAreaUserIds, LP.UserId) ~= nil
		local solo = info.queueLeader == nil and tonumber(info.playersInArea) == 1 and mine
		if info.queueLeader == LP or solo then
			leader = info
		elseif leader and info.queueId == leader.queueId then
			leader = nil
		end
	end)
	local tries = math.max(4, #spots * 2)
	for attempt = 1, tries do
		if not alive() then break end
		local area = spots[(attempt - 1) % #spots + 1]
		status("walking to lift " .. map)
		walkTo(area, 90)
		local t0 = os.clock()
		while alive() and os.clock() - t0 < 12 and not leader do
			task.wait(0.5)
			local root = rootAndHumanoid()
			if root and (Vector3.new(area.X, root.Position.Y, area.Z) - root.Position).Magnitude > 5 then walkTo(area, 6) end
		end
		if leader then break end
		-- other players in this lift: a shared match is slower (no speed control) and costs more, so step
		-- out, let their lift leave and take the next one alone; ride along only on the last try
		local mine = lastInfo and type(lastInfo.inAreaUserIds) == "table" and table.find(lastInfo.inAreaUserIds, LP.UserId) ~= nil
		local others = mine and ((tonumber(lastInfo.playersInArea) or 0) > 1 or (lastInfo.queueLeader ~= nil and lastInfo.queueLeader ~= LP))
		if others then
			if attempt < tries then
				status("lift " .. map .. " busy: waiting for it to leave")
				local root = rootAndHumanoid()
				if root then walkTo(Vector3.new(area.X - 16, root.Position.Y, area.Z), 10) end
				task.wait(45)
			else
				status("riding another player's lift " .. map)
				walkTo(area, 20)
				task.wait(40)
			end
		else
			log("no queue lead at lift " .. map .. " after 12 s (" .. tostring(lastInfo and lastInfo.playersInArea or "no info") .. ")")
		end
	end
	if not leader then
		off()
		return false, "not queue leader"
	end
	if liftDiff and leader.difficulty ~= nil and leader.difficulty ~= liftDiff then
		Net.fire("SetLiftDifficulty", leader.queueId, liftDiff)
		task.wait(0.8)
	end
	log(string.format("queue %s (%s) %s", tostring(leader.mapId), tostring(leader.difficulty or "-"), tostring(leader.readyMode)))
	status("in lift " .. map)
	-- a solo lift counts down and teleports by itself; press Start (as the button does) when it offers it
	local t0, lastStart = os.clock(), -100
	while alive() and os.clock() - t0 < 90 do
		if not leader then break end
		if leader.readyMode == "Teleport" and os.clock() - lastStart > 8 then
			Net.fire("StartTeleport", leader.queueId)
			lastStart = os.clock()
		end
		task.wait(1)
	end
	off()
	return false, leader and "no teleport" or "left the lift"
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

-- from the match: go back to the lobby instead of Play Again?
local function wantLobby(diff)
	local f = cfg.Farm
	if not f.Enabled or cfg.Enabled == false then return true end
	if not f.Replay then return true end
	if num(farm.sinceLobby) >= math.clamp(num(f.LobbyEvery), 1, 100) then return true end
	-- Auto wants another difficulty (or the map setting changed)
	local tier = tierOf(diff)
	if tier and tier ~= wantedTier(diff) then return true end
	local isXmas = kindOf(diff) == "Christmas"
	if isXmas ~= ((f.Map or "Christmas") == "Christmas") then return true end
	return false
end

------------------------------------------------------------------------ farm: match play
local farmInfo = { map = "-", diff = "-", wave = 0, money = 0, units = 0, onMap = 0 }

local function boxOf(part)
	local cf, size = part.CFrame, part.Size
	return { p = cf.Position, r = cf.RightVector, l = cf.LookVector, u = cf.UpVector, hx = size.X / 2, hy = size.Y / 2, hz = size.Z / 2 }
end
local function inside(b, x, z, margin)
	local dx, dz = x - b.p.X, z - b.p.Z
	local lx = dx * b.r.X + dz * b.r.Z
	local lz = dx * b.l.X + dz * b.l.Z
	return math.abs(lx) <= b.hx + margin and math.abs(lz) <= b.hz + margin
end
local function boxes(folderName)
	local out = {}
	local f = workspace:FindFirstChild(folderName)
	if not f then return out end
	for _, part in ipairs(f:GetDescendants()) do
		if part:IsA("BasePart") then table.insert(out, boxOf(part)) end
	end
	return out
end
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
local function gridKey(x, z) return math.floor(x) * 100000 + math.floor(z) end

-- spots beside each route segment, on Ground, off Path, best first (most route within `radius`)
local function buildCandidates(radius)
	local rs = routes()
	local path, ground = boxes("Path"), boxes("Ground")
	if #rs == 0 or #ground == 0 then return {} end
	local samples = {}
	for _, pts in ipairs(rs) do
		for i = 1, #pts - 1 do
			local a, b = pts[i], pts[i + 1]
			local steps = math.max(1, math.floor((b - a).Magnitude / 5))
			for s = 0, steps do table.insert(samples, a + (b - a) * (s / steps)) end
		end
	end
	local r2 = radius * radius
	local seen, spots, n = {}, {}, 0
	for _, pts in ipairs(rs) do
		for i = 1, #pts - 1 do
			local a, b = pts[i], pts[i + 1]
			local d = b - a
			local len = math.sqrt(d.X * d.X + d.Z * d.Z)
			if len < 1 then continue end
			local dir = Vector3.new(d.X / len, 0, d.Z / len)
			local perp = Vector3.new(-dir.Z, 0, dir.X)
			local s = 2
			while s < len - 1 do
				for _, off in ipairs({ 4.5, -4.5, 7, -7, 9.5, -9.5 }) do
					local p = a + dir * s + perp * off
					local k = gridKey(p.X, p.Z)
					if seen[k] then continue end
					seen[k] = true
					local blocked = false
					for _, bx in ipairs(path) do
						if inside(bx, p.X, p.Z, 1.6) then blocked = true; break end
					end
					if blocked then continue end
					local top
					for _, g in ipairs(ground) do
						if inside(g, p.X, p.Z, -0.5) then
							local t = g.p.Y + math.abs(g.u.Y) * g.hy
							if not top or t > top then top = t end
						end
					end
					if not top then continue end
					local score = 0
					for _, q in ipairs(samples) do
						local dx, dz = q.X - p.X, q.Z - p.Z
						if dx * dx + dz * dz <= r2 then score += 1 end
					end
					table.insert(spots, {
						pos = Vector3.new(math.round(p.X * 10) / 10, math.round(top * 10) / 10, math.round(p.Z * 10) / 10),
						score = score,
						key = k,
					})
					n += 1
					if n % 30 == 0 then task.wait() end
				end
				s += 3
			end
		end
	end
	table.sort(spots, function(x, y) return x.score > y.score end)
	return spots
end

local function valueOf(inst)
	if inst and inst:IsA("ValueBase") then return inst.Value end
	return nil
end

-- game speed: MatchSpeedControl:FireServer("SetSpeed", x) as the party leader. 1.5x needs the game's group
-- ("ClaimSpeed15" once in it), 2x level 25 or a gamepass; the server answers "Locked" with what is missing.
local function setSpeed()
	if cfg.Farm.Speed == "Normal" then return end
	local remote = RS:FindFirstChild("MatchSpeedControl")
	if not (remote and remote:IsA("RemoteEvent")) then return end
	local reply
	local conn = remote.OnClientEvent:Connect(function(kind, a, b) reply = { tostring(kind), tostring(a), tostring(b) } end)
	local function current() return tonumber(valueOf(RS:FindFirstChild("SpeedMultiplier"))) or 1 end
	farm.speedLocked = type(farm.speedLocked) == "table" and farm.speedLocked or {}
	local function closePopup()
		local mf = LP:FindFirstChild("PlayerGui") and LP.PlayerGui:FindFirstChild("MainFrames")
		local pop = mf and mf:FindFirstChild("SpeedUnlockFrame")
		if pop and pop:IsA("GuiObject") then pop.Visible = false end
	end
	for _, s in ipairs(cfg.Farm.Speed == "1.5" and { 1.5 } or { 2, 1.5 }) do
		if not alive() then break end
		if (tonumber(farm.speedLocked[tostring(s)]) or 0) > os.time() then continue end
		reply = nil
		remote:FireServer("SetSpeed", s)
		local t0 = os.clock()
		while os.clock() - t0 < 3 and current() ~= s and not reply do task.wait(0.3) end
		task.wait(0.5)
		if current() == s then
			log("game speed " .. s .. "x")
			break
		end
		if reply and reply[1] == "Locked" and reply[3] == "Speed15" and not farm.claim15 then
			farm.claim15 = true
			saveFarm()
			remote:FireServer("ClaimSpeed15")
			task.wait(2)
			remote:FireServer("SetSpeed", s)
			task.wait(2)
			if current() == s then
				log("game speed " .. s .. "x")
				break
			end
		end
		if reply then
			log("speed " .. s .. "x refused: " .. table.concat(reply, " "))
			if reply[1] == "Locked" then
				farm.speedLocked[tostring(s)] = os.time() + 6 * 3600
				saveFarm()
				task.wait(0.5)
				closePopup()
			end
		end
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
	local conns, offs = {}, {}
	local own, ownCount, placedSpots, badSpots, placedTick = {}, 0, {}, {}, 0
	local finished, won = false, false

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
	table.insert(offs, Net.on("ShowMatchFinishStat", function(_, _, _, outcome)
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

	-- the map is built into Workspace about a minute after the server starts
	status("waiting for the map")
	local t0 = os.clock()
	while alive() and os.clock() - t0 < 150 and not finished do
		local g = workspace:FindFirstChild("Ground")
		if #routes() > 0 and g and #g:GetChildren() > 0 then break end
		task.wait(1)
	end

	local waveV = md:FindFirstChild("CurrentWave")
	local skip = md:FindFirstChild("Skip")
	local canSkipV = skip and skip:FindFirstChild("CanSkip")
	-- toilets on the map now: the models in Workspace.Attackers
	local attackers = workspace:FindFirstChild("Attackers") or workspace:WaitForChild("Attackers", 10)
	local function onMap()
		if attackers then return #attackers:GetChildren() end
		local t, b = tonumber(valueOf(md:FindFirstChild("TotalAttackers"))), tonumber(valueOf(md:FindFirstChild("BeatenAttackers")))
		return (t and b) and math.max(0, t - b) or 0
	end
	local skipMode = cfg.Farm.SkipMode or "Smart"
	local maxAlive = math.clamp(num(cfg.Farm.SkipMaxAlive), 0, 100)

	local map = tostring(valueOf(md:FindFirstChild("MapId")) or "?")
	local diff = tostring(valueOf(md:FindFirstChild("DifficultyId")) or "?")
	farmInfo.map, farmInfo.diff = map, diff
	local harder = string.find(diff, "Medium", 1, true) or string.find(diff, "Hard", 1, true) or string.find(diff, "Nightmare", 1, true)
	-- Medium and up: Vacuum Toilets and Boss 2.0 stun nearby units, so spread them out
	local spacing = harder and 6 or 3.2
	local skipAttackers = harder and 4 or 3

	-- tower health text, e.g. "500/500"
	local hpLabel
	do
		local hv = workspace:FindFirstChild("HealthVisualiser")
		local g = hv and hv:FindFirstChild("TowerHealthGui")
		local th = g and g:FindFirstChild("TotalHealth")
		hpLabel = th and th:FindFirstChild("Health")
	end
	local function towerHealth()
		if not (hpLabel and hpLabel:IsA("TextLabel")) then return nil end
		local text = string.gsub(hpLabel.Text, ",", "")
		local a, b = string.match(text, "([%d%.]+)%s*/%s*([%d%.]+)")
		a, b = tonumber(a), tonumber(b)
		if a and b and b > 0 then return a / b end
		local pct = tonumber(string.match(text, "([%d%.]+)%s*%%"))
		return pct and pct / 100 or nil
	end
	-- a lost match pays nothing: leave it early, never in the last 20 % of waves
	local lastWaveOf = 20
	for n, w in pairs(WAVES) do if string.find(diff, n, 1, true) then lastWaveOf = w end end
	local badSince
	local function hopeless(wave)
		if wave >= lastWaveOf * 0.8 then return false end
		local hp, n = towerHealth(), onMap()
		local bad
		if hp then bad = hp <= 0.15 or (hp <= 0.35 and n >= 10) else bad = n >= 30 end
		if not bad then badSince = nil; return false end
		badSince = badSince or os.clock()
		return os.clock() - badSince >= (hp and 20 or 60)
	end

	task.spawn(setSpeed)

	-- equipped units that can be placed, attackers first (cheapest first): a money unit as the opener holds
	-- nothing and the match is lost by wave 4
	local function equippedNames()
		local d = data()
		local uidTo = {}
		local inv = type(d.InventoryItems) == "table" and d.InventoryItems.Troops
		for id, uids in pairs(type(inv) == "table" and inv or {}) do
			for uid in pairs(type(uids) == "table" and uids or {}) do uidTo[uid] = id end
		end
		local names, seen = {}, {}
		local function add(x)
			local name = (type(x) == "string" and unitInfo(x) and x) or uidTo[x]
			if name and not seen[name] then
				seen[name] = true
				table.insert(names, name)
			end
		end
		for _, src in ipairs({ d.EquippedTroops or {}, d.EquippedTroopIds or {} }) do
			for k, v in pairs(type(src) == "table" and src or {}) do
				if type(k) == "string" then add(k) end
				if type(v) == "string" then add(v) end
			end
		end
		return names
	end
	local function placeable()
		local list = {}
		for _, name in ipairs(equippedNames()) do
			local u = unitInfo(name)
			local lim = LIMITS[name]
			if u and u.cost and (not lim or countOf(name) < lim) then
				table.insert(list, { name = name, cost = u.cost, atk = u.atk, range = u.range })
			end
		end
		table.sort(list, function(a, b)
			if a.atk ~= b.atk then return a.atk end
			return a.cost < b.cost
		end)
		return list
	end
	-- right after a teleport the player's data is not there yet: wait for the team
	local units = placeable()
	do
		local waitStart = os.clock()
		while #units == 0 and alive() and os.clock() - waitStart < 45 do
			task.wait(1)
			units = placeable()
		end
	end
	local radius = (units[1] and units[1].atk) and math.max(6, units[1].range) or 10
	status("finding spots")
	local candidates = buildCandidates(radius)
	do
		local names = {}
		for _, u in ipairs(units) do table.insert(names, u.name .. " $" .. u.cost) end
		log(string.format("match %s %s: %d spots, units %s", map, diff, #candidates, table.concat(names, ", ")))
		if #units == 0 then warnf("no equipped units found: equip units or set Team to Best") end
	end

	local function farFromOwn(pos, minDist)
		local m2 = minDist * minDist
		for _, p in ipairs(placedSpots) do
			local dx, dz = p.X - pos.X, p.Z - pos.Z
			if dx * dx + dz * dz < m2 then return false end
		end
		return true
	end
	local function tryPlace(u)
		for _, spot in ipairs(candidates) do
			if not badSpots[spot.key] and farFromOwn(spot.pos, spacing) then
				local before = placedTick
				Net.fire("TryPlaceTroop", u.name, spot.pos, 1)
				local deadline = os.clock() + 2.5
				while placedTick == before and os.clock() < deadline do task.wait(0.2) end
				badSpots[spot.key] = true -- used or refused: never the same spot twice
				if placedTick > before then
					table.insert(placedSpots, spot.pos)
					return true
				end
				return false
			end
		end
		return false
	end
	-- a refused upgrade raises its price here, so it is not re-sent at the same money
	local learned = {}
	local function upgrades()
		local out = {}
		for model, name in pairs(own) do
			if model.Parent then
				local lv = levelOf(model)
				local cost = upgradeCost(name, lv)
				if cost then
					local key = name .. "#" .. lv
					table.insert(out, { model = model, cost = math.max(cost, learned[key] or 0), key = key })
				end
			end
		end
		return out
	end
	local function upgrade(model)
		local lv0 = levelOf(model)
		Net.fire("UpgradeTroop", model)
		local deadline = os.clock() + 2
		while levelOf(model) <= lv0 and os.clock() < deadline do task.wait(0.2) end
		return levelOf(model) > lv0
	end
	-- three openers first; then the cheapest useful thing: an upgrade, or a unit it has fewer than 3 of
	-- (the opener up to 4); when everything is maxed, more units up to each unit's own limit
	local OPENERS, PER_UNIT, OPENER_CAP = 3, 3, 4
	local failed = {}
	local function nextAction(list)
		if ownCount < OPENERS and list[1] and (failed[list[1].name] or 0) < 3 then
			return { kind = "place", unit = list[1], cost = list[1].cost }
		end
		local best
		local function consider(a) if not best or a.cost < best.cost then best = a end end
		if ownCount < maxSlots() then
			for i, u in ipairs(list) do
				if countOf(u.name) < (i == 1 and OPENER_CAP or PER_UNIT) and (failed[u.name] or 0) < 3 then
					consider({ kind = "place", unit = u, cost = u.cost })
				end
			end
		end
		for _, up in ipairs(upgrades()) do consider({ kind = "upgrade", model = up.model, cost = up.cost, key = up.key }) end
		if not best and ownCount < maxSlots() then
			for _, u in ipairs(list) do
				if countOf(u.name) < (LIMITS[u.name] or 5) and (failed[u.name] or 0) < 6 then
					consider({ kind = "place", unit = u, cost = u.cost })
				end
			end
		end
		return best
	end

	local started = os.clock()
	local lastSkipWave, lastWave = -1, -1
	local lastHp, leakWave = nil, -100
	local abandoned = false
	while alive() and not finished do
		local wave = tonumber(valueOf(waveV)) or 0
		local money = tonumber(moneyV.Value) or 0
		-- missed the vote event (the script started late): vote while voting is open
		if not voted and wave == 0 and kindOf(diff) ~= "Christmas" and valueOf(md:FindFirstChild("Voting")) == true
			and os.clock() - started > 5 then
			vote({ wantedTier(diff) })
		end
		units = placeable()
		local acted = false
		local nxt = nextAction(units)
		if nxt and money >= nxt.cost then
			if nxt.kind == "place" then
				acted = tryPlace(nxt.unit)
				if not acted then failed[nxt.unit.name] = (failed[nxt.unit.name] or 0) + 1 end
			else
				acted = upgrade(nxt.model)
				if not acted then learned[nxt.key] = math.max(nxt.cost, money) + 50 end
			end
		end
		-- Smart: only with enough attackers, no tower damage in the last 3 waves and few toilets alive
		-- Always: every wave as soon as the game allows it
		local smartOk = ownAttackers() >= skipAttackers and wave - leakWave >= 3 and onMap() <= maxAlive
		if skipMode ~= "Off" and wave > 0 and wave ~= lastSkipWave and valueOf(canSkipV) == true
			and (skipMode == "Always" or smartOk) then
			task.wait(0.3 + math.random() * 0.7)
			Net.fire("VoteSkipWave")
			lastSkipWave = wave
		end
		if wave ~= lastWave then
			lastWave = wave
			local hp = towerHealth()
			if hp and lastHp and hp < lastHp - 0.001 and wave > 1 then leakWave = wave end
			lastHp = hp or lastHp
		end
		if hopeless(wave) then
			log(string.format("match lost at wave %d: leaving early", wave))
			won, abandoned = false, true
			break
		end
		farmInfo.wave, farmInfo.money, farmInfo.units, farmInfo.onMap = wave, money, ownCount, onMap()
		status(string.format("%s wave %d  $%d  units %d/%d  toilets %d", diff, wave, money, ownCount, maxSlots(), farmInfo.onMap))
		if os.clock() - started > 3600 then
			log("match over an hour: leaving")
			break
		end
		task.wait(acted and 0.4 or 1.5)
	end
	for _, c in ipairs(conns) do c:Disconnect() end
	for _, o in ipairs(offs) do o() end
	if not alive() then return "stop" end

	local secs = os.clock() - started
	farm.matches = num(farm.matches) + 1
	farm.sinceLobby = num(farm.sinceLobby) + 1
	stats.matches += 1
	if won then stats.won += 1 else stats.lost += 1 end
	autoRecord(diff, won, secs)
	if cfg.Webhook.ResultEnabled then
		webhook(won and "Victory" or "Defeat", {"Player: " .. LP.Name, "Map: " .. tostring(map), "Difficulty: " .. tostring(diff), "Wave: " .. tostring(lastWave), "Matches: " .. tostring(farm.matches)}, won and 0x57F287 or 0xED4245, true)
	end
	log(string.format("match %s: %s %s wave %d in %d min; %s", won and "won" or "lost", map, diff, lastWave,
		math.floor(secs / 60 + 0.5), autoDescribe(kindOf(diff))))
	task.wait(4)
	-- other players here: Play Again would keep the shared party, so queue alone from the lobby
	local shared = #Players:GetPlayers() > 1
	if shared or abandoned or wantLobby(diff) then
		goLobby(shared and "shared match" or (abandoned and "lost match" or nil))
		return "lobby"
	end
	status("play again")
	armRerun()
	Net.fire("PlayMatchAgain")
	-- Play Again either teleports to a new match server (this script ends there) or restarts this one
	local t1 = os.clock()
	while alive() and os.clock() - t1 < 90 do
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

------------------------------------------------------------------------ menu (Maclib)
local RARITIES ={ "Basic", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Godly", "Ultimate", "Celestial", "Exclusive" }
local CURRENCY_NAME = {
	Present_Christmas2026 = "Presents", Gems = "Gems", SummerTokens = "Summer Tokens", RaidTickets = "Raid Tickets",
	RankedCoins = "Ranked Coins", OG_Coins_OGEvent_2025 = "OG Coins",
}
-- "Krampus Crate (500 Presents)" <-> "KrampusCrate"
local crateLabels, labelToCrate, crateToLabel = {}, {}, {}
for _, id in ipairs(CRATE_ORDER) do
	local info = CRATES[id]
	local pretty = string.gsub(id, "(%l)(%u)", "%1 %2"):gsub("(%u)(%u%l)", "%1 %2"):gsub("(%a)(%d)", "%1 %2")
	local label = pretty .. " (" .. info[2] .. " " .. (CURRENCY_NAME[info[1]] or info[1]) .. ")"
	table.insert(crateLabels, label)
	labelToCrate[label], crateToLabel[id] = id, label
end

-- switches { A = true, B = false } <-> the names a multi dropdown shows
local function picked(switches, names, toLabel)
	local out = {}
	for _, n in ipairs(names) do
		if type(switches) == "table" and switches[n] == true then table.insert(out, toLabel and toLabel[n] or n) end
	end
	return out
end
local function fromDropdown(value, names, fromLabel)
	local out = {}
	for _, n in ipairs(names) do out[n] = false end
	for k, v in pairs(type(value) == "table" and value or {}) do
		local name = type(k) == "number" and v or k
		local on = type(k) == "number" or v == true
		local id = fromLabel and fromLabel[name] or name
		if on and out[id] ~= nil then out[id] = true end
	end
	return out
end
local function splitNames(text)
	local out = {}
	for n in string.gmatch(tostring(text or ""), "[^,%s]+") do table.insert(out, n) end
	return out
end

-- HubUI: sidebar, cards, purple accents and mobile scaling.
local function createModernWindow()
    local TS = game:GetService("TweenService")
    local UIS = game:GetService("UserInputService")
    local C = {
        Window=Color3.fromRGB(15,17,26), Side=Color3.fromRGB(12,14,21),
        Card=Color3.fromRGB(24,27,38), Field=Color3.fromRGB(19,22,32),
        Stroke=Color3.fromRGB(60,66,88), Text=Color3.fromRGB(236,238,245),
        Muted=Color3.fromRGB(139,146,166), Accent=Color3.fromRGB(168,85,247),
        Off=Color3.fromRGB(58,63,80), Hover=Color3.fromRGB(38,42,58)
    }
    local fast=TweenInfo.new(.2,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
    local function make(class,props,parent)
        local o=Instance.new(class)
        for k,v in pairs(props or {}) do o[k]=v end
        o.Parent=parent
        return o
    end
    local function corner(o,r) make("UICorner",{CornerRadius=UDim.new(0,r)},o) end
    local function stroke(o)
        make("UIStroke",{Color=C.Stroke,Thickness=1,Transparency=.4},o)
    end
    local function label(p,t,size,color,props)
        local a={BackgroundTransparency=1,Text=t or "",TextSize=size or 13,
            Font=Enum.Font.Gotham,TextColor3=color or C.Text,TextXAlignment=Enum.TextXAlignment.Left,
            TextTruncate=Enum.TextTruncate.AtEnd,Size=UDim2.new(1,0,0,20)}
        for k,v in pairs(props or {}) do a[k]=v end
        return make("TextLabel",a,p)
    end
    local function tween(o,props) TS:Create(o,fast,props):Play() end
    local function button(p,t,props)
        local a={Text=t or "",BackgroundColor3=C.Field,BorderSizePixel=0,
            TextColor3=C.Text,Font=Enum.Font.GothamMedium,TextSize=13,AutoButtonColor=false}
        for k,v in pairs(props or {}) do a[k]=v end
        local b=make("TextButton",a,p); corner(b,9); return b
    end
    local W={}; local tabs,sections,conns,unloaded={},{},{},{}
    local function connect(sig,fn)
        local c=sig:Connect(fn); table.insert(conns,c); return c
    end
    local gui=make("ScreenGui",{Name="RamzHubPurple",ResetOnSpawn=false,DisplayOrder=1000,
        ZIndexBehavior=Enum.ZIndexBehavior.Sibling},LP:WaitForChild("PlayerGui"))
    local window=make("Frame",{Name="Window",AnchorPoint=Vector2.new(.5,.5),
        Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(760,480),
        BackgroundColor3=C.Window,BorderSizePixel=0,ClipsDescendants=true},gui)
    corner(window,14); stroke(window)
    local scale=make("UIScale",{Scale=1},window)
    local side=make("Frame",{Name="Sidebar",Size=UDim2.new(0,180,1,0),
        BackgroundColor3=C.Side,BorderSizePixel=0},window)
    make("Frame",{Size=UDim2.new(0,1,1,0),Position=UDim2.new(1,-1,0,0),
        BackgroundColor3=C.Stroke,BorderSizePixel=0},side)
    local avatar=make("Frame",{Size=UDim2.fromOffset(38,38),Position=UDim2.fromOffset(12,14),
        BackgroundColor3=C.Accent,BorderSizePixel=0},side)
    corner(avatar,19)
    label(avatar,"R",16,C.Text,{Size=UDim2.fromScale(1,1),TextXAlignment=Enum.TextXAlignment.Center,
        Font=Enum.Font.GothamBold})
    label(side,"RamzHub",15,C.Text,{Position=UDim2.fromOffset(58,14),Size=UDim2.new(1,-66,0,18),Font=Enum.Font.GothamBold})
    label(side,"TTD Auto",11,C.Muted,{Position=UDim2.fromOffset(58,33),Size=UDim2.new(1,-66,0,14)})
    local nav=make("ScrollingFrame",{Name="Tabs",Position=UDim2.fromOffset(8,68),
        Size=UDim2.new(1,-16,1,-104),BackgroundTransparency=1,BorderSizePixel=0,
        ScrollBarThickness=2,ScrollBarImageColor3=C.Muted,CanvasSize=UDim2.new(),
        AutomaticCanvasSize=Enum.AutomaticSize.Y},side)
    make("UIListLayout",{Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder},nav)
    label(side,"RightCtrl: buka / tutup",10,C.Muted,{Position=UDim2.new(0,12,1,-28),Size=UDim2.new(1,-24,0,16)})
    local main=make("Frame",{Name="Main",Position=UDim2.fromOffset(180,0),
        Size=UDim2.new(1,-180,1,0),BackgroundTransparency=1},window)
    local header=make("Frame",{Name="Header",Size=UDim2.new(1,0,0,56),BackgroundTransparency=1},main)
    local title=label(header,"Home",15,C.Text,{Position=UDim2.fromOffset(20,8),
        Size=UDim2.new(1,-270,0,20),Font=Enum.Font.GothamBold})
    local sub=label(header,"",11,C.Muted,{Position=UDim2.fromOffset(20,29),Size=UDim2.new(1,-270,0,16)})
    local search=make("TextBox",{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-88,.5,0),
        Size=UDim2.fromOffset(160,32),BackgroundColor3=C.Field,BorderSizePixel=0,
        Text="",PlaceholderText="Cari fitur...",PlaceholderColor3=C.Muted,TextColor3=C.Text,
        TextSize=13,Font=Enum.Font.Gotham,TextXAlignment=Enum.TextXAlignment.Left,ClearTextOnFocus=false},header)
    corner(search,9); stroke(search); make("UIPadding",{PaddingLeft=UDim.new(0,10)},search)
    local function hb(t,x)
        return button(header,t,{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,x,.5,0),Size=UDim2.fromOffset(32,32)})
    end
    local min,close=hb("-",-48),hb("X",-8)
    local pages=make("Frame",{Name="Pages",Position=UDim2.fromOffset(0,60),
        Size=UDim2.new(1,0,1,-60),BackgroundTransparency=1,ClipsDescendants=true},main)
    local open=button(gui,"RamzHub",{Position=UDim2.fromOffset(12,12),Size=UDim2.fromOffset(94,36),
        BackgroundColor3=C.Side,Visible=false})
    stroke(open)
    local minimized=false
    local function visible(v) window.Visible=v; open.Visible=not v end
    connect(close.Activated,function() visible(false) end)
    connect(open.Activated,function() visible(true) end)
    connect(min.Activated,function()
        minimized=not minimized
        side.Visible=not minimized; main.Visible=not minimized
        if minimized then
            window.Size=UDim2.fromOffset(250,56)
            local b=button(window,"+",{Name="Restore",Position=UDim2.fromOffset(205,10),Size=UDim2.fromOffset(32,32)})
            connect(b.Activated,function()
                b:Destroy(); minimized=false; window.Size=UDim2.fromOffset(760,480); side.Visible=true; main.Visible=true
            end)
        else window.Size=UDim2.fromOffset(760,480) end
    end)
    local function fit()
        local cam=workspace.CurrentCamera
        if cam then local v=cam.ViewportSize; scale.Scale=math.min(1,math.max(.1,(v.X-16)/760),math.max(.1,(v.Y-16)/480)) end
    end
    if workspace.CurrentCamera then connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"),fit) end
    fit()
    connect(UIS.InputBegan,function(i,processed)
        if not processed and i.KeyCode==Enum.KeyCode.RightControl then visible(not window.Visible) end
    end)
    local dragging,start,origin
    connect(header.InputBegan,function(i)
        if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then
            dragging=i; start=i.Position; origin=window.Position
        end
    end)
    connect(UIS.InputChanged,function(i)
        if dragging and (i==dragging or i.UserInputType==Enum.UserInputType.MouseMovement) then
            local d=i.Position-start
            window.Position=UDim2.new(origin.X.Scale,origin.X.Offset+d.X,origin.Y.Scale,origin.Y.Offset+d.Y)
        end
    end)
    connect(UIS.InputEnded,function(i) if i==dragging then dragging=nil end end)
    function W:SetState(v) visible(v) end
    function W:GetState() return window.Visible end
    local notice=0
    function W:Notify(o)
        notice=notice+1; local n=notice; local old=title.Text
        title.Text=tostring(o.Description or "RamzHub")
        task.delay(3,function() if title.Parent and n==notice then title.Text=old end end)
    end
    function W.onUnloaded(fn) table.insert(unloaded,fn) end
    function W:Unload()
        if not gui.Parent then return end
        for _,fn in ipairs(unloaded) do pcall(fn) end
        for _,c in ipairs(conns) do c:Disconnect() end
        gui:Destroy()
    end
    local function filter()
        local q=string.lower(search.Text)
        for _,s in ipairs(sections) do
            local any=false
            for _,r in ipairs(s.rows) do
                local match=q=="" or string.find(string.lower(r.name),q,1,true)~=nil
                r.frame.Visible=match; if match then any=true end
            end
            s.frame.Visible=q=="" or any
        end
    end
    connect(search:GetPropertyChangedSignal("Text"),filter)
    local group={}
    function W:TabGroup() return group end
    function group:Tab(o)
        local t={}; local name=o.Name or "Tab"
        local b=button(nav,"",{Size=UDim2.new(1,0,0,38),BackgroundColor3=C.Accent,BackgroundTransparency=1,LayoutOrder=#tabs+1})
        local dot=make("Frame",{AnchorPoint=Vector2.new(0,.5),Position=UDim2.new(0,14,.5,0),
            Size=UDim2.fromOffset(6,6),BackgroundColor3=C.Accent,BackgroundTransparency=.6,BorderSizePixel=0},b); corner(dot,3)
        local nl=label(b,name,13,C.Muted,{Position=UDim2.fromOffset(30,0),Size=UDim2.new(1,-38,1,0)})
        local page=make("ScrollingFrame",{Size=UDim2.new(1,-32,1,-8),Position=UDim2.fromOffset(16,4),
            BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollBarImageColor3=C.Muted,
            AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new(),Visible=false},pages)
        make("UIListLayout",{Padding=UDim.new(0,12),SortOrder=Enum.SortOrder.LayoutOrder},page)
        make("UIPadding",{PaddingBottom=UDim.new(0,12),PaddingRight=UDim.new(0,6)},page)
        t.page=page; t.btn=b; t.nameLabel=nl; t.dot=dot
        function t:Select()
            for _,x in ipairs(tabs) do
                local on=x==t; x.page.Visible=on
                tween(x.btn,{BackgroundTransparency=on and .82 or 1})
                tween(x.nameLabel,{TextColor3=on and C.Text or C.Muted})
                tween(x.dot,{BackgroundTransparency=on and 0 or .6})
            end
            title.Text=name; sub.Text=o.Subtitle or "Pengaturan fitur"
            search.Text=""
        end
        connect(b.Activated,function() t:Select() end)
        table.insert(tabs,t)
        function t:Section()
            local card=make("Frame",{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,
                BackgroundColor3=C.Card,BorderSizePixel=0,LayoutOrder=#sections+1},page)
            corner(card,12); stroke(card)
            make("UIListLayout",{SortOrder=Enum.SortOrder.LayoutOrder},card)
            local head=button(card,"",{Size=UDim2.new(1,0,0,48),BackgroundTransparency=1,LayoutOrder=1})
            local h=label(head,"Bagian",14,C.Text,{Position=UDim2.fromOffset(16,0),Size=UDim2.new(1,-50,1,0),Font=Enum.Font.GothamBold})
            local arrow=label(head,"v",14,C.Muted,{Position=UDim2.new(1,-32,0,14),Size=UDim2.fromOffset(20,20)})
            local body=make("Frame",{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,LayoutOrder=2},card)
            make("UIListLayout",{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder},body)
            make("UIPadding",{PaddingLeft=UDim.new(0,12),PaddingRight=UDim.new(0,12),PaddingBottom=UDim.new(0,12)},body)
            connect(head.Activated,function() body.Visible=not body.Visible; arrow.Rotation=body.Visible and 0 or -90 end)
            local S={rows={},frame=card}; table.insert(sections,S)
            local function row(n,height)
                local r=make("Frame",{Size=UDim2.new(1,0,0,height or 50),BackgroundColor3=C.Field,BorderSizePixel=0,LayoutOrder=#S.rows+1},body)
                corner(r,10); table.insert(S.rows,{name=n or "",frame=r}); return r
            end
            function S:Header(o) h.Text=o.Text or "Bagian" end
            function S:SubLabel(o)
                local r=row(o.Text,0); r.AutomaticSize=Enum.AutomaticSize.Y
                local l=label(r,o.Text,11,C.Muted,{Position=UDim2.fromOffset(10,6),Size=UDim2.new(1,-20,0,0),AutomaticSize=Enum.AutomaticSize.Y,TextWrapped=true,TextTruncate=Enum.TextTruncate.None})
                make("UIPadding",{PaddingBottom=UDim.new(0,8)},r)
            end
            function S:Button(o)
                local r=row(o.Name,42); local b=button(r,o.Name,{Size=UDim2.fromScale(1,1),BackgroundColor3=C.Hover})
                connect(b.Activated,o.Callback)
            end
            function S:Toggle(o)
                local r=row(o.Name); label(r,o.Name,13,C.Text,{Position=UDim2.fromOffset(12,0),Size=UDim2.new(1,-76,1,0)})
                local b=button(r,"",{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-12,.5,0),Size=UDim2.fromOffset(40,22)})
                corner(b,11)
                local knob=make("Frame",{Size=UDim2.fromOffset(16,16),BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0},b); corner(knob,8)
                local val=o.Default==true
                local function draw(anim)
                    local color=val and C.Accent or C.Off; local pos=UDim2.fromOffset(val and 21 or 3,3)
                    if anim then tween(b,{BackgroundColor3=color}); tween(knob,{Position=pos})
                    else b.BackgroundColor3=color; knob.Position=pos end
                end
                draw(false); connect(b.Activated,function() val=not val; draw(true); if o.Callback then o.Callback(val) end end)
            end
            function S:Input(o)
                local r=row(o.Name,70)
                label(r,o.Name,13,C.Text,{Position=UDim2.fromOffset(12,4),Size=UDim2.new(1,-24,0,20)})
                local b=make("TextBox",{Position=UDim2.fromOffset(10,28),Size=UDim2.new(1,-20,0,32),BackgroundColor3=C.Card,
                    Text="",PlaceholderText=o.Placeholder or "",PlaceholderColor3=C.Muted,TextColor3=C.Text,
                    Font=Enum.Font.Gotham,TextSize=13,ClearTextOnFocus=false,BorderSizePixel=0},r); corner(b,8); stroke(b)
                connect(b.FocusLost,function() if o.Callback then o.Callback(b.Text) end end)
                return {UpdateText=function(_,v) b.Text=tostring(v) end}
            end
            function S:Paragraph(o)
                local r=row(o.Header,0); r.AutomaticSize=Enum.AutomaticSize.Y
                local l=label(r,(o.Header or "").."\n"..(o.Body or ""),13,C.Text,{Position=UDim2.fromOffset(12,8),
                    Size=UDim2.new(1,-24,0,0),AutomaticSize=Enum.AutomaticSize.Y,TextWrapped=true,TextTruncate=Enum.TextTruncate.None})
                make("UIPadding",{PaddingBottom=UDim.new(0,8)},r)
                return {UpdateBody=function(_,v) l.Text=(o.Header or "").."\n"..tostring(v) end}
            end
            function S:Dropdown(o)
                local r=row(o.Name,0); r.AutomaticSize=Enum.AutomaticSize.Y
                make("UIListLayout",{Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder},r)
                make("UIPadding",{PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8),PaddingBottom=UDim.new(0,8)},r)
                local b=button(r,o.Name.."  v",{Size=UDim2.new(1,0,0,36),LayoutOrder=1,BackgroundColor3=C.Card})
                local list=make("Frame",{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,Visible=false,LayoutOrder=2},r)
                make("UIListLayout",{Padding=UDim.new(0,4)},list)
                local selected={}
                if type(o.Default)=="table" then for _,v in ipairs(o.Default) do selected[v]=true end
                elseif type(o.Default)=="number" and o.Options[o.Default] then selected[o.Options[o.Default]]=true end
                local buttons={}
                local function redraw()
                    for n,x in pairs(buttons) do x.Text=(selected[n] and "✓  " or "○  ")..n; x.BackgroundColor3=selected[n] and C.Accent or C.Hover end
                end
                for _,n in ipairs(o.Options or {}) do
                    local x=button(list,n,{Size=UDim2.new(1,0,0,34),TextWrapped=true}); buttons[n]=x
                    connect(x.Activated,function()
                        if o.Multi then
                            selected[n]=not selected[n]; local out={}
                            for _,v in ipairs(o.Options) do if selected[v] then table.insert(out,v) end end
                            if o.Callback then o.Callback(out) end
                        else
                            selected={[n]=true}; list.Visible=false; b.Text=o.Name..": "..n.." v"
                            if o.Callback then o.Callback(n) end
                        end
                        redraw()
                    end)
                end
                if not o.Multi and type(o.Default)=="number" and o.Options[o.Default] then b.Text=o.Name..": "..o.Options[o.Default].." v" end
                redraw(); connect(b.Activated,function() list.Visible=not list.Visible end)
            end
            return S
        end
        return t
    end
    return W
end

local Window
local function buildMenu()
	-- Calling the game's own code (player data, unit info) leaves this thread unable to touch the menu's
	-- frames until it next yields ("lacking capability Plugin" on some executors, e.g. Real). So the menu
	-- is built right after a yield, and every later menu update runs on its own thread (see onLog below).
	task.wait()
	-- Native responsive UI; no external UI library required.
	Window = createModernWindow()
	local function notify(text) Window:Notify({Description = text}) end

	local group = Window:TabGroup()
	local tabs = {
		Home = group:Tab({ Name = "Home", Image = "rbxassetid://10734950309" }),
		Farm = group:Tab({ Name = "Farm", Image = "rbxassetid://10734950309" }),
		Crates = group:Tab({ Name = "Crates", Image = "rbxassetid://10734950309" }),
		Units = group:Tab({ Name = "Units", Image = "rbxassetid://10734950309" }),
		Webhook = group:Tab({ Name = "Webhook", Image = "rbxassetid://10734950309" }),
		Claims = group:Tab({ Name = "Claims", Image = "rbxassetid://10734950309" }),
		Gift = group:Tab({ Name = "Gift", Image = "rbxassetid://10734950309" }),
	}

	-- helpers: every element writes into cfg and marks the settings for saving
	local function toggle(section, name, tbl, key)
		section:Toggle({
			Name = name,
			Default = tbl[key] == true,
			Callback = function(v)
				tbl[key] = v == true
				markDirty()
			end,
		})
	end
	local function multi(section, name, tbl, key, names, toLabel, fromLabel)
		local options = toLabel and crateLabels or names
		section:Dropdown({
			Name = name,
			Search = #options > 8,
			Multi = true,
			Required = false,
			Options = options,
			Default = picked(tbl[key], names, toLabel),
			Callback = function(value)
				tbl[key] = fromDropdown(value, names, fromLabel)
				markDirty()
			end,
		})
	end
	local function textInput(section, name, placeholder, tbl, key, isList)
		local input = section:Input({
			Name = name,
			Placeholder = placeholder,
			AcceptedCharacters = "All",
			Callback = function(text)
				if isList then tbl[key] = splitNames(text) else tbl[key] = tostring(text or "") end
				markDirty()
			end,
		})
		local current = isList and table.concat(type(tbl[key]) == "table" and tbl[key] or {}, ", ") or tostring(tbl[key] or "")
		if current ~= "" then pcall(function() input:UpdateText(current) end) end
	end
	local function numberInput(section, name, tbl, key)
		local input = section:Input({
			Name = name,
			Placeholder = "0",
			AcceptedCharacters = "Numeric",
			Callback = function(text)
				tbl[key] = tonumber(text) or 0
				markDirty()
			end,
		})
		pcall(function() input:UpdateText(tostring(tbl[key] or 0)) end)
	end
	-- a number box with limits (Maclib's Slider errors on some executors: "lacking capability Plugin")
	local function slider(section, name, tbl, key, minV, maxV)
		tbl[key] = math.clamp(math.floor(tonumber(tbl[key]) or minV), minV, maxV)
		local input
		input = section:Input({
			Name = name .. " (" .. minV .. " to " .. maxV .. ")",
			Placeholder = tostring(minV),
			AcceptedCharacters = "Numeric",
			Callback = function(text)
				local v = math.clamp(math.floor(tonumber(text) or tbl[key]), minV, maxV)
				tbl[key] = v
				markDirty()
				if tostring(v) ~= tostring(text) then pcall(function() input:UpdateText(tostring(v)) end) end
			end,
		})
		pcall(function() input:UpdateText(tostring(tbl[key])) end)
	end

	-- one choice from { {value, label}, ... }
	local function choice(section, name, tbl, key, options)
		local labels, idx = {}, 1
		for i, o in ipairs(options) do
			labels[i] = o[2]
			if o[1] == tbl[key] then idx = i end
		end
		section:Dropdown({
			Name = name,
			Multi = false,
			Required = true,
			Options = labels,
			Default = idx,
			Callback = function(value)
				for _, o in ipairs(options) do
					if o[2] == value then tbl[key] = o[1] end
				end
				markDirty()
			end,
		})
	end
	local function help(section, text) section:SubLabel({ Text = text }) end

	-- Home
	local home = tabs.Home:Section({ Side = "Left" })
	home:Header({ Text = "TTD Auto" })
	toggle(home, "Script running", cfg, "Enabled")
	slider(home, "Seconds between rounds", cfg, "RoundDelay", 10, 120)
	home:SubLabel({ Text = "Settings save by themselves for " .. LP.Name .. ". × / RH hides or opens the menu. RightCtrl also works." })
	local statsBox = home:Paragraph({ Header = "This session", Body = "" })
	local homeR = tabs.Home:Section({ Side = "Right" })
	local activity = homeR:Paragraph({ Header = "Activity", Body = "Starting..." })
	homeR:Button({ Name = "Stop script", Callback = function() Window:Unload() end })
	homeR:Button({
		Name = "Run a round now",
		Callback = function()
			LP:SetAttribute("TTDAutoNow", os.clock())
			notify("Running a round")
		end,
	})
	local function showLog()
		activity:UpdateBody(#recent > 0 and table.concat(recent, "\n") or "Nothing yet")
		statsBox:UpdateBody(string.format("Now: %s\nMatches %d (won %d, lost %d)\nBought %d crates\nOpened %d crates\nSold %d units\nMailed %d units\nClaimed %d rewards",
			farmStatus, stats.matches, stats.won, stats.lost,
			stats.bought, stats.opened, stats.sold, stats.mailed, stats.claimed))
	end
	-- log() runs on threads that call game code, so they only mark the box; this thread redraws it
	local logDirty = true
	onLog = function() logDirty = true end
	task.spawn(function()
		while alive() do
			if logDirty then
				logDirty = false
				pcall(showLog)
			end
			task.wait(0.5)
		end
	end)

	-- Farm
	local f = cfg.Farm
	local play = tabs.Farm:Section({ Side = "Left" })
	play:Header({ Text = "Play matches" })
	toggle(play, "Farm (play matches)", f, "Enabled")
	choice(play, "Map", f, "Map", {
		{ "Christmas", "Christmas (Gift Factory)" }, { "ToiletCity", "ToiletCity" }, { "Desert", "Desert" },
		{ "CameramanHQ", "CameramanHQ" }, { "ToiletHQ", "ToiletHQ" }, { "PalmParadise", "PalmParadise" },
		{ "ToiletLab", "ToiletLab" }, { "ToiletFortress", "ToiletFortress" },
	})
	choice(play, "Christmas difficulty", f, "ChristmasDifficulty", {
		{ "Auto", "Auto (most Presents an hour it can win)" }, { "Easy", "Easy" }, { "Medium", "Medium" },
		{ "Hard", "Hard" }, { "Nightmare", "Nightmare" },
	})
	help(play, "Presents per win: Easy 100, Medium 200, Hard 350, Nightmare 600; a loss pays nothing. Auto plays the mode with the most Presents an hour from its own match times and win rate. A mode opens after 3 wins in a row below it; a lost one after 3, 6, 12, 24.")
	choice(play, "Difficulty (other maps)", f, "Mode", {
		{ "Auto", "Auto (best pay an hour it can win)" }, { "Easy", "Easy" }, { "Medium", "Medium" },
		{ "Hard", "Hard" }, { "Nightmare", "Nightmare" },
	})
	help(play, "Medium has 30 waves and pays 200 Coins (Easy 50); its Vacuum Toilets and Boss 2.0 stun nearby units, so units are spread out there.")
	toggle(play, "Replay", f, "Replay")
	help(play, "Play again after a match instead of going back to the lobby each time.")
	slider(play, "Lobby every (matches)", f, "LobbyEvery", 1, 100)
	help(play, "With Replay on, go back to the lobby after this many matches to claim, buy, open and mail.")
	toggle(play, "Lobby private server", f, "PrivateLobby")
	help(play, "The script can't open a link: join your private server yourself and run the script there. It remembers that server and comes back to it after matches (a public lobby if the game refuses).")

	local fight = tabs.Farm:Section({ Side = "Right" })
	fight:Header({ Text = "In the match" })
	choice(fight, "Skip waves", f, "SkipMode", {
		{ "Smart", "Smart (safe skip)" }, { "Always", "Always (skip every wave at once)" }, { "Off", "Off" },
	})
	help(fight, "Smart skips only with 3+ attacking units, no recent tower damage and at most the number below alive: fewer losses. Always skips every wave as soon as the game allows.")
	slider(fight, "Smart skip: most toilets on the map", f, "SkipMaxAlive", 0, 100)
	choice(fight, "Game speed", f, "Speed", { { "Fastest", "Fastest unlocked (2x, else 1.5x)" }, { "1.5", "1.5x" }, { "Normal", "Normal" } })
	help(fight, "2x unlocks at level 25; 1.5x needs the game's group. A faster match is more wins an hour.")
	toggle(fight, "Claim rewards", f, "Claim")
	help(fight, "Daily, playtime, level rewards and the free code (quests: Claims tab).")
	toggle(fight, "Use boosts", f, "UseBoosts")
	local rerunText = (rerunHow == "file" and "Runs again after teleports from workspace/" .. SCRIPT_FILE .. ".")
		or (rerunHow == "url" and "Runs again after teleports from ScriptUrl.")
		or "Put this script in workspace/" .. SCRIPT_FILE .. " (or your autoexec folder) so it runs again after a teleport."
	help(fight, rerunText)

	-- Crates
	local b, o = cfg.AutoBuyCrates, cfg.AutoOpenCrates
	local buy = tabs.Crates:Section({ Side = "Left" })
	buy:Header({ Text = "Auto buy crates" })
	toggle(buy, "Auto buy", b, "Enabled")
	multi(buy, "Crates to buy", b, "Crates", CRATE_ORDER, crateToLabel, labelToCrate)
	slider(buy, "Buy per crate each round", b, "MaxPerRound", 1, 500)
	numberInput(buy, "Keep Gems", b, "KeepGems")
	numberInput(buy, "Keep Presents", b, "KeepPresents")
	local open = tabs.Crates:Section({ Side = "Right" })
	open:Header({ Text = "Auto open crates" })
	toggle(open, "Auto open", o, "Enabled")
	toggle(open, "Open every crate", o, "OpenAll")
	multi(open, "Crates to open", o, "Crates", CRATE_ORDER, crateToLabel, labelToCrate)
	open:SubLabel({ Text = "Locked crates are never opened." })

	-- Units
	local s, m = cfg.AutoSell, cfg.AutoMail
	local sell = tabs.Units:Section({ Side = "Left" })
	sell:Header({ Text = "Auto sell" })
	toggle(sell, "Auto sell", s, "Enabled")
	multi(sell, "Rarities to sell", s, "Rarities", RARITIES)
	toggle(sell, "Keep shiny units", s, "KeepShiny")
	textInput(sell, "Never sell (unit names)", "TitanCameraman, ...", s, "KeepUnits", true)
	sell:SubLabel({ Text = "Sell batches have a 5-second minimum delay. Equipped, locked and mail-selected units are protected." })
	local mail = tabs.Units:Section({ Side = "Right" })
	mail:Header({ Text = "Auto mail" })
	toggle(mail, "Auto mail", m, "Enabled")
	textInput(mail, "Send to (username)", "Main account", m, "SendTo", false)
	multi(mail, "Rarities to send", m, "Rarities", RARITIES)
	toggle(mail, "Also send shiny units", m, "Shiny")
	textInput(mail, "Always send (unit names)", "TitanKrampus, ...", m, "Units", true)
	textInput(mail, "Message", "optional", m, "Message", false)

	-- Webhook
	local w = cfg.Webhook
	local hook = tabs.Webhook:Section({ Side = "Left" })
	hook:Header({ Text = "Discord webhook" })
	textInput(hook, "Match result webhook", "https://discord.com/api/webhooks/...", w, "ResultUrl", false)
	toggle(hook, "Send match results", w, "ResultEnabled")
	textInput(hook, "Webhook link", "https://discord.com/api/webhooks/...", w, "Url", false)
	textInput(hook, "Ping", "<@your id> (optional)", w, "Ping", false)
	toggle(hook, "Message when units are mailed", w, "OnSend")
	toggle(hook, "Message when a rare unit drops", w, "OnGet")
	multi(hook, "Rarities that count as rare", w, "GetRarities", RARITIES)
	hook:Button({
		Name = "Send a test message",
		Callback = function()
			if not string.find(tostring(w.Url or ""), "^https://") then
				notify("Paste a webhook link first")
				return
			end
			webhook("Test", { "TTD Auto webhook works for **" .. LP.Name .. "**." }, 0x5865F2)
			notify("Test message sent")
		end,
	})

	-- Claims
	local c = cfg.AutoClaim
	local claims = tabs.Claims:Section({ Side = "Left" })
	claims:Header({ Text = "Auto claim" })
	toggle(claims, "Christmas pass tiers", c, "ChristmasPassTiers")
	toggle(claims, "Christmas pass quests", c, "ChristmasPassQuests")
	toggle(claims, "Daily / weekly quests", c, "DailyWeeklyQuests")
	toggle(claims, "Complete-all quest reward", c, "AllQuestsBonus")
	toggle(claims, "Christmas tree quests", c, "ChristmasTreeQuests")
	toggle(claims, "Advent calendar", c, "AdventCalendar")

	-- Gift
	local gift = tabs.Gift:Section({ Side = "Left" })
	gift:Header({ Text = "Christmas shop" })
	textInput(gift, "Recipient username", "Roblox username", cfg.AutoGift, "SendTo", false)
	choice(gift, "Gift", cfg.AutoGift, "Crate", {
		{ "KrampusCrate", "Peti Krampus (500 Presents)" },
		{ "SnowCrate", "Peti Salju (100 Presents)" },
	})
	choice(gift, "Gift size", cfg.AutoGift, "BatchSize", {
		{ 1, "1 crate" }, { 3, "3 crates" }, { 10, "10 crates" },
	})
	toggle(gift, "Auto send gift", cfg.AutoGift, "Enabled")
	local giftHelp = tabs.Gift:Section({ Side = "Right" })
	giftHelp:Header({ Text = "How to send" })
	help(giftHelp, "Turn on Script running in Home, then hide the hub so the shop buttons are clear.")
	help(giftHelp, "Repeats full batches until Presents run low. While enabled, checks again each lobby round.")
	help(giftHelp, "Switch Auto send gift off to stop. See Activity in Home for receipts.")

	Window.onUnloaded(function()
		cleanMobileUI()
		-- closing the menu stops the script
		if alive() then LP:SetAttribute("TTDAutoRun", nil) end
	end)
	tabs.Home:Select()
	if not canSave then notify("This executor can't save files: settings reset when you leave") end
end

------------------------------------------------------------------------ main loop
waitFor(function() return isMatch() or isLobby() end, 20)
-- and for the player's data (it arrives a few seconds after a teleport)
waitFor(function() local d = data(); return type(d.InventoryItems) == "table" and (d.EquippedTroops ~= nil or d.EquippedTroopIds ~= nil) end, 30)
log("running as " .. LP.Name .. " in place " .. tostring(game.PlaceId) .. (isMatch() and " (match)" or (isLobby() and " (lobby)" or " (not lobby or match)")))
armRerun()
do
	-- a menu that breaks part way must not stop the farm: it runs on the saved settings then
	local okMenu, errMenu = xpcall(buildMenu, debug.traceback)
	if not okMenu then warnf("menu error (running anyway): " .. tostring(errMenu)) end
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

-- Sell checks run every five seconds in the lobby, independently of the round delay.
task.spawn(function()
	while alive() do
		if cfg.Enabled ~= false and isLobby() then
			local ok, err = pcall(autoSell)
			if not ok then warnf("sell failed: " .. tostring(err)) end
		end
		task.wait(5)
	end
end)

-- a quick inventory watcher between rounds, so "got" messages are fast
task.spawn(function()
	while alive() do
		pcall(watchNewUnits)
		task.wait(5)
	end
end)

local JOBS = {
	{ "claims", claimAll },
	{ "farm claims", farmClaims },
	{ "boosts", farmBoosts },
	{ "gift", autoGift },
	{ "buy crates", buyCrates },
	{ "open crates", openCrates },
	-- the team before mail: units picked for mail are taken off the team, so they go out now
	{ "mail", autoMail },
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
		if alive() and cfg.Farm.Enabled and cfg.Enabled ~= false then
			local map, liftDiff, tier = farmTarget()
			log("lobby jobs done: queue " .. tostring(map) .. (liftDiff and (" " .. liftDiff) or "") .. " (" .. tostring(tier) .. ")")
			armRerun()
			for attempt = 1, 3 do
				if not alive() or not cfg.Farm.Enabled then break end
				status("queue " .. map .. " try " .. attempt)
				local ok, res, why = pcall(joinQueue, map, liftDiff)
				if not ok then warnf("queue failed: " .. tostring(res)) else log("queue: " .. tostring(why)) end
				-- a harder Christmas lift that never takes this account: play Easy rather than nothing
				if string.find(map, "^Christmas") and map ~= "ChristmasEasy" then map = "ChristmasEasy" end
				task.wait(10)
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
		task.wait(20)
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
if Window then pcall(function() Window:Unload() end) end
log("stopped")
