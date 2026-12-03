-- Ganzes Spiel: Wo soll es losgehen? Nur in Roblox Studio wartet der Server auf die Wahl im
-- Testmenü (Taste O, erscheint beim Start von selbst). Im echten Spiel immer Kapitel 1.
-- Ergebnis: Attribut "StartChoice" an ReplicatedStorage. Kapitel 1 und Kapitel 2
-- (Main.server.lua) warten darauf.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local TestStarts = require(ReplicatedStorage.Shared:WaitForChild("TestStarts"))
local TestShop = require(ReplicatedStorage.Shared:WaitForChild("TestShop"))
local PlayerData = require(ReplicatedStorage.Shared:WaitForChild("PlayerData"))
local ShopCatalog = require(ReplicatedStorage.Shared:WaitForChild("ShopCatalog"))

local CHOOSE_TIME = 40 -- Sekunden; danach geht es normal ab Kapitel 1 los

local valid = {}
for _, entry in TestStarts do
	valid[entry.id] = true
end

local pick = Instance.new("RemoteEvent")
pick.Name = "TestMenuPick"
pick.Parent = ReplicatedStorage

local function choose(id)
	if ReplicatedStorage:GetAttribute("StartChoice") ~= nil then
		return
	end
	if id == "figuren" then
		task.spawn(require(script.Parent:WaitForChild("Figuren")).run)
	elseif id == "charaktere" then
		task.spawn(require(script.Parent:WaitForChild("Figuren")).runList)
	elseif id ~= "kapitel1" then
		Config.TEST_START_KAPITEL2 = id
	end
	print("Ganzes Spiel: Start bei „" .. (id == "" and "Kapitel 2 – Haustür" or id) .. "“")
	ReplicatedStorage:SetAttribute("StartChoice", id)
end

if not RunService:IsStudio() then
	choose("kapitel1")
	return
end

ReplicatedStorage:SetAttribute("TestMenu", true) -- Clients zeigen das Menü
if valid[Config.TEST_AUTOSTART or ""] and Config.TEST_AUTOSTART ~= "" then
	choose(Config.TEST_AUTOSTART)
	return
end
pick.OnServerEvent:Connect(function(_, id)
	if type(id) == "string" and valid[id] then
		choose(id)
	end
end)

-- Shop-Sachen (Spalte rechts im Testmenü): nur vor dem Start, nur für diese Sitzung
local deadline = math.huge
local shopPick = Instance.new("RemoteEvent")
shopPick.Name = "TestMenuShop"
shopPick.Parent = ReplicatedStorage
shopPick.OnServerEvent:Connect(function(player, choice)
	if ReplicatedStorage:GetAttribute("StartChoice") ~= nil then
		return
	end
	choice = TestShop.clean(choice)
	if not choice then
		return
	end
	deadline = os.clock() + CHOOSE_TIME -- wer aussucht, wird nicht vom Zeitablauf überrascht
	ReplicatedStorage:SetAttribute("TestCar", choice.Car)
	local waited = 0
	while player.Parent and not (PlayerData.get(player) and player:GetAttribute("PerksReady")) and waited < 15 do
		waited += task.wait(0.2)
	end
	local equipped = {}
	for _, row in TestShop.ROWS do
		local value = choice[row.key]
		if (row.kind == "skin" or row.kind == "clothing") and value and value ~= "" then
			equipped[row.key] = value
		end
	end
	PlayerData.setSessionEquipped(player, equipped)
	local function pass(id)
		return choice[id] ~= "off"
	end
	player:SetAttribute("MaxHearts", pass("ThreeHearts") and ShopCatalog.MAX_HEARTS_PASS or ShopCatalog.MAX_HEARTS)
	player:SetAttribute("PerkDoubleCoins", pass("DoubleCoins") or nil)
	player:SetAttribute("PerkStrongLight", pass("StrongFlashlight") or nil)
	player:SetAttribute("PerkSupervision", pass("Supervision") or nil)
	player:SetAttribute("TestShopApplied", (player:GetAttribute("TestShopApplied") or 0) + 1)
end)

-- Uhr läuft erst, wenn jemand da ist
task.spawn(function()
	while #Players:GetPlayers() == 0 do
		Players.PlayerAdded:Wait()
	end
	deadline = math.min(deadline, os.clock() + CHOOSE_TIME)
	while os.clock() < deadline do
		task.wait(0.5)
	end
	choose("kapitel1")
end)
