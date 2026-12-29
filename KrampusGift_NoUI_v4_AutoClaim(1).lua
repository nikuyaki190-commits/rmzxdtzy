-- TTD Auto Mail (no UI): mails every owned TitanRewindClockman to SendTo, round-robin.
-- Run in the normal lobby.
local ALLOWED_PLACE_ID = 13775256536
if game.PlaceId ~= ALLOWED_PLACE_ID then
	warn("[AutoMail] Wrong PlaceId. Script stopped.")
	return
end

local CONFIG = {
	SendTo = { "pandaredd60" },     -- receivers, units split in turn: {"akun1", "akun2"}
	Message = "qontol",
	CheckEvery = 3,      -- seconds between loop checks
}
local WEBHOOK = "" -- Discord webhook URL (optional)
local UNIT = "TitanRewindClockman"

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
if not game:IsLoaded() then game.Loaded:Wait() end
while not Players.LocalPlayer do task.wait(.1) end
local LP = Players.LocalPlayer
local env = (type(getgenv) == "function" and getgenv()) or _G
local token = HttpService:GenerateGUID(false)
env.AutoMailOnly = token
local function alive() return env.AutoMailOnly == token end
local function log(...) print("[AutoMail]", ...) end
local function warnf(...) warn("[AutoMail]", ...) end

local MF = require(RS:WaitForChild("MultiboxFramework"))
while not MF.Loaded and alive() do task.wait(.5) end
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

------------------------------------------------------------------------ raw networking
local HASH = {
	ToggleEquipTroop = "3becfe855dbdfda9b2d7daeadbeaf7b7247743142c5b392cc7153259ef97cb50",
	PostOffice_SendGift = "711df440021ecfdd746fdd61925d59482955df21a13d3386d2ed11567fbf6847",
}
local Net = {}
do
	local container = RS:WaitForChild("IdentifiersContainer", 60)
	local nc = RS:WaitForChild("NetworkingContainer", 60)
	local dataRemote = nc and nc:WaitForChild("DataRemote", 60)
	assert(container and dataRemote, "[AutoMail] network not found (are you in Toilet Tower Defense?)")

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
	assert(NIL and OK, "[AutoMail] network identifiers missing")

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

------------------------------------------------------------------------ webhook
local httpRequest = (syn and syn.request) or (http and http.request) or http_request or request
	or (fluxus and fluxus.request)
local function webhook(title, text, color)
	if not (httpRequest and string.find(WEBHOOK, "^https://")) then return end
	local ok, err = pcall(httpRequest, {
		Url = WEBHOOK,
		Method = "POST",
		Headers = { ["Content-Type"] = "application/json" },
		Body = HttpService:JSONEncode({ username = "TTD Auto Mail", embeds = { {
			title = title, description = text, color = color,
			footer = { text = os.date("!%Y-%m-%d %H:%M UTC") },
		} } }),
	})
	if not ok then warnf("webhook gagal: " .. tostring(err)) end
end

------------------------------------------------------------------------ unit helpers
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
	while os.clock() - t0 < 15 and next(pending) do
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

------------------------------------------------------------------------ recipients
local receiverIds, turn = {}, 0
local function recipients()
	local out = {}
	for _, name in ipairs(type(CONFIG.SendTo) == "table" and CONFIG.SendTo or { CONFIG.SendTo }) do
		if name ~= "" and string.lower(name) ~= string.lower(LP.Name) then table.insert(out, name) end
	end
	return out
end

------------------------------------------------------------------------ mail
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
		-- ToggleEquipTroop tidak ada balasan server; jangan tembak dobel di sini,
		-- kalau masih kebaca equipped setelah unequipAll, skip saja
		local why_skip = ((c.L == true or c.DL == true) and "dikunci") or (c.T == false and "tidak bisa ditrade")
			or (equipped(item.uid) and "gagal di-unequip")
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
		webhook("Mail terkirim", string.format("Unit: %s x%d\nDari: %s\nKe: %s",
			UNIT, sent, LP.Name, table.concat(dest, ", ")), 0x57F287)
	end
end

------------------------------------------------------------------------ loop
if #recipients() == 0 then warnf("SendTo masih kosong: unit tidak dikirim") end
while alive() do
	if not isLobby() then task.wait(CONFIG.CheckEvery) continue end
	local ok, err = pcall(mail)
	if not ok then warnf(tostring(err)) end
	task.wait(CONFIG.CheckEvery)
end
