-- Lobby-Auto: dasselbe detaillierte Auto wie in Kapitel 1 (CutsceneCar, ohne Scheiben), nur in der
-- Farbe der Parkbucht. Vorne ist -Z (Blickrichtung von homeCFrame), der Fahrer sitzt links (-X).
-- Die Autos fahren nicht weg: beim Start wird der Bildschirm schwarz, dann kommt der Teleport.
-- Unsichtbare Wände halten Spieler draußen; die Sitze sind unsichtbare Seat-Teile auf den Polstern.
-- VIP-Bucht: statt des normalen Autos steht dort der Sportwagen (SportsCar, schwarz-gold).
local Parts = require(game:GetService("ReplicatedStorage").Shared.Parts)
local SportsCar = require(game:GetService("ReplicatedStorage").Shared.SportsCar)
local CutsceneCar = require(script.Parent.CutsceneCar)

local Car = {}

local KAPITEL1_PAINT = Color3.fromRGB(38, 52, 72) -- Lackfarbe in CutsceneCar
-- Maße für Kern, Wände und Sitze: normales Auto / Sportwagen
local SHAPES = {
	normal = { length = 15, width = 6.8, sill = 2.9, top = 5.8, seatX = 1.4, seatY = 1.75, seatZ = 1.25, seatSize = Vector3.new(1.15, 0.2, 1.7) },
	vip = { length = 16.5, width = 7.6, sill = 2.3, top = 5.3, seatX = 1.35, seatY = 1.5, seatZ = 1.0, seatSize = Vector3.new(1.15, 0.2, 1.4) },
}
local VIP_GOLD = Color3.fromRGB(255, 210, 120)
-- Lichter außen bleiben an; alles andere (Innenraum) leuchtet nur, wenn jemand sitzt
local OUTSIDE_LIGHTS = { Headlight = true, Taillight = true }

local function buildStatusSign(body, title, vip)
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "StatusSign"
	billboard.Size = UDim2.fromOffset(220, 96)
	billboard.StudsOffsetWorldSpace = Vector3.new(0, 9.5, 0)
	billboard.MaxDistance = 25 -- nur sichtbar, wenn man nah am Auto steht
	billboard.LightInfluence = 0
	billboard.Parent = body

	local panel = Instance.new("Frame")
	panel.Size = UDim2.fromScale(1, 1)
	panel.BackgroundColor3 = Color3.fromRGB(15, 12, 12)
	panel.BackgroundTransparency = 0.3
	panel.Parent = billboard
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = panel
	if vip then
		local stroke = Instance.new("UIStroke")
		stroke.Color = VIP_GOLD
		stroke.Thickness = 2
		stroke.Parent = panel
	end

	return {
		mode = Parts.text(panel, {
			Name = "Mode",
			Text = title,
			TextColor3 = vip and VIP_GOLD or Color3.fromRGB(255, 210, 120),
			Size = UDim2.new(1, -16, 0.4, 0),
			Position = UDim2.new(0, 8, 0.04, 0),
		}),
		count = Parts.text(panel, {
			Name = "Count",
			Text = "",
			Size = UDim2.new(1, -16, 0.26, 0),
			Position = UDim2.new(0, 8, 0.44, 0),
		}),
		status = Parts.text(panel, {
			Name = "Status",
			Text = "",
			Font = Enum.Font.Gotham,
			TextColor3 = Color3.fromRGB(210, 200, 190),
			Size = UDim2.new(1, -16, 0.22, 0),
			Position = UDim2.new(0, 8, 0.72, 0),
		}),
	}
end

local function sameColor(a, b)
	return math.abs(a.R - b.R) + math.abs(a.G - b.G) + math.abs(a.B - b.B) < 0.01
end

local function hull(model, name, size, cframe)
	return Parts.new("Part", {
		Name = name,
		Size = size,
		CFrame = cframe,
		Transparency = 1,
		Anchored = true,
		CanCollide = true,
		CanTouch = false,
		CanQuery = false,
		Parent = model,
	})
end

function Car.build(parent, homeCFrame, color, seatCount, name, title, plate, vip)
	local shape = vip and SHAPES.vip or SHAPES.normal
	local LENGTH, WIDTH, SILL, GLASS_TOP = shape.length, shape.width, shape.sill, shape.top
	local model
	if vip then
		-- direkt am Platz bauen: PivotTo würde die Motorhaube (PrimaryPart) auf den Platz setzen
		model = SportsCar.build(nil, homeCFrame, { plate = plate })
	else
		model = CutsceneCar.build(nil)
		model.PrimaryPart.Anchored = true
	end
	model.Name = name

	local interiorLights = {}
	for _, item in model:GetDescendants() do
		if item:IsA("BasePart") then
			item.CanCollide = false
			item.CanTouch = false
			if not vip and sameColor(item.Color, KAPITEL1_PAINT) then
				item.Color = color
			end
		elseif item:IsA("Light") then
			if not OUTSIDE_LIGHTS[item.Parent.Name] then
				item.Shadows = false
				item.Enabled = false
				table.insert(interiorLights, item)
			end
		end
	end
	if not vip then
		model:PivotTo(homeCFrame)
	end

	-- unsichtbarer Kern (Schild, Einsteigen) und Wände, damit niemand durchs Auto läuft
	local body = Parts.new("Part", {
		Name = "Body",
		Size = Vector3.new(WIDTH, SILL - 0.7, LENGTH),
		CFrame = homeCFrame * CFrame.new(0, (SILL + 0.7) / 2, 0),
		Transparency = 1,
		Anchored = true,
		CanCollide = false,
		CanTouch = false,
		Parent = model,
	})
	local wallHeight = GLASS_TOP + 0.3
	for _, side in { -1, 1 } do
		hull(model, "Hull", Vector3.new(0.4, wallHeight, LENGTH), homeCFrame * CFrame.new(side * (WIDTH / 2 - 0.1), wallHeight / 2, 0))
	end
	hull(model, "Hull", Vector3.new(WIDTH, wallHeight, 0.4), homeCFrame * CFrame.new(0, wallHeight / 2, -LENGTH / 2 + 0.1))
	hull(model, "Hull", Vector3.new(WIDTH, wallHeight, 0.4), homeCFrame * CFrame.new(0, wallHeight / 2, LENGTH / 2 - 0.1))
	hull(model, "Hull", Vector3.new(WIDTH, 0.4, LENGTH), homeCFrame * CFrame.new(0, wallHeight, 0))

	local seats = {}
	for index, side in { -1, 1 } do
		if index <= seatCount then
			-- Oberkante = Polster des Vordersitzes (CutsceneCar: Oberseite ca. 1.85, Sportwagen: 1.6)
			local seat = Parts.new("Seat", {
				Name = "Seat",
				Size = shape.seatSize,
				CFrame = homeCFrame * CFrame.new(side * shape.seatX, shape.seatY, shape.seatZ),
				Transparency = 1,
				Anchored = true,
				CanTouch = false,
				Parent = model,
			})
			seat:SetAttribute("LobbyCar", true)
			-- Aussteigen vorne neben dem Auto (die Buchten sind schmal, seitlich steht das Nachbarauto)
			table.insert(seats, { seat = seat, exitOffset = CFrame.new(side * 2, 3, -(LENGTH / 2 + 3)) })
		end
	end

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = vip and "Get in (VIP)" or "Get in"
	prompt.ObjectText = title
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = body

	model.PrimaryPart = body
	model.WorldPivot = homeCFrame
	model:SetAttribute("State", "Idle")
	model.Parent = parent

	return {
		model = model,
		seats = seats,
		prompt = prompt,
		labels = buildStatusSign(body, title, vip),
		-- Innenlicht an, solange jemand im Auto sitzt
		setInteriorLight = function(on)
			for _, light in interiorLights do
				light.Enabled = on
			end
		end,
	}
end

return Car
