-- Lobby-Auto: dasselbe detaillierte Auto wie in Kapitel 1 (CutsceneCar, ohne Scheiben), nur in der
-- Farbe der Parkbucht. Vorne ist -Z (Blickrichtung von homeCFrame), der Fahrer sitzt links (-X).
-- Die Autos fahren nicht weg: beim Start wird der Bildschirm schwarz, dann kommt der Teleport.
-- Unsichtbare Wände halten Spieler draußen; die Sitze sind unsichtbare Seat-Teile auf den Polstern.
local Parts = require(game:GetService("ReplicatedStorage").Shared.Parts)
local CutsceneCar = require(script.Parent.CutsceneCar)

local Car = {}

local KAPITEL1_PAINT = Color3.fromRGB(38, 52, 72) -- Lackfarbe in CutsceneCar
local LENGTH, WIDTH = 15, 6.8
local SILL, GLASS_TOP = 2.9, 5.8
-- Lichter außen bleiben an; alles andere (Innenraum) leuchtet nur, wenn jemand sitzt
local OUTSIDE_LIGHTS = { Headlight = true, Taillight = true }

local function buildStatusSign(body, title)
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

	return {
		mode = Parts.text(panel, {
			Name = "Mode",
			Text = title,
			TextColor3 = Color3.fromRGB(255, 210, 120),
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

function Car.build(parent, homeCFrame, color, seatCount, name, title, _plate)
	local model = CutsceneCar.build(nil)
	model.Name = name
	local root = model.PrimaryPart
	root.Anchored = true

	local interiorLights = {}
	for _, item in model:GetDescendants() do
		if item:IsA("BasePart") then
			item.CanCollide = false
			item.CanTouch = false
			if sameColor(item.Color, KAPITEL1_PAINT) then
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
	model:PivotTo(homeCFrame)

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
			-- Oberkante = Polster des Vordersitzes in CutsceneCar (x ±1.4, Oberseite ca. 1.85)
			local seat = Parts.new("Seat", {
				Name = "Seat",
				Size = Vector3.new(1.15, 0.2, 1.7),
				CFrame = homeCFrame * CFrame.new(side * 1.4, 1.75, 1.25),
				Transparency = 1,
				Anchored = true,
				CanTouch = false,
				Parent = model,
			})
			seat:SetAttribute("LobbyCar", true)
			table.insert(seats, { seat = seat, exitOffset = CFrame.new(side * 7, 3, 1.2) })
		end
	end

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Get in"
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
		labels = buildStatusSign(body, title),
		-- Innenlicht an, solange jemand im Auto sitzt
		setInteriorLight = function(on)
			for _, light in interiorLights do
				light.Enabled = on
			end
		end,
	}
end

return Car
