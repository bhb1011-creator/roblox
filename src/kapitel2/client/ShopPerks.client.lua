-- Was man im Shop gekauft hat, auf diesem Bildschirm (Server: Kapitel2/ShopPerks.lua):
--   • Snack-Leiste rechts (Tasten 1–5 oder antippen), höchstens 3 Snacks pro Runde
--   • Energy Bar / Coffee: schneller laufen   • X-Ray Glasses: Sarp und die Familie durch Wände
--   • Gummy Bears: ein Pfeil zum nächsten Ding, das man braucht
--   • Pass Supervision: Dinge zum Mitnehmen leuchten durch Wände (bis 60 Studs)
--   • Pass Strong Flashlight: das Handylicht (Waldweg in Kapitel 1) heller und weiter
--   • Partner im Game Over: Knopf "Revive <Name>"
--   • Meldungen vom Server (z. B. Münzen am Ende)
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local ShopCatalog = require(Shared:WaitForChild("ShopCatalog"))

local shop = ReplicatedStorage:WaitForChild("GameShop", 60)
if not shop then
	return -- (ohne ShopPerks auf dem Server gibt es hier nichts zu tun)
end

local MAX_SNACKS = 3
local SPEED = { EnergyBar = 1.2, Coffee = 1.1 } -- wie ShopPerks.SNACKS auf dem Server
local DURATION = { EnergyBar = 20, Coffee = 60, MintGum = 60, GummyBears = 20, XRayGlasses = 30 }
local SUPERVISION_RANGE = 60
-- Dinge, die man nehmen oder benutzen muss (Supervision zeigt nur die zum Mitnehmen)
local PICKUP_ACTIONS = { Take = true, ["Take charge"] = true }
local NOT_A_GOAL = { Hide = true, ["Come out"] = true, ["Go to sleep"] = true, ["Get up"] = true, Open = true, Close = true, Knock = true }
-- Feinde für die Röntgenbrille (Namen der Modelle im workspace)
local ENEMIES = { Sarp = true, Sarp1 = true, Sarp2 = true, Stranger = true, Beast = true, Biest = true, MrsWagner = true, MrWagner = true, Lucy = true, Tommy = true }

local INK = Color3.fromRGB(240, 222, 196)
local DARK = Color3.fromRGB(26, 20, 16)
local ACCENT = Color3.fromRGB(214, 170, 92)

local function create(className, props, children)
	local object = Instance.new(className)
	for key, value in props do
		object[key] = value
	end
	for _, child in children or {} do
		child.Parent = object
	end
	return object
end

local function now()
	return workspace:GetServerTimeNow()
end

local function activeUntil(id)
	return player:GetAttribute("Snack_" .. id) or 0
end

local function isActive(id)
	return activeUntil(id) > now()
end

------------------------------------------------------------------ Oberfläche
local gui = create("ScreenGui", {
	Name = "ShopPerks",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 30,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Parent = player:WaitForChild("PlayerGui"),
})

-- Meldungen oben in der Mitte
local noticeLabel = create("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 70),
	Size = UDim2.new(0.8, 0, 0, 44),
	BackgroundColor3 = DARK,
	BackgroundTransparency = 1,
	Font = Enum.Font.SpecialElite,
	Text = "",
	TextSize = 22,
	TextColor3 = INK,
	TextTransparency = 1,
	TextWrapped = true,
	AutoLocalize = false,
	Parent = gui,
}, { create("UICorner", { CornerRadius = UDim.new(0, 8) }) })
local noticeToken = 0
local function notice(text, seconds)
	noticeToken += 1
	local token = noticeToken
	noticeLabel.Text = text
	noticeLabel.TextTransparency = 0
	noticeLabel.BackgroundTransparency = 0.3
	task.delay(seconds or 4, function()
		if token == noticeToken then
			TweenService:Create(noticeLabel, TweenInfo.new(0.6), { TextTransparency = 1, BackgroundTransparency = 1 }):Play()
		end
	end)
end
shop:WaitForChild("Notice").OnClientEvent:Connect(function(text)
	notice(tostring(text), 5)
end)

-- Snack-Leiste rechts in der Mitte
local bar = create("Frame", {
	Name = "Snacks",
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -12, 0.5, 0),
	Size = UDim2.fromOffset(64, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	Visible = false,
	Parent = gui,
}, {
	create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Right }),
})
local usedLabel = create("TextLabel", {
	Size = UDim2.fromOffset(64, 22),
	BackgroundTransparency = 1,
	Font = Enum.Font.SpecialElite,
	Text = "",
	TextSize = 15,
	TextColor3 = INK,
	TextStrokeTransparency = 0.5,
	AutoLocalize = false,
	LayoutOrder = 0,
	Parent = bar,
})

local SHORT = { EnergyBar = "Energy\nBar", Coffee = "Coffee", MintGum = "Mint\nGum", GummyBears = "Gummy\nBears", XRayGlasses = "X-Ray" }
local buttons = {} -- [id] = { button, count, timer }
local useRemote = shop:WaitForChild("UseSnack")
local using = false

local function items()
	local raw = player:GetAttribute("ShopData")
	local ok, data = pcall(function()
		return HttpService:JSONDecode(raw or "{}")
	end)
	return ok and type(data) == "table" and type(data.Items) == "table" and data.Items or {}
end

local function useSnack(id)
	if using then
		return
	end
	using = true
	local ok, ok2, text = pcall(useRemote.InvokeServer, useRemote, id)
	using = false
	if not ok then
		notice("Something went wrong.", 3)
	elseif text then
		notice(text, ok2 and 4 or 3)
	end
end

local function refreshBar()
	local owned = items()
	local used = player:GetAttribute("SnacksUsed") or 0
	local any = false
	for index, item in ShopCatalog.ITEMS do
		local count = owned[item.id] or 0
		local entry = buttons[item.id]
		if count > 0 or isActive(item.id) then
			any = true
			if not entry then
				local button = create("TextButton", {
					Name = item.id,
					Size = UDim2.fromOffset(64, 64),
					BackgroundColor3 = DARK,
					BackgroundTransparency = 0.2,
					AutoButtonColor = true,
					Font = Enum.Font.SpecialElite,
					Text = SHORT[item.id] or item.title,
					TextSize = 13,
					TextWrapped = true,
					TextColor3 = INK,
					AutoLocalize = false,
					LayoutOrder = index,
					Parent = bar,
				}, {
					create("UICorner", { CornerRadius = UDim.new(0, 10) }),
					create("UIStroke", { Color = ACCENT, Thickness = 1.5, Transparency = 0.3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
				})
				local countLabel = create("TextLabel", {
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, -4, 0, 2),
					Size = UDim2.fromOffset(24, 16),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Right,
					TextColor3 = ACCENT,
					AutoLocalize = false,
					Parent = button,
				})
				local keyLabel = create("TextLabel", {
					Position = UDim2.fromOffset(5, 2),
					Size = UDim2.fromOffset(16, 16),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					Text = UserInputService.KeyboardEnabled and tostring(index) or "",
					TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextColor3 = Color3.fromRGB(170, 150, 130),
					AutoLocalize = false,
					Parent = button,
				})
				local timer = create("Frame", {
					AnchorPoint = Vector2.new(0, 1),
					Position = UDim2.new(0, 0, 1, 0),
					Size = UDim2.new(0, 0, 0, 4),
					BackgroundColor3 = ACCENT,
					BorderSizePixel = 0,
					Parent = button,
				})
				local id = item.id
				button.Activated:Connect(function()
					useSnack(id)
				end)
				entry = { button = button, count = countLabel, key = keyLabel, timer = timer }
				buttons[item.id] = entry
			end
			entry.count.Text = "×" .. count
			local blocked = used >= MAX_SNACKS or count <= 0
			entry.button.TextTransparency = blocked and not isActive(item.id) and 0.55 or 0
		elseif entry then
			entry.button:Destroy()
			buttons[item.id] = nil
		end
	end
	usedLabel.Text = used .. " / " .. MAX_SNACKS
	bar.Visible = any and not player:GetAttribute("GameOver")
end
player:GetAttributeChangedSignal("ShopData"):Connect(refreshBar)
player:GetAttributeChangedSignal("SnacksUsed"):Connect(refreshBar)
player:GetAttributeChangedSignal("GameOver"):Connect(refreshBar)
refreshBar()

UserInputService.InputBegan:Connect(function(input, processed)
	if processed or UserInputService:GetFocusedTextBox() or not bar.Visible then
		return
	end
	local keys = { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four, Enum.KeyCode.Five }
	local index = table.find(keys, input.KeyCode)
	local item = index and ShopCatalog.ITEMS[index]
	if item and buttons[item.id] then
		useSnack(item.id)
	end
end)

------------------------------------------------------------------ Schneller laufen (Energy Bar, Coffee)
-- Das Spiel setzt WalkSpeed selbst (Gehen, Schleichen, Stehenbleiben). Hier wird dieser Wert
-- gemerkt und nur mal genommen; 0 bleibt 0.
local base, applied, speedHumanoid
local function speedFactor()
	local factor = 1
	for id, value in SPEED do
		if isActive(id) then
			factor = math.max(factor, value)
		end
	end
	return factor
end
local function applySpeed()
	local humanoid = speedHumanoid
	if not (humanoid and humanoid.Parent and base) then
		return
	end
	local wanted = base * speedFactor()
	if math.abs(humanoid.WalkSpeed - wanted) > 0.01 then
		applied = wanted
		humanoid.WalkSpeed = wanted
	end
end
local function watchHumanoid(character)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if not humanoid then
		return
	end
	speedHumanoid = humanoid
	base, applied = humanoid.WalkSpeed, nil
	humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
		if speedHumanoid ~= humanoid then
			return
		end
		if applied == nil or math.abs(humanoid.WalkSpeed - applied) > 0.01 then
			base = humanoid.WalkSpeed -- neuer Wert vom Spiel
			applied = nil
			applySpeed()
		end
	end)
end
player.CharacterAdded:Connect(watchHumanoid)
if player.Character then
	task.spawn(watchHumanoid, player.Character)
end

------------------------------------------------------------------ Hervorheben (Röntgenbrille, Supervision)
local highlights = {} -- [Instance] = Highlight
local function setHighlight(target, kind)
	local existing = highlights[target]
	if kind == nil then
		if existing then
			existing:Destroy()
			highlights[target] = nil
		end
		return
	end
	if existing and existing:GetAttribute("Kind") == kind then
		return
	end
	if existing then
		existing:Destroy()
	end
	local enemy = kind == "enemy"
	local highlight = create("Highlight", {
		Adornee = target,
		DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
		FillColor = enemy and Color3.fromRGB(200, 30, 30) or Color3.fromRGB(255, 220, 140),
		FillTransparency = enemy and 0.75 or 0.85,
		OutlineColor = enemy and Color3.fromRGB(255, 60, 50) or Color3.fromRGB(255, 230, 170),
		OutlineTransparency = 0,
		Parent = target, -- nur auf diesem Computer (wird nicht übertragen)
	})
	highlight:SetAttribute("Kind", kind)
	highlights[target] = highlight
end

-- alle ProximityPrompts merken (für Supervision und den Pfeil)
local prompts = {}
local function track(item)
	if item:IsA("ProximityPrompt") then
		prompts[item] = true
	end
end
for _, item in workspace:GetDescendants() do
	track(item)
end
workspace.DescendantAdded:Connect(track)
workspace.DescendantRemoving:Connect(function(item)
	prompts[item] = nil
end)

local function promptPosition(prompt)
	local parent = prompt.Parent
	if parent and parent:IsA("Attachment") then
		return parent.WorldPosition, parent.Parent
	elseif parent and parent:IsA("BasePart") then
		return parent.Position, parent
	elseif parent and parent:IsA("Model") then
		return parent:GetPivot().Position, parent
	end
	return nil
end

local function enemyModels()
	local list = {}
	for _, item in workspace:GetDescendants() do
		if item:IsA("Model") and ENEMIES[item.Name] and not Players:GetPlayerFromCharacter(item) then
			table.insert(list, item)
		end
	end
	return list
end

------------------------------------------------------------------ Pfeil (Gummibärchen)
local arrow = create("Frame", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 120),
	Size = UDim2.fromOffset(120, 84),
	BackgroundTransparency = 1,
	Visible = false,
	Parent = gui,
})
local arrowSign = create("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.36),
	Size = UDim2.fromOffset(56, 56),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBold,
	Text = "↑",
	TextSize = 52,
	TextColor3 = ACCENT,
	TextStrokeTransparency = 0.3,
	AutoLocalize = false,
	Parent = arrow,
})
local arrowText = create("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.fromScale(0.5, 1),
	Size = UDim2.new(1, 0, 0, 22),
	BackgroundTransparency = 1,
	Font = Enum.Font.SpecialElite,
	Text = "",
	TextSize = 16,
	TextColor3 = INK,
	TextStrokeTransparency = 0.4,
	AutoLocalize = false,
	Parent = arrow,
})

local function nearestGoal(from)
	local best, bestDistance
	for prompt in prompts do
		if prompt.Enabled and prompt:IsDescendantOf(workspace) and not NOT_A_GOAL[prompt.ActionText] then
			local position = promptPosition(prompt)
			if position then
				local distance = (position - from).Magnitude
				if distance < 250 and (not bestDistance or distance < bestDistance) then
					best, bestDistance = position, distance
				end
			end
		end
	end
	return best, bestDistance
end

------------------------------------------------------------------ Partner wiederbeleben
local friendButton = create("TextButton", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 120),
	Size = UDim2.fromOffset(300, 52),
	BackgroundColor3 = Color3.fromRGB(70, 18, 14),
	Font = Enum.Font.SpecialElite,
	Text = "",
	TextSize = 20,
	TextColor3 = INK,
	AutoLocalize = false,
	Visible = false,
	Parent = gui,
}, {
	create("UICorner", { CornerRadius = UDim.new(0, 10) }),
	create("UIStroke", { Color = ACCENT, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
})
local friendTarget
friendButton.Activated:Connect(function()
	if friendTarget then
		shop:WaitForChild("ReviveFriend"):FireServer(friendTarget)
	end
end)
local function refreshFriend()
	friendTarget = nil
	if not player:GetAttribute("GameOver") then
		for _, other in Players:GetPlayers() do
			if other ~= player and other:GetAttribute("GameOver") then
				friendTarget = other
				break
			end
		end
	end
	if friendTarget then
		local count = player:GetAttribute("Revives") or 0
		friendButton.Text = "Revive " .. friendTarget.DisplayName .. "  ·  " .. (count > 0 and ("1 of your " .. count) or ("R$ " .. tostring(shop:GetAttribute("ReviveRobux") or 30)))
	end
	friendButton.Visible = friendTarget ~= nil
end
local function watchPlayer(other)
	other:GetAttributeChangedSignal("GameOver"):Connect(refreshFriend)
end
for _, other in Players:GetPlayers() do
	watchPlayer(other)
end
Players.PlayerAdded:Connect(watchPlayer)
Players.PlayerRemoving:Connect(function()
	task.defer(refreshFriend)
end)
player:GetAttributeChangedSignal("Revives"):Connect(refreshFriend)
refreshFriend()

------------------------------------------------------------------ Starkes Handylicht
local function strengthen(light)
	if light:IsA("SpotLight") and light.Name == "PhoneLight" and not light:GetAttribute("Strong") then
		local part = light.Parent
		-- nur das eigene Licht (liegt als Teil "PhoneLight" direkt im workspace)
		if part and part.Name == "PhoneLight" and part.Parent == workspace then
			light:SetAttribute("Strong", true)
			light.Range = math.max(light.Range, 70)
			light.Angle = math.max(light.Angle, 75)
			light.Brightness = light.Brightness * 1.4
		end
	end
end
local function strongLightOn()
	if not player:GetAttribute("PerkStrongLight") then
		return
	end
	for _, item in workspace:GetChildren() do
		if item.Name == "PhoneLight" then
			for _, light in item:GetChildren() do
				strengthen(light)
			end
		end
	end
end
workspace.DescendantAdded:Connect(function(item)
	if player:GetAttribute("PerkStrongLight") and item:IsA("SpotLight") then
		task.defer(strengthen, item)
	end
end)
player:GetAttributeChangedSignal("PerkStrongLight"):Connect(strongLightOn)
strongLightOn()

------------------------------------------------------------------ Jede Viertelsekunde
local lastEnemyScan = 0
local enemies = {}
local wasActive = {}
while true do
	task.wait(0.25)
	local t = now()
	-- Snack-Zeitbalken und Ende einer Wirkung
	for id, entry in buttons do
		local left = activeUntil(id) - t
		local total = DURATION[id] or 1
		entry.timer.Size = UDim2.new(math.clamp(left / total, 0, 1), 0, 0, 4)
	end
	local anyChanged = false
	for _, item in ShopCatalog.ITEMS do
		local active = isActive(item.id)
		if active ~= (wasActive[item.id] or false) then
			wasActive[item.id] = active
			anyChanged = true
			if not active then
				notice(item.title .. " wore off.", 2.5)
			end
		end
	end
	if anyChanged then
		refreshBar()
		applySpeed()
	end

	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local camera = workspace.CurrentCamera
	local here = root and root.Position or (camera and camera.CFrame.Position)
	local gameOver = player:GetAttribute("GameOver")

	-- Röntgenbrille: Feinde rot durch Wände
	local xray = isActive("XRayGlasses") and not gameOver
	if xray then
		if t - lastEnemyScan > 1.5 then
			lastEnemyScan = t
			enemies = enemyModels()
		end
	else
		enemies = {}
	end
	local wantEnemy = {}
	for _, model in enemies do
		if model.Parent then
			wantEnemy[model] = true
		end
	end

	-- Supervision: Dinge zum Mitnehmen in der Nähe leuchten
	local wantItem = {}
	if player:GetAttribute("PerkSupervision") and here and not gameOver then
		for prompt in prompts do
			if prompt.Enabled and PICKUP_ACTIONS[prompt.ActionText] and prompt:IsDescendantOf(workspace) then
				local position, target = promptPosition(prompt)
				if position and target and (position - here).Magnitude <= SUPERVISION_RANGE then
					wantItem[target] = true
				end
			end
		end
	end
	for target in highlights do
		if not wantEnemy[target] and not wantItem[target] then
			setHighlight(target, nil)
		end
	end
	for target in wantItem do
		setHighlight(target, "item")
	end
	for target in wantEnemy do
		setHighlight(target, "enemy")
	end

	-- Gummibärchen: Pfeil zum nächsten Ding, das man braucht
	if isActive("GummyBears") and here and camera and not gameOver then
		local goal, distance = nearestGoal(here)
		if goal then
			local look = camera.CFrame.LookVector
			local to = goal - here
			local angle = math.atan2(to.X, to.Z) - math.atan2(look.X, look.Z)
			arrowSign.Rotation = -math.deg(angle)
			arrowText.Text = math.floor(distance + 0.5) .. " studs"
		else
			arrowSign.Rotation = 0
			arrowText.Text = "Nothing nearby"
		end
		arrow.Visible = not friendButton.Visible
	else
		arrow.Visible = false
	end
end
