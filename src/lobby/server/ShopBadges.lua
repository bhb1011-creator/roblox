-- Abzeichen aus den Packs (Golden Pack: GOLD, Sarp VIP Pack: SARP VIP, Everything: beide) als
-- kleines Schild über dem Kopf in der Lobby. Liest das Attribut ShopData (PlayerData).
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local ShopBadges = {}

local GOLD = Color3.fromRGB(236, 190, 84)
local VIP = Color3.fromRGB(214, 70, 60)

local function badgesOf(player)
	local ok, data = pcall(function()
		return HttpService:JSONDecode(player:GetAttribute("ShopData") or "{}")
	end)
	local owned = ok and type(data) == "table" and type(data.Owned) == "table" and data.Owned or {}
	local list = {}
	if owned.GoldenPack or owned.Everything then
		table.insert(list, { "GOLD", GOLD })
	end
	if owned.SarpVip or owned.Everything then
		table.insert(list, { "SARP VIP", VIP })
	elseif owned.SportsCar then
		-- Sportwagen besitzen = VIP-Buchten auf dem Parkplatz; so sieht man es am Namen
		table.insert(list, { "VIP", GOLD })
	end
	return list
end

local function refresh(player)
	local character = player.Character
	local head = character and character:FindFirstChild("Head")
	if not head then
		return
	end
	local old = head:FindFirstChild("ShopBadge")
	if old then
		old:Destroy()
	end
	local list = badgesOf(player)
	if #list == 0 then
		return
	end
	local board = Instance.new("BillboardGui")
	board.Name = "ShopBadge"
	board.Size = UDim2.fromOffset(#list * 96, 26)
	board.StudsOffset = Vector3.new(0, 2.6, 0)
	board.MaxDistance = 60
	board.LightInfluence = 0
	board.AlwaysOnTop = false
	local row = Instance.new("UIListLayout")
	row.FillDirection = Enum.FillDirection.Horizontal
	row.HorizontalAlignment = Enum.HorizontalAlignment.Center
	row.Padding = UDim.new(0, 6)
	row.Parent = board
	for _, badge in list do
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromOffset(88, 24)
		label.BackgroundColor3 = Color3.fromRGB(20, 16, 14)
		label.BackgroundTransparency = 0.15
		label.Font = Enum.Font.GothamBold
		label.Text = "★ " .. badge[1]
		label.TextSize = 13
		label.TextColor3 = badge[2]
		label.AutoLocalize = false
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 12)
		corner.Parent = label
		local stroke = Instance.new("UIStroke")
		stroke.Color = badge[2]
		stroke.Thickness = 1.5
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Parent = label
		label.Parent = board
	end
	board.Parent = head
end

function ShopBadges.init()
	local function watch(player)
		player.CharacterAdded:Connect(function(character)
			character:WaitForChild("Head", 10)
			refresh(player)
		end)
		player:GetAttributeChangedSignal("ShopData"):Connect(function()
			refresh(player)
		end)
		refresh(player)
	end
	Players.PlayerAdded:Connect(watch)
	for _, player in Players:GetPlayers() do
		task.spawn(watch, player)
	end
end

return ShopBadges
