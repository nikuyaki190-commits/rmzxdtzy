-- TTD Auto Open Crate / Sell / Buy TRC / Mail (no UI). Run in the lobby.
local CONFIG = {
	SendTo = { "pandaredd60", "pandaredd61", "pandaredd62", "iCanFlyBelieve30" },
	Webhook = "",             -- Discord webhook
	Open = true,              -- open every unlocked crate
	Sell = true,              -- sell Basic to Godly
	SellGodly = true,         -- false = keep Godly and mail it instead
	Keep = {},                -- units never sold or mailed, e.g. {"Forcefield Cameraman"}
	MailAlso = { "Man Face Man" }, -- never sold, always mailed
	MailRare = true,          -- mail Celestial / Ultimate (and Godly if not sold)
	Claim = true,             -- quests, pass, event, daily, playtime, level (no Advent Calendar)
	Trc = true,               -- buy TitanRewindClockman and mail it
	Every = 0.2,              -- seconds between rounds
}

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
if not game:IsLoaded() then game.Loaded:Wait() end
while not Players.LocalPlayer do task.wait(0.1) end
local LP = Players.LocalPlayer
local env = (type(getgenv) == "function" and getgenv()) or _G
-- a loader may set getgenv().TTD_CRATE = { SendTo = {...}, Webhook = "..." } to override
for k, v in pairs(env.TTD_CRATE or {}) do CONFIG[k] = v end
local token = HttpService:GenerateGUID(false)
env.TTDCrateMail = token
local function alive() return env.TTDCrateMail == token end
local function log(...) print("[CrateMail]", ...) end
local function warnf(...) warn("[CrateMail]", ...) end

local MF = require(RS:WaitForChild("MultiboxFramework"))
while not MF.Loaded and alive() do task.wait(0.5) end
local function data()
	local ok, d = pcall(function() return MF.PlrDataHandler:GetLocalPlayerData() end)
	return ok and type(d) == "table" and d or {}
end
local function isLobby()
	if RS:FindFirstChild("MatchData") or game.PlaceId == 14082129854 then return false end
	local flag = RS:FindFirstChild("IsTradingPlaza")
	if flag and flag:IsA("BoolValue") and flag.Value then return false end
	if game.PlaceId == 13775256536 then return true end
	local f = RS:FindFirstChild("IsLobby")
	if f and f:IsA("BoolValue") and f.Value then return true end
	for _, n in ipairs({ "Worlds", "NewWorlds" }) do
		local w = workspace:FindFirstChild(n)
		if w and w:FindFirstChild("Lobby") then return true end
	end
	return false
end

local HASH = {
	RewindShopBuy = "2b642fd2f8ff4205682a611082ba5e4cbe57992018b138bc68675090bf2f81f7",
	PostOffice_SendGift = "711df440021ecfdd746fdd61925d59482955df21a13d3386d2ed11567fbf6847",
	SellTroops = "a0e455bacc8e733fc688948302e8c887df8cb99f43a78b2d20c57fe549aec5fc",
	ClaimQuestReward = "97616fefac05d11d9b8b27c14573e6282e885922e14b4c609dd2e3341bad60d9",
	ClaimQuestsAllCompletedReward = "376d9beb02ea73319402f475264da199df2a6217c8b91b1b8a6c7f931a464b08",
	Daily_Rewards_Try_Claim = "ed7a8caa512339024743d4e02667fd0f6dd94f2ef354822c10b1ee38d5616c8d",
	PlayTimeRewards_Try_Claim = "98a59e4d90bdb07157573747c16da466bec3f73d8c5c072ebdbbf36ccf569252",
	OpenCrates = "36c24ca0c15be2f6dafac27b984ad32fb18425eda49e23c153df96804dbbbfb9",
	UnequipAllTroops = "1edda84065d0e3995be0bad774e389c1c947efd6e8b9ffe02bf915e2bff72494",
}
local Net = {}
do
	local container = RS:WaitForChild("IdentifiersContainer", 60)
	local nc = RS:WaitForChild("NetworkingContainer", 60)
	local dataRemote = nc and nc:WaitForChild("DataRemote", 60)
	assert(container and dataRemote, "[CrateMail] network not found (are you in Toilet Tower Defense?)")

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
	assert(NIL and OK, "[CrateMail] network identifiers missing")

	local pending = {}
	dataRemote.OnClientEvent:Connect(function(items)
		if type(items) ~= "table" then return end
		for _, item in ipairs(items) do
			if type(item) == "table" then
				local slot = type(item[2]) == "string" and pending[item[2]]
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

	local function uuid()
		local b = table.create(16)
		for i = 1, 16 do b[i] = string.char(math.random(48, 122)) end
		return table.concat(b)
	end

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
		return slot.ok, table.unpack(slot.results, 1, slot.n)
	end
end

------------------------------------------------------------------------ helpers
local SEND = { Godly = true, Celestial = true, Ultimate = true }
local SELL = { Basic = true, Uncommon = true, Rare = true, Epic = true, Legendary = true, Mythic = true }
local TRC = "TitanRewindClockman"
if CONFIG.SellGodly then SELL.Godly, SEND.Godly = true, nil end

local function num(v) return tonumber(v) or 0 end
local function waitFor(fn, timeout)
	local t0 = os.clock()
	while os.clock() - t0 < timeout do
		if fn() then return true end
		task.wait()
	end
	return fn() and true or false
end
local function currency(key) return num((data().Currencies or {})[key]) end
local function inv(category)
	local i = data().InventoryItems
	return type(i) == "table" and type(i[category]) == "table" and i[category] or {}
end
local function troops()
	local out = {}
	for id, uids in pairs(inv("Troops")) do
		if type(uids) == "table" then
			for uid, c in pairs(uids) do table.insert(out, { id = id, uid = uid, c = type(c) == "table" and c or {} }) end
		end
	end
	return out
end
local function itemConfig(id)
	local ok, c = pcall(MF.Inventory.GetItemConfig, "Troops", id)
	return ok and type(c) == "table" and c or {}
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

-- units equipped at any time during this run are never sold (mail unequips everything)
local protected = {}
local function protect()
	for uid in pairs(equippedSet()) do protected[uid] = true end
end
local function plain(name) return (string.lower(tostring(name)):gsub("[%s_]", "")) end
local function kept(c)
	local id, name = plain(c.id), plain(itemConfig(c.id).DisplayName or c.id)
	for _, k in ipairs(CONFIG.Keep) do
		if plain(k) == id or plain(k) == name then return true end
	end
	return false
end
local function special(c)
	local id, name = plain(c.id), plain(itemConfig(c.id).DisplayName or c.id)
	for _, k in ipairs(CONFIG.MailAlso) do
		if plain(k) == id or plain(k) == name then return true end
	end
	return false
end

local httpRequest = (syn and syn.request) or (http and http.request) or http_request or request
	or (fluxus and fluxus.request)
local function notify(title, lines, color)
	if not (httpRequest and string.find(CONFIG.Webhook, "^https://")) then return end
	task.spawn(function()
		local ok, err = pcall(httpRequest, {
			Url = CONFIG.Webhook, Method = "POST", Headers = { ["Content-Type"] = "application/json" },
			Body = HttpService:JSONEncode({ username = "TTD Crate/Mail", embeds = { {
				title = title, description = table.concat(lines, "\n"), color = color,
				footer = { text = os.date("!%Y-%m-%d %H:%M UTC") },
			} } }),
		})
		if not ok then warnf("webhook gagal: " .. tostring(err)) end
	end)
end

local ids = {}
local function targets()
	local out = {}
	for _, name in ipairs(CONFIG.SendTo) do
		if name ~= "" and string.lower(name) ~= string.lower(LP.Name) then
			if not ids[name] then
				local ok, id = pcall(Players.GetUserIdFromNameAsync, Players, name)
				if ok then ids[name] = id else warnf("username tidak ada: " .. name) end
			end
			if ids[name] then table.insert(out, { name = name, id = ids[name] }) end
		end
	end
	return out
end

------------------------------------------------------------------------ mail
local turn = 0
local function mail()
	local list = targets()
	if #list == 0 then return end
	if num(LP:GetAttribute("TradeAccess")) == 2 then
		warnf("akun ini belum boleh kirim mail")
		return
	end
	protect()
	local send, eq, unequip = {}, equippedSet(), false
	for _, c in ipairs(troops()) do
		local wanted = (CONFIG.MailRare and SEND[itemConfig(c.id).Rarity]) or (CONFIG.Trc and c.id == TRC) or special(c)
		if wanted and not kept(c) and not locked(c.c) and c.c.T ~= false then
			table.insert(send, c)
			if eq[c.uid] then unequip = true end
		end
	end
	if #send == 0 then return end
	if unequip then
		Net.fire("UnequipAllTroops")
		task.wait(1.5)
	end
	local sent, refused, per, bad, reasons = 0, 0, {}, {}, {}
	for _, c in ipairs(send) do
		-- take turns; a refusal passes the same unit to the next user
		local tries, waits = 0, 0
		while tries < #list and waits < 40 do
			if not alive() or not isLobby() then break end
			local open = {}
			for _, t in ipairs(list) do
				if num(bad[t.name]) < 3 then table.insert(open, t) end
			end
			if #open == 0 then break end
			local to = open[turn % #open + 1]
			turn += 1
			local ok, res, why = Net.invoke("PostOffice_SendGift", 20, to.id, "Troops", c.uid, 0, "")
			if ok and res == true then
				sent += 1
				bad[to.name] = 0
				local name = (itemConfig(c.id).DisplayName or c.id) .. " -> " .. to.name
				per[name] = num(per[name]) + 1
				break
			end
			local reason = tostring(why or res)
			if string.find(string.lower(reason), "cooldown") then
				-- not a refusal: wait, then send the same unit to the same user
				waits += 1
				turn -= 1
				task.wait(0.3) -- retry right as the server cooldown ends
			else
				tries += 1
				refused += 1
				bad[to.name] = num(bad[to.name]) + 1
				reasons[to.name] = reason
				warnf("mail ke " .. to.name .. " ditolak: " .. reason)
			end
		end
	end
	if sent > 0 or refused > 0 then
		local lines = { "Dari: " .. LP.Name, "Terkirim: " .. sent, "Ditolak: " .. refused }
		for name, n in pairs(per) do table.insert(lines, name .. " x" .. n) end
		for name, why in pairs(reasons) do table.insert(lines, "Ditolak " .. name .. ": " .. why) end
		notify(sent > 0 and "Mail terkirim" or "Mail gagal", lines, sent > 0 and 0x57F287 or 0xED4245)
	end
end

------------------------------------------------------------------------ sell
local function sell()
	if not CONFIG.Sell then return end
	while alive() and isLobby() do
		protect()
		local list = {}
		for _, c in ipairs(troops()) do
			if SELL[itemConfig(c.id).Rarity] and c.id ~= TRC and not special(c) and not kept(c) and not protected[c.uid]
				and not locked(c.c) and c.c.SH ~= true then
				table.insert(list, c.uid)
				if #list >= 100 then break end
			end
		end
		if #list == 0 then return end
		local before = #troops()
		Net.fire("SellTroops", list)
		if not waitFor(function() return #troops() < before end, 6) then return end
		log("jual " .. #list .. " unit")
	end
end

------------------------------------------------------------------------ crates
local function tap()
	pcall(function()
		local view = workspace.CurrentCamera.ViewportSize
		local vim = game:GetService("VirtualInputManager")
		vim:SendMouseButtonEvent(view.X * 0.5, view.Y * 0.93, 0, true, game, 0)
		task.wait()
		vim:SendMouseButtonEvent(view.X * 0.5, view.Y * 0.93, 0, false, game, 0)
	end)
end

local failed = {}
-- opens up to 10 batches (8 crates each)
local function openCrates()
	if not CONFIG.Open then return false end
	for _ = 1, 10 do
		if not alive() or not isLobby() then return false end
		local byId = {}
		for id, uids in pairs(inv("Crates")) do
			for uid, c in pairs(type(uids) == "table" and uids or {}) do
				if not (failed[id] and os.clock() < failed[id]) and not (type(c) == "table" and locked(c)) then
					byId[id] = byId[id] or {}
					table.insert(byId[id], uid)
				end
			end
		end
		local id, uids = next(byId)
		if not id then return false end
		local function count()
			local n = 0
			for _ in pairs(inv("Crates")[id] or {}) do n += 1 end
			return n
		end
		local before = count()
		Net.fire("OpenCrates", uids[1], math.min(8, #uids))
		if waitFor(function() return count() < before end, 6) then
			log("buka " .. (before - count()) .. "x " .. id)
		else
			warnf("gagal buka " .. id .. ", coba lagi 5 menit")
			failed[id] = os.clock() + 300
		end
	end
	return true
end

------------------------------------------------------------------------ TRC
local function buyTrc()
	while CONFIG.Trc and alive() and isLobby() and currency("RewindTickets") >= 100 do
		local tickets = currency("RewindTickets")
		-- send every affordable buy at once (10 per burst), without waiting for each reply
		for _ = 1, math.min(10, math.floor(tickets / 100)) do
			task.spawn(Net.invoke, "RewindShopBuy", 10, TRC)
		end
		if not waitFor(function() return currency("RewindTickets") < tickets end, 5) then return end
		task.wait(0.3)
	end
end

------------------------------------------------------------------------ claims
local PLAYTIME = { 300, 600, 1800, 3600, 7200, 10800, 14400, 18000, 21600 }
local function claimAll()
	-- Christmas pass (real RemoteEvents in ReplicatedStorage.ChristmasPass)
	local cp = RS:FindFirstChild("ChristmasPass")
	if cp then
		local ok, st = pcall(function() return cp.GetState:InvokeServer() end)
		if ok and type(st) == "table" then
			do
				for kind, list in pairs({ Daily = st.DailyQuests, Weekly = st.WeeklyQuests }) do
					for _, q in ipairs(type(list) == "table" and list or {}) do
						if type(q) == "table" and not q.Claimed and q.Id and num(q.Progress) >= num(q.Goal) then
							cp.ClaimQuest:FireServer(kind, q.Id)
							log("pass quest claimed: " .. kind .. " " .. tostring(q.Id))
							task.wait(0.5)
						end
					end
				end
			end
			do
				local level, claimed = num(st.Level), type(st.ClaimedTiers) == "table" and st.ClaimedTiers or {}
				for i = 1, level do
					if claimed["T" .. i] ~= true then
						cp.ClaimAll:FireServer()
						log("pass tiers claimed (level " .. level .. ")")
						task.wait(0.5)
						break
					end
				end
			end
		end
	end

	-- daily / weekly quests: done when progress >= Requirements[2] and not claimed (q[2])
	if true then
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
						elseif num(q[1]) >= need then
							Net.fire("ClaimQuestReward", kind, id)
							log("quest claimed: " .. kind .. " " .. tostring(id))
							task.wait(0.4)
						end
					end
				end
				-- once a reset period, after the server shows every quest claimed: the "all done" reward
				local key = "TTDAll" .. kind .. tostring(type(bucket) == "table" and bucket.LastResetTime)
				if total > 0 and claimed >= total and not LP:GetAttribute(key) then
					Net.fire("ClaimQuestsAllCompletedReward", flag)
					LP:SetAttribute(key, true)
					log("all " .. kind .. " quests reward claimed")
				end
			end
		end
	end

	-- Christmas tree quests: claim the finished one, start the next
	local tq = RS:FindFirstChild("ChristmasTreeQuests")
	if tq then
		local okC, conf = pcall(require, RS:FindFirstChild("ChristmasTreeQuestConfig"))
		local ok, st = pcall(function() return tq.GetState:InvokeServer() end)
		if ok and type(st) == "table" and st.ActiveQuest and not st.QuestsEnded then
			local quest = okC and type(conf) == "table" and conf.Quests and conf.Quests[st.ActiveQuest]
			if not st.Started then
				tq.Action:FireServer("SeenIntro", st.ActiveQuest)
				task.wait(0.5)
				tq.Action:FireServer("StartQuest")
				log("tree quest " .. tostring(st.ActiveQuest) .. " started")
			elseif quest and num(st.Progress) >= num(quest.Goal) then
				tq.Action:FireServer("ClaimQuest")
				log("tree quest " .. tostring(st.ActiveQuest) .. " claimed")
			end
		end
	end


	local d = data()
	if num(d.NextDailyClaimTime) <= os.time() then
		Net.fire("Daily_Rewards_Try_Claim")
		task.wait(0.5)
	end
	local played = num(LP:GetAttribute("PLAYTIME_REWARDS_TIME_PLAYED"))
	local got = type(d.ClaimedTimedRewards) == "table" and d.ClaimedTimedRewards or {}
	for i, need in ipairs(PLAYTIME) do
		if played >= need and not table.find(got, i) and not got[tostring(i)] then
			Net.fire("PlayTimeRewards_Try_Claim", i)
			task.wait(0.5)
		end
	end
	local lr = RS:FindFirstChild("LevelRewards")
	if lr and lr:IsA("RemoteEvent") then pcall(lr.FireServer, lr, "Claim") end
end

------------------------------------------------------------------------ loop: each job runs on its own
if #targets() == 0 then warnf("isi CONFIG.SendTo untuk mail") end
local function every(delay, step)
	task.spawn(function()
		while alive() do
			if isLobby() and type(data().InventoryItems) == "table" then
				local ok, err = pcall(step)
				if not ok then warnf(tostring(err)) end
			end
			task.wait(delay)
		end
	end)
end
protect()
every(CONFIG.Every, openCrates)
every(CONFIG.Every, sell)
every(CONFIG.Every, buyTrc)
every(0.1, mail)
if CONFIG.Claim then every(60, claimAll) end
every(1.5, function() -- slow tap to skip the opening
	local gui = LP:FindFirstChild("PlayerGui")
	local results = gui and gui:FindFirstChild("ResultsGui")
	local frame = results and results:FindFirstChild("TroopResultsFrame")
	if frame and frame.Visible then tap() end
end)
