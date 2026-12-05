-- Findet flackernde Überlagerungen (Z-Fighting): zwei sichtbare Flächen liegen genau in derselben Ebene,
-- zeigen in dieselbe Richtung und überdecken sich, haben aber andere Farbe oder anderes Material.
-- Prüft nur Quader (Part mit Shape Block). Zum Ausführen in Studio (execute_luau, Server im Play-Test).
local ROOT = workspace
local MIN_AREA = 0.02 -- kleinere Überdeckungen sieht man nicht
local results = {}

local function visible(part)
	if part.Transparency >= 0.95 then
		return false
	end
	local model = part:FindFirstAncestorOfClass("Model")
	while model do
		if model:FindFirstChildOfClass("Humanoid") then
			return false
		end
		model = model.Parent and model.Parent:FindFirstAncestorOfClass("Model")
	end
	return true
end

local function r(v, s)
	return math.floor(v / s + 0.5)
end

local groups = {}
local count = 0
for _, part in ROOT:GetDescendants() do
	if part:IsA("Part") and part.Shape == Enum.PartType.Block and visible(part) then
		count += 1
		local cf, size = part.CFrame, part.Size
		local axes = { cf.RightVector, cf.UpVector, -cf.LookVector }
		local half = { size.X / 2, size.Y / 2, size.Z / 2 }
		for i = 1, 3 do
			for _, sign in { 1, -1 } do
				local n = axes[i] * sign
				local center = cf.Position + n * half[i]
				local d = n:Dot(center)
				local key = string.format("%d,%d,%d|%d", r(n.X, 0.002), r(n.Y, 0.002), r(n.Z, 0.002), r(d, 0.004))
				local a, b = axes[i % 3 + 1], axes[(i + 1) % 3 + 1]
				local ha, hb = half[i % 3 + 1], half[(i + 1) % 3 + 1]
				local face = { part = part, n = n, c = center, a = a * ha, b = b * hb }
				local g = groups[key]
				if not g then
					g = {}
					groups[key] = g
				end
				table.insert(g, face)
			end
		end
		if count % 3000 == 0 then
			task.wait()
		end
	end
end

-- 2D-Trennachsentest für zwei Rechtecke in derselben Ebene; liefert grob die Überdeckung
local function corners(f)
	return { f.c + f.a + f.b, f.c + f.a - f.b, f.c - f.a - f.b, f.c - f.a + f.b }
end
local function overlapArea(f1, f2)
	local c1, c2 = corners(f1), corners(f2)
	local minLen = math.huge
	local center = f1.c
	for index, axis in { f1.a.Unit, f1.b.Unit, f2.a.Unit, f2.b.Unit } do
		local lo1, hi1, lo2, hi2 = math.huge, -math.huge, math.huge, -math.huge
		for _, p in c1 do
			local v = p:Dot(axis)
			lo1, hi1 = math.min(lo1, v), math.max(hi1, v)
		end
		for _, p in c2 do
			local v = p:Dot(axis)
			lo2, hi2 = math.min(lo2, v), math.max(hi2, v)
		end
		local o = math.min(hi1, hi2) - math.max(lo1, lo2)
		if o <= 0.01 then
			return 0
		end
		minLen = math.min(minLen, o)
		if index <= 2 then
			-- Mitte der Überdeckung entlang der Achsen von f1
			local mid = (math.min(hi1, hi2) + math.max(lo1, lo2)) / 2
			center += axis * (mid - center:Dot(axis))
		end
	end
	return minLen * minLen, center -- Fläche grob genähert
end

local checked = 0
for _, g in groups do
	if #g > 1 and #g < 400 then
		for i = 1, #g - 1 do
			for j = i + 1, #g do
				local f1, f2 = g[i], g[j]
				local p1, p2 = f1.part, f2.part
				if p1 ~= p2 and (p1.Color ~= p2.Color or p1.Material ~= p2.Material or p1.Transparency ~= p2.Transparency) then
					local area, center = overlapArea(f1, f2)
					if area >= MIN_AREA then
						table.insert(results, { p1 = p1, p2 = p2, area = area, at = center, n = f1.n })
					end
				end
			end
			checked += 1
			if checked % 2000 == 0 then
				task.wait()
			end
		end
	end
end

-- nur sichtbare: direkt vor der Fläche darf nichts Undurchsichtiges liegen; Unterseiten zählen nur,
-- wenn darunter mindestens 2 Studs frei sind (Decke), nicht am Boden oder unterm Auto
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
local visibleResults = {}
for _, h in results do
	params.FilterDescendantsInstances = { h.p1, h.p2 }
	local reach = h.n.Y < -0.5 and 2 or 0.15
	local hit = workspace:Raycast(h.at + h.n * 0.01, h.n * reach, params)
	local covered = hit and (not hit.Instance:IsA("BasePart") or hit.Instance.Transparency < 0.5)
	if not covered then
		table.insert(visibleResults, h)
	end
end
results = visibleResults

-- nach Ort (oberster Ordner/Model) zusammenfassen
local byArea = {}
for _, hit in results do
	local top = hit.p1
	while top.Parent and top.Parent ~= ROOT do
		top = top.Parent
	end
	local key = hit.p1.Parent.Name
	byArea[key] = byArea[key] or {}
	table.insert(byArea[key], hit)
end
local lines = { string.format("%d Quader geprüft, %d Überlagerungen", count, #results) }
for key, hits in byArea do
	table.insert(lines, string.format("== %s: %d", key, #hits))
	table.sort(hits, function(x, y)
		return x.area > y.area
	end)
	for k = 1, math.min(#hits, 25) do
		local h = hits[k]
		table.insert(lines, string.format("  %s <> %s (%.2f) n=%d,%d,%d @%.1f,%.1f,%.1f", h.p1.Parent.Name .. "." .. h.p1.Name, h.p2.Name, h.area, math.round(h.n.X), math.round(h.n.Y), math.round(h.n.Z), h.at.X, h.at.Y, h.at.Z))
	end
end
_G.ZFightResults = results
return table.concat(lines, "\n")
