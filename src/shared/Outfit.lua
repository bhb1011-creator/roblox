-- Kleidung aus dem Shop an eine Figur hängen (Modelle: ReplicatedStorage.Shop.Kleidung.<id>).
--   Outfit.wear(model, id, weld)      -- ein Teil; weld = true für echte Spielfiguren, die laufen
--   Outfit.dress(character, equipped) -- alles, was der Spieler trägt (equipped[slot] = id)
-- Ohne weld (Anprobe im Shop) wird nur verankert hingestellt. Mit weld hängt jedes Teil fest am
-- passenden Körperteil (Kopf, Oberkörper, Hand) und wiegt nichts.
-- Schuhe sind EIN Modell für beide Füße – an einer laufenden Figur sähe das falsch aus. Dort
-- werden stattdessen die Füße selbst zu braunem Leder.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ShopCatalog = require(script.Parent.ShopCatalog)

local Outfit = {}

Outfit.SLOTS = { "Head", "Face", "Neck", "Back", "Jacket", "Hands", "Feet" }

local function template(id)
	local folder = ReplicatedStorage:FindFirstChild("Shop") and ReplicatedStorage.Shop:FindFirstChild("Kleidung")
	return folder and folder:FindFirstChild(id)
end

function Outfit.has(id)
	return template(id) ~= nil
end

function Outfit.wear(model, id, weld)
	local item = ShopCatalog.find(id)
	local source = template(id)
	local root = model:FindFirstChild("HumanoidRootPart")
	local head = model:FindFirstChild("Head")
	if not (item and source and root and head) then
		return
	end
	local rot = root.CFrame.Rotation
	local headTop = head.Position.Y + head.Size.Y * 0.5
	local headBottom = head.Position.Y - head.Size.Y * 0.42
	local lower = model:FindFirstChild("LowerTorso")
	local hip = lower and (lower.Position.Y - lower.Size.Y * 0.2) or headBottom - 2
	local front = root.CFrame.LookVector -- Blickrichtung der Figur
	local torso = model:FindFirstChild("UpperTorso") or root
	local function place(name, size, cf, holder)
		local part = source:Clone()
		part.Name = "Try_" .. name
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.Size = size
		part.CFrame = cf
		if weld then
			part.Name = "Outfit_" .. name
			part.Anchored = false
			part.Massless = true
			part.CastShadow = false
			local joint = Instance.new("WeldConstraint")
			joint.Part0 = holder
			joint.Part1 = part
			joint.Parent = part
		else
			part.Anchored = true
		end
		part.Parent = model
		return part
	end
	local function scaledTo(axis, value)
		local s = source.Size
		return s * (value / s[axis])
	end
	local headWidth = math.min(head.Size.X, head.Size.Z) * 1.1
	if item.slot == "Head" then
		local size = scaledTo("X", headWidth * (id == "Headlamp" and 1.08 or 1.18))
		local y = id == "Headlamp" and (head.Position.Y + head.Size.Y * 0.12) or (headTop - size.Y * 0.42)
		place(id, size, CFrame.new(head.Position.X, y, head.Position.Z) * rot, head)
	elseif item.slot == "Face" then
		local size = scaledTo("X", headWidth * 1.02)
		local pos = head.Position + Vector3.new(0, head.Size.Y * 0.08, 0) + front * (head.Size.Z * 0.36)
		place(id, size, CFrame.new(pos) * rot, head)
	elseif item.slot == "Neck" then
		local size = scaledTo("X", headWidth * 1.8)
		local pos = Vector3.new(head.Position.X, headBottom - size.Y * 0.35, head.Position.Z) + front * 0.1
		place(id, size, CFrame.new(pos) * rot, torso)
	elseif item.slot == "Back" then
		local size = scaledTo("Y", (headBottom - hip) * 0.85)
		local center = torso.Position
		local pos = Vector3.new(center.X, (headBottom + hip) / 2, center.Z) - front * (0.35 + size.Z * 0.45)
		place(id, size, CFrame.new(pos) * rot, torso)
	elseif item.slot == "Jacket" then
		local size = scaledTo("Y", (headBottom - hip) * 1.18)
		local center = torso.Position
		place(id, size, CFrame.new(center.X, (headBottom + hip) / 2 - size.Y * 0.04, center.Z) * rot, torso)
	elseif item.slot == "Hands" then
		for _, side in { "Left", "Right" } do
			local hand = model:FindFirstChild(side .. "Hand")
			if hand then
				local size = scaledTo("Y", hand.Size.Y * 1.15)
				place(id .. side, size, CFrame.new(hand.Position) * rot, hand)
			end
		end
	elseif item.slot == "Feet" then
		local left, right = model:FindFirstChild("LeftFoot"), model:FindFirstChild("RightFoot")
		if not (left and right) then
			return
		end
		if weld then
			for _, foot in { left, right } do
				local look = foot:FindFirstChildOfClass("SurfaceAppearance")
				if look then
					look:Destroy()
				end
				foot.Color = Color3.fromRGB(78, 52, 34)
				foot.Material = Enum.Material.Leather
			end
			return
		end
		local span = (left.Position - right.Position).Magnitude + math.max(left.Size.X, right.Size.X)
		local size = scaledTo("X", span * 1.05)
		local bottom = math.min(left.Position.Y - left.Size.Y / 2, right.Position.Y - right.Size.Y / 2)
		local mid = (left.Position + right.Position) / 2
		place(id, size, CFrame.new(mid.X, bottom + size.Y / 2, mid.Z) * rot)
	end
end

-- Alles anziehen, was in `equipped` steht (nur Kleidung, keine Anzüge). Gibt die Anzahl zurück.
function Outfit.dress(character, equipped)
	local count = 0
	for _, slot in Outfit.SLOTS do
		local id = type(equipped) == "table" and equipped[slot]
		local item = type(id) == "string" and ShopCatalog.find(id)
		if item and item.slot == slot then
			local ok, problem = pcall(Outfit.wear, character, id, true)
			if ok then
				count += 1
			else
				warn("Kleidung " .. id .. " konnte nicht angezogen werden: " .. tostring(problem))
			end
		end
	end
	return count
end

return Outfit
