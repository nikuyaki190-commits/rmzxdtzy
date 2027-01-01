-- Ditzyy Sender (Toilet Tower Defense). Run in the lobby.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local UIS = game:GetService("UserInputService")
if not game:IsLoaded() then game.Loaded:Wait() end
while not Players.LocalPlayer do task.wait(0.1) end
local LP = Players.LocalPlayer
local env = (type(getgenv) == "function" and getgenv()) or _G
local token = HttpService:GenerateGUID(false)
env.DitzyySender = token
local function alive() return env.DitzyySender == token end
local DELAY = 3

local MF = require(RS:WaitForChild("MultiboxFramework"))
while not MF.Loaded and alive() do task.wait(0.5) end
local function data()
	local ok, d = pcall(function() return MF.PlrDataHandler:GetLocalPlayerData() end)
	return ok and type(d) == "table" and d or {}
end
local function num(v) return tonumber(v) or 0 end
local function gems() return num((data().Currencies or {}).Gems) end

------------------------------------------------------------------------ network
local ids = RS:WaitForChild("IdentifiersContainer", 60)
local remote = RS:WaitForChild("NetworkingContainer", 60):WaitForChild("DataRemote", 60)
local function idOf(name)
	local v = ids:FindFirstChild(name)
	return v and v.Value
end
local NIL, OK = idOf("NilIdentifier"), idOf("NetworkFunc_Success")
local MAIL = "RF_711df440021ecfdd746fdd61925d59482955df21a13d3386d2ed11567fbf6847_S"
local UNEQUIP = "RE_1edda84065d0e3995be0bad774e389c1c947efd6e8b9ffe02bf915e2bff72494"

local pending = {}
local conn = remote.OnClientEvent:Connect(function(items)
	if type(items) ~= "table" then return end
	for _, item in ipairs(items) do
		if type(item) == "table" then
			local slot = type(item[2]) == "string" and pending[item[2]]
			if slot and item[1] == slot.rID then
				slot.ok, slot.done = item[3] == OK, true
				slot.res, slot.why = item[4], item[5]
				if slot.res == NIL then slot.res = nil end
			end
		end
	end
end)

-- name = "RF_..._S"; args is a list of length n
local function invoke(name, args, n)
	local sID, rID = idOf(name), idOf((name:gsub("_S$", "_R")))
	if not (sID and rID) then return false, nil, "event tidak ada" end
	local tag = HttpService:GenerateGUID(false):sub(1, 16)
	local slot = { done = false, rID = rID }
	pending[tag] = slot
	local packet = { sID, tag }
	for i = 1, n do
		packet[i + 2] = args[i] == nil and NIL or args[i]
	end
	remote:FireServer({ packet })
	local t0 = os.clock()
	while not slot.done and os.clock() - t0 < 20 do task.wait(0.1) end
	pending[tag] = nil
	if not slot.done then return false, nil, "timeout" end
	return slot.ok, slot.res, slot.why
end

------------------------------------------------------------------------ saved settings
local FILE = "DitzyySender_" .. LP.Name .. ".json"
local save = {}
pcall(function() save = HttpService:JSONDecode(readfile(FILE)) end)
if type(save) ~= "table" then save = {} end
local function store() pcall(function() writefile(FILE, HttpService:JSONEncode(save)) end) end

------------------------------------------------------------------------ UI
local BG, CARD, ACCENT = Color3.fromRGB(12, 18, 20), Color3.fromRGB(22, 31, 34), Color3.fromRGB(30, 110, 104)
local WHITE, DIM = Color3.fromRGB(235, 240, 240), Color3.fromRGB(135, 150, 150)
local GOLD, RED = Color3.fromRGB(110, 88, 40), Color3.fromRGB(105, 45, 45)
local W, H = 340, 620

local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end
local function round(o) new("UICorner", { CornerRadius = UDim.new(0, 8) }, o) return o end
local function base(class, parent, x, y, w, h, color, text)
	local o = new(class, { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
		BackgroundColor3 = color, BorderSizePixel = 0 }, parent)
	if class ~= "Frame" and class ~= "ScrollingFrame" then
		o.Text, o.TextColor3, o.TextSize, o.Font = text or "", WHITE, 13, Enum.Font.GothamMedium
	end
	return round(o)
end
local function input(parent, x, y, w, text, hint)
	local t = base("TextBox", parent, x, y, w, 32, CARD, text)
	t.PlaceholderText, t.ClearTextOnFocus, t.ClipsDescendants = hint, false, true
	return t
end
local function scroll(parent, x, y, w, h)
	local s = base("ScrollingFrame", parent, x, y, w, h, CARD)
	s.ScrollBarThickness, s.CanvasSize, s.AutomaticCanvasSize = 4, UDim2.new(), Enum.AutomaticSize.Y
	new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, s)
	return s
end

local gui = new("ScreenGui", { Name = "DitzyySender", ResetOnSpawn = false, DisplayOrder = 999 })
if env.DitzyySenderGui then env.DitzyySenderGui:Destroy() end
env.DitzyySenderGui = gui
gui.Parent = (type(gethui) == "function" and gethui()) or LP:WaitForChild("PlayerGui")

local view = workspace.CurrentCamera.ViewportSize
local main = base("Frame", gui, 8, 8, W, H, BG)
local scale = new("UIScale", { Scale = math.clamp((view.Y - 60) / H, 0.4, 1) }, main)
local opener = base("TextButton", gui, 8, 60, 44, 44, ACCENT, "DS")
opener.Visible = false

local title = base("TextLabel", main, 10, 8, 276, 30, BG, "Ditzyy Sender")
title.TextSize, title.TextXAlignment, title.Active = 16, Enum.TextXAlignment.Left, true
local hide = base("TextButton", main, W - 44, 8, 34, 30, CARD, "-")
hide.Activated:Connect(function() main.Visible, opener.Visible = false, true end)
opener.Activated:Connect(function() main.Visible, opener.Visible = true, false end)

local users = input(main, 10, 44, 320, tostring(save.users or ""), "Username: user1, user2, user3")
local gemBox = input(main, 10, 82, 130, "", "Jumlah gems")
local gemSend = base("TextButton", main, 146, 82, 100, 32, GOLD, "SEND GEMS")
local gemLearn = base("TextButton", main, 252, 82, 78, 32, CARD, "REKAM")
local search = input(main, 10, 120, 320, "", "cari unit...")
local head = base("TextLabel", main, 10, 154, 320, 18, BG, "Inventory (isi jumlah per username)")
head.TextColor3, head.TextSize, head.TextXAlignment = DIM, 11, Enum.TextXAlignment.Left
local list = scroll(main, 10, 174, 320, 230)
local send = base("TextButton", main, 10, 410, 156, 34, ACCENT, "SEND")
local clear = base("TextButton", main, 172, 410, 76, 34, RED, "CLEAR")
local refresh = base("TextButton", main, 254, 410, 76, 34, CARD, "INV")
local logs = scroll(main, 10, 450, 320, 150)
local grip = base("TextButton", main, W - 24, H - 20, 22, 18, CARD, "//")

-- drag by the title, resize from the corner
local function draggable(handle, onStart, onMove)
	handle.InputBegan:Connect(function(i)
		if i.UserInputType ~= Enum.UserInputType.Touch and i.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
		local from, state, move, stop = i.Position, onStart(), nil, nil
		move = UIS.InputChanged:Connect(function(m)
			if m == i or m.UserInputType == Enum.UserInputType.MouseMovement then onMove(state, m.Position - from) end
		end)
		stop = UIS.InputEnded:Connect(function(e)
			if e == i or e.UserInputType == Enum.UserInputType.MouseButton1 then
				move:Disconnect()
				stop:Disconnect()
			end
		end)
	end)
end
draggable(title, function() return main.Position end, function(p, d)
	main.Position = UDim2.fromOffset(p.X.Offset + d.X, p.Y.Offset + d.Y)
end)
draggable(grip, function() return scale.Scale end, function(s, d)
	scale.Scale = math.clamp(s + (d.X / W + d.Y / H) / 2, 0.4, 1.8)
end)

local order = 0
local function log(text, color)
	order += 1
	local l = new("TextLabel", { Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
		Text = os.date("%H:%M:%S ") .. text, TextColor3 = color or WHITE, TextSize = 11, Font = Enum.Font.Gotham,
		TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = order }, logs)
	local old = logs:FindFirstChild("L" .. (order - 60))
	l.Name = "L" .. order
	if old then old:Destroy() end
	task.defer(function() logs.CanvasPosition = Vector2.new(0, 1e6) end)
end

------------------------------------------------------------------------ inventory
local RANK = { Ultimate = 1, Celestial = 2, Godly = 3, Mythic = 4, Legendary = 5, Epic = 6, Rare = 7, Uncommon = 8, Basic = 9 }
local wanted, groups = {}, {} -- wanted[key] = amount per username

local function equippedSet()
	local s = {}
	for k, v in pairs(data().EquippedTroopIds or {}) do
		s[k] = true
		if type(v) == "string" then s[v] = true end
	end
	return s
end

local function scan()
	local out = {}
	local inv = data().InventoryItems
	for id, uids in pairs(type(inv) == "table" and type(inv.Troops) == "table" and inv.Troops or {}) do
		local ok, conf = pcall(MF.Inventory.GetItemConfig, "Troops", id)
		conf = ok and type(conf) == "table" and conf or {}
		for uid, c in pairs(type(uids) == "table" and uids or {}) do
			c = type(c) == "table" and c or {}
			if c.L ~= true and c.DL ~= true and c.T ~= false then
				local key = id .. (c.SH and "|S" or "")
				local g = out[key]
				if not g then
					g = { key = key, uids = {}, rank = RANK[conf.Rarity] or 10,
						name = (c.SH and "Shiny " or "") .. tostring(conf.DisplayName or id),
						rarity = tostring(conf.Rarity or "?") }
					out[key] = g
				end
				table.insert(g.uids, uid)
			end
		end
	end
	return out
end

local function draw()
	for _, o in ipairs(list:GetChildren()) do
		if o:IsA("Frame") then o:Destroy() end
	end
	local sorted = {}
	local find = string.lower(search.Text)
	for _, g in pairs(groups) do
		if string.find(string.lower(g.name .. " " .. g.rarity), find, 1, true) then table.insert(sorted, g) end
	end
	table.sort(sorted, function(a, b)
		if a.rank ~= b.rank then return a.rank < b.rank end
		return a.name < b.name
	end)
	for i, g in ipairs(sorted) do
		local row = base("Frame", list, 0, 0, 310, 30, wanted[g.key] and ACCENT or BG)
		row.LayoutOrder = i
		local name = new("TextButton", { Position = UDim2.fromOffset(8, 0), Size = UDim2.fromOffset(240, 30),
			BackgroundTransparency = 1, Text = string.format("%s (x%d) %s", g.name, #g.uids, g.rarity), TextColor3 = WHITE,
			TextSize = 11, Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd }, row)
		local box = input(row, 252, 3, 54, wanted[g.key] and tostring(wanted[g.key]) or "", "0")
		box.Size = UDim2.fromOffset(54, 24)
		local function set(n)
			wanted[g.key] = n > 0 and math.floor(n) or nil
			box.Text = wanted[g.key] and tostring(wanted[g.key]) or ""
			row.BackgroundColor3 = wanted[g.key] and ACCENT or BG
		end
		box.FocusLost:Connect(function() set(num(box.Text)) end)
		name.Activated:Connect(function() set(wanted[g.key] and 0 or 1) end)
	end
end

local function reload()
	groups = scan()
	draw()
	local total = 0
	for _, g in pairs(groups) do total += #g.uids end
	log("inventory: " .. total .. " unit, gems " .. gems(), DIM)
end

------------------------------------------------------------------------ sending
local userIds = {}
local function targets()
	local out = {}
	for name in string.gmatch(users.Text, "[%w_]+") do
		if string.lower(name) ~= string.lower(LP.Name) then
			if not userIds[name] then
				local ok, id = pcall(Players.GetUserIdFromNameAsync, Players, name)
				if ok then userIds[name] = id else log("username tidak ada: " .. name, Color3.fromRGB(240, 120, 120)) end
			end
			if userIds[name] then table.insert(out, { name = name, id = userIds[name] }) end
		end
	end
	return out
end

local busy, stop = false, false
local BAD, GOOD = Color3.fromRGB(240, 120, 120), Color3.fromRGB(110, 220, 140)

-- runs one send, waiting out the server's cooldown
local function attempt(fn)
	for _ = 1, 20 do
		if stop or not alive() then return false, "dihentikan" end
		local ok, res, why = fn()
		task.wait(DELAY)
		if ok and res == true then return true end
		local reason = tostring(why or res)
		if not string.find(string.lower(reason), "cooldown") then return false, reason end
		log("cooldown, coba lagi...", DIM)
	end
	return false, "cooldown terus"
end

local function job(fn)
	if busy then
		stop = true
		return
	end
	if LP:GetAttribute("TradeAccess") == 2 then
		log("akun ini belum boleh kirim mail", BAD)
		return
	end
	busy, stop, send.Text = true, false, "STOP"
	local ok, err = pcall(fn)
	if not ok then log("error: " .. tostring(err), BAD) end
	busy, send.Text = false, "SEND"
	reload()
end

local function sendUnits()
	local to = targets()
	if #to == 0 then return log("isi username dulu", BAD) end
	if not next(wanted) then return log("pilih unit dan jumlahnya dulu", BAD) end
	groups = scan()
	local eq, used, unequip = equippedSet(), {}, false
	for key, n in pairs(wanted) do
		local g = groups[key]
		if g then
			table.sort(g.uids, function(a, b) return not eq[a] and eq[b] == true end)
			for i = 1, math.min(#g.uids, n * #to) do
				if eq[g.uids[i]] then unequip = true end
			end
		end
	end
	if unequip and idOf(UNEQUIP) then
		remote:FireServer({ { idOf(UNEQUIP) } })
		task.wait(1.5)
	end
	for _, t in ipairs(to) do
		local fails = 0
		for key, n in pairs(wanted) do
			local g, sent = groups[key], 0
			for _, uid in ipairs(g and g.uids or {}) do
				if sent >= n or fails >= 3 or stop then break end
				if not used[uid] then
					local ok, why = attempt(function()
						return invoke(MAIL, { t.id, "Troops", uid, 0, "" }, 5)
					end)
					if ok then
						used[uid], fails = true, 0
						sent += 1
						log(string.format("%s -> %s (%d/%d)", g.name, t.name, sent, n), GOOD)
					else
						fails += 1
						log(t.name .. " ditolak: " .. why, BAD)
					end
				end
			end
			if sent < n and not stop then
				log(string.format("%s: %s cuma %d/%d", t.name, g and g.name or key, sent, n), BAD)
			end
		end
		if stop then break end
	end
	log("selesai")
end

------------------------------------------------------------------------ gems (format learned from one manual send)
local recording

local function find(args, n, match)
	for i = 1, n do
		if match(args[i]) then return { i } end
		if type(args[i]) == "table" then
			for k, v in pairs(args[i]) do
				if match(v) then return { i, k } end
			end
		end
	end
end

env.DitzyySenderHook = function(packets)
	if not (recording and type(packets) == "table") then return end
	for _, p in ipairs(packets) do
		local name
		for _, v in ipairs(ids:GetChildren()) do
			if v:IsA("StringValue") and type(p) == "table" and v.Value == p[1] then name = v.Name break end
		end
		if name then
			local first = string.sub(name, 1, 3) == "RF_" and 3 or 2
			local args, n = {}, #p - first + 1
			for i = 1, n do
				args[i] = p[i + first - 1]
				if args[i] == NIL then args[i] = "__NIL__" end
			end
			local amountAt = find(args, n, function(v) return tostring(v) == tostring(recording.amount) end)
			local userAt = find(args, n, function(v) return v == recording.id or v == recording.name end)
			if amountAt and userAt then
				save.gems = { name = name, args = args, n = n, amountAt = amountAt, userAt = userAt,
					asName = (userAt[2] and args[userAt[1]][userAt[2]] or args[userAt[1]]) == recording.name }
				store()
				recording = nil
				gemLearn.Text = "REKAM"
				log("format gems tersimpan", GOOD)
				return
			end
		end
	end
end

if not env.DitzyySenderHooked and type(hookmetamethod) == "function" and type(getnamecallmethod) == "function" then
	env.DitzyySenderHooked = true
	local old
	old = hookmetamethod(game, "__namecall", function(self, ...)
		if self == remote and getnamecallmethod() == "FireServer" then
			task.defer(env.DitzyySenderHook, (...))
		end
		return old(self, ...)
	end)
end

gemLearn.Activated:Connect(function()
	local amount, to = math.floor(num(gemBox.Text)), targets()[1]
	if amount < 1 or not to then return log("isi username dan jumlah gems dulu", BAD) end
	if not env.DitzyySenderHooked then return log("executor tidak bisa rekam (hookmetamethod)", BAD) end
	recording = { amount = amount, id = to.id, name = to.name }
	gemLearn.Text = "..."
	log(string.format("sekarang kirim MANUAL %d gems ke %s lewat Post Office game", amount, to.name), GOLD:Lerp(WHITE, 0.5))
end)

local function sendGems()
	local amount, to = math.floor(num(gemBox.Text)), targets()
	local t = save.gems
	if amount < 1 or #to == 0 then return log("isi username dan jumlah gems", BAD) end
	if type(t) ~= "table" then return log("format gems belum ada: tekan REKAM dulu", BAD) end
	for _, user in ipairs(to) do
		if stop then break end
		local args = {}
		for i = 1, t.n do
			local v = t.args[i]
			if type(v) == "table" then v = table.clone(v) end
			if v == "__NIL__" then v = NIL end
			args[i] = v
		end
		local function put(at, v)
			if at[2] ~= nil then args[at[1]][at[2]] = v else args[at[1]] = v end
		end
		put(t.amountAt, amount)
		put(t.userAt, t.asName and user.name or user.id)
		local before = gems()
		local ok, why = attempt(function()
			if string.sub(t.name, 1, 3) == "RF_" then return invoke(t.name, args, t.n) end
			local id = idOf(t.name)
			if not id then return false, nil, "event tidak ada" end
			local packet = { id }
			for i = 1, t.n do packet[i + 1] = args[i] end
			local had = gems()
			remote:FireServer({ packet })
			task.wait(2)
			return true, gems() < had, "gems tidak berkurang"
		end)
		if ok then
			log(string.format("%d gems -> %s (sisa %d)", before - gems(), user.name, gems()), GOOD)
		else
			log(user.name .. " gems gagal: " .. why, BAD)
			break
		end
	end
	log("selesai")
end

send.Activated:Connect(function() job(sendUnits) end)
gemSend.Activated:Connect(function()
	if not busy then job(sendGems) end
end)
clear.Activated:Connect(function()
	wanted = {}
	draw()
end)
refresh.Activated:Connect(reload)
search:GetPropertyChangedSignal("Text"):Connect(draw)
users.FocusLost:Connect(function()
	save.users = users.Text
	store()
end)
gui.Destroying:Connect(function()
	stop = true
	conn:Disconnect()
end)

reload()
