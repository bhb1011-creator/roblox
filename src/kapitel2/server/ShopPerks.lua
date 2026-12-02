-- Was man im Shop (Lobby) gekauft hat, wirkt hier im Spiel. Gestartet von ShopPerksStart.server.lua,
-- benutzt von Kapitel2.lua (Herzen, Wiederbelebung), Escape.lua (Kaugummi), Kapitel3.lua (Münzen am
-- Ende), SarpStage2.lua (Sarp-Skin) und Wagners.lua (Familie in Gold).
--
-- Daten: Shared/PlayerData (derselbe DataStore wie in der Lobby). Am Spieler stehen danach:
--   MaxHearts (2, mit Pass „3 Hearts“ 3), PerkDoubleCoins, PerkStrongLight, PerkSupervision,
--   PlayerSkin, Coins, Revives, ShopData (JSON) und PerksReady = true.
-- Snacks: höchstens 3 pro Runde (Attribut SnacksUsed). Ein benutzter Snack setzt Snack_<id> =
--   Endzeit (workspace:GetServerTimeNow()); die Wirkung zeigt ShopPerks.client.lua.
-- Wiederbelebung: eigene gekaufte Revives zuerst, sonst Kauf für 30 R$ (auch für den Partner).
-- In Studio ohne DataStore gibt es zum Testen je 2 Snacks und 1 Revive (nicht gespeichert).
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local ShopCatalog = require(Shared.ShopCatalog)
local PlayerData = require(Shared.PlayerData)
local Skins = require(Shared.Skins)
local Outfit = require(Shared.Outfit)

local ShopPerks = {}

ShopPerks.MAX_SNACKS = 3
-- Wirkung und Dauer der Snacks (Texte im Shop: ShopCatalog.ITEMS)
ShopPerks.SNACKS = {
	EnergyBar = { seconds = 20, speed = 1.2 },
	Coffee = { seconds = 60, speed = 1.1 },
	MintGum = { seconds = 60 },
	GummyBears = { seconds = 20 },
	XRayGlasses = { seconds = 30 },
}

local remotes -- ReplicatedStorage.GameShop
local reviveHandler -- function(player): belebt wieder (kommt aus Kapitel2.lua)
local pendingFriend = {} -- [Käufer] = Spieler, den er gerade wiederbeleben will
local busy = {}
local started = false

local function now()
	return workspace:GetServerTimeNow()
end

local function notice(player, text)
	if remotes and player.Parent then
		remotes.Notice:FireClient(player, text)
	end
end

-- Revive-Produkte (Config.PRODUCTS mit field = "Revives"): productId -> Anzahl
local REVIVE_PRODUCTS = {}
local REVIVE_ONE
for _, product in Config.PRODUCTS do
	if product.field == "Revives" and product.id ~= 0 then
		REVIVE_PRODUCTS[product.id] = product.amount
		if product.amount == 1 then
			REVIVE_ONE = product.id
		end
	end
end

------------------------------------------------------------------ Abfragen für die Kapitel
function ShopPerks.maxHearts(player)
	return player:GetAttribute("MaxHearts") or ShopCatalog.MAX_HEARTS
end

-- Kaugummi: Sarp hört einen nur halb so weit
function ShopPerks.isQuiet(player)
	return (player:GetAttribute("Snack_MintGum") or 0) > now()
end

-- Sarp-Skin, den der erste Spieler (mit einem Sarp-Skin) trägt, sonst nil
function ShopPerks.sarpSkin()
	for _, player in Players:GetPlayers() do
		local data = PlayerData.get(player)
		local id = data and data.Equipped.Sarp
		if id and data.Owned[id] and Skins.has(id) then
			return id
		end
	end
	return nil
end

-- Golden Pack: Trägt jemand den goldenen Anzug, ist auch die Familie Wagner in Gold
function ShopPerks.familyGold()
	for _, player in Players:GetPlayers() do
		local data = PlayerData.get(player)
		if data and data.Equipped.Player == "GoldSuit" and data.Owned.GoldSuit then
			return true
		end
	end
	return false
end

-- kurz warten, bis die Daten der Spieler da sind (höchstens `timeout` Sekunden)
function ShopPerks.waitForPlayers(timeout)
	local start = os.clock()
	while os.clock() - start < (timeout or 5) do
		local players = Players:GetPlayers()
		local ready = #players > 0
		for _, player in players do
			if not player:GetAttribute("PerksReady") then
				ready = false
			end
		end
		if ready then
			return true
		end
		task.wait(0.2)
	end
	return false
end

function ShopPerks.setReviveHandler(fn)
	reviveHandler = fn
end

-- Ende geschafft: Münzen (mit Pass „2x Coins“ doppelt)
function ShopPerks.rewardWin(players)
	for _, player in players do
		if player.Parent then
			local amount = ShopCatalog.COINS_PER_WIN * (player:GetAttribute("PerkDoubleCoins") and 2 or 1)
			local ok = PlayerData.update(player, function(data)
				data.Coins += amount
				data.Wins = (type(data.Wins) == "number" and data.Wins or 0) + 1
				return true
			end)
			if ok then
				notice(player, "+" .. amount .. " coins for surviving the night!")
			else
				warn("ShopPerks: Münzen für " .. player.Name .. " konnten nicht gespeichert werden.")
			end
		end
	end
end

------------------------------------------------------------------ Laden
local function setMaxHearts(player, value)
	local before = ShopPerks.maxHearts(player)
	player:SetAttribute("MaxHearts", value)
	-- noch kein Herz verloren: gleich auf die neue Zahl
	local hearts = player:GetAttribute("Hearts")
	if hearts ~= nil and hearts == before and value > before and not player:GetAttribute("GameOver") then
		player:SetAttribute("Hearts", value)
	end
end

local function dressCharacter(player, character)
	local waited = 0
	while not (character:IsDescendantOf(workspace) and character:FindFirstChild("HumanoidRootPart")) and waited < 10 do
		waited += task.wait(0.1)
	end
	waited = 0
	while not player:GetAttribute("PerksReady") and waited < 15 do
		waited += task.wait(0.2)
	end
	if player.Character ~= character or character:GetAttribute("ShopDressed") or not character:IsDescendantOf(workspace) then
		return
	end
	character:SetAttribute("ShopDressed", true)
	local skinId = player:GetAttribute("PlayerSkin")
	if skinId then
		local skin = ShopCatalog.find(skinId)
		local ok, problem = pcall(Skins.apply, character, skinId, skin and skin.options)
		if not ok then
			warn("ShopPerks: Skin " .. tostring(skinId) .. " ging nicht: " .. tostring(problem))
		end
	end
	local data = PlayerData.get(player)
	if data then
		Outfit.dress(character, data.Equipped)
	end
end

local function loadPlayer(player)
	local ok, problem = pcall(PlayerData.load, player)
	if not ok then
		warn("ShopPerks: Spielerdaten von " .. player.Name .. " nicht geladen: " .. tostring(problem))
	end
	local data = PlayerData.get(player)
	if data and RunService:IsStudio() and player:GetAttribute("TestCoins") then
		-- Studio ohne DataStore: etwas zum Ausprobieren (wird nicht gespeichert)
		PlayerData.update(player, function(saved)
			for _, item in ShopCatalog.ITEMS do
				saved.Items[item.id] = math.max(saved.Items[item.id] or 0, 2)
			end
			saved.Revives = math.max(saved.Revives, 1)
			return true
		end)
	end
	-- Gamepässe: gespeicherter Besitz oder direkt bei Roblox nachfragen
	local owned = {}
	for _, pass in ShopCatalog.GAMEPASSES do
		local has = data and data.Owned[pass.id] == true
		if not has and pass.passId ~= 0 then
			local asked, result = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, player.UserId, pass.passId)
			has = asked and result == true
		end
		owned[pass.id] = has
	end
	if not player.Parent then
		return
	end
	setMaxHearts(player, owned.ThreeHearts and ShopCatalog.MAX_HEARTS_PASS or ShopCatalog.MAX_HEARTS)
	player:SetAttribute("PerkDoubleCoins", owned.DoubleCoins or nil)
	player:SetAttribute("PerkStrongLight", owned.StrongFlashlight or nil)
	player:SetAttribute("PerkSupervision", owned.Supervision or nil)
	player:SetAttribute("SnacksUsed", player:GetAttribute("SnacksUsed") or 0)
	player:SetAttribute("PerksReady", true)
end

------------------------------------------------------------------ Wiederbeleben
local function revive(target)
	if target.Parent and target:GetAttribute("GameOver") and reviveHandler then
		reviveHandler(target)
		return true
	end
	return false
end

-- eine gespeicherte Wiederbelebung des Spielers verbrauchen
local function useStoredRevive(player)
	local data = PlayerData.get(player)
	if not data or data.Revives <= 0 then
		return false
	end
	return PlayerData.update(player, function(saved)
		if saved.Revives <= 0 then
			return false, "none"
		end
		saved.Revives -= 1
		return true
	end) == true
end

local function requestRevive(buyer, target)
	if busy[buyer] then
		return
	end
	busy[buyer] = true
	if useStoredRevive(buyer) then
		revive(target)
		if buyer ~= target then
			notice(buyer, "You revived " .. target.DisplayName .. ".")
			notice(target, buyer.DisplayName .. " revived you!")
		end
	elseif REVIVE_ONE then
		pendingFriend[buyer] = target
		MarketplaceService:PromptProductPurchase(buyer, REVIVE_ONE)
	end
	busy[buyer] = nil
end

local function processReceipt(receipt)
	local amount = REVIVE_PRODUCTS[receipt.ProductId]
	if not amount then
		-- alle anderen Produkte schreibt die Lobby gut (Roblox fragt dort erneut nach)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local buyer = Players:GetPlayerByUserId(receipt.PlayerId)
	local target = buyer and pendingFriend[buyer]
	if not (target and target.Parent and target:GetAttribute("GameOver")) then
		target = buyer and buyer:GetAttribute("GameOver") and buyer or nil
	end
	local useNow = false
	local saved = PlayerData.grantReceipt(receipt.PlayerId, receipt.PurchaseId, function(data)
		-- eine gleich benutzen (wenn jemand wartet), den Rest aufheben
		useNow = target ~= nil
		data.Revives += useNow and amount - 1 or amount
	end)
	if not saved then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	if buyer then
		pendingFriend[buyer] = nil
	end
	if useNow and revive(target) then
		if buyer and buyer ~= target then
			notice(buyer, "You revived " .. target.DisplayName .. ".")
			notice(target, buyer.DisplayName .. " revived you!")
		end
	elseif buyer then
		notice(buyer, amount == 1 and "You got a revive." or ("You got " .. amount .. " revives."))
	end
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

------------------------------------------------------------------ Snacks
local function useSnack(player, id)
	local effect = type(id) == "string" and ShopPerks.SNACKS[id]
	local item = effect and ShopCatalog.find(id)
	if not item then
		return false, "That's not a snack."
	end
	if busy[player] then
		return false, "Please wait a moment."
	end
	if player:GetAttribute("GameOver") then
		return false, "Not now."
	end
	local used = player:GetAttribute("SnacksUsed") or 0
	if used >= ShopPerks.MAX_SNACKS then
		return false, "You can only use " .. ShopPerks.MAX_SNACKS .. " snacks per round."
	end
	if (player:GetAttribute("Snack_" .. id) or 0) > now() then
		return false, item.title .. " is still working."
	end
	busy[player] = true
	local ok, reason = PlayerData.update(player, function(data)
		if (data.Items[id] or 0) <= 0 then
			return false, "You have no " .. item.title .. " left."
		end
		data.Items[id] -= 1
		return true
	end)
	busy[player] = nil
	if not ok then
		return false, reason or "Something went wrong."
	end
	player:SetAttribute("SnacksUsed", used + 1)
	player:SetAttribute("Snack_" .. id, now() + effect.seconds)
	return true, item.title .. ": " .. item.description
end

------------------------------------------------------------------ Start
function ShopPerks.init()
	if started then
		return
	end
	started = true
	remotes = Instance.new("Folder")
	remotes.Name = "GameShop"
	local useRemote = Instance.new("RemoteFunction")
	useRemote.Name = "UseSnack"
	useRemote.Parent = remotes
	local reviveRemote = Instance.new("RemoteEvent")
	reviveRemote.Name = "Revive" -- Game Over: sich selbst wiederbeleben
	reviveRemote.Parent = remotes
	local friendRemote = Instance.new("RemoteEvent")
	friendRemote.Name = "ReviveFriend" -- den Partner wiederbeleben
	friendRemote.Parent = remotes
	local noticeRemote = Instance.new("RemoteEvent")
	noticeRemote.Name = "Notice"
	noticeRemote.Parent = remotes
	remotes:SetAttribute("ReviveRobux", ShopCatalog.REVIVE_ROBUX)
	remotes.Parent = ReplicatedStorage

	useRemote.OnServerInvoke = useSnack
	reviveRemote.OnServerEvent:Connect(function(player)
		if player:GetAttribute("GameOver") then
			requestRevive(player, player)
		end
	end)
	friendRemote.OnServerEvent:Connect(function(player, target)
		if typeof(target) == "Instance" and target:IsA("Player") and target ~= player and target:GetAttribute("GameOver") and not player:GetAttribute("GameOver") then
			requestRevive(player, target)
		end
	end)
	MarketplaceService.PromptProductPurchaseFinished:Connect(function(userId, _, purchased)
		local player = Players:GetPlayerByUserId(userId)
		if player and not purchased then
			pendingFriend[player] = nil
		end
	end)
	MarketplaceService.ProcessReceipt = processReceipt

	local function onPlayer(player)
		player.CharacterAdded:Connect(function(character)
			dressCharacter(player, character)
		end)
		if player.Character then
			task.spawn(dressCharacter, player, player.Character)
		end
		loadPlayer(player)
	end
	Players.PlayerAdded:Connect(onPlayer)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayer, player)
	end
	Players.PlayerRemoving:Connect(function(player)
		pendingFriend[player] = nil
		busy[player] = nil
		for buyer, target in pendingFriend do
			if target == player then
				pendingFriend[buyer] = nil
			end
		end
		PlayerData.unload(player)
	end)
end

return ShopPerks
