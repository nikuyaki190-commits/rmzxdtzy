-- KrampusGift NoUI V5 (remote, no UI clicking): round-robin targets, stop below 500, receipt guard.
-- Run in the normal lobby. No custom GUI.
local ALLOWED_PLACE_ID = 13775256536
if game.PlaceId ~= ALLOWED_PLACE_ID then
    warn("[GiftOnly] Wrong PlaceId. Script stopped.")
    return
end
local RETRY_SECONDS = 10
-- Edit the target list and webhook before running. Never share your webhook URL.
local TARGETS = {
    "pandaredd60", -- user 1
    "pandaredd61",       -- user 2
    -- "USER3",    -- uncomment to add user 3
} -- rotates in order
local WEBHOOK = "" -- Discord webhook URL
-- hash of the game event that gifts crates (found with the finder snippet)
-- REWIND MAIL: auto buy TitanRewindClockman (100 RewindTickets) and mail it
local REWIND = {
    Enabled = true,
    SendTo = {"pandaredd60", "pandaredd61"},      -- receivers, units are split in turn: {"akun1", "akun2"}
    Message = "anjeng lu",
    AutoBuy = true,
    BuyRemoteHash = "2b642fd2f8ff4205682a611082ba5e4cbe57992018b138bc68675090bf2f81f7",
    CheckEvery = 5,
}
local GIFT_HASH = "568aa1290c312f898edaff1a0e3ad1a8d5116b426fbf12d7d2f90b60f83d39ad"
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
if not game:IsLoaded() then game.Loaded:Wait() end
while not Players.LocalPlayer do task.wait(.1) end
local LP = Players.LocalPlayer
local env = (type(getgenv) == "function" and getgenv()) or _G
local token = HttpService:GenerateGUID(false)
env.KrampusGiftOnly = token
-- Keep progress across re-executions in the same executor session.
local giftState = env.KrampusGiftState
if type(giftState) ~= "table" then
    giftState = { nextTarget = 1, pending = nil, sent = {} }
    env.KrampusGiftState = giftState
end
local function alive() return env.KrampusGiftOnly == token end
local function log(...) print("[GiftOnly]", ...) end
local function warnf(...) warn("[GiftOnly]", ...) end
local MF = require(RS:WaitForChild("MultiboxFramework"))
while not MF.Loaded and alive() do task.wait(.5) end
local function data()
    local ok, d = pcall(function() return MF.PlrDataHandler:GetLocalPlayerData() end)
    return ok and type(d) == "table" and d or {}
end
local function currency(key) return tonumber((data().Currencies or {})[key]) or 0 end
local CRATES = {KrampusCrate = {"Present_Christmas2026", 500}, SnowCrate = {"Present_Christmas2026", 100}}
local function displayName(category, id)
    local ok, c = pcall(MF.Inventory.GetItemConfig, category, id)
    return ok and type(c) == "table" and c.DisplayName or tostring(id)
end
local function isLobby()
    if RS:FindFirstChild("MatchData") or game.PlaceId == 14082129854 then return false end
    local flag = RS:FindFirstChild("IsTradingPlaza")
    if flag and flag:IsA("BoolValue") and flag.Value then return false end
    if game.PlaceId == 13775256536 then return true end
    local f = RS:FindFirstChild("IsLobby")
    if f and f:IsA("BoolValue") and f.Value then return true end
    for _, n in ipairs({"Worlds", "NewWorlds"}) do
        local w = workspace:FindFirstChild(n)
        if w and w:FindFirstChild("Lobby") then return true end
    end
    return false
end
local function notifyGift(recipient, count)
    if WEBHOOK == "" then return end
    local req = (syn and syn.request) or (http and http.request) or http_request or request or (fluxus and fluxus.request)
    if not req then warnf("HTTP request unavailable") return end
    local body = {username = "Gift Logger", embeds = {{
        title = "Gift sent", color = 0xA855F7,
        description = "**Sender:** " .. LP.Name .. "\n**" .. recipient .. "** gifted **" .. count .. " KrampusCrate**"
    }}}
    local ok, res = pcall(req, {Url = WEBHOOK, Method = "POST", Headers = {["Content-Type"] = "application/json"}, Body = HttpService:JSONEncode(body)})
    if not ok or (type(res) == "table" and res.StatusCode and res.StatusCode >= 400) then warnf("webhook failed") end
end
local autoGift
do
	-- Add usernames in order. Gifts rotate 1 -> 2 -> 3 -> 1 ...
	local settings = { Enabled = true, Targets = TARGETS, Crate = "KrampusCrate", BatchSize = 10 }
	local pending = giftState.pending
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
	local function ownCrates(id)
		local inv = data().InventoryItems
		local t = type(inv) == "table" and type(inv.Crates) == "table" and inv.Crates[id]
		local n = 0
		for _ in pairs(type(t) == "table" and t or {}) do n += 1 end
		return n
	end
	-- same packet the gift button sends: { eventId, crate, "Buy1"/"Buy3"/"Buy10", recipientUserId }
	local function send(order)
		local container = RS:FindFirstChild("IdentifiersContainer")
		local nc = RS:FindFirstChild("NetworkingContainer")
		local remote = nc and nc:FindFirstChild("DataRemote")
		local id = container and container:FindFirstChild("RE_" .. GIFT_HASH)
		if not (id and id:IsA("StringValue") and remote and remote:IsA("RemoteEvent")) then
			return false, "gift event not found: check GIFT_HASH"
		end
		local d = data()
		if not d.Currencies or tonumber(d.Currencies[PRESENTS]) ~= order.balance then
			return false, "balance changed before sending"
		end
		order.stamp, order.count = giftReceipt(d, order)
		order.owned = ownCrates(order.id)
		pending = order
		giftState.pending = order
		remote:FireServer({ { id.Value, order.id, "Buy" .. order.size, order.uid } })
		return true
	end
	local function runGifts()
		if not settings.Enabled or not alive() or not isLobby() then return end
		-- Never resend an order whose result was not confirmed.
		pending = giftState.pending
		if pending then
			if not confirmed(data(), pending) then
				warnf("gift: previous batch is still unconfirmed; stopped to prevent a duplicate")
				return
			end
			giftState.nextTarget = (tonumber(pending.targetIndex) or (tonumber(giftState.nextTarget) or 1)) + 1
			giftState.pending = nil
			pending = nil
		end
		local targets = {}
		for _, raw in ipairs(settings.Targets) do
			local name = recipient(raw)
			if name and #name <= 20 and name:lower() ~= LP.Name:lower() then
				table.insert(targets, name)
			end
		end
		if #targets == 0 then warnf("gift: add at least one valid target username") return end
		local PRESENTS = "Present_Christmas2026"
		local pass = require(RS:WaitForChild("ChristmasPassConfig", 5))
		if pass.PRESENT_CURRENCY_ID ~= PRESENTS then warnf("gift: Christmas shop currency changed") return end
		if LP.AccountAge < pass.CRATE_GIFT_MIN_AGE_DAYS then
			warnf("gift: this account must be at least " .. pass.CRATE_GIFT_MIN_AGE_DAYS .. " days old")
			return
		end
		local id = settings.Crate
		while alive() and settings.Enabled and isLobby() and not giftState.blocked do
			local balance = currency(PRESENTS)
			if balance < 500 then
				log("auto stop: Presents below 500 (" .. balance .. " remaining)")
				return
			end
			local size = balance >= 5000 and 10 or (balance >= 1500 and 3 or 1)
			local price = giftPrice(id, size)
			if not price or balance < price then
				log("gift: not enough Presents for the next crate")
				return
			end
			local index = ((tonumber(giftState.nextTarget) or 1) - 1) % #targets + 1
			local name = targets[index]
			local ok, uid = pcall(Players.GetUserIdFromNameAsync, Players, name)
			if not ok or type(uid) ~= "number" or uid <= 0 or uid == LP.UserId then
				warnf("gift: could not verify recipient " .. name)
				return
			end
			local resolved, username = pcall(Players.GetNameFromUserIdAsync, Players, uid)
			if not resolved or username:lower() ~= name:lower() then
				warnf("gift: check recipient username " .. name)
				return
			end
			local order = { name = username, uid = uid, id = id, size = size, price = price, balance = balance, targetIndex = index }
			local pressed, reason = send(order)
			if not pressed then
				if alive() then warnf("gift: " .. reason) end
				return
			end
			local deadline = os.clock() + 12
			repeat
				if confirmed(data(), order) then
					pending = nil
					giftState.pending = nil
					giftState.nextTarget = (index % #targets) + 1
					giftState.sent[username] = (giftState.sent[username] or 0) + size
					log("gift: sent " .. size .. "x " .. giftNames[id] .. " to " .. username .. " (total this session: " .. giftState.sent[username] .. ")")
					notifyGift(username, size)
					break
				end
				task.wait(.2)
			until not alive() or os.clock() >= deadline
			if pending or giftState.pending then
				if ownCrates(id) > order.owned then
					giftState.blocked = true
					warnf("gift: the crate went to THIS account: GIFT_HASH is wrong, gifting stopped")
				else
					warnf("gift: no matching receipt yet; stopped before another batch to prevent duplicates")
				end
				return
			end
			task.wait(1.5)
		end
	end
	autoGift = function()
		local ok = pcall(runGifts)
		if not ok then warnf("gift: error while sending, check the console") end
	end
end


-- Auto claim: all six categories enabled, no custom UI.
local AUTO_CLAIM = {
    ChristmasPassTiers = true,
    ChristmasPassQuests = true,
    DailyWeeklyQuests = true,
    AllQuestsBonus = true,
    ChristmasTreeQuests = true,
    AdventCalendar = true,
}
local function num(v) return tonumber(v) or 0 end
local bonusClaimed = {}
local function claimQuestEvent(name, ...)
    local hashes = {
        ClaimQuestReward = "97616fefac05d11d9b8b27c14573e6282e885922e14b4c609dd2e3341bad60d9",
        ClaimQuestsAllCompletedReward = "376d9beb02ea73319402f475264da199df2a6217c8b91b1b8a6c7f931a464b08",
    }
    local container = RS:FindFirstChild("IdentifiersContainer")
    local nc = RS:FindFirstChild("NetworkingContainer")
    local remote = nc and nc:FindFirstChild("DataRemote")
    local id = container and hashes[name] and container:FindFirstChild("RE_" .. hashes[name])
    if not (id and id:IsA("StringValue") and remote and remote:IsA("RemoteEvent")) then return false end
    remote:FireServer({{id.Value, ...}})
    return true
end
local function claimAll()
    local c = AUTO_CLAIM
    local cp = RS:FindFirstChild("ChristmasPass")
    if cp and (c.ChristmasPassTiers or c.ChristmasPassQuests) then
        local ok, st = pcall(function() return cp.GetState:InvokeServer() end)
        if ok and type(st) == "table" then
            if c.ChristmasPassQuests then
                for kind, list in pairs({Daily = st.DailyQuests, Weekly = st.WeeklyQuests}) do
                    for _, q in ipairs(type(list) == "table" and list or {}) do
                        if type(q) == "table" and not q.Claimed and q.Id and num(q.Progress) >= num(q.Goal) then
                            cp.ClaimQuest:FireServer(kind, q.Id)
                            task.wait(.5)
                        end
                    end
                end
            end
            if c.ChristmasPassTiers then
                local claimed = type(st.ClaimedTiers) == "table" and st.ClaimedTiers or {}
                for i = 1, num(st.Level) do
                    if claimed["T" .. i] ~= true then
                        cp.ClaimAll:FireServer()
                        task.wait(.5)
                        break
                    end
                end
            end
        end
    end
    if c.DailyWeeklyQuests or c.AllQuestsBonus then
        local ok, qdata = pcall(function() return MF:WaitForModule("SharedData").QuestsData.Quests end)
        local quests = data().Quests
        if ok and type(qdata) == "table" and type(quests) == "table" then
            for kind, flag in pairs({Daily = false, Weekly = true}) do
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
                            claimQuestEvent("ClaimQuestReward", kind, id)
                            task.wait(.4)
                        end
                    end
                end
                local key = kind .. tostring(type(bucket) == "table" and bucket.LastResetTime)
                if c.AllQuestsBonus and total > 0 and claimed >= total and not bonusClaimed[key] then
                    if claimQuestEvent("ClaimQuestsAllCompletedReward", flag) then bonusClaimed[key] = true end
                end
            end
        end
    end
    local tq = RS:FindFirstChild("ChristmasTreeQuests")
    if tq and c.ChristmasTreeQuests then
        local okC, conf = pcall(require, RS:FindFirstChild("ChristmasTreeQuestConfig"))
        local ok, st = pcall(function() return tq.GetState:InvokeServer() end)
        if ok and type(st) == "table" and st.ActiveQuest and not st.QuestsEnded then
            local quest = okC and type(conf) == "table" and conf.Quests and conf.Quests[st.ActiveQuest]
            if not st.Started then
                tq.Action:FireServer("SeenIntro", st.ActiveQuest)
                task.wait(.5)
                tq.Action:FireServer("StartQuest")
            elseif quest and num(st.Progress) >= num(quest.Goal) then
                tq.Action:FireServer("ClaimQuest")
            end
        end
    end
    local ac = RS:FindFirstChild("AdventCalendar")
    if ac and c.AdventCalendar then
        local ok, st = pcall(function() return ac.GetState:InvokeServer() end)
        if ok and type(st) == "table" and num(st.Day) > 0 then
            local got = false
            for _, d in pairs(type(st.Free) == "table" and st.Free or {}) do
                if num(d) == num(st.Day) then got = true end
            end
            if not got then ac.Claim:FireServer(st.Day) end
        end
    end
end
-- Independent worker: claim continues while the gift worker is busy.
task.spawn(function()
    while alive() and game.PlaceId == ALLOWED_PLACE_ID do
        if isLobby() then
            local ok, err = pcall(claimAll)
            if not ok then warnf("auto claim: " .. tostring(err)) end
        end
        task.wait(15)
    end
end)

-- Independent worker: buy TitanRewindClockman and mail it.
local function rewindWorker()
local CONFIG = REWIND
CONFIG.WebhookUrl = WEBHOOK
local UNIT, PRICE, CURRENCY = "TitanRewindClockman", 100, "RewindTickets"
local httpRequest = (syn and syn.request) or (http and http.request) or http_request or request
	or (fluxus and fluxus.request)
local HASH = {
	ToggleEquipTroop = "3becfe855dbdfda9b2d7daeadbeaf7b7247743142c5b392cc7153259ef97cb50",
	PostOffice_SendGift = "711df440021ecfdd746fdd61925d59482955df21a13d3386d2ed11567fbf6847",
	BuyUnit = CONFIG.BuyRemoteHash,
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

local function tickets()
	local c = data().Currencies
	return type(c) == "table" and tonumber(c[CURRENCY]) or nil
end
-- every copy of the unit: { uid, data }
local function owned()
	local out = {}
	local inv = data().InventoryItems
	local t = type(inv) == "table" and type(inv.Troops) == "table" and inv.Troops[UNIT]
	for uid, c in pairs(type(t) == "table" and t or {}) do
		table.insert(out, { uid = uid, c = type(c) == "table" and c or {} })
	end
	return out
end
-- the equip lists may hold uids or unit names, as keys or values
local function equipped(uid)
	local d = data()
	for _, list in ipairs({ d.EquippedTroopIds or {}, d.EquippedTroops or {} }) do
		for k, v in pairs(list) do
			if k == uid or v == uid or k == UNIT or v == UNIT then return true end
		end
	end
	return false
end
-- unequip every equipped uid of this unit at once (one toggle fire each, one shared wait)
local function unequipAll(list)
	local pending = {}
	for _, item in ipairs(list) do
		if equipped(item.uid) then
			Net.fire("ToggleEquipTroop", item.uid)
			pending[item.uid] = true
		end
	end
	if not next(pending) then return end
	local t0 = os.clock()
	while os.clock() - t0 < 8 and next(pending) do
		task.wait(2)
		for uid in pairs(pending) do if not equipped(uid) then pending[uid] = nil end end
	end
	if next(pending) then
		local n = 0
		for _ in pairs(pending) do n += 1 end
		warnf(n .. " unit gagal di-unequip")
	else
		log("un-equip semua " .. UNIT)
	end
end

local function webhook(title, text, color)
	if not (httpRequest and string.find(CONFIG.WebhookUrl, "^https://")) then return end
	local ok, err = pcall(httpRequest, {
		Url = CONFIG.WebhookUrl,
		Method = "POST",
		Headers = { ["Content-Type"] = "application/json" },
		Body = HttpService:JSONEncode({ username = "TTD Rewind Mail", embeds = { {
			title = title, description = text, color = color,
			footer = { text = os.date("!%Y-%m-%d %H:%M UTC") },
		} } }),
	})
	if not ok then warnf("webhook gagal: " .. tostring(err)) end
end

------------------------------------------------------------------------ buy
local buyPausedUntil = 0
local function buy()
	if not CONFIG.AutoBuy or os.clock() < buyPausedUntil then return end
	if CONFIG.BuyRemoteHash == "" then
		warnf("BuyRemoteHash kosong: auto buy mati")
		buyPausedUntil = math.huge
		return
	end
	while alive() do
		local money, before = tickets(), #owned()
		if not money or money < PRICE then return end
		local ok, res = Net.invoke("BuyUnit", 15, UNIT)
		local t0 = os.clock()
		while os.clock() - t0 < 6 and #owned() <= before and (tickets() or money) == money do task.wait(0.25) end
		local spent = money - (tickets() or money)
		if #owned() <= before then
			if spent > 0 then
				-- tiket berkurang tapi TitanRewindClockman tidak nambah: index 15 salah, beli item lain
				warnf("auto buy salah item (tiket -" .. spent .. ", bukan " .. UNIT .. "): auto buy dimatikan, cek BuyRemoteHash/index")
				webhook("Auto buy salah item", "Tiket terpakai " .. spent .. " tapi " .. UNIT .. " tidak bertambah. Auto buy dimatikan.", 0xED4245)
				CONFIG.AutoBuy = false
				buyPausedUntil = math.huge
			else
				warnf("beli gagal: " .. tostring(ok) .. " " .. tostring(res) .. " (coba lagi 5 menit)")
				buyPausedUntil = os.clock() + 300
			end
			return
		end
		if spent ~= PRICE then
			warnf("beli " .. UNIT .. " tapi harga tidak " .. PRICE .. " (-" .. spent .. "), cek harga di shop")
		end
		log("beli " .. UNIT .. ", sisa tiket " .. tostring(tickets()))
		task.wait(1.5)
	end
end

------------------------------------------------------------------------ mail
local receiverIds, turn = {}, 0
local function recipients()
	local out = {}
	for _, name in ipairs(type(CONFIG.SendTo) == "table" and CONFIG.SendTo or { CONFIG.SendTo }) do
		if name ~= "" and string.lower(name) ~= string.lower(LP.Name) then table.insert(out, name) end
	end
	return out
end
local mailPausedUntil = 0
local lastReason, lastSummary
local function mail()
	local names = recipients()
	if #names == 0 or os.clock() < mailPausedUntil then return end
	if tonumber(LP:GetAttribute("TradeAccess")) == 2 then
		warnf("akun ini belum boleh kirim mail")
		mailPausedUntil = os.clock() + 600
		return
	end
	local targets = {}
	for _, name in ipairs(names) do
		if not receiverIds[name] then
			local ok, id = pcall(Players.GetUserIdFromNameAsync, Players, name)
			if ok then receiverIds[name] = id else warnf("username tidak ditemukan: " .. name) end
		end
		if receiverIds[name] then table.insert(targets, name) end
	end
	if #targets == 0 then
		mailPausedUntil = os.clock() + 60
		return
	end
	local sentTo = {}
	local sent, refused, skipped = 0, 0, {}
	local list = owned()
	unequipAll(list)
	for _, item in ipairs(list) do
		if not alive() then break end
		local c = item.c
		if equipped(item.uid) then
			-- ke-equip lagi (mis. oleh auto-equip macro lain): unequip ulang tepat sebelum kirim
			Net.fire("ToggleEquipTroop", item.uid)
			local t0 = os.clock()
			while os.clock() - t0 < 3 and equipped(item.uid) do task.wait(0.25) end
		end
		local why_skip = ((c.L == true or c.DL == true) and "dikunci") or (c.T == false and "tidak bisa ditrade")
			or (equipped(item.uid) and "gagal di-unequip (ke-equip lagi)")
		if why_skip then
			skipped[why_skip] = (skipped[why_skip] or 0) + 1
		else
			local to = targets[turn % #targets + 1]
			turn += 1
			local ok, res, why = Net.invoke("PostOffice_SendGift", 20, receiverIds[to], "Troops", item.uid, 0, CONFIG.Message)
			if ok and res == true then
				sent += 1
				sentTo[to] = (sentTo[to] or 0) + 1
				lastReason = nil
				log("terkirim ke " .. to)
			else
				local reason = tostring(why or res)
				refused += 1
				warnf("mail ditolak: " .. reason)
				if reason ~= lastReason then
					lastReason = reason
					webhook("Mail gagal", "Akun: " .. LP.Name .. "\nTujuan: " .. to .. "\nAlasan: " .. reason, 0xED4245)
				end
				-- one refused unit must not block the others
				if refused >= 3 then break end
			end
			task.wait(3)
		end
	end
	if refused > 0 then mailPausedUntil = os.clock() + 30 end
	local parts = { "punya " .. #list, "terkirim " .. sent, "ditolak " .. refused }
	for reason, n in pairs(skipped) do table.insert(parts, reason .. " " .. n) end
	local summary = table.concat(parts, ", ")
	if #list > 0 and summary ~= lastSummary then
		lastSummary = summary
		log("mail: " .. summary)
	end
	if sent > 0 then
		local dest = {}
		for name, n in pairs(sentTo) do table.insert(dest, name .. " x" .. n) end
		webhook("Mail terkirim", string.format("Unit: %s x%d\nDari: %s\nKe: %s\nSisa RewindTickets: %s",
			UNIT, sent, LP.Name, table.concat(dest, ", "), tostring(tickets())), 0x57F287)
	end
end

------------------------------------------------------------------------ loop
if #recipients() == 0 then warnf("SendTo masih kosong: unit tidak dikirim") end
local last
while alive() do
	if not isLobby() then task.wait(5) continue end
	local now = tickets()
	if now and now ~= last then
		last = now
		log("RewindTickets: " .. now)
	end
	for _, job in ipairs({ buy, mail }) do
		local ok, err = pcall(job)
		if not ok then warnf(tostring(err)) end
	end
	task.wait(math.max(3, CONFIG.CheckEvery))
end
end
if REWIND.Enabled then task.spawn(rewindWorker) end

-- Wait for lobby and player data inside the retry loop.
-- Retry after each completed attempt, without overlapping gift workers.
-- Pending gifts remain tracked by the same worker; unconfirmed gifts are not resent.
while alive() and game.PlaceId == ALLOWED_PLACE_ID do
    if isLobby() and type(data().Currencies) == "table" then
        autoGift()
    end
    task.wait(RETRY_SECONDS)
end
