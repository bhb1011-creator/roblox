-- Baut die Welt der ersten Zwischensequenz: Dämmerung, Waldboden, eine lange
-- Waldstraße mit Leitpfosten, Leitplanken, Schildern und Strommasten, die Parkbucht
-- mit Waldweg und dichten Wald links und rechts.
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Forest = require(ReplicatedStorage.Shared.Forest)
local Parts = require(ReplicatedStorage.Shared.Parts)
local Route = require(ReplicatedStorage.Shared.LevelRoute)
local House = require(script.Parent.House)

local World = {}

-- Nur für Kapitel 2 (World.build({ keepRadius = … })): Dinge weit weg vom Haus der Wagners
-- werden gar nicht gebaut. nil = alles bauen (Kapitel 1, unverändert).
local keep = nil

local Y = Route.GROUND_Y
local WIDTH = Route.ROAD_WIDTH
local SEGMENT = 4
local COLORS = {
	asphalt = Color3.fromRGB(42, 42, 46),
	line = Color3.fromRGB(215, 210, 195),
	post = Color3.fromRGB(215, 215, 210),
	reflector = Color3.fromRGB(150, 65, 15),
	metal = Color3.fromRGB(150, 152, 158),
	darkMetal = Color3.fromRGB(45, 45, 48),
	wood = Color3.fromRGB(70, 52, 38),
	gravel = Color3.fromRGB(112, 106, 98),
	dirt = Color3.fromRGB(150, 128, 98), -- heller Waldweg, damit man ihn im Dunkeln sieht
	lamp = Color3.fromRGB(255, 190, 120),
}

-- Pechschwarze Nacht: kein Mond, keine Sterne, schwarzer Himmel. Licht kommt nur von
-- den orangen Straßenlaternen, den Scheinwerfern und dem Innenlicht. Ein schwaches,
-- neutrales Grundlicht lässt nahe Umrisse gerade noch erkennen.
local function setupLighting(drive)
	Lighting.ClockTime = 0
	Lighting.GeographicLatitude = 41
	Lighting.Brightness = 0
	Lighting.ExposureCompensation = 0.3
	-- Grundlicht leicht kühl-blau (wie eine mondlose Nacht), damit die warmen Laternen,
	-- Kerzen und Scheinwerfer stärker dagegen wirken. Drinnen etwas dunkler als draußen.
	Lighting.Ambient = Color3.fromRGB(26, 27, 33)
	Lighting.OutdoorAmbient = Color3.fromRGB(36, 40, 52)
	Lighting.EnvironmentDiffuseScale = 0.3
	Lighting.EnvironmentSpecularScale = 0.6
	Lighting.ShadowSoftness = 0.12 -- schärfere Schatten wirken bedrohlicher
	Lighting.GlobalShadows = true
	for _, child in Lighting:GetChildren() do
		if child:IsA("Atmosphere") or child:IsA("PostEffect") or child:IsA("Sky") then
			child:Destroy()
		end
	end
	local sky = Instance.new("Sky")
	sky.StarCount = 0
	sky.MoonTextureId = ""
	sky.CelestialBodiesShown = false
	sky.Parent = Lighting

	-- Dunkler, leicht bläulicher Nebel: in der Ferne verschwindet alles. Etwas Haze, damit
	-- man den Nebel im Licht von Taschenlampe, Scheinwerfern und Laternen sieht.
	local atmosphere = Instance.new("Atmosphere")
	atmosphere.Density = 0.38
	atmosphere.Offset = 0.05
	atmosphere.Color = Color3.fromRGB(16, 18, 24)
	atmosphere.Decay = Color3.fromRGB(4, 5, 8)
	atmosphere.Glare = 0
	atmosphere.Haze = 0.6
	atmosphere.Parent = Lighting

	-- Farben etwas entsättigt und kontrastreicher (Horror-Look), ganz leicht kühl
	local grading = Instance.new("ColorCorrectionEffect")
	grading.Saturation = -0.15
	grading.Contrast = 0.2
	grading.Brightness = -0.02
	grading.TintColor = Color3.fromRGB(244, 247, 255)
	grading.Parent = Lighting

	-- Nur sehr helle Dinge (Flammen, Laternen, Neon) leuchten weich nach
	local bloom = Instance.new("BloomEffect")
	bloom.Intensity = 0.5
	bloom.Size = 20
	bloom.Threshold = 1.25
	bloom.Parent = Lighting

	-- Kapitel 1 (Fahrt und Waldweg): Sonst ist alles außerhalb der Scheinwerfer ganz schwarz und nur
	-- ein einzelner Baum grell. Blaues Nachtlicht und heller Dunst: man sieht die Bäume als Umrisse.
	if drive then
		Lighting.OutdoorAmbient = Color3.fromRGB(104, 114, 140)
		Lighting.ExposureCompensation = 0.55
		atmosphere.Density = 0.3
		atmosphere.Offset = 0.2
		atmosphere.Haze = 2
		atmosphere.Color = Color3.fromRGB(60, 68, 86)
		atmosphere.Decay = Color3.fromRGB(30, 34, 44)
		grading.Contrast = 0.08
		grading.Brightness = 0
	end
end

-- Abschnitte der Straße: CFrame (Mitte auf Höhe 0, Blick entlang der Straße) und Länge
local function roadSegments()
	local segments = {}
	local samples = Route.roadSamples(SEGMENT)
	-- ein winziges letztes Stück würde mit seinen Nachbarn flimmern
	if #samples > 2 and samples[#samples] - samples[#samples - 1] < 1 then
		table.remove(samples, #samples - 1)
	end
	for i = 1, #samples - 1 do
		local from, to = Route.centerAt(samples[i]), Route.centerAt(samples[i + 1])
		table.insert(segments, {
			s = samples[i],
			cframe = CFrame.lookAt((from + to) / 2, to),
			length = (to - from).Magnitude,
		})
	end
	return segments
end

local function buildTerrain(segments)
	local terrain = workspace.Terrain
	terrain:Clear()
	pcall(function()
		terrain.Decoration = false
	end)
	terrain:SetMaterialColor(Enum.Material.LeafyGrass, Color3.fromRGB(58, 66, 40))
	terrain:SetMaterialColor(Enum.Material.Ground, Color3.fromRGB(78, 64, 48))
	terrain:SetMaterialColor(Enum.Material.Mud, Color3.fromRGB(60, 50, 40))

	if keep then
		-- nur ein Quadrat ums Haus (etwas größer als der Bau-Umkreis, damit man keinen Rand sieht)
		local middle = Route.houseCFrame().Position
		local size = keep.radius * 2 + 260
		terrain:FillBlock(CFrame.new(middle.X, -6, middle.Z), Vector3.new(size, 12, size), Enum.Material.LeafyGrass)
	else
		terrain:FillBlock(CFrame.new(10, -6, -900), Vector3.new(900, 12, 2400), Enum.Material.LeafyGrass)
	end
	local rng = Random.new(5)
	for _ = 1, 260 do
		local s = rng:NextNumber(0, Route.TOTAL_LENGTH)
		local position = Route.sidePoint(s, rng:NextNumber(-180, 180), 0)
		local cframe = CFrame.new(position.X, -2, position.Z) * CFrame.Angles(0, rng:NextNumber(0, math.pi), 0)
		local size = Vector3.new(rng:NextNumber(10, 34), 4, rng:NextNumber(10, 34))
		local material = rng:NextNumber() < 0.7 and Enum.Material.Ground or Enum.Material.Mud
		if not keep or keep.near(position) then
			terrain:FillBlock(cframe, size, material)
		end
	end
	-- Der Hügel mit dem Haus der Wagners: Säulen aus Gelände, so hoch wie Route.hillHeight
	local center = Route.houseCFrame().Position
	local cell = 4
	local cx0, cz0 = math.floor(center.X / cell) * cell, math.floor(center.Z / cell) * cell
	for x = cx0 - 340, cx0 + 340, cell do
		for z = cz0 - 340, cz0 + 340, cell do
			local px, pz = x + cell / 2, z + cell / 2
			local height = Route.hillHeight(px, pz)
			if height > 0.3 then
				local material = math.noise(px / 34, pz / 34, 0.5) > 0.2 and Enum.Material.Ground or Enum.Material.LeafyGrass
				terrain:FillBlock(CFrame.new(px, (height - 6) / 2, pz), Vector3.new(cell, height + 6, cell), material)
			end
		end
	end

	-- Erdiger Seitenstreifen, dann unter Straße, Parkbucht und Waldweg das Gelände entfernen
	for _, segment in segments do
		terrain:FillBlock(segment.cframe * CFrame.new(0, -2, 0), Vector3.new(WIDTH + 12, 4, segment.length + 2), Enum.Material.Ground)
	end
	for _, segment in segments do
		terrain:FillBlock(segment.cframe, Vector3.new(WIDTH + 1, 8, segment.length + 2), Enum.Material.Air)
		if segment.s >= Route.LAYBY_START_S - 8 and segment.s <= Route.LAYBY_END_S then
			terrain:FillBlock(segment.cframe * CFrame.new(Route.LAYBY_OFFSET, 0, 0), Vector3.new(Route.LAYBY_WIDTH + 1, 8, segment.length + 2), Enum.Material.Air)
		end
	end
	local path = Route.forestPathSamples()
	for i = 1, #path - 1 do
		local a, b = path[i], path[i + 1]
		terrain:FillBlock(CFrame.lookAt((a + b) / 2, b), Vector3.new(6, 8, (b - a).Magnitude + 2), Enum.Material.Air)
	end
end

-- An der Einfahrt zum Haus stehen rechts keine Pfosten und Laternen
local function nearDriveway(s)
	return s > Route.HOUSE_S - 62 and s < Route.HOUSE_S - 18
end

local function buildRoad(parent, segments)
	local road = Instance.new("Folder")
	road.Name = "Road"
	road.Parent = parent

	local previousForward
	for index, segment in segments do
		-- Benachbarte Stücke liegen minimal versetzt, damit Überlappungen in Kurven nicht flimmern
		local lift = (index % 2) * 0.012
		local cf = segment.cframe * CFrame.new(0, lift, 0)
		local length = segment.length + 0.6
		Parts.new("Part", {
			Name = "RoadSurface",
			Size = Vector3.new(WIDTH + (index % 2) * 0.08, 4.2, length),
			CFrame = cf * CFrame.new(0, Y - 2.1, 0),
			Color = COLORS.asphalt,
			Material = Enum.Material.Asphalt,
			Parent = road,
		})
		for _, side in { -1, 1 } do
			Parts.new("Part", {
				Name = "EdgeLine",
				Size = Vector3.new(0.35, 0.02, length),
				CFrame = cf * CFrame.new(side * (WIDTH / 2 - 0.8), Y + 0.01, 0),
				Color = COLORS.line,
				CanCollide = false,
				Parent = road,
			})
		end
		if index % 4 == 0 then
			Parts.new("Part", {
				Name = "CenterLine",
				Size = Vector3.new(0.3, 0.02, 5),
				CFrame = cf * CFrame.new(0, Y + 0.01, 0),
				Color = COLORS.line,
				CanCollide = false,
				Parent = road,
			})
		end

		-- Leitpfosten alle 48 Studs auf beiden Seiten
		if index % 12 == 0 then
			for _, side in { -1, 1 } do
				if side == 1 and nearDriveway(segment.s) then
					continue
				end
				local base = cf * CFrame.new(side * (WIDTH / 2 + 2.5), 0, 0)
				Parts.new("Part", { Name = "MarkerPost", Size = Vector3.new(0.5, 3.2, 0.5), CFrame = base * CFrame.new(0, 1.6, 0), Color = COLORS.post, Parent = road })
				Parts.new("Part", { Name = "MarkerBand", Size = Vector3.new(0.52, 0.5, 0.52), CFrame = base * CFrame.new(0, 2.7, 0), Color = Color3.fromRGB(25, 25, 25), Parent = road })
				Parts.new("Part", {
					Name = "Reflector",
					Size = Vector3.new(0.2, 0.3, 0.54),
					CFrame = base * CFrame.new(0, 2.7, 0),
					Color = COLORS.reflector,
					Material = Enum.Material.Neon,
					Parent = road,
				})
			end
		end

		-- Leitplanke in Kurven (auf der Außenseite)
		local forward = cf.LookVector
		if previousForward then
			local turn = previousForward:Cross(forward).Y
			if math.abs(turn) > 0.006 and not (segment.s > Route.LAYBY_START_S - 20 and segment.s < Route.LAYBY_END_S + 10) then
				local side = turn > 0 and 1 or -1
				local base = cf * CFrame.new(side * (WIDTH / 2 + 1.6), 0, 0)
				Parts.new("Part", {
					Name = "GuardRail",
					Size = Vector3.new(0.25, 0.8, length),
					CFrame = base * CFrame.new(0, 2.1, 0),
					Color = COLORS.metal,
					Material = Enum.Material.DiamondPlate,
					Parent = road,
				})
				Parts.new("Part", {
					Name = "GuardRailPost",
					Size = Vector3.new(0.3, 2.3, 0.3),
					CFrame = base * CFrame.new(side * 0.25, 1.15, 0),
					Color = COLORS.darkMetal,
					Material = Enum.Material.Metal,
					Parent = road,
				})
			end
		end
		previousForward = forward
	end
end

-- Strommasten aus Holz links der Straße, mit durchhängenden Leitungen
local function buildPowerLine(parent, segments)
	local folder = Instance.new("Folder")
	folder.Name = "PowerLine"
	folder.Parent = parent
	local tops = {}
	for index, segment in segments do
		if index % 16 == 1 then
			local base = segment.cframe * CFrame.new(-(WIDTH / 2 + 7), 0, 0)
			Parts.column({ Name = "Pole", Color = COLORS.wood, Material = Enum.Material.Wood, Parent = folder }, 22, 0.9, base)
			Parts.new("Part", {
				Name = "CrossArm",
				Size = Vector3.new(5, 0.4, 0.4),
				CFrame = base * CFrame.new(0, 21, 0),
				Color = COLORS.wood,
				Material = Enum.Material.Wood,
				Parent = folder,
			})
			local pair = {}
			for _, x in { -2.1, 2.1 } do
				local insulator = base * CFrame.new(x, 21.45, 0)
				Parts.new("Part", { Name = "Insulator", Size = Vector3.new(0.3, 0.5, 0.3), CFrame = insulator, Color = Color3.fromRGB(120, 140, 150), Parent = folder })
				table.insert(pair, (insulator * CFrame.new(0, 0.25, 0)).Position)
			end
			table.insert(tops, pair)
		end
	end
	for i = 1, #tops - 1 do
		for wire = 1, 2 do
			local a, b = tops[i][wire], tops[i + 1][wire]
			local previous = a
			for step = 1, 6 do
				local t = step / 6
				local point = a:Lerp(b, t) - Vector3.new(0, 2.2 * 4 * t * (1 - t), 0)
				Parts.beam({ Name = "Wire", Color = Color3.fromRGB(20, 20, 20), CanCollide = false, CastShadow = false, Parent = folder }, previous, point, 0.08)
				previous = point
			end
		end
	end
end

-- Orange Straßenlaternen (wie alte Natriumdampflampen) rechts der Straße, der Arm
-- ragt über den Rand. In der Parkbucht steht keine, dort gibt es die alte Laterne.
local function buildStreetLamps(parent, segments)
	local folder = Instance.new("Folder")
	folder.Name = "StreetLamps"
	folder.Parent = parent
	local sodium = Color3.fromRGB(255, 145, 55)
	local count = 0
	for index, segment in segments do
		local inLayby = segment.s > Route.LAYBY_START_S - 30 and segment.s < Route.LAYBY_END_S + 15
		if index % 16 == 9 and not inLayby and not nearDriveway(segment.s) then
			count += 1
			local base = segment.cframe * CFrame.new(WIDTH / 2 + 2.5, 0, 0)
			Parts.new("Part", { Name = "LampFoot", Size = Vector3.new(1.2, 1.6, 1.2), CFrame = base * CFrame.new(0, 0.3, 0), Color = Color3.fromRGB(120, 118, 112), Material = Enum.Material.Concrete, Parent = folder })
			Parts.column({ Name = "LampPole", Color = COLORS.darkMetal, Material = Enum.Material.Metal, Parent = folder }, 18, 0.5, base)
			Parts.new("Part", { Name = "LampArm", Size = Vector3.new(5, 0.35, 0.35), CFrame = base * CFrame.new(-2.5, 17.75, 0), Color = COLORS.darkMetal, Material = Enum.Material.Metal, Parent = folder })
			Parts.new("Part", { Name = "LampHead", Size = Vector3.new(2.6, 0.55, 1.4), CFrame = base * CFrame.new(-5.2, 17.7, 0), Color = Color3.fromRGB(35, 35, 38), Material = Enum.Material.Metal, Parent = folder })
			local lens = Parts.new("Part", {
				Name = "LampLens",
				Size = Vector3.new(2.2, 0.12, 1.1),
				CFrame = base * CFrame.new(-5.2, 17.38, 0),
				Color = sodium,
				Material = Enum.Material.Neon,
				Parent = folder,
			})
			-- Schatten an: sonst scheint das Laternenlicht durch das Autodach in den Innenraum
			Parts.light("SpotLight", lens, { Face = Enum.NormalId.Bottom, Range = 48, Angle = 120, Brightness = 2.4, Color = sodium, Shadows = true })
			-- jede fünfte Laterne flackert ab und zu
			if count % 5 == 0 then
				CollectionService:AddTag(lens, "FlickerLamp")
			end
		end
	end
end

-- Verkehrsschild am rechten Straßenrand, Vorderseite zum herankommenden Auto
local function buildSign(parent, s, draw)
	local position = Route.sidePoint(s, WIDTH / 2 + 3.5, 0)
	local _, forward = Route.frameAt(s)
	local base = CFrame.lookAt(position, position - forward)
	Parts.column({ Name = "SignPost", Color = Color3.fromRGB(130, 130, 135), Material = Enum.Material.Metal, Parent = parent }, 7.5, 0.3, base)
	local board = Parts.new("Part", {
		Name = "SignBoard",
		Size = Vector3.new(3.2, 3.2, 0.12),
		CFrame = base * CFrame.new(0, 6.6, -0.25),
		Transparency = 1,
		Parent = parent,
	})
	local gui = Parts.surfaceGui(board, Enum.NormalId.Front)
	draw(gui)
end

local function roundSign(text, ring, background, textColor)
	return function(gui)
		local frame = Instance.new("Frame")
		frame.Size = UDim2.fromScale(1, 1)
		frame.BackgroundColor3 = background
		frame.Parent = gui
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0.5, 0)
		corner.Parent = frame
		local stroke = Instance.new("UIStroke")
		stroke.Color = ring
		stroke.Thickness = 14
		stroke.Parent = frame
		Parts.text(frame, { Text = text, TextColor3 = textColor, Size = UDim2.fromScale(0.7, 0.6), Position = UDim2.fromScale(0.15, 0.2) })
	end
end

local function boardSign(text, background, textColor, border)
	return function(gui)
		local frame = Instance.new("Frame")
		frame.Size = UDim2.fromScale(1, 0.7)
		frame.Position = UDim2.fromScale(0, 0.15)
		frame.BackgroundColor3 = background
		frame.Parent = gui
		if border then
			local stroke = Instance.new("UIStroke")
			stroke.Color = border
			stroke.Thickness = 8
			stroke.Parent = frame
		end
		Parts.text(frame, { Text = text, TextColor3 = textColor, Size = UDim2.fromScale(0.9, 0.8), Position = UDim2.fromScale(0.05, 0.1) })
	end
end

local function buildSigns(parent)
	local signs = Instance.new("Folder")
	signs.Name = "Signs"
	signs.Parent = parent
	local white, red, black = Color3.fromRGB(240, 240, 235), Color3.fromRGB(190, 30, 30), Color3.fromRGB(25, 25, 25)
	buildSign(signs, 130, roundSign("70", red, white, black))
	buildSign(signs, 300, boardSign("⚠ WILDWECHSEL", white, black, red))
	buildSign(signs, 560, boardSign("Waldheim 12 km", Color3.fromRGB(240, 200, 40), black))
	buildSign(signs, 820, boardSign("⚠ KURVEN", white, black, red))
	buildSign(signs, 1100, roundSign("50", red, white, black))
	buildSign(signs, Route.LAYBY_START_S - 120, boardSign("P  Parkplatz 200 m", Color3.fromRGB(30, 70, 150), white))
end

-- Parkbucht aus Schotter, Waldweg mit kaputter Schranke, alte Laterne, Mülleimer und Tafel
local function buildLayby(parent, segments)
	local layby = Instance.new("Folder")
	layby.Name = "Layby"
	layby.Parent = parent

	local pathStart = Route.forestPath()[1]
	for index, segment in segments do
		if segment.s >= Route.LAYBY_START_S - 8 and segment.s <= Route.LAYBY_END_S then
			Parts.new("Part", {
				Name = "Gravel",
				Size = Vector3.new(Route.LAYBY_WIDTH, 4.2, segment.length + 1.2),
				CFrame = segment.cframe * CFrame.new(Route.LAYBY_OFFSET, Y + (index % 2) * 0.012 - 2.1, 0),
				Color = COLORS.gravel,
				Material = Enum.Material.Pebble,
				Parent = layby,
			})
			-- niedrige Holzpfosten am äußeren Rand (nicht am Anfang des Waldwegs)
			local bollard = segment.cframe * CFrame.new(Route.LAYBY_OFFSET + Route.LAYBY_WIDTH / 2 + 0.4, Y + 0.2, 0)
			if (Vector3.new(bollard.X, pathStart.Y, bollard.Z) - pathStart).Magnitude > 3.5 then
				Parts.new("Part", {
					Name = "Bollard",
					Size = Vector3.new(0.5, 2, 0.5),
					CFrame = bollard,
					Color = COLORS.wood,
					Material = Enum.Material.Wood,
					Parent = layby,
				})
			end
		end
	end

	-- Waldweg: quer durch den Wald und den Hang hinauf bis zum Haus
	local path = Route.forestPathSamples()
	for i = 1, #path - 1 do
		local a, b = path[i], path[i + 1]
		Parts.new("Part", {
			Name = "ForestPath",
			Size = Vector3.new(5, 4.2, (b - a).Magnitude + 0.8),
			-- abwechselnd minimal höher, damit überlappende Stücke nicht flimmern
			CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.new(0, (i % 2) * 0.012 + 0.006 - 2.1, 0), -- +0.006: nie gleich hoch wie der Kies
			Color = COLORS.dirt,
			Material = Enum.Material.Ground,
			Parent = layby,
		})
	end

	-- Damit man den Weg im Dunkeln findet: helle Randsteine und kleine, schwach leuchtende
	-- Pilze, die wie eine Spur den Hügel hinauf führen
	local rng = Random.new(77)
	for i = 2, #path - 1 do
		local here, ahead = path[i], path[i + 1]
		local across = (ahead - here).Unit:Cross(Vector3.yAxis)
		for _, side in { -1, 1 } do
			local roll = rng:NextNumber()
			local spot = here + across * side * rng:NextNumber(2.7, 3.1)
			local size = rng:NextNumber(0.5, 0.9)
			local stretch = rng:NextNumber(0.8, 1.2)
			-- auf dem Hof vor der Veranda keine Randsteine (sahen dort wie verlorene Klötze aus)
			if roll < 0.8 and Route.distanceToHouse(spot.X, spot.Z) > 0.5 then
				Parts.new("Part", {
					Name = "PathStone",
					Size = Vector3.new(size, size * 0.4, size * stretch),
					CFrame = CFrame.new(spot.X, Route.groundY(spot.X, spot.Z) + size * 0.15, spot.Z) * CFrame.Angles(0, rng:NextNumber(0, math.pi), rng:NextNumber(-0.2, 0.2)),
					Color = Color3.fromRGB(176, 172, 162),
					Material = Enum.Material.Slate,
					Parent = layby,
				})
			end
		end
		if i % 4 == 0 then
			local side = (i % 8 == 0) and 1 or -1
			local spot = here + across * side * rng:NextNumber(3.4, 4.2)
			for _ = 1, rng:NextInteger(2, 3) do
				local base = Vector3.new(spot.X + rng:NextNumber(-0.5, 0.5), 0, spot.Z + rng:NextNumber(-0.5, 0.5))
				local ground = Route.groundY(base.X, base.Z)
				local height = rng:NextNumber(0.25, 0.5)
				Parts.new("Part", { Name = "MushroomStem", Size = Vector3.new(0.1, height, 0.1), CFrame = CFrame.new(base.X, ground + height / 2, base.Z), Color = Color3.fromRGB(200, 205, 195), CanCollide = false, Parent = layby })
				Parts.new("Part", {
					Name = "MushroomCap",
					Shape = Enum.PartType.Ball,
					Size = Vector3.new(0.32, 0.32, 0.32),
					CFrame = CFrame.new(base.X, ground + height, base.Z),
					Color = Color3.fromRGB(110, 175, 150),
					Material = Enum.Material.Neon,
					CanCollide = false,
					CastShadow = false,
					Parent = layby,
				})
			end
		end
	end

	-- Kaputte Schranke am Anfang des Weges
	local entrance = CFrame.lookAt(path[1], path[4]) * CFrame.new(0, 0, -7)
	for _, x in { -3.4, 3.4 } do
		Parts.new("Part", { Name = "BarrierPost", Size = Vector3.new(0.6, 3, 0.6), CFrame = entrance * CFrame.new(x, 1.5, 0), Color = COLORS.wood, Material = Enum.Material.Wood, Parent = layby })
	end
	Parts.new("Part", {
		Name = "BarrierLog",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(5.8, 0.5, 0.5),
		CFrame = entrance * CFrame.new(-3.6, 0.3, 0.8) * CFrame.Angles(0, math.rad(70), math.rad(-8)),
		Color = Color3.fromRGB(95, 72, 50),
		Material = Enum.Material.Wood,
		Parent = layby,
	})

	-- Alte Laterne direkt am Anfang des Waldwegs: sie flackert und beleuchtet den Fremden,
	-- wenn er aus dem Wald kommt
	local lampBase = CFrame.lookAt(Route.sidePoint(Route.STOP_S + 2, Route.LAYBY_OFFSET + 8, 0), Route.sidePoint(Route.STOP_S + 2, 0, 0))
	Parts.column({ Name = "LampPole", Color = COLORS.darkMetal, Material = Enum.Material.Metal, Parent = layby }, 14.2, 0.45, lampBase)
	Parts.new("Part", { Name = "LampArm", Size = Vector3.new(0.3, 0.3, 2.6), CFrame = lampBase * CFrame.new(0, Y + 13.8, -1.2), Color = COLORS.darkMetal, Material = Enum.Material.Metal, Parent = layby })
	local lens = Parts.new("Part", {
		Name = "LampLens",
		Size = Vector3.new(1.2, 0.3, 1.6),
		CFrame = lampBase * CFrame.new(0, Y + 13.5, -2.4),
		Color = COLORS.lamp,
		Material = Enum.Material.Neon,
		Parent = layby,
	})
	Parts.light("SpotLight", lens, { Face = Enum.NormalId.Bottom, Range = 34, Angle = 120, Brightness = 2.2, Color = COLORS.lamp, Shadows = true })
	CollectionService:AddTag(lens, "FlickerLamp")

	-- Mülleimer und eine verwitterte Infotafel
	local binBase = CFrame.new(Route.sidePoint(Route.STOP_S + 12, Route.LAYBY_OFFSET + 5, 0)) + Vector3.new(0, Y, 0)
	Parts.column({ Name = "TrashBin", Color = Color3.fromRGB(40, 60, 42), Material = Enum.Material.Metal, Parent = layby }, 3, 1.8, binBase)
	local boardPosition = Route.sidePoint(Route.STOP_S + 6, Route.LAYBY_OFFSET + Route.LAYBY_WIDTH / 2 + 1.5, 0)
	local boardBase = CFrame.lookAt(boardPosition, Route.sidePoint(Route.STOP_S + 6, 0, 0))
	for _, x in { -2.2, 2.2 } do
		Parts.new("Part", { Name = "BoardPost", Size = Vector3.new(0.4, 6, 0.4), CFrame = boardBase * CFrame.new(x, 3, 0.2), Color = COLORS.wood, Material = Enum.Material.Wood, Parent = layby })
	end
	local board = Parts.new("Part", {
		Name = "InfoBoard",
		Size = Vector3.new(5, 3, 0.25),
		CFrame = boardBase * CFrame.new(0, 4.2, 0),
		Color = Color3.fromRGB(80, 62, 44),
		Material = Enum.Material.WoodPlanks,
		Parent = layby,
	})
	Parts.text(Parts.surfaceGui(board, Enum.NormalId.Front), {
		Text = "FOREST NATURE TRAIL\nDo not enter the paths\nafter dark.",
		Font = Enum.Font.SpecialElite,
		TextColor3 = Color3.fromRGB(220, 205, 180),
		Size = UDim2.fromScale(0.9, 0.85),
		Position = UDim2.fromScale(0.05, 0.08),
	})
end

-- Höhe für Bäume und Steine: am Hang etwas eingesunken, damit nichts schwebt
local function groundLevel(x, z)
	local height = Route.hillHeight(x, z)
	return height > 0 and height - 0.5 or 0
end

local function buildForest(parent)
	local forest = Instance.new("Folder")
	forest.Name = "Forest"
	forest.Parent = parent
	local builders = Forest.builders
	local rng = Random.new(2027)

	local function isClear(position, margin, pathMargin)
		return Route.distanceToRoad(position.X, position.Z) > WIDTH / 2 + 4 + margin
			and Route.distanceToLayby(position.X, position.Z) > Route.LAYBY_WIDTH / 2 + 3 + margin
			and Route.distanceToPath(position.X, position.Z) > 3.5 + (pathMargin or margin)
			and Route.distanceToDriveway(position.X, position.Z) > 6 + (pathMargin or margin)
			and Route.distanceToHouse(position.X, position.Z) > margin
	end

	-- Streut Objekte in einem Band neben der Straße (Abstand von der Mitte in Studs)
	local function scatter(count, minDistance, maxDistance, margin, build, pathMargin)
		local placed, attempts = 0, 0
		while placed < count and attempts < count * 20 do
			attempts += 1
			local s = rng:NextNumber(0, Route.TOTAL_LENGTH)
			local side = rng:NextNumber() < 0.5 and -1 or 1
			local position = Route.sidePoint(s, side * rng:NextNumber(minDistance, maxDistance), 0)
			position = Vector3.new(position.X, groundLevel(position.X, position.Z), position.Z)
			if isClear(position, margin, pathMargin) then
				if not keep or keep.near(position) then
					build(position)
				end
				placed += 1
			end
		end
	end

	-- Große Tannen haben Äste bis ~11 Studs Radius: so weit weg, dass nichts in die Fahrbahn ragt
	-- Wie in der Lobby: dichter Ring echter Tannen an der Straße …
	scatter(math.round(380 * Forest.treeFactor()), WIDTH / 2 + 17, 55, 3, function(position)
		builders.pine(forest, position, rng:NextNumber(30, 52), rng)
	end, 12)
	-- … dahinter große, einfache Büsche zwischen den Stämmen, damit man nicht durch den
	-- Wald in die Leere sieht (undurchsichtige Kugeln kosten kaum Leistung)
	scatter(520, 26, 75, 1, function(position)
		builders.bush(forest, position, rng, rng:NextNumber(1.4, 2.2))
	end, 8)
	-- weit weg (55–170): einfache Bäume, sonst wird es auf der Grafikkarte zu teuer (gemessen)
	scatter(math.round(620 * Forest.treeFactor()), 52, 170, 3, function(position)
		builders.blockPine(forest, position, rng:NextNumber(32, 54), rng)
	end, 9)
	scatter(30, 16, 70, 4, function(position)
		builders.deadTree(forest, position, rng)
	end)
	scatter(320, WIDTH / 2 + 4, 45, 1, function(position)
		builders.bush(forest, position, rng)
	end, 3)
	scatter(90, 14, 80, 2, function(position)
		builders.rock(forest, position, rng)
	end)
	scatter(22, 18, 70, 10, function(position)
		builders.fallenLog(forest, position, rng)
	end)
	scatter(30, 14, 60, 2, function(position)
		builders.stump(forest, position, rng)
	end)

	-- Dichter Wald links und rechts vom Waldweg: man läuft wirklich durch den Wald
	local path = Route.forestPathSamples()
	local function nearPath(count, minDistance, maxDistance, margin, pathMargin, build)
		local placed, attempts = 0, 0
		while placed < count and attempts < count * 20 do
			attempts += 1
			local index = rng:NextInteger(1, #path - 1)
			local here, ahead = path[index], path[index + 1]
			local across = (ahead - here).Unit:Cross(Vector3.yAxis)
			local side = rng:NextNumber() < 0.5 and -1 or 1
			local position = here + across * side * rng:NextNumber(minDistance, maxDistance)
			position = Vector3.new(position.X, groundLevel(position.X, position.Z), position.Z)
			if isClear(position, margin, pathMargin) then
				if not keep or keep.near(position) then
					build(position)
				end
				placed += 1
			end
		end
	end
	nearPath(math.round(110 * Forest.treeFactor()), 15, 60, 4, 12, function(position)
		builders.pine(forest, position, rng:NextNumber(30, 50), rng)
	end)
	nearPath(math.round(170 * Forest.treeFactor()), 12, 70, 4, 9, function(position)
		builders.simplePine(forest, position, rng:NextNumber(30, 50), rng)
	end)
	nearPath(130, 6.5, 22, 1, 3, function(position)
		builders.bush(forest, position, rng)
	end)
	-- große Büsche etwas weiter weg vom Waldweg: der Wald wirkt dicht und endlos
	nearPath(180, 18, 60, 1, 10, function(position)
		builders.bush(forest, position, rng, rng:NextNumber(1.4, 2.0))
	end)
	nearPath(30, 6, 30, 2, 3, function(position)
		builders.rock(forest, position, rng)
	end)
	nearPath(10, 9, 30, 6, 6, function(position)
		builders.fallenLog(forest, position, rng)
	end)
	nearPath(16, 6, 30, 2, 3, function(position)
		builders.stump(forest, position, rng)
	end)
end

-- Der Waldweg ist unheimlich: tote Bäume dicht am Weg, Bündel aus Zweigen, die wie
-- kleine Figuren an Schnüren von den Ästen hängen, Stoffstreifen und Steinhaufen.
local function buildCreepyPath(parent)
	local folder = Instance.new("Folder")
	folder.Name = "CreepyPath"
	folder.Parent = parent
	local rng = Random.new(1014)
	local line = Route.polyline(Route.forestPath(), 2)
	local twig = Color3.fromRGB(62, 50, 38)
	local cloth = Color3.fromRGB(150, 140, 125)

	-- Hängende Zweigfigur: Körper, Arme, Beine, an einer Schnur
	local function hangingFigure(top)
		local length = rng:NextNumber(1.5, 4)
		local body = CFrame.new(top - Vector3.new(0, length + 1, 0)) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), rng:NextNumber(-0.15, 0.15))
		Parts.new("Part", { Name = "String", Size = Vector3.new(0.05, length, 0.05), CFrame = CFrame.new(top - Vector3.new(0, length / 2, 0)), Color = Color3.fromRGB(120, 110, 90), CanCollide = false, Parent = folder })
		Parts.new("Part", { Name = "StickFigure", Size = Vector3.new(0.18, 2, 0.18), CFrame = body, Color = twig, Material = Enum.Material.Wood, CanCollide = false, Parent = folder })
		Parts.new("Part", { Name = "StickFigure", Size = Vector3.new(1.6, 0.14, 0.14), CFrame = body * CFrame.new(0, 0.5, 0), Color = twig, Material = Enum.Material.Wood, CanCollide = false, Parent = folder })
		for _, side in { -1, 1 } do
			Parts.new("Part", {
				Name = "StickFigure",
				Size = Vector3.new(0.14, 1.2, 0.14),
				CFrame = body * CFrame.new(side * 0.3, -1.3, 0) * CFrame.Angles(0, 0, side * 0.35),
				Color = twig,
				Material = Enum.Material.Wood,
				CanCollide = false,
				Parent = folder,
			})
		end
		Parts.new("Part", { Name = "Binding", Size = Vector3.new(0.3, 0.25, 0.3), CFrame = body * CFrame.new(0, 0.5, 0), Color = cloth, Material = Enum.Material.Fabric, CanCollide = false, Parent = folder })
	end

	for s = 22, line.length - 25, 9 do
		local cframe = line.cframeAt(s)
		local side = rng:NextNumber() < 0.5 and -1 or 1
		local spot = (cframe * CFrame.new(side * rng:NextNumber(5.5, 8), 0, 0)).Position
		spot = Vector3.new(spot.X, groundLevel(spot.X, spot.Z), spot.Z)
		if Route.distanceToPath(spot.X, spot.Z) > 4.5 and Route.distanceToHouse(spot.X, spot.Z) > 2 then
			Forest.builders.deadTree(folder, spot, rng)
			-- ein Ast, der über den Weg ragt, mit einer hängenden Figur
			if rng:NextNumber() < 0.6 then
				local height = rng:NextNumber(10, 14)
				local from = spot + Vector3.new(0, height, 0)
				local over = (cframe * CFrame.new(side * rng:NextNumber(2.6, 3.6), 0, 0)).Position
				local to = Vector3.new(over.X, spot.Y + height - 1, over.Z)
				Parts.beam({ Name = "Branch", Color = Color3.fromRGB(66, 58, 50), Material = Enum.Material.Wood, CanCollide = false, Parent = folder }, from, to, 0.4)
				hangingFigure(to)
			end
		end
		-- Stoffstreifen an Pfählen und kleine Steinhaufen am Wegrand
		local roll = rng:NextNumber()
		local edge = (cframe * CFrame.new(-side * 3.2, 0, 0)).Position
		if roll < 0.3 then
			Parts.new("Part", { Name = "Stake", Size = Vector3.new(0.3, 3.5, 0.3), CFrame = CFrame.new(edge.X, Route.groundY(edge.X, edge.Z) + 1.5, edge.Z) * CFrame.Angles(0.08, 0, -0.1), Color = twig, Material = Enum.Material.Wood, Parent = folder })
			Parts.new("Part", { Name = "ClothStrip", Size = Vector3.new(0.08, 1.6, 0.4), CFrame = CFrame.new(edge.X + 0.2, Route.groundY(edge.X, edge.Z) + 2.4, edge.Z) * CFrame.Angles(0, rng:NextNumber(0, 3), 0.1), Color = cloth, Material = Enum.Material.Fabric, CanCollide = false, Parent = folder })
		elseif roll < 0.5 then
			for level = 0, 2 do
				local size = 1.3 - level * 0.35
				Parts.new("Part", {
					Name = "Cairn",
					Size = Vector3.new(size, 0.5, size),
					CFrame = CFrame.new(edge.X, Route.groundY(edge.X, edge.Z) + 0.1 + level * 0.48, edge.Z) * CFrame.Angles(0, rng:NextNumber(0, 3), 0),
					Color = Color3.fromRGB(96, 94, 90),
					Material = Enum.Material.Slate,
					Parent = folder,
				})
			end
		end
	end
end

function World.build(options)
	for _, name in { "Baseplate", "SpawnLocation" } do
		local existing = workspace:FindFirstChild(name)
		if existing then
			existing:Destroy()
		end
	end
	setupLighting(not (options and options.keepRadius))

	keep = nil
	if options and options.keepRadius then
		local middle = Route.houseCFrame().Position
		local radius = options.keepRadius
		keep = {
			radius = radius,
			near = function(position)
				return Vector2.new(position.X - middle.X, position.Z - middle.Z).Magnitude <= radius
			end,
		}
	end

	local segments = roadSegments()
	if keep then
		local nearSegments = {}
		for _, segment in segments do
			if keep.near(segment.cframe.Position) then
				table.insert(nearSegments, segment)
			end
		end
		segments = nearSegments
	end
	buildTerrain(segments)

	local world = Instance.new("Folder")
	world.Name = "Level1"
	world.Parent = workspace
	buildRoad(world, segments)
	buildPowerLine(world, segments)
	buildStreetLamps(world, segments)
	buildSigns(world)
	buildLayby(world, segments)
	House.build(world)
	buildCreepyPath(world)
	buildForest(world)
	if keep then
		-- Reste weit weg vom Haus (Schilder, Parkbucht, Laternen …) wieder entfernen
		for _, folder in world:GetChildren() do
			if folder.Name ~= "Forest" and not folder:IsA("BasePart") then
				for _, item in folder:GetChildren() do
					local position = item:IsA("BasePart") and item.Position or item:IsA("Model") and item:GetPivot().Position
					if position and not keep.near(position) then
						item:Destroy()
					end
				end
			end
		end
	end
end

return World
