-- Sportwagen (Shop: Golden Pack / Sarp VIP Pack oder 3000 Münzen / 399 R$).
-- Flach, breit, Mittelmotor: hohe Kotflügel über den Rädern, LED-Scheinwerfer, Heckflügel,
-- Diffusor, vier Auspuffrohre, große Felgen mit roten Bremssätteln. Innen: Schalensitze,
-- Lenkrad mit Schaltwippen, Tacho und Drehzahlmesser, Mittelbildschirm mit Radio,
-- Mittelkonsole, Türverkleidungen, Pedale, Dachhimmel. Durch die Heckscheibe sieht man den Motor.
--
--   SportsCar.build(parent, cframe, options) -> Model
--     options.paint  = Lackfarbe (Standard: glänzendes Schwarz)
--     options.accent = Zierfarbe (Standard: Gold)
--     options.plate  = Kennzeichen (Standard: "VIP 1")
--     options.rig    = true: Fahrzeug für die Autofahrt in Kapitel 1 (wie CutsceneCar):
--                      Model "Car", PrimaryPart "Root" im Ursprung, alle Teile angeschweißt,
--                      drehbares Lenkrad (SteeringWeld) und Räder (WheelWeld, Attribut Front),
--                      Blinker "Indicator", BlinkerArrow, RadioText, SpeedNeedle/RpmNeedle/SpeedText.
--                      Sitz- und Augenpositionen stehen als Attribute am Model (EyeDriver, HipDriver …).
-- Vorne ist -Z, der Fahrer sitzt links (-X). Boden = y 0 des CFrames. Ohne rig ist alles verankert.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Parts = require(ReplicatedStorage.Shared.Parts)

local SportsCar = {}

local M = Enum.Material
local V = Vector3.new
local CF = CFrame.new
local ALONG_Y = CFrame.Angles(0, 0, math.rad(90)) -- Zylinder zeigt nach oben
local ALONG_Z = CFrame.Angles(0, math.rad(90), 0) -- Zylinder zeigt nach vorne/hinten

local CARBON = Color3.fromRGB(24, 24, 27)
local BLACK = Color3.fromRGB(10, 10, 11)
local TIRE = Color3.fromRGB(22, 22, 22)
local CHROME = Color3.fromRGB(190, 192, 198)
local ALU = Color3.fromRGB(150, 152, 158)
local GLASS = Color3.fromRGB(30, 36, 44)
local LEATHER = Color3.fromRGB(28, 26, 26)
local ALCANTARA = Color3.fromRGB(40, 38, 38)
local DASH = Color3.fromRGB(20, 20, 22)
local RED = Color3.fromRGB(200, 20, 24)
local LED = Color3.fromRGB(235, 245, 255)
local AMBER = Color3.fromRGB(120, 70, 20) -- Blinker aus (der Client macht sie hell)
local GAUGE_WHITE = Color3.fromRGB(235, 230, 220)
local GAUGE_GREY = Color3.fromRGB(150, 146, 138)
local GAUGE_RED = Color3.fromRGB(230, 60, 40)

-- Maße
local W, L = 7.6, 16.5
local HALF = W / 2
local CORE = 2.55 -- halbe Breite des Innenraums / Rumpfes zwischen den Radhäusern
local BAND_X = (CORE + HALF) / 2 -- Mitte der Seitenteile über den Rädern
local BAND_W = HALF - CORE
local SILL = 0.75 -- Unterkante der Karosserie
local NOSE_TOP = 2.25
local BELT = 2.9 -- Oberkante der Türen
local ROOF = 5.3
local FRONT, BACK = -L / 2, L / 2
local WHEEL_FRONT, WHEEL_BACK = -5.3, 5.0
local WHEEL_R = 1.3
local WHEEL_X = 3.15
local ARCH = 1.45 -- halbe Länge der Radausschnitte
local GLASS_X = 3.2
local SHIELD_Z = -4.4 -- Unterkante der Frontscheibe
local ROOF_FRONT, ROOF_BACK = -0.6, 2.6
local TAIL_Z, TAIL_TOP = 6.8, 3.0
local DASH_Z = -1.9 -- Fläche des Armaturenbretts, die zum Fahrer zeigt
local SEAT_X, SEAT_Z = 1.35, 1.0

-- Wo Augen (Kamera) und Hüfte (sitzende Figur) relativ zum Auto liegen
SportsCar.EYES = { Driver = CF(-SEAT_X, 4.5, 1.6), Passenger = CF(SEAT_X, 4.5, 1.6) }
SportsCar.HIPS = { Driver = CF(-SEAT_X, 2.96, 1.2), Passenger = CF(SEAT_X, 2.96, 1.2) }

function SportsCar.build(parent, cframe, options)
	options = options or {}
	local rig = options.rig == true
	local PAINT = options.paint or Color3.fromRGB(14, 14, 16)
	local ACCENT = options.accent or Color3.fromRGB(212, 168, 70)
	local origin = rig and CFrame.new() or (cframe or CFrame.new())

	local model = Instance.new("Model")
	model.Name = rig and "Car" or "SportsCar"

	-- Teile sammeln: normal am Rumpf, in joint() an einem drehbaren Gelenk
	local body = {}
	local joints = {}
	local current = body

	local function part(name, size, offset, color, material, extra)
		local props = {
			Name = name,
			Size = size,
			CFrame = origin * offset,
			Color = color,
			Material = material or M.SmoothPlastic,
			CanTouch = false,
			Parent = model,
		}
		for key, value in extra or {} do
			props[key] = value
		end
		local className = props.ClassName or "Part"
		props.ClassName = nil
		local created = Parts.new(className, props)
		if math.max(size.X, size.Y, size.Z) < 1 then
			created.CastShadow = false
		end
		if rig then
			created.CanCollide = false
			created.CanQuery = false
			created.Massless = true
		end
		table.insert(current, created)
		return created
	end
	local function wedge(name, size, offset, color, material, extra)
		local props = { ClassName = "WedgePart" }
		for key, value in extra or {} do
			props[key] = value
		end
		return part(name, size, offset, color, material, props)
	end
	local function cyl(name, length, diameter, offset, color, material, extra)
		local props = { Shape = Enum.PartType.Cylinder }
		for key, value in extra or {} do
			props[key] = value
		end
		return part(name, V(length, diameter, diameter), offset, color, material, props)
	end
	-- dünne Platte zwischen zwei Punkten (für schräge Scheiben)
	local function plate(name, width, from, to, thickness, color, material, extra)
		return part(name, V(width, thickness, (to - from).Magnitude), CFrame.lookAt((from + to) / 2, to), color, material, extra)
	end
	local function beam(name, from, to, thickness, color, material)
		return part(name, V(thickness, thickness, (to - from).Magnitude), CFrame.lookAt((from + to) / 2, to), color, material)
	end
	-- Block zwischen zwei Höhen und zwei Z-Werten
	local function box(name, x, width, y0, y1, z0, z1, color, material, extra)
		return part(name, V(width, y1 - y0, z1 - z0), CF(x, (y0 + y1) / 2, (z0 + z1) / 2), color, material, extra)
	end
	-- Keil, der nach hinten (+Z) ansteigt; mit `falling` steigt er nach vorne an
	local function ramp(name, x, width, y0, y1, z0, z1, color, material, extra, falling)
		local at = CF(x, (y0 + y1) / 2, (z0 + z1) / 2)
		if falling then
			at *= CFrame.Angles(0, math.pi, 0)
		end
		return wedge(name, V(width, y1 - y0, z1 - z0), at, color, material, extra)
	end
	-- Alles, was in `build` entsteht, dreht sich um `at` (nur bei rig wirklich beweglich)
	local function joint(weldName, at, front, build)
		local list = {}
		table.insert(joints, { weldName = weldName, at = at, front = front, parts = list })
		local before = current
		current = list
		build()
		current = before
	end
	local function frame(parentGui, props)
		local created = Instance.new("Frame")
		created.BorderSizePixel = 0
		for key, value in props do
			created[key] = value
		end
		created.Parent = parentGui
		return created
	end
	local function round(target, scale)
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(scale, 0)
		corner.Parent = target
	end

	local paint = { Reflectance = 0.18 }
	local glass = { Transparency = 0.4, Reflectance = 0.22 }

	------------------------------------------------------------------ Rumpf (Mitte)
	part("Underbody", V(CORE * 2 - 0.1, 0.3, L - 1.0), CF(0, SILL + 0.15, 0), CARBON)
	box("FrontBody", 0, CORE * 2, SILL, 1.5, FRONT + 0.3, SHIELD_Z, PAINT, nil, paint)
	ramp("Nose", 0, CORE * 2, 1.5, NOSE_TOP, FRONT + 0.3, -6.6, PAINT, nil, paint)
	box("HoodBase", 0, CORE * 2, 1.5, NOSE_TOP, -6.6, SHIELD_Z, PAINT, nil, paint)
	ramp("Hood", 0, CORE * 2, NOSE_TOP, BELT, -6.6, SHIELD_Z, PAINT, nil, paint)
	for _, side in { -1, 1 } do
		-- Lüftungsschlitze auf der Haube
		for i = 0, 3 do
			local z = -6.2 + i * 0.32
			local y = NOSE_TOP + (z + 6.6) / 2.2 * (BELT - NOSE_TOP)
			part("HoodVent", V(1.0, 0.03, 0.1), CF(side * 1.1, y + 0.02, z) * CFrame.Angles(math.atan((BELT - NOSE_TOP) / 2.2), 0, 0), BLACK)
		end
	end
	-- Heck: Motorraum unter der Glasscheibe, dahinter das Heckteil
	box("EngineBay", 0, CORE * 2, SILL, 2.6, ROOF_BACK + 0.15, TAIL_Z, CARBON)
	box("Tail", 0, CORE * 2, SILL, TAIL_TOP, TAIL_Z, BACK - 0.3, PAINT, nil, paint)

	------------------------------------------------------------------ Seitenteile
	for _, side in { -1, 1 } do
		local bx = side * BAND_X
		local outer = side * (HALF + 0.005)
		-- vordere Ecke: unten Block, oben schräg bis zur Kotflügelhöhe
		box("FrontCorner", bx, BAND_W, SILL, 1.5, FRONT + 0.3, WHEEL_FRONT - ARCH, PAINT, nil, paint)
		ramp("FrontCornerTop", bx, BAND_W, 1.5, 3.0, FRONT + 0.3, WHEEL_FRONT - ARCH, PAINT, nil, paint)
		-- Kotflügel über den Rädern (höher als Haube und Türen = breite Schultern)
		box("Fender", bx, BAND_W, 2.6, 3.0, WHEEL_FRONT - ARCH, WHEEL_FRONT + ARCH, PAINT, nil, paint)
		ramp("FenderRamp", bx, BAND_W, BELT, 3.0, WHEEL_FRONT + ARCH, WHEEL_FRONT + ARCH + 0.8, PAINT, nil, paint, true)
		box("RearFender", bx, BAND_W, 2.6, 3.25, WHEEL_BACK - ARCH, WHEEL_BACK + ARCH, PAINT, nil, paint)
		ramp("RearFenderRamp", bx, BAND_W, BELT, 3.25, WHEEL_BACK - ARCH - 1.0, WHEEL_BACK - ARCH, PAINT, nil, paint)
		for _, wheelZ in { WHEEL_FRONT, WHEEL_BACK } do
			-- Radhaus innen dunkel
			box("WheelHouse", side * (CORE + 0.03), 0.06, 1.0, 2.6, wheelZ - ARCH, wheelZ + ARCH, BLACK)
			box("ArchLiner", bx, BAND_W, 2.56, 2.62, wheelZ - ARCH, wheelZ + ARCH, BLACK)
			box("ArchLip", side * (HALF - 0.04), 0.1, 2.5, 2.62, wheelZ - ARCH, wheelZ + ARCH, CARBON)
		end
		-- Tür und Seitenteil mit Lufteinlass zwischen den Rädern
		box("Door", bx, BAND_W, SILL, BELT, WHEEL_FRONT + ARCH, 1.0, PAINT, nil, paint)
		box("SidePanel", bx, BAND_W, SILL, BELT, 1.0, WHEEL_BACK - ARCH, PAINT, nil, paint)
		for _, z in { -3.6, 1.0 } do
			box("DoorGap", outer, 0.03, 1.05, BELT - 0.08, z - 0.025, z + 0.025, BLACK)
		end
		box("DoorHandle", side * (HALF + 0.02), 0.05, 2.52, 2.62, 0.1, 0.7, ACCENT, M.Metal)
		box("SideIntake", side * (HALF + 0.01), 0.04, 1.4, 2.45, 1.6, 3.3, BLACK)
		for i = 0, 3 do
			box("IntakeSlat", side * (HALF + 0.03), 0.06, 1.52 + i * 0.26, 1.58 + i * 0.26, 1.6, 3.3, CARBON)
		end
		-- hinten: Ecke bis zum Stoßfänger
		box("RearCorner", bx, BAND_W, SILL, 3.25, WHEEL_BACK + ARCH, BACK - 0.3, PAINT, nil, paint)
		-- Seitenschweller aus Karbon
		box("SideSkirt", bx + side * 0.06, BAND_W + 0.12, SILL - 0.05, 1.05, WHEEL_FRONT + ARCH, WHEEL_BACK - ARCH, CARBON)
		-- Außenspiegel auf einem Arm, mit Blinker
		beam("MirrorArm", V(side * GLASS_X, 3.05, -3.25), V(side * (HALF + 0.3), 3.3, -3.1), 0.1, CARBON)
		part("Mirror", V(0.6, 0.36, 0.65), CF(side * (HALF + 0.42), 3.38, -3.05), PAINT, nil, paint)
		part("MirrorGlass", V(0.5, 0.27, 0.03), CF(side * (HALF + 0.42), 3.38, -2.715), Color3.fromRGB(90, 100, 110), M.Glass, { Reflectance = 0.6 })
		part("Indicator", V(0.06, 0.08, 0.4), CF(side * (HALF + 0.73), 3.38, -3.1), AMBER, M.Neon)
	end

	------------------------------------------------------------------ Glashaus
	plate("Windshield", GLASS_X * 2 + 0.1, V(0, BELT, SHIELD_Z), V(0, ROOF, ROOF_FRONT), 0.08, GLASS, M.Glass, glass)
	part("Roof", V(GLASS_X * 2 + 0.1, 0.15, ROOF_BACK - ROOF_FRONT), CF(0, ROOF + 0.07, (ROOF_FRONT + ROOF_BACK) / 2), PAINT, nil, paint)
	-- flache Scheibe über dem Motor
	local rearFrom, rearTo = V(0, ROOF, ROOF_BACK), V(0, TAIL_TOP, TAIL_Z)
	plate("RearGlass", CORE * 2 + 0.6, rearFrom, rearTo, 0.08, GLASS, M.Glass, glass)
	for i = 1, 4 do
		local at = rearFrom:Lerp(rearTo, i / 5)
		part("RearGlassSlat", V(CORE * 2 + 0.5, 0.04, 0.14), CFrame.lookAt(at, at + (rearTo - rearFrom)) * CF(0, 0.06, 0), BLACK)
	end
	for _, side in { -1, 1 } do
		local x = side * GLASS_X
		local midY = (ROOF + BELT) / 2
		wedge("SideGlassFront", V(0.08, ROOF - BELT, ROOF_FRONT - SHIELD_Z), CF(x, midY, (SHIELD_Z + ROOF_FRONT) / 2), GLASS, M.Glass, glass)
		part("SideGlass", V(0.08, ROOF - BELT, ROOF_BACK - ROOF_FRONT), CF(x, midY, (ROOF_FRONT + ROOF_BACK) / 2), GLASS, M.Glass, glass)
		-- Heck-Seitenteil (Finne) in Wagenfarbe
		ramp("Buttress", side * (GLASS_X - 0.05), 0.2, TAIL_TOP, ROOF, ROOF_BACK, TAIL_Z, PAINT, nil, paint, true)
		beam("APillar", V(x, BELT, SHIELD_Z), V(x, ROOF, ROOF_FRONT), 0.2, BLACK)
		part("RoofRail", V(0.2, 0.2, ROOF_BACK - ROOF_FRONT), CF(x, ROOF, (ROOF_FRONT + ROOF_BACK) / 2), BLACK)
		part("BPillar", V(0.22, ROOF - BELT, 0.25), CF(x, midY, ROOF_BACK - 0.1), BLACK)
		box("WindowSeal", x, 0.12, BELT - 0.04, BELT + 0.04, SHIELD_Z, ROOF_BACK, BLACK)
	end

	------------------------------------------------------------------ Front
	local cornerSlope = math.atan(1.5 / (WHEEL_FRONT - ARCH - FRONT - 0.3))
	local cornerZ = (FRONT + 0.3 + WHEEL_FRONT - ARCH) / 2
	for _, side in { -1, 1 } do
		-- schmale LED-Scheinwerfer auf der schrägen Ecke
		local at = CF(side * BAND_X, 2.28, cornerZ) * CFrame.Angles(-cornerSlope, 0, 0)
		part("HeadlightHousing", V(1.05, 0.06, 1.2), at, BLACK, nil, { Reflectance = 0.2 })
		for i = -1, 1 do
			part("HeadlightLED", V(0.22, 0.05, 0.16), at * CF(i * 0.3, 0.03, -0.15), LED, M.Neon)
		end
		part("DRL", V(0.95, 0.05, 0.06), at * CF(0, 0.03, 0.4), LED, M.Neon)
		local lamp = part("HeadlightLamp", V(0.3, 0.3, 0.3), CF(side * BAND_X, 2.2, cornerZ - 0.3), LED, nil, { Transparency = 1 })
		Parts.light("SpotLight", lamp, {
			Face = Enum.NormalId.Front,
			Range = rig and 60 or 30,
			Angle = rig and 70 or 50,
			Brightness = rig and 1.8 or 1.5,
			Color = Color3.fromRGB(240, 246, 255),
			Shadows = rig,
		})
		part("Indicator", V(0.5, 0.14, 0.06), CF(side * (HALF - 0.4), 1.25, FRONT + 0.27), AMBER, M.Neon)
		-- große Lufteinlässe im Stoßfänger
		box("FrontIntake", side * 2.2, 1.5, 0.95, 1.4, FRONT - 0.02, FRONT + 0.02, BLACK)
		for i = 0, 3 do
			box("IntakeFin", side * (1.55 + i * 0.43), 0.05, 0.95, 1.4, FRONT - 0.05, FRONT + 0.05, CARBON)
		end
	end
	box("FrontBumper", 0, W - 0.3, SILL, 1.5, FRONT, FRONT + 0.3, PAINT, nil, paint)
	box("Grille", 0, 2.2, 0.85, 1.35, FRONT - 0.03, FRONT, BLACK)
	for i = -3, 3 do
		box("GrilleBar", i * 0.3, 0.05, 0.86, 1.34, FRONT - 0.06, FRONT, CARBON)
	end
	box("GrilleFrame", 0, 2.3, 1.35, 1.42, FRONT - 0.06, FRONT, ACCENT, M.Metal)
	cyl("Badge", 0.04, 0.36, CF(0, NOSE_TOP - 0.25, FRONT + 0.75) * CFrame.Angles(-math.atan((NOSE_TOP - 1.5) / 1.35), 0, 0) * ALONG_Y, ACCENT, M.Metal)
	box("Splitter", 0, W + 0.1, 0.58, 0.66, FRONT - 0.1, FRONT + 0.7, CARBON)

	------------------------------------------------------------------ Heck
	box("RearBumper", 0, W - 0.3, SILL, 2.0, BACK - 0.3, BACK, PAINT, nil, paint)
	box("TailLight", 0, W - 1.7, 2.52, 2.68, BACK - 0.33, BACK - 0.27, RED, M.Neon)
	local tailGlow = box("TailLightGlow", 0, 1, 2.52, 2.68, BACK - 0.33, BACK - 0.3, RED, M.Neon)
	Parts.light("PointLight", tailGlow, { Range = 8, Brightness = 0.8, Color = Color3.fromRGB(255, 40, 30) })
	for _, side in { -1, 1 } do
		box("Indicator", side * (HALF - 0.45), 0.5, 2.5, 2.7, BACK - 0.33, BACK - 0.27, AMBER, M.Neon)
		box("ReverseLight", side * 1.6, 0.35, 1.7, 1.85, BACK - 0.03, BACK + 0.02, Color3.fromRGB(220, 220, 220), M.Glass)
	end
	-- Diffusor, Auspuff
	box("Diffuser", 0, CORE * 2, SILL - 0.1, 1.15, BACK - 0.9, BACK + 0.05, CARBON)
	for i = -3, 3 do
		box("DiffuserFin", i * 0.65, 0.05, SILL - 0.1, 1.15, BACK - 0.9, BACK + 0.1, BLACK)
	end
	for _, x in { -1.05, -0.65, 0.65, 1.05 } do
		cyl("Exhaust", 0.4, 0.32, CF(x, 1.35, BACK + 0.05) * ALONG_Z, CHROME, M.Metal)
		cyl("ExhaustInner", 0.41, 0.22, CF(x, 1.35, BACK + 0.05) * ALONG_Z, BLACK)
	end
	-- Heckflügel auf zwei Stützen
	for _, side in { -1, 1 } do
		beam("WingStrut", V(side * 1.6, TAIL_TOP, 7.3), V(side * 1.6, 3.75, 7.55), 0.12, CARBON)
		box("WingPlate", side * (HALF - 0.45), 0.06, 3.45, 3.95, 7.1, 8.0, CARBON)
	end
	part("Wing", V(W - 0.9, 0.1, 0.95), CF(0, 3.8, 7.55) * CFrame.Angles(math.rad(-6), 0, 0), CARBON)
	part("WingLip", V(W - 0.9, 0.12, 0.06), CF(0, 3.86, 8.02), ACCENT, M.Metal)

	-- Kennzeichen vorne und hinten
	local plateText = options.plate or "VIP 1"
	for _, info in { { "FrontPlate", CF(0, 1.1, FRONT - 0.04) }, { "RearPlate", CF(0, 1.45, BACK + 0.03) * CFrame.Angles(0, math.pi, 0) } } do
		local sign = part(info[1], V(2, 0.5, 0.04), info[2], Color3.fromRGB(235, 235, 230))
		Parts.text(Parts.surfaceGui(sign, Enum.NormalId.Front), { Text = plateText, Font = Enum.Font.Code, TextColor3 = Color3.fromRGB(20, 20, 20) })
	end

	------------------------------------------------------------------ Motor (durch die Heckscheibe sichtbar)
	box("EngineBlock", 0, 2.6, 2.6, 3.0, 3.4, 6.0, Color3.fromRGB(36, 36, 40), M.Metal)
	for _, side in { -1, 1 } do
		local cover = box("CamCover", side * 0.75, 0.75, 3.0, 3.25, 3.5, 5.9, RED)
		local gui = Parts.surfaceGui(cover, Enum.NormalId.Top)
		gui.PixelsPerStud = 60
		Parts.text(gui, { Text = "V8", Font = Enum.Font.GothamBlack, TextColor3 = ACCENT, Size = UDim2.fromScale(0.8, 0.25), Position = UDim2.fromScale(0.1, 0.37), Rotation = 90 })
		for i = 0, 3 do
			cyl("CoilPack", 0.12, 0.16, CF(side * 1.25, 3.08, 3.8 + i * 0.6) * ALONG_Y, BLACK)
		end
	end
	box("Plenum", 0, 0.6, 3.0, 3.45, 3.6, 5.6, CARBON)
	cyl("AirFilter", 0.7, 0.55, CF(0, 3.25, 3.3) * ALONG_Z, Color3.fromRGB(60, 60, 64), M.Metal)
	beam("StrutBrace", V(-2.3, 3.2, 3.2), V(2.3, 3.2, 3.2), 0.12, ACCENT)

	------------------------------------------------------------------ Räder (drehen sich)
	for _, side in { -1, 1 } do
		for _, z in { WHEEL_FRONT, WHEEL_BACK } do
			local center = CF(side * WHEEL_X, WHEEL_R, z)
			joint("WheelWeld", center, z < 0, function()
				cyl("Tire", 1.25, WHEEL_R * 2, center, TIRE, M.Rubber)
				-- Felge: dunkles Felgenbett, davor zehn goldene Speichen
				cyl("Rim", 1.29, 1.95, center, Color3.fromRGB(30, 30, 33), M.Metal)
				for spoke = 0, 9 do
					local angle = spoke / 10 * math.pi * 2
					part("Spoke", V(0.06, 0.12, 0.86), center * CF(side * 0.68, 0, 0) * CFrame.Angles(angle, 0, 0) * CF(0, 0, 0.5), ACCENT, M.Metal)
				end
				cyl("WheelCap", 0.08, 0.42, center * CF(side * 0.69, 0, 0), BLACK, M.Metal)
				cyl("WheelLogo", 0.08, 0.22, center * CF(side * 0.7, 0, 0), ACCENT, M.Metal)
			end)
			-- Bremse dreht sich nicht mit (zwischen den Speichen sichtbar)
			cyl("BrakeDisc", 0.02, 1.6, center * CF(side * 0.652, 0, 0), Color3.fromRGB(120, 120, 124), M.Metal)
			part("Caliper", V(0.04, 0.45, 0.32), center * CF(side * 0.66, 0.5, 0.3) * CFrame.Angles(math.rad(35), 0, 0), RED)
		end
	end

	------------------------------------------------------------------ Innenraum: Boden, Wände
	box("CabinFloor", 0, CORE * 2, 1.0, 1.2, SHIELD_Z, ROOF_BACK + 0.15, CARBON)
	box("Carpet", 0, CORE * 2 - 0.1, 1.2, 1.24, -3.4, ROOF_BACK, Color3.fromRGB(30, 30, 32), M.Carpet)
	for _, side in { -1, 1 } do
		box("FloorMat", side * SEAT_X, 1.3, 1.24, 1.28, -1.7, -0.05, BLACK, M.Rubber)
	end
	-- Fußraum eng wie im echten Sportwagen: vorne steigt der Boden steil zur Stirnwand an,
	-- die Radkästen ragen seitlich hinein, die Pedale stehen direkt vor den Füßen.
	box("FootwellFill", 0, CORE * 2 - 0.1, 1.24, 2.2, -3.4, -2.4, Color3.fromRGB(30, 30, 32), M.Carpet)
	ramp("ToeBoard", 0, CORE * 2 - 0.1, 1.24, 2.2, -2.4, -1.75, Color3.fromRGB(30, 30, 32), M.Carpet, nil, true)
	for _, side in { -1, 1 } do
		box("WheelTub", side * (CORE - 0.3), 0.6, 1.24, 2.3, -3.4, -2.0, CARBON)
		ramp("WheelTubSlope", side * (CORE - 0.3), 0.6, 1.24, 2.3, -2.0, -1.6, CARBON, nil, nil, true)
	end
	box("Bulkhead", 0, CORE * 2, 1.2, 3.6, ROOF_BACK, ROOF_BACK + 0.15, LEATHER, M.Leather)
	box("BulkheadTop", 0, CORE * 2, 3.6, 3.68, ROOF_BACK - 0.05, ROOF_BACK + 0.2, CARBON)
	-- Vorne unter der Scheibe
	box("Cowl", 0, CORE * 2, 1.2, BELT, SHIELD_Z, -3.4, DASH)
	ramp("CowlSlope", 0, CORE * 2, BELT, 3.5, SHIELD_Z, -3.4, DASH)

	------------------------------------------------------------------ Armaturenbrett
	box("Dashboard", 0, CORE * 2, 2.2, 3.5, -3.4, DASH_Z, DASH)
	box("DashTop", 0, CORE * 2, 3.5, 3.95, -2.7, DASH_Z, DASH)
	ramp("DashSlope", 0, CORE * 2, 3.5, 3.95, -3.4, -2.7, DASH)
	box("DashPad", 0, CORE * 2, 3.95, 4.0, -2.6, DASH_Z + 0.02, LEATHER, M.Leather)
	box("DashTrim", 0, CORE * 2, 3.0, 3.18, DASH_Z, DASH_Z + 0.04, CARBON)
	box("DashTrimAccent", 1.35, 2.0, 3.06, 3.12, DASH_Z + 0.04, DASH_Z + 0.06, ACCENT, M.Metal)

	-- runde Lüftungsdüsen mit Chromring und goldener Mitte (zeigen zum Fahrer)
	local function roundVent(at, diameter)
		cyl("VentRing", 0.05, diameter + 0.08, at * ALONG_Z, CHROME, M.Metal)
		cyl("Vent", 0.06, diameter, at * CF(0, 0, 0.01) * ALONG_Z, BLACK)
		for i = -1, 1 do
			part("VentSlat", V(diameter * 0.9, 0.025, 0.05), at * CF(0, i * diameter * 0.25, 0.04), Color3.fromRGB(52, 52, 56))
		end
		cyl("VentHub", 0.08, diameter * 0.25, at * CF(0, 0, 0.05) * ALONG_Z, ACCENT, M.Metal)
	end
	roundVent(CF(-2.15, 3.55, DASH_Z + 0.02), 0.42)
	roundVent(CF(2.15, 3.55, DASH_Z + 0.02), 0.42)
	roundVent(CF(-0.3, 3.82, DASH_Z + 0.02), 0.26)
	roundVent(CF(0.3, 3.82, DASH_Z + 0.02), 0.26)
	box("HazardButton", 0, 0.14, 3.75, 3.89, DASH_Z, DASH_Z + 0.05, Color3.fromRGB(190, 30, 30), M.Neon)

	-- Fahrerseite: Lichtschalter, Knieblende
	cyl("LightSwitchRing", 0.05, 0.3, CF(-2.15, 2.9, DASH_Z + 0.02) * ALONG_Z, ALU, M.Metal)
	cyl("LightSwitch", 0.08, 0.24, CF(-2.15, 2.9, DASH_Z + 0.05) * ALONG_Z, BLACK)
	box("KneePad", -1.35, 1.6, 2.3, 2.75, DASH_Z, DASH_Z + 0.05, LEATHER, M.Leather)
	-- Beifahrerseite: Handschuhfach, Haltegriff, Schriftzug
	box("GloveBox", 1.35, 1.6, 2.35, 2.9, DASH_Z, DASH_Z + 0.04, Color3.fromRGB(34, 33, 35))
	box("GloveBoxHandle", 1.35, 0.4, 2.78, 2.84, DASH_Z + 0.04, DASH_Z + 0.08, ALU, M.Metal)
	box("GrabHandle", 1.35, 1.1, 3.3, 3.38, DASH_Z, DASH_Z + 0.12, LEATHER, M.Leather)
	local plaque = box("DashPlaque", 1.35, 0.9, 3.45, 3.62, DASH_Z, DASH_Z + 0.03, Color3.fromRGB(14, 14, 15))
	local plaqueGui = Parts.surfaceGui(plaque, Enum.NormalId.Back)
	plaqueGui.PixelsPerStud = 200
	Parts.text(plaqueGui, { Text = "V8  ·  SPORT", Font = Enum.Font.GothamBold, TextColor3 = ACCENT, Size = UDim2.fromScale(0.9, 0.7), Position = UDim2.fromScale(0.05, 0.15) })
	for _, side in { -1, 1 } do
		local footLight = box("FootwellLight", side * SEAT_X, 0.3, 2.16, 2.2, -2.15, -2.05, Color3.fromRGB(255, 190, 110), M.Neon, { Transparency = 0.4 })
		Parts.light("PointLight", footLight, { Range = 3.5, Brightness = 0.25, Color = Color3.fromRGB(255, 180, 100) })
	end

	------------------------------------------------------------------ Tacho und Drehzahlmesser
	-- Unter einer Lederhaube; vom Fahrersitz sieht man sie durch den oberen Lenkradkranz.
	local CLUSTER_Y = 3.85
	box("ClusterHood", -SEAT_X, 1.75, 4.08, 4.2, -2.45, DASH_Z + 0.25, LEATHER, M.Leather)
	for _, dx in { -0.85, 0.85 } do
		box("ClusterSide", -SEAT_X + dx, 0.06, 3.6, 4.1, -2.2, DASH_Z + 0.22, LEATHER, M.Leather)
	end
	local cluster = box("Cluster", -SEAT_X, 1.6, CLUSTER_Y - 0.24, CLUSTER_Y + 0.24, DASH_Z - 0.02, DASH_Z + 0.03, BLACK)
	local clusterGui = Parts.surfaceGui(cluster, Enum.NormalId.Back, true)
	clusterGui.PixelsPerStud = 220
	for _, info in { { "Speed", 0.22, "km/h", 11, 300 }, { "Rpm", 0.78, "x1000 rpm", 10, 9 } } do
		local name, posX, unit, majors, maxValue = info[1], info[2], info[3], info[4], info[5]
		local dial = frame(clusterGui, {
			Name = name .. "Dial",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(posX, 0.5),
			Size = UDim2.fromScale(0.4, 0.94),
			BackgroundColor3 = Color3.fromRGB(12, 12, 14),
		})
		local aspect = Instance.new("UIAspectRatioConstraint")
		aspect.AspectRatio = 1
		aspect.Parent = dial
		round(dial, 0.5)
		local ring = Instance.new("UIStroke")
		ring.Color = ACCENT
		ring.Thickness = 2
		ring.Parent = dial
		local steps = (majors - 1) * 2
		for t = 0, steps do
			local angle = -120 + t * 240 / steps
			local major = t % 2 == 0
			local redZone = name == "Rpm" and t >= steps - 3
			local holder = frame(dial, { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Rotation = angle })
			frame(holder, {
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.fromScale(0.5, 0.04),
				Size = major and UDim2.fromScale(0.022, 0.09) or UDim2.fromScale(0.012, 0.05),
				BackgroundColor3 = redZone and GAUGE_RED or GAUGE_WHITE,
			})
			if major then
				local r = math.rad(angle)
				Parts.text(dial, {
					Text = tostring(math.round(t / steps * maxValue)),
					TextColor3 = redZone and GAUGE_RED or GAUGE_WHITE,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5 + 0.3 * math.sin(r), 0.5 - 0.3 * math.cos(r)),
					Size = UDim2.fromScale(0.17, 0.09),
				})
			end
		end
		-- Nadel dreht sich um die Mitte (der Client stellt Rotation von -120 bis 120)
		local needleHolder = frame(dial, { Name = name .. "Needle", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Rotation = -120, ZIndex = 2 })
		frame(needleHolder, {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.025, 0.4),
			BackgroundColor3 = Color3.fromRGB(255, 80, 40),
			ZIndex = 2,
		})
		local cap = frame(dial, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.13, 0.13), BackgroundColor3 = Color3.fromRGB(36, 36, 40), ZIndex = 3 })
		round(cap, 0.5)
		Parts.text(dial, {
			Name = name .. "Text",
			Text = name == "Speed" and "0" or "",
			TextColor3 = GAUGE_WHITE,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.72),
			Size = UDim2.fromScale(0.36, 0.13),
			ZIndex = 2,
		})
		Parts.text(dial, {
			Text = unit,
			Font = Enum.Font.Gotham,
			TextColor3 = GAUGE_GREY,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.86),
			Size = UDim2.fromScale(0.42, 0.07),
		})
	end
	-- Mitte: Gang, Temperatur, Tank
	local info = frame(clusterGui, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.6),
		Size = UDim2.fromScale(0.16, 0.66),
		BackgroundColor3 = Color3.fromRGB(6, 8, 10),
	})
	round(info, 0.12)
	Parts.text(info, { Text = "D", Font = Enum.Font.GothamBlack, TextColor3 = ACCENT, Size = UDim2.fromScale(0.6, 0.32), Position = UDim2.fromScale(0.2, 0.04) })
	Parts.text(info, { Text = "4°C", TextColor3 = Color3.fromRGB(150, 200, 255), Size = UDim2.fromScale(0.8, 0.16), Position = UDim2.fromScale(0.1, 0.4) })
	Parts.text(info, { Text = "FUEL", Font = Enum.Font.Gotham, TextColor3 = GAUGE_GREY, Size = UDim2.fromScale(0.6, 0.1), Position = UDim2.fromScale(0.2, 0.62) })
	local fuelBar = frame(info, { Position = UDim2.fromScale(0.12, 0.78), Size = UDim2.fromScale(0.76, 0.07), BackgroundColor3 = Color3.fromRGB(40, 40, 44) })
	frame(fuelBar, { Size = UDim2.fromScale(0.7, 1), BackgroundColor3 = ACCENT })
	Parts.text(clusterGui, {
		Name = "BlinkerArrow",
		Text = "▶",
		TextColor3 = Color3.fromRGB(80, 255, 110),
		TextTransparency = 1,
		Size = UDim2.fromScale(0.08, 0.22),
		Position = UDim2.fromScale(0.46, 0.02),
	})
	Parts.light("PointLight", cluster, { Range = 4, Brightness = 0.8, Color = Color3.fromRGB(255, 200, 120) })

	------------------------------------------------------------------ Mittelkonsole
	box("CenterStack", 0, 1.1, 2.0, 3.2, -2.6, DASH_Z + 0.05, CARBON)
	-- Bildschirm mit Radio
	local screenAt = CF(0, 3.36, DASH_Z + 0.06) * CFrame.Angles(math.rad(-8), 0, 0)
	part("ScreenBezel", V(1.36, 0.66, 0.04), screenAt, BLACK, nil, { Reflectance = 0.15 })
	local screen = part("RadioDisplay", V(1.26, 0.56, 0.03), screenAt * CF(0, 0, 0.02), Color3.fromRGB(6, 8, 10))
	local screenGui = Parts.surfaceGui(screen, Enum.NormalId.Back, true)
	screenGui.PixelsPerStud = 220
	Parts.text(screenGui, {
		Name = "RadioText",
		Text = "FM 98.4  PINE RADIO   18:47",
		Font = Enum.Font.Code,
		TextColor3 = ACCENT,
		Size = UDim2.fromScale(0.94, 0.22),
		Position = UDim2.fromScale(0.03, 0.1),
	})
	local progress = frame(screenGui, { Position = UDim2.fromScale(0.06, 0.44), Size = UDim2.fromScale(0.88, 0.035), BackgroundColor3 = Color3.fromRGB(45, 40, 30) })
	frame(progress, { Size = UDim2.fromScale(0.36, 1), BackgroundColor3 = ACCENT })
	Parts.text(screenGui, {
		Text = "RADIO    MEDIA    NAV    SPORT+",
		Font = Enum.Font.Gotham,
		TextColor3 = Color3.fromRGB(130, 125, 115),
		Size = UDim2.fromScale(0.9, 0.13),
		Position = UDim2.fromScale(0.05, 0.75),
	})
	-- Klima: drei Drehknöpfe und eine Tastenreihe
	for i = -1, 1 do
		cyl("ClimateKnob", 0.12, 0.24, CF(i * 0.36, 2.48, DASH_Z + 0.1) * ALONG_Z, ALU, M.Metal)
		cyl("ClimateKnobCap", 0.13, 0.16, CF(i * 0.36, 2.48, DASH_Z + 0.11) * ALONG_Z, BLACK)
	end
	for i = 0, 5 do
		box("ClimateButton", -0.42 + i * 0.168, 0.13, 2.76, 2.86, DASH_Z + 0.05, DASH_Z + 0.09, i == 2 and ACCENT or Color3.fromRGB(40, 40, 44))
	end
	-- Tunnel zwischen den Sitzen
	box("Tunnel", 0, 1.0, 1.2, 1.95, -2.6, 2.4, CARBON)
	box("TunnelLeather", 0, 1.02, 1.95, 2.0, -0.5, 2.4, LEATHER, M.Leather)
	for _, side in { -1, 1 } do
		box("TunnelSide", side * 0.51, 0.02, 1.3, 1.9, -2.5, 2.3, LEATHER, M.Leather)
	end
	cyl("SelectorRing", 0.04, 0.34, CF(0, 2.0, -0.6) * ALONG_Y, CHROME, M.Metal)
	box("Selector", 0, 0.2, 2.0, 2.32, -0.72, -0.48, LEATHER, M.Leather)
	box("SelectorTop", 0, 0.22, 2.32, 2.36, -0.74, -0.46, ACCENT, M.Metal)
	cyl("StartRing", 0.04, 0.3, CF(-0.22, 1.96, -1.4) * ALONG_Y, ACCENT, M.Metal)
	cyl("StartButton", 0.06, 0.2, CF(-0.22, 1.97, -1.4) * ALONG_Y, RED, M.Neon)
	cyl("DriveModeDial", 0.1, 0.26, CF(0.22, 2.0, -1.4) * ALONG_Y, ALU, M.Metal)
	box("DriveModeMark", 0.22, 0.03, 2.05, 2.06, -1.52, -1.4, RED)
	for _, x in { -0.22, 0.22 } do
		cyl("CupHolder", 0.03, 0.3, CF(x, 1.97, 0.3) * ALONG_Y, BLACK)
	end
	box("Armrest", 0, 0.9, 2.0, 2.3, 1.0, 2.3, LEATHER, M.Leather)

	------------------------------------------------------------------ Pedale (Fahrerseite)
	for _, info in { { "Gas", -0.95, V(0.24, 0.5, 0.06) }, { "Brake", -1.45, V(0.42, 0.32, 0.06) } } do
		local pad = CF(info[2], 1.68, -1.68) * CFrame.Angles(math.rad(-30), 0, 0)
		part("Pedal" .. info[1], info[3], pad, ALU, M.Metal)
		for g = -1, 1 do
			part("PedalGrip", V(info[3].X - 0.06, 0.03, 0.02), pad * CF(0, g * 0.09, 0.04), BLACK, M.Rubber)
		end
		beam("PedalArm", (pad * CF(0, 0.15, -0.03)).Position, V(info[2], 2.2, -2.05), 0.06, CARBON)
	end
	part("FootRest", V(0.35, 0.6, 0.06), CF(-1.85, 1.62, -1.68) * CFrame.Angles(math.rad(-40), 0, 0), ALU, M.Metal)

	------------------------------------------------------------------ Lenkrad (dreht sich)
	local steeringBase = CF(-SEAT_X, 3.62, -1.15) * CFrame.Angles(math.rad(-20), 0, 0)
	part("SteeringColumn", V(0.24, 0.24, 0.9), steeringBase * CF(0, 0, -0.5), CARBON)
	part("ColumnShroud", V(0.44, 0.36, 0.5), steeringBase * CF(0, -0.05, -0.6), DASH)
	for _, side in { -1, 1 } do
		cyl("Stalk", 0.5, 0.06, steeringBase * CF(side * 0.42, 0.03, -0.45) * CFrame.Angles(0, 0, math.rad(-side * 8)), CARBON)
	end
	joint("SteeringWeld", steeringBase, nil, function()
		local radius, segments = 0.6, 28
		for i = 0, segments - 1 do
			local angle = i / segments * math.pi * 2
			-- unten flach (dort sitzt ein gerader Steg)
			if math.sin(angle) > -0.78 then
				local grip = math.abs(math.cos(angle)) > 0.85
				local thick = (grip and 0.17 or 0.14) + (i % 2) * 0.012
				local top = i == segments / 4
				part("WheelRim", V(thick, 2 * math.pi * radius / segments + 0.03, thick), steeringBase * CFrame.Angles(0, 0, angle) * CF(radius, 0, 0), top and ACCENT or LEATHER, M.Leather)
			end
		end
		part("WheelFlat", V(0.75, 0.14, 0.14), steeringBase * CF(0, -0.47, 0), LEATHER, M.Leather)
		for _, side in { -1, 1 } do
			part("WheelSpoke", V(0.42, 0.13, 0.08), steeringBase * CF(side * 0.33, -0.02, 0.02), CARBON)
			for b = 0, 1 do
				part("WheelButton", V(0.08, 0.07, 0.03), steeringBase * CF(side * (0.28 + b * 0.1), 0.03, 0.07), Color3.fromRGB(44, 44, 48))
			end
			-- Schaltwippen hinter dem Lenkrad
			part("ShiftPaddle", V(0.24, 0.3, 0.03), steeringBase * CF(side * 0.36, 0.14, -0.14), ACCENT, M.Metal)
		end
		part("WheelSpokeLow", V(0.1, 0.36, 0.08), steeringBase * CF(0, -0.28, 0.02), CARBON)
		part("WheelHub", V(0.36, 0.3, 0.12), steeringBase * CF(0, -0.02, 0.03), LEATHER, M.Leather)
		cyl("WheelLogo", 0.03, 0.14, steeringBase * CF(0, 0, 0.1) * ALONG_Z, ACCENT, M.Metal)
	end)

	------------------------------------------------------------------ Sitze
	for _, side in { -1, 1 } do
		local x = side * SEAT_X
		for _, rx in { -0.45, 0.45 } do
			box("SeatRail", x + rx, 0.08, 1.24, 1.3, SEAT_Z - 0.9, SEAT_Z + 0.8, ALU, M.Metal)
		end
		box("SeatBase", x, 1.3, 1.28, 1.42, SEAT_Z - 0.75, SEAT_Z + 0.75, CARBON)
		box("SeatCushion", x, 0.9, 1.4, 1.6, SEAT_Z - 0.72, SEAT_Z + 0.72, LEATHER, M.Leather)
		box("CushionInsert", x, 0.5, 1.6, 1.62, SEAT_Z - 0.6, SEAT_Z + 0.6, ALCANTARA, M.SmoothPlastic)
		for _, bx in { -1, 1 } do
			box("CushionBolster", x + bx * 0.55, 0.22, 1.4, 1.78, SEAT_Z - 0.7, SEAT_Z + 0.7, LEATHER, M.Leather)
		end
		-- Lehne nach hinten geneigt, Kopfstütze ist Teil der Schale
		local seatBack = CF(x, 1.45, SEAT_Z + 0.85) * CFrame.Angles(math.rad(15), 0, 0)
		part("SeatBack", V(0.95, 2.1, 0.22), seatBack * CF(0, 1.05, 0), LEATHER, M.Leather)
		part("BackInsert", V(0.5, 1.5, 0.02), seatBack * CF(0, 1.0, -0.12), ALCANTARA, M.SmoothPlastic)
		for _, bx in { -1, 1 } do
			part("SeatWing", V(0.22, 1.8, 0.45), seatBack * CF(bx * 0.56, 0.95, -0.08), LEATHER, M.Leather)
			part("BeltSlot", V(0.18, 0.08, 0.26), seatBack * CF(bx * 0.25, 2.12, 0), BLACK)
		end
		part("SeatShell", V(1.32, 2.7, 0.12), seatBack * CF(0, 1.35, 0.17), CARBON)
		part("HeadRest", V(0.75, 0.55, 0.22), seatBack * CF(0, 2.45, 0), LEATHER, M.Leather)
		part("SeatLogo", V(0.3, 0.1, 0.02), seatBack * CF(0, 2.5, -0.12), ACCENT, M.Metal)
		-- Gurtschloss innen, Gurt aufgerollt an der Wand
		box("Buckle", x - side * 0.62, 0.1, 1.6, 1.85, SEAT_Z + 0.35, SEAT_Z + 0.5, Color3.fromRGB(60, 60, 64), M.Metal)
		box("BeltRoll", side * (CORE - 0.12), 0.2, 3.6, 4.4, ROOF_BACK - 0.3, ROOF_BACK - 0.1, Color3.fromRGB(30, 30, 32), M.Fabric)
	end

	------------------------------------------------------------------ Türverkleidung innen
	for _, side in { -1, 1 } do
		local x = side * (CORE - 0.04)
		box("DoorCard", x, 0.08, 1.24, BELT, -3.4, ROOF_BACK, LEATHER, M.Leather)
		box("DoorCarbon", x - side * 0.02, 0.06, 2.6, BELT - 0.05, -3.2, 1.0, CARBON)
		box("Armrest", side * (CORE - 0.2), 0.3, 2.15, 2.33, -1.4, 1.1, LEATHER, M.Leather)
		box("DoorPull", side * (CORE - 0.2), 0.08, 2.0, 2.15, -0.3, 0.6, ALU, M.Metal)
		box("DoorRelease", side * (CORE - 0.1), 0.05, 2.6, 2.7, -1.7, -1.3, CHROME, M.Metal)
		box("DoorPocket", side * (CORE - 0.15), 0.2, 1.4, 1.75, -2.6, 0.2, Color3.fromRGB(22, 22, 24), M.Fabric)
		cyl("DoorSpeaker", 0.04, 0.5, CF(side * (CORE - 0.09), 1.95, -2.6), Color3.fromRGB(26, 26, 28), M.Fabric)
		cyl("SpeakerRing", 0.03, 0.56, CF(side * (CORE - 0.08), 1.95, -2.6), ALU, M.Metal)
		for i = 0, 1 do
			box("WindowSwitch", side * (CORE - 0.2), 0.1, 2.33, 2.37, -0.9 + i * 0.2, -0.78 + i * 0.2, Color3.fromRGB(40, 40, 44))
		end
		-- Sonnenblende
		box("SunVisor", side * SEAT_X, 1.3, ROOF - 0.2, ROOF - 0.12, ROOF_FRONT + 0.05, ROOF_FRONT + 0.6, ALCANTARA, M.SmoothPlastic)
	end

	------------------------------------------------------------------ Dachhimmel, Spiegel, Licht
	box("Headliner", 0, GLASS_X * 2 - 0.2, ROOF - 0.08, ROOF - 0.02, ROOF_FRONT, ROOF_BACK, ALCANTARA, M.SmoothPlastic)
	local dome = box("DomeLight", 0, 0.5, ROOF - 0.12, ROOF - 0.08, 0.6, 0.9, Color3.fromRGB(230, 225, 210), M.Glass)
	Parts.light("SpotLight", dome, { Face = Enum.NormalId.Bottom, Range = 6, Angle = 90, Brightness = 0.35, Color = Color3.fromRGB(255, 220, 170) })
	beam("MirrorStem", V(0, ROOF - 0.1, ROOF_FRONT + 0.15), V(0, 4.88, ROOF_FRONT + 0.2), 0.08, BLACK)
	local mirrorAt = CF(0, 4.76, ROOF_FRONT + 0.2) * CFrame.Angles(0, math.rad(-8), 0)
	part("RearViewMirror", V(1.0, 0.3, 0.12), mirrorAt, BLACK)
	part("RearViewGlass", V(0.94, 0.24, 0.02), mirrorAt * CF(0, 0, 0.065), Color3.fromRGB(44, 50, 56), nil, { Reflectance = 0.4 })

	------------------------------------------------------------------ Zusammenbauen
	if rig then
		local root = Parts.new("Part", {
			Name = "Root",
			Size = V(1, 1, 1),
			CFrame = CFrame.new(),
			Transparency = 1,
			CanCollide = false,
			CanTouch = false,
			CanQuery = false,
			Parent = model,
		})
		model.PrimaryPart = root
		local function attach(list, to)
			for _, created in list do
				created.Anchored = false
				local weld = Instance.new("WeldConstraint")
				weld.Part0 = to
				weld.Part1 = created
				weld.Parent = created
			end
		end
		attach(body, root)
		for _, info in joints do
			local pivot = Parts.new("Part", {
				Name = info.weldName == "SteeringWeld" and "SteeringHub" or "WheelAxle",
				Size = V(0.2, 0.2, 0.2),
				CFrame = info.at,
				Transparency = 1,
				CanCollide = false,
				CanTouch = false,
				CanQuery = false,
				Massless = true,
				Parent = model,
			})
			pivot.Anchored = false
			local weld = Instance.new("Weld")
			weld.Name = info.weldName
			weld.Part0 = root
			weld.Part1 = pivot
			weld.C0 = info.at
			if info.front ~= nil then
				weld:SetAttribute("Front", info.front)
			end
			weld.Parent = pivot
			attach(info.parts, pivot)
		end
		for seat, at in SportsCar.EYES do
			model:SetAttribute("Eye" .. seat, at)
		end
		for seat, at in SportsCar.HIPS do
			model:SetAttribute("Hip" .. seat, at)
		end
		model.WorldPivot = CFrame.new()
	else
		model.PrimaryPart = model:FindFirstChild("Hood")
		model.WorldPivot = origin
	end
	model.Parent = parent
	return model
end

return SportsCar
