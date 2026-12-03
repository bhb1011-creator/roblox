-- Testmenü (nur Studio, ganzes Spiel): Shop-Sachen vor dem Start auswählen und im Spiel ansehen.
-- Benutzt von spiel/client/TestMenu.client.lua (Knöpfe) und spiel/server/TestStart.server.lua.
-- Jede Zeile hat eine Liste von Möglichkeiten; ein Klick schaltet zur nächsten.
-- Gilt nur für diese Testsitzung, nichts wird gespeichert.
local ShopCatalog = require(script.Parent.ShopCatalog)

local TestShop = {}

local SLOT_TITLES = {
	Head = "Kopf",
	Face = "Gesicht",
	Neck = "Hals",
	Back = "Rücken",
	Jacket = "Jacke",
	Hands = "Hände",
	Feet = "Füße",
}

-- key = Feld in der Auswahl. kind: "car", "skin" (Equipped.Player / Equipped.Sarp),
-- "clothing" (Equipped[slot]) oder "pass" (an/aus).
TestShop.ROWS = {
	{ key = "Car", kind = "car", title = "Auto (Kapitel 1)", options = {
		{ id = "sports", title = "Sportwagen" },
		{ id = "normal", title = "Normales Auto" },
	} },
}

local function skinRow(slot, title)
	local options = { { id = "", title = "Normal" } }
	for _, skin in ShopCatalog.SKINS do
		if skin.slot == slot then
			table.insert(options, { id = skin.id, title = skin.title })
		end
	end
	table.insert(TestShop.ROWS, { key = slot, kind = "skin", title = title, options = options })
end
skinRow("Player", "Skin Spieler")
skinRow("Sarp", "Skin Sarp")

for _, slot in { "Head", "Face", "Neck", "Back", "Jacket", "Hands", "Feet" } do
	local options = { { id = "", title = "Nichts" } }
	for _, item in ShopCatalog.CLOTHING do
		if item.slot == slot then
			table.insert(options, { id = item.id, title = item.title })
		end
	end
	table.insert(TestShop.ROWS, { key = slot, kind = "clothing", title = SLOT_TITLES[slot], options = options })
end

for _, pass in ShopCatalog.GAMEPASSES do
	if pass.id ~= "VipCar" then -- wirkt nur in der Lobby
		table.insert(TestShop.ROWS, { key = pass.id, kind = "pass", title = pass.title, options = {
			{ id = "on", title = "An" },
			{ id = "off", title = "Aus" },
		} })
	end
end

function TestShop.row(key)
	for _, row in TestShop.ROWS do
		if row.key == key then
			return row
		end
	end
	return nil
end

-- prüft eine Auswahl vom Client: nur bekannte Zeilen und Möglichkeiten
function TestShop.clean(choice)
	if type(choice) ~= "table" then
		return nil
	end
	local result = {}
	for _, row in TestShop.ROWS do
		local value = choice[row.key]
		for _, option in row.options do
			if option.id == value then
				result[row.key] = value
			end
		end
	end
	return result
end

return TestShop
