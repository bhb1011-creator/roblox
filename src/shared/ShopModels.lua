-- Kleine gebaute Modelle für die Kiosk-Waren: Snacks, Brille, Erste-Hilfe-Koffer (Revive), Kartons.
-- Dieselben Modelle stehen im Kiosk-Regal (Lobby) und in der Vorschau im Kiosk-Menü.
--   ShopModels.snack(parent, id, origin, scale)
--   ShopModels.revive(parent, amount, origin, scale)
--   ShopModels.box(parent, origin, scale, seed)
-- origin = CFrame der Modellmitte, scale = Größe (1 = Vorschau, ca. 0.4 = Regal).
local ShopModels = {}

local WHITE = Color3.fromRGB(240, 236, 228)
local KIT_RED = Color3.fromRGB(176, 40, 40)

local function builder(parent, origin, scale)
	origin = origin or CFrame.new()
	scale = scale or 1
	return function(size, cf, color, material, shape)
		local part = Instance.new("Part")
		part.Size = size * scale
		part.CFrame = origin * (CFrame.new(cf.Position * scale) * cf.Rotation)
		part.Color = color
		part.Material = material or Enum.Material.SmoothPlastic
		part.Shape = shape or Enum.PartType.Block
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CastShadow = scale >= 0.8 -- im Regal keine Schatten (viele kleine Teile)
		part.Parent = parent
		return part
	end
end

local SNACK_COLORS = {
	EnergyBar = Color3.fromRGB(190, 60, 44),
	Coffee = Color3.fromRGB(230, 225, 215),
	MintGum = Color3.fromRGB(90, 170, 140),
	GummyBears = Color3.fromRGB(230, 170, 60),
	XRayGlasses = Color3.fromRGB(40, 40, 46),
}

function ShopModels.snack(parent, id, origin, scale)
	local block = builder(parent, origin, scale)
	local color = SNACK_COLORS[id] or Color3.fromRGB(200, 160, 90)
	if id == "EnergyBar" then
		block(Vector3.new(3, 0.5, 1.2), CFrame.Angles(0, math.rad(20), math.rad(8)), color)
		block(Vector3.new(1, 0.52, 1.22), CFrame.Angles(0, math.rad(20), math.rad(8)), Color3.fromRGB(240, 220, 170))
	elseif id == "Coffee" then
		block(Vector3.new(2, 1.4, 1.4), CFrame.Angles(0, 0, math.rad(90)), color, nil, Enum.PartType.Cylinder)
		block(Vector3.new(0.2, 1.5, 1.5), CFrame.new(0, 1.05, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(60, 40, 30), nil, Enum.PartType.Cylinder)
		block(Vector3.new(0.6, 1.42, 1.42), CFrame.new(0, -0.1, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(150, 100, 60), Enum.Material.Cardboard, Enum.PartType.Cylinder)
	elseif id == "MintGum" then
		block(Vector3.new(2, 1.3, 0.5), CFrame.Angles(0, math.rad(-20), 0), color)
		block(Vector3.new(2.02, 0.35, 0.52), CFrame.new(0, 0.3, 0) * CFrame.Angles(0, math.rad(-20), 0), Color3.fromRGB(235, 245, 240))
	elseif id == "GummyBears" then
		block(Vector3.new(2, 2.4, 0.8), CFrame.new(), color, Enum.Material.Plastic)
		for i, c in { Color3.fromRGB(200, 40, 40), Color3.fromRGB(60, 160, 60), Color3.fromRGB(240, 200, 40) } do
			block(Vector3.new(0.5, 0.5, 0.5), CFrame.new(-0.9 + i * 0.45, -1.35, -0.6), c, Enum.Material.Glass, Enum.PartType.Ball)
		end
	elseif id == "XRayGlasses" then
		for _, x in { -0.7, 0.7 } do
			block(Vector3.new(0.12, 1, 1), CFrame.new(x, 0, 0) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(120, 230, 160), Enum.Material.Neon, Enum.PartType.Cylinder)
			block(Vector3.new(0.1, 1.15, 1.15), CFrame.new(x, 0, 0.04) * CFrame.Angles(0, math.rad(90), 0), color, Enum.Material.Metal, Enum.PartType.Cylinder)
		end
		block(Vector3.new(0.5, 0.12, 0.12), CFrame.new(0, 0.2, 0), color, Enum.Material.Metal)
	end
end

-- ein Erste-Hilfe-Koffer: roter Koffer, weißes Kreuz vorne, hinten und oben, dunkler Griff
local function kit(block, at)
	block(Vector3.new(2, 1.3, 1), at, KIT_RED)
	-- Kreuz: senkrechter und waagrechter Balken, etwas vor der Fläche (kein Flackern)
	for _, side in { -1, 1 } do
		local face = at * CFrame.new(0, 0, side * 0.53)
		block(Vector3.new(0.26, 0.86, 0.06), face, WHITE)
		block(Vector3.new(0.86, 0.26, 0.05), face, WHITE)
	end
	block(Vector3.new(0.5, 0.06, 0.16), at * CFrame.new(0, 0.68, 0), WHITE)
	block(Vector3.new(0.16, 0.05, 0.5), at * CFrame.new(0, 0.68, 0), WHITE)
	-- Griff oben
	for _, x in { -0.5, 0.5 } do
		block(Vector3.new(0.14, 0.3, 0.14), at * CFrame.new(x, 0.8, 0), Color3.fromRGB(40, 38, 40), Enum.Material.Metal)
	end
	block(Vector3.new(1.14, 0.14, 0.2), at * CFrame.new(0, 0.98, 0), Color3.fromRGB(40, 38, 40), Enum.Material.Metal)
end

-- 1 = ein Koffer, 3 = drei Koffer (zwei hinten schräg, einer vorne)
function ShopModels.revive(parent, amount, origin, scale)
	local block = builder(parent, origin, scale)
	if (amount or 1) <= 1 then
		kit(block, CFrame.Angles(0, math.rad(-15), 0))
		return
	end
	kit(block, CFrame.new(-1.15, 0, 0.6) * CFrame.Angles(0, math.rad(18), 0))
	kit(block, CFrame.new(1.15, 0, 0.6) * CFrame.Angles(0, math.rad(-18), 0))
	kit(block, CFrame.new(0, 0, -0.7))
end

-- schlichter Karton (Vorrat im Regal)
function ShopModels.box(parent, origin, scale, seed)
	local block = builder(parent, origin, scale)
	local shade = ((seed or 0) % 3) * 0.06
	local color = Color3.fromRGB(170, 128, 82):Lerp(Color3.fromRGB(110, 80, 50), shade)
	block(Vector3.new(2.6, 1.8, 1.9), CFrame.Angles(0, math.rad(((seed or 0) % 5) * 3 - 6), 0), color, Enum.Material.Cardboard)
end

return ShopModels
