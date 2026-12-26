-- KrampusGift NoUI V3: round-robin targets, stop below 500, receipt guard.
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
				giftState.pending = order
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
		local send = shopSender(function()
			return alive() and settings.Enabled and isLobby() and settings.Crate == id
		end)
		while alive() and settings.Enabled and isLobby() do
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
				warnf("gift: no matching receipt yet; stopped before another batch to prevent duplicates")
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

-- Wait for lobby and player data inside the retry loop.
-- Retry after each completed attempt, without overlapping gift workers.
-- Pending gifts remain tracked by the same worker; unconfirmed gifts are not resent.
while alive() and game.PlaceId == ALLOWED_PLACE_ID do
    if isLobby() and type(data().Currencies) == "table" then
        autoGift()
    end
    task.wait(RETRY_SECONDS)
end
