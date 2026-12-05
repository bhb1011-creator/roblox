-- Abzeichen-Logos für den Shop (Gamepässe, Münz-Pakete, Coin Boost, Skins, Sportauto, Kleidung).
-- Alles aus Frames gebaut, alle Maße in Anteilen – passt sich jeder Feldgröße an.
-- ShopLogos.draw(view, id, big): legt das Logo über ein Vorschaufeld (nil entfernt es).
-- Wird vom Shop benutzt und kann in Studio im Edit-Modus einzeln getestet werden.

local ShopLogos = {}

local T = { coin = Color3.fromRGB(230, 184, 84) }

local function create(className, props, children)
	local instance = Instance.new(className)
	for key, value in props do
		if key ~= "Parent" then
			instance[key] = value
		end
	end
	for _, child in children or {} do
		child.Parent = instance
	end
	instance.Parent = props.Parent
	return instance
end

local LOGOS = {
	ThreeHearts = { face = { Color3.fromRGB(170, 34, 44), Color3.fromRGB(52, 6, 12) }, rim = { Color3.fromRGB(255, 214, 196), Color3.fromRGB(160, 92, 84) }, ribbon = Color3.fromRGB(236, 72, 72), ribbonText = Color3.fromRGB(255, 244, 238), label = "3 HEARTS", kicker = "GAME PASS" },
	DoubleCoins = { face = { Color3.fromRGB(176, 128, 36), Color3.fromRGB(62, 40, 8) }, rim = { Color3.fromRGB(255, 236, 170), Color3.fromRGB(150, 104, 30) }, ribbon = Color3.fromRGB(64, 40, 12), ribbonText = Color3.fromRGB(255, 226, 150), label = "2X COINS", kicker = "GAME PASS", rays = true },
	StrongFlashlight = { face = { Color3.fromRGB(52, 70, 100), Color3.fromRGB(10, 14, 24) }, rim = { Color3.fromRGB(220, 228, 240), Color3.fromRGB(100, 110, 128) }, ribbon = Color3.fromRGB(250, 226, 140), ribbonText = Color3.fromRGB(30, 34, 46), label = "FLASHLIGHT", kicker = "GAME PASS" },
	Supervision = { face = { Color3.fromRGB(38, 96, 80), Color3.fromRGB(6, 24, 20) }, rim = { Color3.fromRGB(210, 255, 232), Color3.fromRGB(84, 140, 118) }, ribbon = Color3.fromRGB(30, 60, 50), ribbonText = Color3.fromRGB(196, 255, 224), label = "SUPERVISION", kicker = "GAME PASS", rays = true },
	VipCar = { face = { Color3.fromRGB(56, 50, 56), Color3.fromRGB(8, 8, 10) }, rim = { Color3.fromRGB(255, 226, 140), Color3.fromRGB(150, 104, 30) }, ribbon = Color3.fromRGB(150, 24, 30), ribbonText = Color3.fromRGB(255, 226, 150), label = "VIP CAR", kicker = "GAME PASS", rays = true },
	Coins200 = { face = { Color3.fromRGB(150, 92, 52), Color3.fromRGB(52, 28, 14) }, rim = { Color3.fromRGB(240, 186, 140), Color3.fromRGB(130, 76, 40) }, ribbon = Color3.fromRGB(90, 52, 28), ribbonText = Color3.fromRGB(252, 220, 180), label = "200", kicker = "COINS", coins = 1 },
	Coins500 = { face = { Color3.fromRGB(120, 124, 134), Color3.fromRGB(34, 36, 42) }, rim = { Color3.fromRGB(240, 242, 248), Color3.fromRGB(130, 134, 146) }, ribbon = Color3.fromRGB(52, 56, 66), ribbonText = Color3.fromRGB(236, 240, 250), label = "500", kicker = "COINS", coins = 2 },
	Coins1500 = { face = { Color3.fromRGB(180, 130, 36), Color3.fromRGB(64, 40, 8) }, rim = { Color3.fromRGB(255, 236, 170), Color3.fromRGB(150, 104, 30) }, ribbon = Color3.fromRGB(70, 44, 10), ribbonText = Color3.fromRGB(255, 226, 150), label = "1,500", kicker = "COINS", coins = 3, rays = true },
	Coins5000 = { face = { Color3.fromRGB(92, 40, 120), Color3.fromRGB(24, 8, 36) }, rim = { Color3.fromRGB(255, 226, 140), Color3.fromRGB(150, 104, 30) }, ribbon = Color3.fromRGB(230, 182, 74), ribbonText = Color3.fromRGB(44, 16, 60), label = "5,000", kicker = "COINS", chest = true, rays = true },
	CoinBoost = { face = { Color3.fromRGB(36, 84, 150), Color3.fromRGB(8, 18, 40) }, rim = { Color3.fromRGB(200, 236, 255), Color3.fromRGB(70, 120, 170) }, ribbon = Color3.fromRGB(255, 214, 80), ribbonText = Color3.fromRGB(20, 30, 60), label = "BOOST", kicker = "2X COINS", bolt = true, rays = true },
	-- Skins, Sportauto und Kleidung (die Karten im Shop zeigen dieses Logo statt einer 3D-Figur, die jedes Mal laden müsste).
	-- Glanz-Strahlen nur bei Epic und Legendary.
	SilverSuit = { face = { Color3.fromRGB(70, 86, 118), Color3.fromRGB(10, 14, 28) }, rim = { Color3.fromRGB(240, 244, 250), Color3.fromRGB(130, 136, 150) }, ribbon = Color3.fromRGB(30, 34, 44), ribbonText = Color3.fromRGB(226, 232, 244), label = "SILVER SUIT", kicker = "SUIT", rays = true },
	GoldSuit = { face = { Color3.fromRGB(34, 84, 66), Color3.fromRGB(6, 22, 16) }, rim = { Color3.fromRGB(255, 236, 170), Color3.fromRGB(150, 104, 30) }, ribbon = Color3.fromRGB(60, 38, 10), ribbonText = Color3.fromRGB(255, 226, 150), label = "GOLD SUIT", kicker = "SUIT", rays = true },
	GildedHorror = { face = { Color3.fromRGB(124, 24, 30), Color3.fromRGB(26, 4, 6) }, rim = { Color3.fromRGB(255, 226, 140), Color3.fromRGB(150, 104, 30) }, ribbon = Color3.fromRGB(60, 38, 10), ribbonText = Color3.fromRGB(255, 226, 150), label = "GILDED", kicker = "SARP SKIN", rays = true },
	ShadowSarp = { face = { Color3.fromRGB(70, 46, 104), Color3.fromRGB(8, 6, 14) }, rim = { Color3.fromRGB(214, 196, 240), Color3.fromRGB(100, 84, 130) }, ribbon = Color3.fromRGB(24, 16, 38), ribbonText = Color3.fromRGB(214, 196, 240), label = "SHADOW", kicker = "SARP SKIN", rays = true },
	SportsCar = { face = { Color3.fromRGB(100, 92, 72), Color3.fromRGB(14, 12, 8) }, rim = { Color3.fromRGB(255, 226, 140), Color3.fromRGB(150, 104, 30) }, ribbon = Color3.fromRGB(230, 182, 74), ribbonText = Color3.fromRGB(34, 22, 6), label = "SPORTS CAR", kicker = "CAR", rays = true },
	RainJacket = { face = { Color3.fromRGB(40, 72, 100), Color3.fromRGB(8, 16, 28) }, rim = { Color3.fromRGB(255, 236, 170), Color3.fromRGB(150, 104, 30) }, ribbon = Color3.fromRGB(60, 44, 10), ribbonText = Color3.fromRGB(255, 226, 140), label = "RAIN JACKET", kicker = "JACKET", rays = true },
	FlannelVest = { face = { Color3.fromRGB(70, 74, 92), Color3.fromRGB(16, 18, 28) }, rim = { Color3.fromRGB(255, 214, 196), Color3.fromRGB(160, 92, 84) }, ribbon = Color3.fromRGB(58, 70, 34), ribbonText = Color3.fromRGB(232, 242, 198), label = "FLANNEL VEST", kicker = "JACKET", rays = true },
	LeatherJacket = { face = { Color3.fromRGB(76, 92, 72), Color3.fromRGB(14, 22, 14) }, rim = { Color3.fromRGB(255, 226, 140), Color3.fromRGB(150, 104, 30) }, ribbon = Color3.fromRGB(150, 24, 30), ribbonText = Color3.fromRGB(255, 226, 150), label = "LEATHER", kicker = "JACKET", rays = true },
	DownJacket = { face = { Color3.fromRGB(120, 70, 48), Color3.fromRGB(34, 16, 8) }, rim = { Color3.fromRGB(255, 236, 170), Color3.fromRGB(150, 104, 30) }, ribbon = Color3.fromRGB(22, 42, 82), ribbonText = Color3.fromRGB(255, 226, 150), label = "DOWN JACKET", kicker = "JACKET", rays = true },
	Scarf = { face = { Color3.fromRGB(40, 92, 92), Color3.fromRGB(8, 24, 26) }, rim = { Color3.fromRGB(240, 200, 190), Color3.fromRGB(140, 84, 80) }, ribbon = Color3.fromRGB(110, 30, 34), ribbonText = Color3.fromRGB(255, 226, 214), label = "SCARF", kicker = "NECK" },
	Beanie = { face = { Color3.fromRGB(130, 62, 66), Color3.fromRGB(40, 14, 18) }, rim = { Color3.fromRGB(232, 234, 240), Color3.fromRGB(126, 128, 140) }, ribbon = Color3.fromRGB(34, 52, 92), ribbonText = Color3.fromRGB(220, 236, 255), label = "BEANIE", kicker = "HEAD" },
	Cap = { face = { Color3.fromRGB(78, 78, 92), Color3.fromRGB(16, 16, 22) }, rim = { Color3.fromRGB(236, 238, 244), Color3.fromRGB(126, 128, 140) }, ribbon = Color3.fromRGB(170, 40, 44), ribbonText = Color3.fromRGB(255, 236, 230), label = "CAP", kicker = "HEAD" },
	LeatherGloves = { face = { Color3.fromRGB(60, 88, 104), Color3.fromRGB(10, 22, 30) }, rim = { Color3.fromRGB(240, 216, 180), Color3.fromRGB(140, 104, 68) }, ribbon = Color3.fromRGB(70, 44, 24), ribbonText = Color3.fromRGB(250, 226, 190), label = "GLOVES", kicker = "HANDS" },
	Sunglasses = { face = { Color3.fromRGB(214, 154, 62), Color3.fromRGB(70, 38, 10) }, rim = { Color3.fromRGB(255, 236, 170), Color3.fromRGB(150, 104, 30) }, ribbon = Color3.fromRGB(44, 32, 20), ribbonText = Color3.fromRGB(255, 224, 150), label = "AVIATORS", kicker = "FACE" },
	HikingBoots = { face = { Color3.fromRGB(96, 114, 72), Color3.fromRGB(20, 30, 16) }, rim = { Color3.fromRGB(226, 240, 210), Color3.fromRGB(110, 130, 90) }, ribbon = Color3.fromRGB(60, 44, 28), ribbonText = Color3.fromRGB(240, 226, 196), label = "BOOTS", kicker = "FEET" },
	Headlamp = { face = { Color3.fromRGB(44, 60, 88), Color3.fromRGB(8, 12, 26) }, rim = { Color3.fromRGB(220, 230, 245), Color3.fromRGB(100, 112, 132) }, ribbon = Color3.fromRGB(250, 222, 124), ribbonText = Color3.fromRGB(30, 34, 46), label = "HEADLAMP", kicker = "HEAD" },
	Backpack = { face = { Color3.fromRGB(50, 90, 70), Color3.fromRGB(10, 28, 20) }, rim = { Color3.fromRGB(250, 214, 176), Color3.fromRGB(150, 92, 52) }, ribbon = Color3.fromRGB(84, 44, 22), ribbonText = Color3.fromRGB(252, 226, 190), label = "BACKPACK", kicker = "BACK" },
	-- Bundles und Kleidungs-Sets (Karten zeigen das Logo, die 3D-Figuren laden erst beim Anklicken)
	StarterPack = { face = { Color3.fromRGB(70, 104, 62), Color3.fromRGB(14, 26, 12) }, rim = { Color3.fromRGB(244, 232, 186), Color3.fromRGB(130, 112, 64) }, ribbon = Color3.fromRGB(150, 40, 34), ribbonText = Color3.fromRGB(255, 236, 210), label = "STARTER", kicker = "BUNDLE" },
	GoldenPack = { face = { Color3.fromRGB(126, 92, 30), Color3.fromRGB(24, 16, 6) }, rim = { Color3.fromRGB(255, 236, 170), Color3.fromRGB(150, 104, 30) }, ribbon = Color3.fromRGB(60, 38, 10), ribbonText = Color3.fromRGB(255, 226, 150), label = "GOLDEN PACK", kicker = "BUNDLE", rays = true },
	SarpVip = { face = { Color3.fromRGB(118, 18, 24), Color3.fromRGB(18, 4, 6) }, rim = { Color3.fromRGB(255, 226, 140), Color3.fromRGB(150, 104, 30) }, ribbon = Color3.fromRGB(24, 8, 8), ribbonText = Color3.fromRGB(255, 120, 96), label = "SARP VIP", kicker = "BUNDLE", rays = true },
	Everything = { face = { Color3.fromRGB(120, 70, 30), Color3.fromRGB(40, 8, 10) }, rim = { Color3.fromRGB(255, 236, 170), Color3.fromRGB(150, 104, 30) }, ribbon = Color3.fromRGB(150, 24, 30), ribbonText = Color3.fromRGB(255, 226, 150), label = "EVERYTHING", kicker = "BUNDLE", rays = true },
	HikerSet = { face = { Color3.fromRGB(150, 116, 36), Color3.fromRGB(34, 34, 20) }, rim = { Color3.fromRGB(252, 244, 214), Color3.fromRGB(140, 124, 80) }, ribbon = Color3.fromRGB(46, 50, 30), ribbonText = Color3.fromRGB(252, 236, 170), label = "HIKER", kicker = "SET" },
	NightWalkSet = { face = { Color3.fromRGB(34, 46, 92), Color3.fromRGB(6, 8, 18) }, rim = { Color3.fromRGB(214, 226, 255), Color3.fromRGB(100, 112, 150) }, ribbon = Color3.fromRGB(16, 20, 40), ribbonText = Color3.fromRGB(214, 226, 255), label = "NIGHT WALK", kicker = "SET" },
	RoadTripSet = { face = { Color3.fromRGB(176, 86, 40), Color3.fromRGB(40, 14, 12) }, rim = { Color3.fromRGB(255, 230, 186), Color3.fromRGB(150, 92, 52) }, ribbon = Color3.fromRGB(40, 14, 12), ribbonText = Color3.fromRGB(255, 220, 170), label = "ROAD TRIP", kicker = "SET" },
	-- Kiosk: Revives (Erste-Hilfe-Koffer mit Kreuz)
	Revive = { face = { Color3.fromRGB(150, 30, 34), Color3.fromRGB(34, 6, 8) }, rim = { Color3.fromRGB(248, 236, 226), Color3.fromRGB(150, 120, 110) }, ribbon = Color3.fromRGB(240, 232, 220), ribbonText = Color3.fromRGB(140, 24, 28), label = "REVIVE", kicker = "EXTRA LIFE" },
	Revive3 = { face = { Color3.fromRGB(150, 30, 34), Color3.fromRGB(34, 6, 8) }, rim = { Color3.fromRGB(255, 226, 140), Color3.fromRGB(150, 104, 30) }, ribbon = Color3.fromRGB(240, 232, 220), ribbonText = Color3.fromRGB(140, 24, 28), label = "3X REVIVE", kicker = "EXTRA LIVES", rays = true },
}

local function round(frame)
	create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = frame })
	return frame
end

-- kleines Teil im Symbol-Feld (Position/Größe in Anteilen des Feldes)
local function shape(parent, x, y, w, h, color, z, props)
	local f = create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(x, y), Size = UDim2.fromScale(w, h), BackgroundColor3 = color, BorderSizePixel = 0, ZIndex = z, Parent = parent })
	for key, value in props or {} do
		f[key] = value
	end
	return f
end

local function vgrad(frame, top, bottom, rotation)
	create("UIGradient", { Rotation = rotation or 90, Color = ColorSequence.new(top, bottom), Parent = frame })
	return frame
end

-- Glanzlicht: weiße Fläche, die nach unten ausblendet
local function gloss(parent, x, y, w, h, z, strength)
	local g = round(shape(parent, x, y, w, h, Color3.new(1, 1, 1), z))
	create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1 - (strength or 0.35)), NumberSequenceKeypoint.new(1, 1) }), Parent = g })
	return g
end

local function heart(parent, x, y, size, color, z)
	local box = shape(parent, x, y, size, size, color, z, { BackgroundTransparency = 1 })
	local dark = color:Lerp(Color3.new(0, 0, 0), 0.35)
	vgrad(round(shape(box, 0.3, 0.36, 0.52, 0.52, color, z)), color, dark)
	vgrad(round(shape(box, 0.7, 0.36, 0.52, 0.52, color, z)), color, dark)
	vgrad(shape(box, 0.5, 0.56, 0.52, 0.52, color, z, { Rotation = 45 }), color:Lerp(dark, 0.4), dark, 45)
	round(shape(box, 0.3, 0.3, 0.16, 0.12, Color3.new(1, 1, 1), z + 1, { BackgroundTransparency = 0.35, Rotation = -30 }))
	return box
end

-- Münze von vorne
local function coinFace(parent, x, y, size, z, label)
	local c = vgrad(round(shape(parent, x, y, size, size, T.coin, z)), Color3.fromRGB(255, 226, 130), Color3.fromRGB(196, 140, 40))
	create("UIStroke", { Color = Color3.fromRGB(130, 86, 24), Thickness = 2, Parent = c })
	local ring = round(shape(c, 0.5, 0.5, 0.74, 0.74, T.coin, z, { BackgroundTransparency = 1 }))
	create("UIStroke", { Color = Color3.fromRGB(150, 100, 30), Thickness = 1.5, Transparency = 0.25, Parent = ring })
	-- Riffelung am Rand
	for i = 0, 15 do
		local a = i / 16 * math.pi * 2
		shape(c, 0.5 + math.cos(a) * 0.46, 0.5 + math.sin(a) * 0.46, 0.03, 0.08, Color3.fromRGB(150, 100, 30), z + 1, { Rotation = math.deg(a) + 90, BackgroundTransparency = 0.35 })
	end
	gloss(c, 0.42, 0.3, 0.5, 0.3, z + 1, 0.5)
	if not label then
		create("TextLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, Text = "★", TextScaled = true, TextColor3 = Color3.fromRGB(176, 120, 36), ZIndex = z + 2, Parent = c })
	end
	if label then
		create("TextLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.53), Size = UDim2.fromScale(0.7, 0.55), BackgroundTransparency = 1, Font = Enum.Font.Bangers, Text = label, TextScaled = true, TextColor3 = Color3.fromRGB(110, 70, 18), ZIndex = z + 2, Parent = c })
	end
	return c
end

-- Münzstapel von der Seite
local function coinStack(parent, x, bottom, width, count, z)
	for i = 0, count - 1 do
		local piece = vgrad(shape(parent, x, bottom - i * 0.075, width, 0.085, T.coin, z + i), Color3.fromRGB(255, 220, 120), Color3.fromRGB(170, 116, 30))
		create("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = piece })
		create("UIStroke", { Color = Color3.fromRGB(120, 78, 20), Thickness = 1, Parent = piece })
	end
end

-- Funkeln: kleiner Stern aus zwei dünnen Strichen
local function sparkle(parent, x, y, size, color, z)
	-- weicher Schein, dann zwei spitz auslaufende Strahlen (senkrecht und waagerecht)
	local glow = round(shape(parent, x, y, size * 0.9, size * 0.9, color, z))
	create("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) }), Parent = glow })
	for _, r in { 0, 90 } do
		local ray = shape(parent, x, y, size * 0.09, size * 1.1, Color3.new(1, 1, 1), z + 1, { Rotation = r })
		create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) }), Parent = ray })
	end
	shape(parent, x, y, size * 0.2, size * 0.2, Color3.new(1, 1, 1), z + 2, { Rotation = 45 })
end

-- Linie zwischen zwei Punkten im Feld (für Zickzack, Speedlines)
local function line(parent, x1, y1, x2, y2, thick, color, z, transparency)
	local dx, dy = x2 - x1, y2 - y1
	local length = math.sqrt(dx * dx + dy * dy)
	return shape(parent, (x1 + x2) / 2, (y1 + y2) / 2, length, thick, color, z, { Rotation = math.deg(math.atan2(dy, dx)), BackgroundTransparency = transparency or 0 })
end

local ICONS = {}
function ICONS.ThreeHearts(icon, style, z)
	-- Herzschlag-Linie hinter den Herzen
	-- Herzschlag-Linie unter den Herzen
	local pulse = { { 0.04, 0.9 }, { 0.36, 0.9 }, { 0.42, 0.8 }, { 0.48, 0.98 }, { 0.54, 0.84 }, { 0.6, 0.9 }, { 0.96, 0.9 } }
	for i = 1, #pulse - 1 do
		line(icon, pulse[i][1], pulse[i][2], pulse[i + 1][1], pulse[i + 1][2], 0.03, Color3.fromRGB(255, 200, 190), z, 0.25)
	end
	heart(icon, 0.18, 0.52, 0.38, Color3.fromRGB(226, 70, 76), z)
	heart(icon, 0.82, 0.52, 0.38, Color3.fromRGB(226, 70, 76), z)
	heart(icon, 0.5, 0.42, 0.6, Color3.fromRGB(246, 70, 72), z + 2)
	sparkle(icon, 0.74, 0.18, 0.16, Color3.fromRGB(255, 220, 210), z + 4)
end
-- Erste-Hilfe-Koffer: heller Koffer mit rotem Kreuz und dunklem Griff
local function medkit(parent, x, y, size, z)
	local box = shape(parent, x, y, size, size * 0.72, Color3.new(1, 1, 1), z, { BackgroundTransparency = 1 })
	local handle = shape(box, 0.5, 0.02, 0.4, 0.2, Color3.fromRGB(40, 36, 38), z, { BackgroundTransparency = 1 })
	create("UICorner", { CornerRadius = UDim.new(0.4, 0), Parent = handle })
	create("UIStroke", { Color = Color3.fromRGB(40, 36, 38), Thickness = 3, Parent = handle })
	local case = vgrad(shape(box, 0.5, 0.58, 1, 0.84, Color3.fromRGB(246, 240, 232), z + 1), Color3.fromRGB(255, 252, 246), Color3.fromRGB(206, 196, 186))
	create("UICorner", { CornerRadius = UDim.new(0.16, 0), Parent = case })
	create("UIStroke", { Color = Color3.fromRGB(90, 70, 66), Thickness = 1.5, Parent = case })
	local red = Color3.fromRGB(206, 40, 44)
	shape(case, 0.5, 0.52, 0.2, 0.62, red, z + 2)
	shape(case, 0.5, 0.52, 0.42, 0.3, red, z + 2)
	gloss(case, 0.5, 0.2, 0.86, 0.26, z + 3, 0.45)
	return box
end
function ICONS.Revive(icon, style, z)
	-- Herzschlag-Linie hinter dem Koffer: er bringt dich zurück
	local pulse = { { 0.02, 0.62 }, { 0.2, 0.62 }, { 0.26, 0.48 }, { 0.32, 0.76 }, { 0.38, 0.62 }, { 0.98, 0.62 } }
	for i = 1, #pulse - 1 do
		line(icon, pulse[i][1], pulse[i][2], pulse[i + 1][1], pulse[i + 1][2], 0.03, Color3.fromRGB(255, 200, 190), z, 0.35)
	end
	medkit(icon, 0.56, 0.54, 0.66, z + 1)
	sparkle(icon, 0.86, 0.18, 0.16, Color3.fromRGB(255, 230, 220), z + 6)
end
function ICONS.Revive3(icon, style, z)
	medkit(icon, 0.26, 0.6, 0.42, z)
	medkit(icon, 0.74, 0.6, 0.42, z)
	medkit(icon, 0.5, 0.48, 0.52, z + 4)
	sparkle(icon, 0.88, 0.16, 0.16, Color3.fromRGB(255, 240, 190), z + 9)
end
function ICONS.DoubleCoins(icon, style, z)
	coinFace(icon, 0.36, 0.56, 0.56, z, nil)
	coinFace(icon, 0.6, 0.46, 0.7, z + 3, "2x")
	for i = 0, 2 do
		line(icon, 0.02, 0.3 + i * 0.12, 0.2, 0.3 + i * 0.12, 0.03, Color3.fromRGB(255, 226, 150), z, 0.3 + i * 0.15)
	end
	sparkle(icon, 0.9, 0.16, 0.18, Color3.fromRGB(255, 240, 190), z + 8)
	sparkle(icon, 0.16, 0.86, 0.12, Color3.fromRGB(255, 240, 190), z + 8)
end
function ICONS.StrongFlashlight(icon, style, z)
	local beam = shape(icon, 0.7, 0.33, 0.95, 0.42, Color3.fromRGB(255, 240, 190), z, { Rotation = -35 })
	create("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = beam })
	create("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.05), NumberSequenceKeypoint.new(0.7, 0.75), NumberSequenceKeypoint.new(1, 1) }), Parent = beam })
	local body = vgrad(shape(icon, 0.32, 0.68, 0.5, 0.17, Color3.fromRGB(46, 46, 52), z + 1, { Rotation = -35 }), Color3.fromRGB(90, 90, 100), Color3.fromRGB(24, 24, 28))
	create("UICorner", { CornerRadius = UDim.new(0.35, 0), Parent = body })
	for i = 0, 2 do
		shape(icon, 0.24 + i * 0.07, 0.73 - i * 0.05, 0.03, 0.16, Color3.fromRGB(20, 20, 24), z + 2, { Rotation = -35 })
	end
	vgrad(shape(icon, 0.52, 0.53, 0.2, 0.28, Color3.fromRGB(90, 90, 100), z + 1, { Rotation = -35 }), Color3.fromRGB(150, 150, 160), Color3.fromRGB(50, 50, 58))
	round(shape(icon, 0.57, 0.48, 0.15, 0.15, Color3.fromRGB(255, 250, 220), z + 3))
	-- Schalter am Griff
	vgrad(shape(icon, 0.38, 0.6, 0.07, 0.05, Color3.fromRGB(200, 40, 40), z + 3, { Rotation = -35 }), Color3.fromRGB(240, 80, 70), Color3.fromRGB(140, 20, 20))
	-- Staub im Lichtkegel
	local rng = Random.new(3)
	for _ = 1, 9 do
		round(shape(icon, rng:NextNumber(0.62, 0.98), rng:NextNumber(0.05, 0.4), 0.025, 0.025, Color3.new(1, 1, 1), z + 1, { BackgroundTransparency = rng:NextNumber(0.2, 0.6) }))
	end
end
function ICONS.Supervision(icon, style, z)
	for i = 0, 11 do
		shape(icon, 0.5, 0.5, 0.025, 1.02, style.rim[1], z, { Rotation = i * 15, BackgroundTransparency = i % 2 == 0 and 0.45 or 0.7 })
	end
	local white = vgrad(shape(icon, 0.5, 0.5, 0.84, 0.46, Color3.new(1, 1, 1), z + 1), Color3.fromRGB(250, 248, 240), Color3.fromRGB(196, 192, 182))
	create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = white })
	create("UIStroke", { Color = Color3.fromRGB(10, 30, 24), Thickness = 2, Parent = white })
	vgrad(round(shape(icon, 0.5, 0.5, 0.38, 0.38, Color3.fromRGB(60, 170, 120), z + 2)), Color3.fromRGB(110, 220, 160), Color3.fromRGB(20, 100, 70))
	round(shape(icon, 0.5, 0.5, 0.17, 0.17, Color3.fromRGB(8, 12, 10), z + 3))
	round(shape(icon, 0.57, 0.43, 0.07, 0.07, Color3.new(1, 1, 1), z + 4))
	-- Wimpern oben
	for i = -2, 2 do
		line(icon, 0.5 + i * 0.13, 0.27 - math.abs(i) * -0.02, 0.5 + i * 0.17, 0.13 + math.abs(i) * 0.05, 0.03, Color3.fromRGB(10, 30, 24), z + 2)
	end
	-- Spiegelung eines Gegenstands in der Pupille
	round(shape(icon, 0.45, 0.56, 0.035, 0.035, Color3.fromRGB(255, 220, 120), z + 4))
end
function ICONS.VipCar(icon, style, z)
	for i = -1, 1 do
		create("TextLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5 + i * 0.24, i == 0 and 0.13 or 0.2), Size = UDim2.fromScale(i == 0 and 0.24 or 0.18, i == 0 and 0.24 or 0.18), Rotation = i * 14, BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, Text = "★", TextScaled = true, TextColor3 = style.rim[1], TextStrokeColor3 = style.rim[2], TextStrokeTransparency = 0.2, ZIndex = z, Parent = icon })
	end
	local red, dark = Color3.fromRGB(196, 36, 42), Color3.fromRGB(92, 12, 16)
	local body = vgrad(shape(icon, 0.5, 0.63, 0.96, 0.21, red, z), red, dark)
	create("UICorner", { CornerRadius = UDim.new(0.4, 0), Parent = body })
	local cabin = vgrad(shape(icon, 0.46, 0.49, 0.5, 0.17, red, z), red:Lerp(Color3.new(1, 1, 1), 0.1), dark)
	create("UICorner", { CornerRadius = UDim.new(0.6, 0), Parent = cabin })
	for _, x in { 0.36, 0.56 } do
		vgrad(shape(icon, x, 0.5, 0.17, 0.09, Color3.new(1, 1, 1), z + 1), Color3.fromRGB(190, 220, 240), Color3.fromRGB(80, 110, 130))
	end
	shape(icon, 0.5, 0.6, 0.88, 0.02, Color3.fromRGB(255, 220, 140), z + 1, { BackgroundTransparency = 0.3 })
	round(shape(icon, 0.95, 0.6, 0.07, 0.06, Color3.fromRGB(255, 244, 200), z + 2))
	-- Lichtkegel des Scheinwerfers
	local glow = shape(icon, 1.08, 0.6, 0.26, 0.14, Color3.fromRGB(255, 240, 190), z + 1)
	create("UIGradient", { Transparency = NumberSequence.new(0.3, 1), Parent = glow })
	-- Fahrtwind hinter dem Auto
	for i = 0, 2 do
		line(icon, -0.12, 0.54 + i * 0.07, 0.02, 0.54 + i * 0.07, 0.025, style.rim[1], z, 0.3 + i * 0.2)
	end
	-- Nummernschild „VIP“
	local plate = shape(icon, 0.5, 0.7, 0.2, 0.08, Color3.fromRGB(240, 236, 220), z + 2)
	create("UIStroke", { Color = Color3.fromRGB(30, 30, 30), Thickness = 1, Parent = plate })
	create("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, Text = "VIP", TextScaled = true, TextColor3 = Color3.fromRGB(30, 30, 30), ZIndex = z + 3, Parent = plate })
	for _, x in { 0.26, 0.74 } do
		round(shape(icon, x, 0.75, 0.2, 0.2, Color3.fromRGB(16, 16, 18), z + 2))
		vgrad(round(shape(icon, x, 0.75, 0.1, 0.1, style.rim[1], z + 3)), style.rim[1], style.rim[2])
	end
end
------------------------------------------------------------------ Kleidung, Anzüge, Sarp-Skins, Sportauto
local BLACK = Color3.new(0, 0, 0)
local function darker(color, amount)
	return color:Lerp(BLACK, amount or 0.35)
end
local function lighter(color, amount)
	return color:Lerp(Color3.new(1, 1, 1), amount or 0.25)
end

-- Kasten mit Farbverlauf (oben heller, unten dunkler) und runden Ecken (radius 0 bis 0.5)
local function box(parent, x, y, w, h, color, z, radius, props)
	local f = vgrad(shape(parent, x, y, w, h, color, z, props), lighter(color, 0.14), darker(color, 0.22))
	if radius then
		create("UICorner", { CornerRadius = UDim.new(radius, 0), Parent = f })
	end
	return f
end

-- Halbkreis (Kuppel): Mitte x, Unterkante `bottom`, Breite w
local function dome(parent, x, bottom, w, color, z)
	local clip = shape(parent, x, bottom - w * 0.25, w, w * 0.5, color, z, { BackgroundTransparency = 1, ClipsDescendants = true })
	local circle = round(shape(clip, 0.5, 1, 1, 2, color, z))
	create("UIGradient", { Rotation = 90, Color = ColorSequence.new(lighter(color, 0.18), darker(color, 0.25)), Parent = circle })
	return clip, circle
end

local SILVER = Color3.fromRGB(214, 218, 226)

-- Ärmel einer Jacke von vorne (leicht nach außen), mit Bündchen
local function sleeves(icon, z, color, bodyWidth, length)
	length = length or 0.6
	for _, side in { -1, 1 } do
		local x = 0.5 + side * (bodyWidth / 2 + 0.065)
		box(icon, x, 0.58, 0.16, length, color, z, 0.4, { Rotation = side * -9 })
		box(icon, x + side * 0.045, 0.58 + length / 2 - 0.03, 0.15, 0.065, darker(color, 0.3), z + 1, 0.35, { Rotation = side * -9 })
	end
end

-- Kragen: zwei gedrehte Quadrate am Hals
local function collar(icon, z, color, size)
	for _, side in { -1, 1 } do
		box(icon, 0.5 + side * 0.075, 0.25, size or 0.14, size or 0.14, color, z, 0.12, { Rotation = 45 })
	end
end

function ICONS.RainJacket(icon, style, z)
	local yellow = Color3.fromRGB(246, 200, 46)
	-- Kapuze hinter dem Hals
	box(icon, 0.5, 0.2, 0.36, 0.24, darker(yellow, 0.12), z, 0.5)
	sleeves(icon, z + 1, Color3.fromRGB(238, 190, 38), 0.46)
	box(icon, 0.5, 0.58, 0.46, 0.66, yellow, z + 2, 0.1)
	-- Reißverschluss mit Zieher
	shape(icon, 0.5, 0.6, 0.016, 0.62, Color3.fromRGB(70, 56, 10), z + 4)
	box(icon, 0.5, 0.33, 0.04, 0.06, SILVER, z + 5, 0.3)
	-- Kordeln der Kapuze
	for _, x in { 0.45, 0.55 } do
		shape(icon, x, 0.38, 0.018, 0.1, Color3.fromRGB(250, 246, 236), z + 4)
	end
	-- Brusttaschen mit Klappe
	for _, side in { -1, 1 } do
		box(icon, 0.5 + side * 0.13, 0.69, 0.13, 0.12, darker(yellow, 0.1), z + 4, 0.15)
		box(icon, 0.5 + side * 0.13, 0.635, 0.14, 0.04, darker(yellow, 0.28), z + 5, 0.4)
		-- Reflektorstreifen an den Ärmeln
		box(icon, 0.5 + side * 0.335, 0.72, 0.15, 0.04, Color3.fromRGB(226, 230, 236), z + 3, 0.3, { Rotation = side * -9 })
	end
	-- Regentropfen
	for _, d in { { 0.14, 0.14 }, { 0.86, 0.22 }, { 0.2, 0.9 }, { 0.84, 0.88 } } do
		round(shape(icon, d[1], d[2], 0.05, 0.075, Color3.fromRGB(176, 220, 255), z + 6, { BackgroundTransparency = 0.25 }))
	end
	gloss(icon, 0.5, 0.4, 0.4, 0.3, z + 7, 0.2)
end

function ICONS.FlannelVest(icon, style, z)
	local red = Color3.fromRGB(184, 46, 40)
	sleeves(icon, z, red, 0.5)
	local shirt = box(icon, 0.5, 0.58, 0.5, 0.66, red, z + 1, 0.1)
	shirt.ClipsDescendants = true
	-- Karomuster
	for i = 0, 5 do
		shape(shirt, 0.1 + i * 0.16, 0.5, 0.06, 1, Color3.fromRGB(30, 10, 10), z + 2, { BackgroundTransparency = 0.6 })
		shape(shirt, 0.5, 0.06 + i * 0.17, 1, 0.07, Color3.fromRGB(30, 10, 10), z + 2, { BackgroundTransparency = 0.6 })
	end
	collar(icon, z + 5, darker(red, 0.2))
	-- Weste (olivgrün), vorne offen
	local vest = Color3.fromRGB(94, 110, 60)
	for _, side in { -1, 1 } do
		box(icon, 0.5 + side * 0.15, 0.61, 0.19, 0.6, vest, z + 4, 0.12)
	end
	for i = 0, 2 do
		local button = round(shape(icon, 0.575, 0.46 + i * 0.12, 0.04, 0.04, Color3.fromRGB(222, 198, 146), z + 6))
		create("UIStroke", { Color = Color3.fromRGB(80, 60, 30), Thickness = 1, Parent = button })
	end
	box(icon, 0.4, 0.66, 0.09, 0.07, darker(vest, 0.22), z + 5, 0.15)
	gloss(icon, 0.5, 0.4, 0.4, 0.3, z + 7, 0.14)
end

function ICONS.LeatherJacket(icon, style, z)
	local brown = Color3.fromRGB(104, 64, 40)
	sleeves(icon, z, Color3.fromRGB(94, 58, 36), 0.48)
	box(icon, 0.5, 0.58, 0.48, 0.66, brown, z + 1, 0.1)
	-- Taillenbund mit Schnalle
	box(icon, 0.5, 0.87, 0.5, 0.07, darker(brown, 0.3), z + 3, 0.3)
	box(icon, 0.5, 0.87, 0.06, 0.05, SILVER, z + 4, 0.2)
	-- Revers, nach außen geklappt, mit Nieten
	for _, side in { -1, 1 } do
		box(icon, 0.5 + side * 0.09, 0.37, 0.11, 0.3, lighter(brown, 0.16), z + 3, 0.15, { Rotation = side * -20 })
		for i = 0, 1 do
			round(shape(icon, 0.5 + side * (0.1 + i * 0.035), 0.3 + i * 0.07, 0.024, 0.024, SILVER, z + 5))
		end
	end
	-- Reißverschluss schräg, Brusttasche mit Reißverschluss
	line(icon, 0.53, 0.3, 0.47, 0.84, 0.018, SILVER, z + 4)
	line(icon, 0.6, 0.55, 0.7, 0.55, 0.016, SILVER, z + 4)
	line(icon, 0.3, 0.55, 0.4, 0.55, 0.016, SILVER, z + 4)
	gloss(icon, 0.5, 0.38, 0.4, 0.22, z + 6, 0.24)
end

function ICONS.DownJacket(icon, style, z)
	local blue = Color3.fromRGB(58, 110, 178)
	-- Ärmel: je drei Wülste
	for _, side in { -1, 1 } do
		for i = 0, 2 do
			box(icon, 0.5 + side * (0.285 + i * 0.027), 0.4 + i * 0.17, 0.16, 0.19, blue, z, 0.5, { Rotation = side * -9 })
		end
	end
	-- Körper: vier gesteppte Wülste
	for i = 0, 3 do
		local row = box(icon, 0.5, 0.36 + i * 0.16, 0.5, 0.2, blue, z + 1 + i, 0.5)
		round(shape(row, 0.3, 0.3, 0.36, 0.2, Color3.new(1, 1, 1), z + 2 + i, { BackgroundTransparency = 0.78 }))
	end
	-- hoher Stehkragen und Reißverschluss
	box(icon, 0.5, 0.2, 0.3, 0.13, darker(blue, 0.12), z + 7, 0.5)
	shape(icon, 0.5, 0.62, 0.014, 0.5, SILVER, z + 7)
	box(icon, 0.5, 0.36, 0.035, 0.05, SILVER, z + 8, 0.3)
	sparkle(icon, 0.9, 0.12, 0.16, Color3.fromRGB(214, 236, 255), z + 9)
	sparkle(icon, 0.12, 0.88, 0.12, Color3.fromRGB(214, 236, 255), z + 9)
end

function ICONS.Beanie(icon, style, z)
	local wool = Color3.fromRGB(70, 110, 176)
	round(shape(icon, 0.5, 0.2, 0.2, 0.2, lighter(wool, 0.3), z + 3))
	for i = 0, 5 do
		local a = i / 6 * math.pi * 2
		shape(icon, 0.5 + math.cos(a) * 0.06, 0.2 + math.sin(a) * 0.06, 0.03, 0.07, lighter(wool, 0.5), z + 4, { Rotation = math.deg(a) + 90, BackgroundTransparency = 0.4 })
	end
	local _, circle = dome(icon, 0.5, 0.68, 0.7, wool, z + 1)
	gloss(circle, 0.36, 0.3, 0.4, 0.18, z + 2, 0.3)
	-- Umschlag mit Rippen
	local cuff = box(icon, 0.5, 0.72, 0.78, 0.2, darker(wool, 0.15), z + 2, 0.2)
	cuff.ClipsDescendants = true
	for i = 0, 11 do
		shape(cuff, 0.06 + i * 0.079, 0.5, 0.03, 1, Color3.new(0, 0, 0), z + 3, { BackgroundTransparency = 0.72 })
	end
	sparkle(icon, 0.86, 0.22, 0.14, Color3.fromRGB(220, 236, 255), z + 6)
end

function ICONS.Cap(icon, style, z)
	local navy = Color3.fromRGB(64, 100, 176)
	-- Schirm nach rechts
	box(icon, 0.72, 0.64, 0.46, 0.1, darker(navy, 0.1), z + 2, 0.5, { Rotation = 6 })
	local _, circle = dome(icon, 0.44, 0.66, 0.66, navy, z + 1)
	gloss(circle, 0.36, 0.3, 0.4, 0.18, z + 2, 0.3)
	-- Knopf, Naht und Verstellband hinten
	round(shape(icon, 0.44, 0.33, 0.06, 0.06, darker(navy, 0.2), z + 3))
	box(icon, 0.44, 0.6, 0.66, 0.05, darker(navy, 0.25), z + 3, 0.3)
	box(icon, 0.1, 0.62, 0.1, 0.07, darker(navy, 0.1), z + 3, 0.3)
	-- aufgenähtes Abzeichen
	local patch = box(icon, 0.56, 0.5, 0.15, 0.12, Color3.fromRGB(196, 54, 50), z + 3, 0.2)
	create("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, Text = "★", TextScaled = true, TextColor3 = Color3.fromRGB(255, 236, 200), ZIndex = z + 4, Parent = patch })
end

function ICONS.Scarf(icon, style, z)
	local red = Color3.fromRGB(176, 52, 52)
	local cream = Color3.fromRGB(244, 224, 196)
	-- herabhängende Enden (hinten kürzer, vorne länger) mit Fransen
	local back = box(icon, 0.6, 0.64, 0.2, 0.42, darker(red, 0.2), z, 0.1, { Rotation = -8 })
	local front = box(icon, 0.4, 0.68, 0.22, 0.5, red, z + 2, 0.1, { Rotation = 6 })
	front.ClipsDescendants = true
	for i = 0, 2 do
		shape(front, 0.5, 0.3 + i * 0.22, 1, 0.1, cream, z + 3, { BackgroundTransparency = 0.1 })
	end
	for i = 0, 4 do
		shape(icon, 0.3 + i * 0.045 + 0.02, 0.96, 0.018, 0.07, red, z + 1, { Rotation = 6 })
	end
	back.ClipsDescendants = true
	-- um den Hals gewickelt
	local wrap = box(icon, 0.5, 0.36, 0.78, 0.22, red, z + 4, 0.5)
	wrap.ClipsDescendants = true
	for i = 0, 6 do
		shape(wrap, 0.06 + i * 0.148, 0.5, 0.06, 1, cream, z + 5, { BackgroundTransparency = 0.1 })
	end
	gloss(wrap, 0.4, 0.3, 0.6, 0.4, z + 6, 0.25)
end

-- ein Handschuh (Handfläche, vier Finger, Daumen, Stulpe); flip spiegelt den Daumen
local function glove(parent, x, y, size, rotation, flip, color, cuffColor, z)
	local g = shape(parent, x, y, size * 0.7, size, color, z, { BackgroundTransparency = 1, Rotation = rotation })
	local heights = { 0.34, 0.42, 0.38, 0.3 }
	for i = 1, 4 do
		box(g, 0.14 + (i - 1) * 0.24, 0.42 - heights[i] / 2, 0.2, heights[i], color, z + 1, 0.5)
	end
	box(g, 0.5, 0.6, 0.86, 0.46, color, z + 2, 0.18)
	box(g, flip and 0.98 or 0.02, 0.58, 0.24, 0.34, lighter(color, 0.05), z + 2, 0.5, { Rotation = flip and -35 or 35 })
	-- Nähte zwischen den Fingern
	for i = 1, 3 do
		shape(g, 0.26 + (i - 1) * 0.24, 0.3, 0.02, 0.3, darker(color, 0.5), z + 3, { BackgroundTransparency = 0.3 })
	end
	local cuff = box(g, 0.5, 0.9, 0.9, 0.2, cuffColor, z + 3, 0.2)
	box(cuff, 0.5, 0.5, 0.86, 0.14, lighter(cuffColor, 0.2), z + 4, 0.4, { BackgroundTransparency = 0.5 })
	gloss(g, 0.4, 0.5, 0.6, 0.3, z + 5, 0.28)
end

function ICONS.LeatherGloves(icon, style, z)
	local leather = Color3.fromRGB(120, 78, 48)
	glove(icon, 0.34, 0.52, 0.8, -14, false, darker(leather, 0.12), Color3.fromRGB(60, 40, 24), z)
	glove(icon, 0.66, 0.5, 0.8, 14, true, leather, Color3.fromRGB(60, 40, 24), z + 8)
	sparkle(icon, 0.88, 0.14, 0.14, Color3.fromRGB(255, 240, 200), z + 20)
end

function ICONS.Sunglasses(icon, style, z)
	local gold = Color3.fromRGB(232, 190, 88)
	-- Bügel
	for _, side in { -1, 1 } do
		line(icon, 0.5 + side * 0.4, 0.46, 0.5 + side * 0.52, 0.4, 0.04, gold, z)
	end
	-- Gläser (Tropfenform) mit Goldrand und Spiegelung
	for _, side in { -1, 1 } do
		local lens = round(shape(icon, 0.5 + side * 0.24, 0.52, 0.4, 0.4, Color3.fromRGB(40, 30, 28), z + 1))
		create("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(150, 104, 64), Color3.fromRGB(28, 22, 22)), Parent = lens })
		create("UIStroke", { Color = gold, Thickness = 3, Parent = lens })
		local shine = round(shape(lens, 0.34, 0.3, 0.28, 0.14, Color3.new(1, 1, 1), z + 3, { Rotation = -35, BackgroundTransparency = 0.45 }))
		create("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = shine })
	end
	-- Steg und Nasenpads
	for _, y in { 0.44, 0.5 } do
		shape(icon, 0.5, y, 0.12, 0.03, gold, z + 2)
	end
	for _, side in { -1, 1 } do
		round(shape(icon, 0.5 + side * 0.045, 0.66, 0.03, 0.05, Color3.fromRGB(240, 240, 236), z + 2, { BackgroundTransparency = 0.3 }))
	end
	sparkle(icon, 0.86, 0.16, 0.16, Color3.fromRGB(255, 240, 190), z + 6)
end

function ICONS.HikingBoots(icon, style, z)
	local tan = Color3.fromRGB(176, 124, 70)
	local dark = Color3.fromRGB(58, 38, 24)
	-- Schaft, Fußteil, Kappe, Sohle
	box(icon, 0.36, 0.38, 0.3, 0.54, tan, z, 0.14)
	box(icon, 0.56, 0.7, 0.72, 0.26, tan, z + 1, 0.42)
	box(icon, 0.8, 0.72, 0.22, 0.2, darker(tan, 0.15), z + 2, 0.5)
	box(icon, 0.36, 0.14, 0.34, 0.1, dark, z + 3, 0.4)
	local sole = box(icon, 0.56, 0.86, 0.78, 0.1, dark, z + 3, 0.4)
	for i = 0, 7 do
		shape(sole, 0.08 + i * 0.12, 0.5, 0.05, 0.7, Color3.fromRGB(26, 16, 10), z + 4)
	end
	-- Schnürung mit Ösen
	for i = 0, 3 do
		local y = 0.24 + i * 0.1
		box(icon, 0.36, y, 0.2, 0.035, Color3.fromRGB(246, 240, 226), z + 4, 0.5, { Rotation = i % 2 == 0 and 12 or -12 })
		round(shape(icon, 0.27, y, 0.03, 0.03, SILVER, z + 5))
		round(shape(icon, 0.45, y, 0.03, 0.03, SILVER, z + 5))
	end
	-- Naht um den Fuß und Fersenschlaufe
	shape(icon, 0.58, 0.64, 0.5, 0.012, darker(tan, 0.5), z + 3, { BackgroundTransparency = 0.3 })
	box(icon, 0.19, 0.2, 0.04, 0.12, dark, z + 3, 0.4)
	gloss(icon, 0.4, 0.3, 0.26, 0.3, z + 6, 0.2)
end

function ICONS.Headlamp(icon, style, z)
	-- Lichtkegel nach rechts oben
	local beam = shape(icon, 0.82, 0.34, 0.8, 0.36, Color3.fromRGB(255, 244, 196), z, { Rotation = -24 })
	create("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = beam })
	create("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.7, 0.8), NumberSequenceKeypoint.new(1, 1) }), Parent = beam })
	-- Stirnband
	local strap = box(icon, 0.5, 0.66, 0.96, 0.13, Color3.fromRGB(46, 50, 60), z + 1, 0.4)
	strap.ClipsDescendants = true
	for i = 0, 11 do
		shape(strap, 0.04 + i * 0.087, 0.5, 0.03, 1, Color3.new(1, 1, 1), z + 2, { BackgroundTransparency = 0.88 })
	end
	box(icon, 0.9, 0.66, 0.08, 0.16, Color3.fromRGB(230, 120, 40), z + 2, 0.3)
	-- Gehäuse mit Linse und Taste
	box(icon, 0.5, 0.52, 0.4, 0.34, Color3.fromRGB(70, 76, 90), z + 3, 0.22)
	box(icon, 0.5, 0.34, 0.14, 0.07, Color3.fromRGB(230, 120, 40), z + 3, 0.3)
	local lens = round(shape(icon, 0.5, 0.53, 0.24, 0.24, Color3.fromRGB(255, 250, 220), z + 4))
	create("UIStroke", { Color = Color3.fromRGB(150, 156, 170), Thickness = 3, Parent = lens })
	round(shape(lens, 0.5, 0.5, 0.55, 0.55, Color3.fromRGB(255, 255, 255), z + 5, { BackgroundTransparency = 0.35 }))
	local rng = Random.new(9)
	for _ = 1, 8 do
		round(shape(icon, rng:NextNumber(0.62, 0.98), rng:NextNumber(0.04, 0.4), 0.025, 0.025, Color3.new(1, 1, 1), z + 1, { BackgroundTransparency = rng:NextNumber(0.2, 0.6) }))
	end
end

function ICONS.Backpack(icon, style, z)
	local orange = Color3.fromRGB(206, 90, 44)
	-- Schlafmatte unten, Haltegriff oben
	box(icon, 0.5, 0.93, 0.5, 0.13, Color3.fromRGB(70, 104, 80), z, 0.5)
	local handle = box(icon, 0.5, 0.1, 0.16, 0.1, darker(orange, 0.3), z, 0.5)
	create("UIStroke", { Color = darker(orange, 0.5), Thickness = 1, Parent = handle })
	-- Seitentaschen (Trinkflaschen)
	for _, side in { -1, 1 } do
		box(icon, 0.5 + side * 0.3, 0.7, 0.14, 0.34, darker(orange, 0.12), z + 1, 0.35)
		round(shape(icon, 0.5 + side * 0.3, 0.55, 0.09, 0.05, Color3.fromRGB(180, 210, 236), z + 2))
	end
	box(icon, 0.5, 0.56, 0.52, 0.66, orange, z + 2, 0.25)
	-- Deckelklappe, Schnalle, Fronttasche
	box(icon, 0.5, 0.34, 0.52, 0.28, darker(orange, 0.2), z + 3, 0.4)
	for _, side in { -1, 1 } do
		box(icon, 0.5 + side * 0.13, 0.5, 0.04, 0.12, Color3.fromRGB(60, 36, 22), z + 4, 0.2)
	end
	box(icon, 0.5, 0.46, 0.09, 0.07, Color3.fromRGB(236, 196, 96), z + 5, 0.2)
	local pocket = box(icon, 0.5, 0.72, 0.38, 0.26, lighter(orange, 0.1), z + 4, 0.25)
	shape(pocket, 0.5, 0.2, 0.9, 0.04, darker(orange, 0.45), z + 5, { BackgroundTransparency = 0.2 })
	gloss(icon, 0.42, 0.4, 0.4, 0.3, z + 7, 0.2)
end

-- Anzug: Jackett, weißes Hemd, Fliege; Farben als Tabelle { jacket, lapel, accent }
local function tuxedo(icon, z, c)
	sleeves(icon, z, c.jacket, 0.5)
	box(icon, 0.5, 0.58, 0.5, 0.66, c.jacket, z + 1, 0.1)
	-- weißes Hemd mit V-Ausschnitt
	box(icon, 0.5, 0.5, 0.16, 0.46, Color3.fromRGB(248, 246, 240), z + 2, 0.1)
	for _, side in { -1, 1 } do
		box(icon, 0.5 + side * 0.085, 0.46, 0.09, 0.42, c.lapel, z + 3, 0.12, { Rotation = side * 14 })
	end
	-- Fliege und Knöpfe
	for _, side in { -1, 1 } do
		box(icon, 0.5 + side * 0.04, 0.29, 0.07, 0.06, Color3.fromRGB(20, 20, 24), z + 5, 0.3, { Rotation = side * -12 })
	end
	box(icon, 0.5, 0.29, 0.035, 0.05, Color3.fromRGB(40, 40, 46), z + 6, 0.3)
	for i = 0, 1 do
		round(shape(icon, 0.5, 0.52 + i * 0.1, 0.03, 0.03, c.accent, z + 5))
	end
	-- Einstecktuch
	box(icon, 0.38, 0.52, 0.06, 0.04, c.accent, z + 4, 0.2, { Rotation = -10 })
	gloss(icon, 0.5, 0.4, 0.4, 0.3, z + 7, 0.2)
	sparkle(icon, 0.88, 0.14, 0.16, lighter(c.accent, 0.5), z + 9)
	sparkle(icon, 0.12, 0.84, 0.12, lighter(c.accent, 0.5), z + 9)
end
function ICONS.SilverSuit(icon, style, z)
	tuxedo(icon, z, { jacket = Color3.fromRGB(176, 182, 194), lapel = Color3.fromRGB(104, 110, 126), accent = Color3.fromRGB(236, 240, 248) })
end
function ICONS.GoldSuit(icon, style, z)
	tuxedo(icon, z, { jacket = Color3.fromRGB(214, 166, 60), lapel = Color3.fromRGB(150, 104, 30), accent = Color3.fromRGB(255, 232, 150) })
end

-- Sarp von vorne: Schultern, Hals, länglicher Kopf, Augenhöhlen, Mund mit Zähnen
local function sarpHead(icon, z, skin, socketColor, eyeColor)
	box(icon, 0.5, 0.96, 0.78, 0.3, darker(skin, 0.45), z, 0.4)
	box(icon, 0.5, 0.82, 0.2, 0.22, darker(skin, 0.25), z + 1, 0.2)
	local head = box(icon, 0.5, 0.5, 0.46, 0.64, skin, z + 2, 0.5)
	-- Wangenschatten, Augenhöhlen, glühende Pupillen
	for _, side in { -1, 1 } do
		round(shape(icon, 0.5 + side * 0.11, 0.52, 0.15, 0.12, socketColor, z + 4, { Rotation = side * 12 }))
		round(shape(icon, 0.5 + side * 0.11, 0.52, 0.045, 0.045, eyeColor, z + 5))
		shape(icon, 0.5 + side * 0.17, 0.72, 0.04, 0.16, darker(skin, 0.3), z + 3, { Rotation = side * -12, BackgroundTransparency = 0.5 })
	end
	-- Nase
	shape(icon, 0.5, 0.62, 0.025, 0.1, darker(skin, 0.4), z + 4)
	-- Mund mit Zähnen
	local mouth = box(icon, 0.5, 0.74, 0.28, 0.07, socketColor, z + 4, 0.4)
	for i = 0, 5 do
		shape(mouth, 0.1 + i * 0.16, i % 2 == 0 and 0.28 or 0.72, 0.07, 0.5, Color3.fromRGB(236, 230, 214), z + 5)
	end
	return head
end

function ICONS.GildedHorror(icon, style, z)
	local gold = Color3.fromRGB(214, 168, 70)
	sarpHead(icon, z, gold, Color3.fromRGB(22, 6, 6), Color3.fromRGB(255, 70, 40))
	-- Dornenkrone mit brennendem Rubin
	box(icon, 0.5, 0.27, 0.5, 0.07, darker(gold, 0.35), z + 6, 0.5, { Rotation = 0 })
	for i = -3, 3 do
		if i ~= 0 then
			box(icon, 0.5 + i * 0.07, 0.22 - (3 - math.abs(i)) * 0.01, 0.045, 0.1, darker(gold, 0.45), z + 6, 0.1, { Rotation = i * 9 })
		end
	end
	local flame = round(shape(icon, 0.5, 0.15, 0.1, 0.17, Color3.fromRGB(255, 140, 30), z + 6))
	create("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(255, 240, 150), Color3.fromRGB(230, 60, 20)), Parent = flame })
	local ruby = shape(icon, 0.5, 0.28, 0.1, 0.1, Color3.fromRGB(220, 30, 50), z + 8, { Rotation = 45 })
	create("UIGradient", { Rotation = 45, Color = ColorSequence.new(Color3.fromRGB(255, 120, 130), Color3.fromRGB(130, 8, 24)), Parent = ruby })
	create("UIStroke", { Color = Color3.fromRGB(255, 226, 140), Thickness = 2, Parent = ruby })
	sparkle(icon, 0.82, 0.3, 0.16, Color3.fromRGB(255, 226, 150), z + 9)
	sparkle(icon, 0.16, 0.7, 0.12, Color3.fromRGB(255, 226, 150), z + 9)
end

function ICONS.ShadowSarp(icon, style, z)
	-- Rauch hinter dem Kopf
	local rng = Random.new(5)
	for i = 1, 9 do
		local puff = round(shape(icon, 0.5 + (i - 5) * 0.1, 0.2 + rng:NextNumber(-0.05, 0.12) + math.abs(i - 5) * 0.035, rng:NextNumber(0.18, 0.28), rng:NextNumber(0.18, 0.28), Color3.fromRGB(122, 96, 170), z, { BackgroundTransparency = rng:NextNumber(0.45, 0.8) }))
		create("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) }), Parent = puff })
	end
	local head = sarpHead(icon, z + 1, Color3.fromRGB(34, 28, 46), Color3.fromRGB(8, 6, 12), Color3.fromRGB(236, 220, 255))
	create("UIStroke", { Color = Color3.fromRGB(150, 120, 210), Thickness = 2, Transparency = 0.2, Parent = head })
	-- Augen leuchten
	for _, side in { -1, 1 } do
		local glow = round(shape(icon, 0.5 + side * 0.11, 0.52, 0.2, 0.2, Color3.fromRGB(190, 160, 255), z + 8))
		create("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1) }), Parent = glow })
	end
	-- Rauchfäden nach oben
	for _, d in { { 0.2, 0.46 }, { 0.82, 0.36 }, { 0.12, 0.2 }, { 0.9, 0.14 } } do
		sparkle(icon, d[1], d[2], 0.1, Color3.fromRGB(200, 176, 255), z + 9)
	end
end

function ICONS.SportsCar(icon, style, z)
	local gold = Color3.fromRGB(240, 196, 92)
	-- Fahrtwind
	for i = 0, 2 do
		line(icon, -0.14, 0.52 + i * 0.07, 0.04, 0.52 + i * 0.07, 0.025, gold, z, 0.3 + i * 0.2)
	end
	-- flacher, breiter Körper mit Goldstreifen
	local body = vgrad(shape(icon, 0.52, 0.64, 0.98, 0.2, Color3.fromRGB(24, 24, 28), z), Color3.fromRGB(60, 60, 68), Color3.fromRGB(8, 8, 10))
	create("UICorner", { CornerRadius = UDim.new(0.45, 0), Parent = body })
	shape(icon, 0.52, 0.62, 0.86, 0.022, gold, z + 1, { BackgroundTransparency = 0.1 })
	local cabin = vgrad(shape(icon, 0.46, 0.49, 0.44, 0.17, Color3.fromRGB(30, 30, 36), z), Color3.fromRGB(70, 70, 80), Color3.fromRGB(12, 12, 14))
	create("UICorner", { CornerRadius = UDim.new(0.6, 0), Parent = cabin })
	for _, x in { 0.38, 0.54 } do
		vgrad(shape(icon, x, 0.5, 0.13, 0.085, Color3.new(1, 1, 1), z + 1), Color3.fromRGB(150, 190, 226), Color3.fromRGB(40, 60, 84))
	end
	-- Heckspoiler
	shape(icon, 0.08, 0.5, 0.03, 0.1, Color3.fromRGB(20, 20, 24), z + 1)
	box(icon, 0.08, 0.44, 0.16, 0.035, gold, z + 2, 0.4)
	-- Scheinwerfer mit Lichtkegel
	round(shape(icon, 0.97, 0.62, 0.06, 0.05, Color3.fromRGB(255, 244, 200), z + 2))
	local glow = shape(icon, 1.1, 0.62, 0.26, 0.14, Color3.fromRGB(255, 240, 190), z + 1)
	create("UIGradient", { Transparency = NumberSequence.new(0.3, 1), Parent = glow })
	-- Räder mit Goldfelgen
	for _, x in { 0.27, 0.75 } do
		round(shape(icon, x, 0.76, 0.2, 0.2, Color3.fromRGB(14, 14, 16), z + 2))
		vgrad(round(shape(icon, x, 0.76, 0.11, 0.11, gold, z + 3)), gold, Color3.fromRGB(150, 104, 30))
		for i = 0, 4 do
			local a = i / 5 * math.pi * 2
			shape(icon, x + math.cos(a) * 0.035, 0.76 + math.sin(a) * 0.035, 0.012, 0.05, Color3.fromRGB(90, 60, 16), z + 4, { Rotation = math.deg(a) + 90 })
		end
	end
	sparkle(icon, 0.84, 0.22, 0.16, Color3.fromRGB(255, 240, 190), z + 8)
	sparkle(icon, 0.14, 0.2, 0.12, Color3.fromRGB(255, 240, 190), z + 8)
end

------------------------------------------------------------------ Bundles und Sets: Symbole aus den Einzel-Symbolen zusammengesetzt
-- kleines Symbol eines anderen Logos in einem eigenen Feld (x, y = Mitte, size = Anteil des Symbol-Felds);
-- `layer` ordnet die Felder untereinander (höher = weiter vorne)
local function mini(icon, id, x, y, size, z, layer)
	local field = shape(icon, x, y, size, size, Color3.new(0, 0, 0), z + layer, { BackgroundTransparency = 1 })
	ICONS[id](field, LOGOS[id], z + layer)
	return field
end

function ICONS.StarterPack(icon, style, z)
	-- Mütze, Münze und Energieriegel: das, was im Starter Pack steckt
	coinFace(icon, 0.76, 0.3, 0.36, z, nil)
	mini(icon, "Beanie", 0.36, 0.36, 0.62, z, 1)
	local bar = box(icon, 0.52, 0.8, 0.74, 0.18, Color3.fromRGB(196, 58, 44), z + 3, 0.3)
	box(bar, 0.5, 0.5, 0.24, 1, Color3.fromRGB(244, 222, 170), z + 4, 0.1)
	sparkle(icon, 0.12, 0.8, 0.12, Color3.fromRGB(255, 240, 200), z + 6)
end
function ICONS.GoldenPack(icon, style, z)
	mini(icon, "GoldSuit", 0.5, 0.4, 0.82, z, 0)
	mini(icon, "SportsCar", 0.5, 0.82, 0.52, z, 1)
end
function ICONS.SarpVip(icon, style, z)
	mini(icon, "GildedHorror", 0.5, 0.4, 0.84, z, 0)
	mini(icon, "SportsCar", 0.5, 0.82, 0.52, z, 1)
end
function ICONS.Everything(icon, style, z)
	mini(icon, "GoldSuit", 0.28, 0.42, 0.62, z, 0)
	mini(icon, "GildedHorror", 0.72, 0.42, 0.62, z, 1)
	mini(icon, "SportsCar", 0.5, 0.84, 0.5, z, 2)
end
function ICONS.HikerSet(icon, style, z)
	mini(icon, "RainJacket", 0.52, 0.52, 0.82, z, 0)
	mini(icon, "Beanie", 0.16, 0.2, 0.38, z, 1)
	mini(icon, "HikingBoots", 0.86, 0.84, 0.38, z, 2)
end
function ICONS.NightWalkSet(icon, style, z)
	mini(icon, "DownJacket", 0.52, 0.52, 0.82, z, 0)
	mini(icon, "Headlamp", 0.16, 0.2, 0.38, z, 1)
	mini(icon, "Scarf", 0.86, 0.84, 0.38, z, 2)
end
function ICONS.RoadTripSet(icon, style, z)
	mini(icon, "LeatherJacket", 0.52, 0.52, 0.82, z, 0)
	mini(icon, "Cap", 0.16, 0.2, 0.38, z, 1)
	mini(icon, "Sunglasses", 0.86, 0.84, 0.38, z, 2)
end

-- Münz-Pakete: mehr Münzen, je größer das Paket
local function coinsIcon(icon, style, z)
	if style.chest then
		-- Schatztruhe voller Münzen
		coinFace(icon, 0.3, 0.3, 0.3, z, nil)
		coinFace(icon, 0.55, 0.24, 0.34, z + 1, nil)
		coinFace(icon, 0.74, 0.34, 0.28, z, nil)
		local chest = vgrad(shape(icon, 0.5, 0.66, 0.84, 0.44, Color3.fromRGB(120, 70, 36), z + 3), Color3.fromRGB(150, 92, 50), Color3.fromRGB(70, 38, 18))
		create("UICorner", { CornerRadius = UDim.new(0.12, 0), Parent = chest })
		create("UIStroke", { Color = Color3.fromRGB(40, 20, 8), Thickness = 2, Parent = chest })
		for _, x in { 0.16, 0.84 } do
			vgrad(shape(icon, x, 0.66, 0.07, 0.44, T.coin, z + 4), Color3.fromRGB(255, 220, 120), Color3.fromRGB(160, 110, 30))
		end
		vgrad(shape(icon, 0.5, 0.5, 0.86, 0.06, T.coin, z + 4), Color3.fromRGB(255, 220, 120), Color3.fromRGB(160, 110, 30))
		-- Lichtschein aus der Truhe und Edelsteine
		local shine = round(shape(icon, 0.5, 0.36, 0.95, 0.7, Color3.fromRGB(255, 230, 150), z - 1))
		create("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.45), NumberSequenceKeypoint.new(1, 1) }), Parent = shine })
		for i, color in { Color3.fromRGB(220, 40, 60), Color3.fromRGB(60, 140, 240), Color3.fromRGB(60, 200, 120) } do
			shape(icon, 0.24 + (i - 1) * 0.26, 0.82, 0.08, 0.08, color, z + 5, { Rotation = 45 })
		end
		sparkle(icon, 0.84, 0.12, 0.16, Color3.fromRGB(255, 240, 190), z + 6)
		sparkle(icon, 0.16, 0.2, 0.12, Color3.fromRGB(255, 240, 190), z + 6)
		local lock = vgrad(shape(icon, 0.5, 0.6, 0.14, 0.16, T.coin, z + 5), Color3.fromRGB(255, 226, 130), Color3.fromRGB(170, 116, 30))
		create("UICorner", { CornerRadius = UDim.new(0.25, 0), Parent = lock })
		round(shape(lock, 0.5, 0.45, 0.32, 0.32, Color3.fromRGB(50, 30, 10), z + 6))
	elseif style.bolt then
		coinFace(icon, 0.42, 0.56, 0.68, z, "2x")
		-- Blitz: drei Striche im Zickzack, dunkler Rand darunter
		local bolt = { { 0.86, 0.08 }, { 0.7, 0.4 }, { 0.86, 0.4 }, { 0.68, 0.76 } }
		for i = 1, #bolt - 1 do
			local a, b = bolt[i], bolt[i + 1]
			line(icon, a[1], a[2], b[1], b[2], 0.13, Color3.fromRGB(120, 60, 10), z + 4)
		end
		for i = 1, #bolt - 1 do
			local a, b = bolt[i], bolt[i + 1]
			vgrad(line(icon, a[1], a[2], b[1], b[2], 0.08, Color3.new(1, 1, 1), z + 5), Color3.fromRGB(255, 248, 170), Color3.fromRGB(250, 180, 40))
		end
		-- elektrische Funken um die Münze
		for _, seg in { { 0.08, 0.3, 0.16, 0.22 }, { 0.16, 0.22, 0.12, 0.14 }, { 0.06, 0.8, 0.16, 0.88 }, { 0.16, 0.88, 0.12, 0.96 } } do
			line(icon, seg[1], seg[2], seg[3], seg[4], 0.03, Color3.fromRGB(170, 230, 255), z + 2)
		end
	else
		local n = style.coins or 1
		sparkle(icon, 0.86, 0.16, 0.14, Color3.fromRGB(255, 244, 210), z + 12)
		if n == 1 then
			coinFace(icon, 0.5, 0.5, 0.78, z, nil)
		elseif n == 2 then
			coinStack(icon, 0.3, 0.84, 0.42, 4, z)
			coinFace(icon, 0.6, 0.48, 0.66, z + 6, nil)
		else
			coinStack(icon, 0.22, 0.86, 0.36, 5, z)
			coinStack(icon, 0.78, 0.86, 0.36, 6, z)
			coinFace(icon, 0.5, 0.44, 0.66, z + 8, nil)
		end
	end
end

-- Logo in ein „Foto“-Feld legen (über dem leeren Vorschaufenster); nil entfernt es
local function passLogo(view, id, big)
	local back = view.Parent
	local old = back:FindFirstChild("Logo")
	if old then
		old:Destroy()
	end
	local style = id and LOGOS[id]
	if not style then
		return
	end
	back.ClipsDescendants = true -- Strahlen nicht über den Rand
	local z = view.ZIndex + 1
	-- gleiche Fläche wie das Vorschaufenster (bei Bundle-Plakaten der Teil unter dem Titel)
	local holder = create("Frame", { Name = "Logo", Position = view.Position, Size = view.Size, BackgroundTransparency = 1, ZIndex = z, Parent = back })
	-- quadratische Fläche in der Mitte (alles darin in Anteilen)
	local area = create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.47), Size = UDim2.fromScale(0.92, 0.92), SizeConstraint = Enum.SizeConstraint.RelativeYY, BackgroundTransparency = 1, ZIndex = z, Parent = holder })
	if style.rays then
		for i = 0, 11 do
			shape(area, 0.5, 0.5, 0.05, 1.5, style.rim[1], z, { Rotation = i * 15, BackgroundTransparency = 0.88 })
		end
	end
	-- Schatten unter dem Abzeichen
	round(shape(area, 0.52, 0.54, 0.9, 0.9, Color3.new(0, 0, 0), z, { BackgroundTransparency = 0.55 }))
	-- Metallrand mit Glanz
	local rim = round(shape(area, 0.5, 0.5, 0.9, 0.9, Color3.new(1, 1, 1), z))
	create("UIGradient", { Rotation = 135, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, style.rim[1]), ColorSequenceKeypoint.new(0.5, style.rim[2]), ColorSequenceKeypoint.new(1, style.rim[1]:Lerp(style.rim[2], 0.5)) }), Parent = rim })
	-- dunkler Innenring, dann das Gesicht
	local inner = round(shape(rim, 0.5, 0.5, 0.86, 0.86, style.face[2]:Lerp(Color3.new(0, 0, 0), 0.4), z))
	local face = round(shape(inner, 0.5, 0.5, 0.95, 0.95, Color3.new(1, 1, 1), z))
	create("UIGradient", { Rotation = 90, Color = ColorSequence.new(style.face[1], style.face[2]), Parent = face })
	-- Nieten rundum im Metallrand
	for i = 0, 11 do
		local a = i / 12 * math.pi * 2 - math.pi / 2
		local rivet = round(shape(rim, 0.5 + math.cos(a) * 0.465, 0.5 + math.sin(a) * 0.465, 0.035, 0.035, style.rim[2], z + 1))
		create("UIGradient", { Rotation = 135, Color = ColorSequence.new(style.rim[1], style.rim[2]:Lerp(Color3.new(0, 0, 0), 0.4)), Parent = rivet })
	end
	-- feine gravierte Schräglinien im Gesicht
	face.ClipsDescendants = true
	for i = -4, 4 do
		shape(face, 0.5 + i * 0.13, 0.5, 0.012, 1.6, Color3.new(1, 1, 1), z, { Rotation = 30, BackgroundTransparency = 0.93 })
	end
	local ring = round(shape(face, 0.5, 0.5, 0.88, 0.88, Color3.new(1, 1, 1), z, { BackgroundTransparency = 1 }))
	create("UIStroke", { Color = style.rim[1], Thickness = big and 2 or 1, Transparency = 0.55, Parent = ring })
	-- kleine Kopfzeile oben im Ring
	create("TextLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.15), Size = UDim2.fromScale(0.5, 0.09), BackgroundTransparency = 1, Font = Enum.Font.Oswald, Text = style.kicker, TextScaled = true, TextColor3 = style.rim[1], TextTransparency = 0.15, ZIndex = z + 1, Parent = face })
	-- Symbol
	local icon = create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.48), Size = UDim2.fromScale(0.6, 0.6), BackgroundTransparency = 1, ZIndex = z + 1, Parent = face })
	if ICONS[id] then
		ICONS[id](icon, style, z + 1)
	else
		coinsIcon(icon, style, z + 1)
	end
	-- Glanzlicht oben auf dem Abzeichen
	gloss(face, 0.5, 0.24, 0.78, 0.42, z + 12, 0.18)
	-- Banner mit gefalteten Enden
	for _, side in { -1, 1 } do
		-- Bandende: zwei schräge Hälften ergeben eine Schwalbenschwanz-Kerbe
		local tailColor = style.ribbon:Lerp(Color3.new(0, 0, 0), 0.35)
		for _, half in { -1, 1 } do
			vgrad(shape(area, 0.5 + side * 0.44, 0.84 + half * 0.035, 0.15, 0.075, tailColor, z + 13, { Rotation = side * half * -12 }), tailColor, style.ribbon:Lerp(Color3.new(0, 0, 0), 0.55))
		end
		-- Falte, wo das Band nach hinten läuft
		shape(area, 0.5 + side * 0.39, 0.87, 0.05, 0.06, style.ribbon:Lerp(Color3.new(0, 0, 0), 0.7), z + 14, { Rotation = 45 })
	end
	local banner = vgrad(shape(area, 0.5, 0.79, 0.86, 0.17, style.ribbon, z + 15), style.ribbon:Lerp(Color3.new(1, 1, 1), 0.18), style.ribbon:Lerp(Color3.new(0, 0, 0), 0.15))
	create("UICorner", { CornerRadius = UDim.new(0, 3), Parent = banner })
	create("UIStroke", { Color = style.ribbon:Lerp(Color3.new(0, 0, 0), 0.5), Thickness = big and 2 or 1, Parent = banner })
	shape(banner, 0.5, 0.12, 0.94, 0.06, Color3.new(1, 1, 1), z + 16, { BackgroundTransparency = 0.7 })
	-- Naht oben und unten am Banner
	for _, y in { 0.2, 0.82 } do
		for i = 0, 13 do
			shape(banner, 0.06 + i * 0.068, y, 0.04, 0.05, style.ribbonText, z + 16, { BackgroundTransparency = 0.55 })
		end
	end
	-- kleine Sterne links und rechts vom Namen
	for _, x in { 0.07, 0.93 } do
		create("TextLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(x, 0.52), Size = UDim2.fromScale(0.08, 0.5), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, Text = "★", TextScaled = true, TextColor3 = style.ribbonText, TextTransparency = 0.25, ZIndex = z + 17, Parent = banner })
	end
	create("TextLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.54), Size = UDim2.fromScale(0.74, 0.8), BackgroundTransparency = 1, Font = Enum.Font.Oswald, Text = style.label, TextScaled = true, TextColor3 = style.ribbonText, ZIndex = z + 17, Parent = banner })
	return holder
end

ShopLogos.LOGOS = LOGOS
ShopLogos.draw = passLogo
return ShopLogos
