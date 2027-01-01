-- Builds workspace.Interiors: Office (x = 900) and Bakery (x = 700), open on the +Z (camera) side.
-- Coordinates below are local to the room: x across, y up, z = 0 at the room centre, back wall at z = -10.
local M, rgb, rad = Enum.Material, Color3.fromRGB, math.rad
local rng = Random.new(4)
local old = workspace:FindFirstChild("Interiors")
if old then old:Destroy() end
local root = Instance.new("Folder")
root.Name = "Interiors"
root.Parent = workspace
local O -- origin of the room being built
local failed = {}

local function inert(p)
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
end
local function P(par, size, x, y, z, col, mat, rx, ry, rz, class, shape)
	local p = Instance.new(class or "Part")
	if shape then p.Shape = shape end
	inert(p)
	p.Size, p.Color, p.Material = size, col, mat or M.SmoothPlastic
	p.CFrame = O * CFrame.new(x, y, z) * CFrame.Angles(rad(rx or 0), rad(ry or 0), rad(rz or 0))
	p.Parent = par
	return p
end
local V = Vector3.new
local function disk(par, d, t, x, y, z, col, mat) -- round face towards +Z
	return P(par, V(t, d, d), x, y, z, col, mat, 0, 90, 0, "Part", Enum.PartType.Cylinder)
end
local function can(par, d, h, x, y, z, col, mat) -- upright cylinder, y = its bottom
	return P(par, V(h, d, d), x, y + h / 2, z, col, mat, 0, 0, 90, "Part", Enum.PartType.Cylinder)
end
local function blob(par, size, x, y, z, col, mat, ry, rz)
	local p = P(par, size, x, y, z, col, mat, 0, ry, rz)
	local m = Instance.new("SpecialMesh")
	m.MeshType = Enum.MeshType.Sphere
	m.Parent = p
	return p
end
local function rope(par, d, col, pts, mat)
	for i = 2, #pts do
		local a, b = O * pts[i - 1], O * pts[i]
		local p = P(par, V(d, d, (b - a).Magnitude + d * 0.5), 0, 0, 0, col, mat or M.Fabric)
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end
end
local function section(room, name, fn)
	local m = Instance.new("Model")
	m.Name = name
	fn(m)
	m.Parent = room
	task.wait()
	return m
end
local function light(par, class, x, y, z, props, at)
	local p = P(par, V(0.2, 0.2, 0.2), x, y, z, rgb(255, 255, 255))
	p.Transparency, p.CastShadow, p.Name = 1, false, "LightHolder"
	if at then p.CFrame = CFrame.lookAt(p.Position, O * at) end
	local l = Instance.new(class)
	for k, v in props do l[k] = v end
	l.Parent = p
	return l
end

-- Free store models, stripped to scenery. Placed by the bottom centre of their world bounding box, scaled to height h.
local cache = {}
local function bounds(m)
	local lo, hi = Vector3.one * 1e9, Vector3.one * -1e9
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			local c, s = p.CFrame, p.Size / 2
			local e = V(math.abs(c.RightVector.X) * s.X + math.abs(c.UpVector.X) * s.Y + math.abs(c.LookVector.X) * s.Z,
				math.abs(c.RightVector.Y) * s.X + math.abs(c.UpVector.Y) * s.Y + math.abs(c.LookVector.Y) * s.Z,
				math.abs(c.RightVector.Z) * s.X + math.abs(c.UpVector.Z) * s.Y + math.abs(c.LookVector.Z) * s.Z)
			lo, hi = lo:Min(c.Position - e), hi:Max(c.Position + e)
		end
	end
	return lo, hi
end
local function asset(par, id, h, x, y, z, rot, name)
	if cache[id] == nil then
		local ok, got = pcall(function() return game:GetObjects("rbxassetid://" .. id) end)
		local m = Instance.new("Model")
		for _, o in ok and got or {} do o.Parent = m end
		for _, d in m:GetDescendants() do
			if d:IsA("LuaSourceContainer") or d:IsA("Light") or d:IsA("Fire") or d:IsA("Smoke") or d:IsA("ParticleEmitter") or d:IsA("Sound")
				or d:IsA("ProximityPrompt") or d:IsA("ClickDetector") or d:IsA("JointInstance") or d:IsA("Constraint") or d:IsA("BodyMover") then
				d:Destroy()
			elseif d:IsA("BasePart") then
				inert(d)
				if d:IsA("Seat") then d.Disabled = true end
			end
		end
		cache[id] = m:FindFirstChildWhichIsA("BasePart", true) and m or false
		if not cache[id] then table.insert(failed, id) end
	end
	if not cache[id] then return end
	local m = cache[id]:Clone()
	m.Name = name or "Asset" .. id
	m:PivotTo((rot or CFrame.identity) * m:GetPivot())
	local lo, hi = bounds(m)
	m:ScaleTo(m:GetScale() * h / (hi.Y - lo.Y))
	lo, hi = bounds(m)
	m:PivotTo(m:GetPivot() + (O * V(x, y, z) - V((lo.X + hi.X) / 2, lo.Y, (lo.Z + hi.Z) / 2)))
	m.Parent = par
	return m
end
local function yaw(d) return CFrame.Angles(0, rad(d), 0) end

-- Back wall with an opening; `spring` is where the arch starts (arch radius = half width), or nil for a flat top at `top`.
local function wallWithHole(par, cx, half, sill, top, spring, col, mat)
	local L, R = cx - half, cx + half
	P(par, V(L + 12, 13, 1), (L - 12) / 2, 6.5, -10.5, col, mat)
	P(par, V(12 - R, 13, 1), (R + 12) / 2, 6.5, -10.5, col, mat)
	P(par, V(2 * half, sill, 1), cx, sill / 2, -10.5, col, mat)
	if spring then
		local n = 20
		for i = 1, n do
			local x = -half + (i - 0.5) * 2 * half / n
			local y = spring + math.sqrt(half * half - x * x)
			P(par, V(2 * half / n, 13 - y, 1), cx + x, (13 + y) / 2, -10.5, col, mat)
		end
	else
		P(par, V(2 * half, 13 - top, 1), cx, (13 + top) / 2, -10.5, col, mat)
	end
end
local function archTrim(par, cx, cy, r, w, d, z, n, col, mat, jitter)
	for i = 1, n do
		local a = 180 * (i - 0.5) / n
		local c = jitter and col:Lerp(rgb(90, 40, 26), rng:NextNumber(0, 0.45)) or col
		P(par, V(w, math.pi * (r + w / 2) / n * (jitter and 0.93 or 1.06), d), cx + math.cos(rad(a)) * (r + w / 2), cy + math.sin(rad(a)) * (r + w / 2), z, c, mat, 0, 0, a)
	end
end
local function house(par, x, z, w, top, col)
	P(par, V(w, 20, 6), x, top - 10, z, col, M.Plaster)
	local roof = rgb(196, 92, 54)
	P(par, V(w + 0.8, 1.6, 3.4), x, top + 0.8, z + 1.7, roof, M.ClayRoofTiles, 0, 180, 0, "WedgePart")
	P(par, V(w + 0.8, 1.6, 3.4), x, top + 0.8, z - 1.7, roof, M.ClayRoofTiles, 0, 0, 0, "WedgePart")
	for i = -1, 1, 2 do P(par, V(0.9, 1.4, 0.1), x + i * w / 4, top - 1.6, z + 3, rgb(52, 92, 110)) end
end

---------------------------------------------------------------- OFFICE
O = CFrame.new(900, 0, 0)
local office = Instance.new("Model")
office.Name = "Office"
office.Parent = root
local WOOD, DARK, GOLD = rgb(92, 48, 28), rgb(58, 29, 19), rgb(214, 160, 58)
local PAPER, PAPER2, PURPLE, CREAM = rgb(20, 62, 66), rgb(26, 74, 77), rgb(74, 28, 120), rgb(240, 225, 192)
local WX, WR, SILL, SPRING = 4, 2.4, 4, 8.1

section(office, "Floor", function(m)
	P(m, V(26, 1, 26), 0, -0.52, 2, rgb(206, 184, 150), M.Marble)
	for i = 0, 11 do for j = i % 2, 11, 2 do -- the rug hides the rest
		if math.abs(-11 + 2 * i) > 6 or j < 4 then P(m, V(2, 0.1, 2), -11 + 2 * i, -0.05, -9 + 2 * j, rgb(84, 40, 36), M.Marble).Reflectance = 0.05 end
	end end
end)
section(office, "Walls", function(m)
	wallWithHole(m, WX, WR, SILL, nil, SPRING, PAPER, M.Fabric)
	for s = -1, 1, 2 do P(m, V(1, 13, 26), s * 12.5, 6.5, 2, PAPER, M.Fabric) end
	-- wallpaper stripes with gold diamonds
	for x = -11.25, 11.25, 1.5 do
		local open = math.abs(x - WX) < WR + 0.7
		if not open then
			P(m, V(0.75, 7.6, 0.06), x, 8.4, -9.99, PAPER2, M.Fabric)
			for y = 6.3, 11.4, 2.4 do P(m, V(0.2, 0.2, 0.05), x, y, -9.95, GOLD, M.Metal, 0, 0, 45) end
		end
	end
	for z = -8.5, 14, 2.5 do P(m, V(0.06, 7.6, 1.25), -11.99, 8.4, z, PAPER2, M.Fabric) end
end)
section(office, "Panelling", function(m)
	local function run(len, x, z, ry, n) -- a wainscot run centred at x, z
		local home = O
		O = O * CFrame.new(x, 0, z) * yaw(ry)
		P(m, V(len, 4, 0.3), 0, 2, 0.15, WOOD, M.Wood)
		P(m, V(len, 0.6, 0.5), 0, 0.3, 0.25, DARK, M.Wood)
		P(m, V(len, 0.3, 0.65), 0, 4.1, 0.3, DARK, M.Wood)
		P(m, V(len, 0.1, 0.5), 0, 4.32, 0.25, GOLD, M.Metal)
		P(m, V(len, 0.7, 0.7), 0, 12.6, 0.35, DARK, M.Wood)
		P(m, V(len, 0.16, 0.85), 0, 12.15, 0.4, GOLD, M.Metal)
		local w = len / n
		for i = 1, n do
			local c = -len / 2 + (i - 0.5) * w
			P(m, V(w - 0.5, 2.7, 0.12), c, 2.2, 0.33, DARK, M.Wood)
			P(m, V(w - 0.8, 2.4, 0.14), c, 2.2, 0.38, rgb(112, 60, 34), M.Wood)
		end
		O = home
	end
	run(24, 0, -10, 0, 9)
	run(25, -12, 2.5, 90, 8)
	run(25, 12, 2.5, -90, 8)
end)
section(office, "Ceiling", function(m)
	P(m, V(26, 0.6, 26), 0, 13.3, 2, rgb(168, 120, 82), M.Wood)
	for x = -12, 12, 4 do P(m, V(0.7, 0.8, 25), x, 12.7, 2.5, DARK, M.Wood) end
	for z = -10, 14, 4 do P(m, V(24, 0.8, 0.7), 0, 12.72, z, DARK, M.Wood) end
	for i = 1, 4 do for j = 0, 2 do
		P(m, V(2.5, 0.12, 2.5), -10 + 4 * i, 12.95, -8 + 4 * j, rgb(44, 24, 62), M.Wood)
		P(m, V(0.9, 0.2, 0.9), -10 + 4 * i, 12.85, -8 + 4 * j, GOLD, M.Metal, 0, 45, 0)
	end end
end)
section(office, "Window", function(m)
	archTrim(m, WX, SPRING, WR - 0.12, 0.47, 1.4, -10.2, 18, GOLD, M.Metal)
	archTrim(m, WX, SPRING, WR + 0.35, 0.35, 0.35, -9.85, 18, DARK, M.Wood)
	for s = -1, 1, 2 do
		P(m, V(0.35, SPRING - SILL, 0.5), WX + s * (WR + 0.175), (SPRING + SILL) / 2, -9.85, GOLD, M.Metal)
		P(m, V(0.35, SPRING - SILL, 0.35), WX + s * (WR + 0.52), (SPRING + SILL) / 2, -9.85, DARK, M.Wood)
	end
	P(m, V(2 * WR + 1.6, 0.3, 1.5), WX, SILL + 0.05, -9.9, CREAM, M.Marble)
	-- casements swung outwards: the window is open
	for s = -1, 1, 2 do
		for _, y in { SILL + 0.3, 6.2, SPRING } do P(m, V(0.14, 0.14, 2), WX + s * WR, y, -12, DARK, M.Wood) end
		for _, z in { -11.1, -12.9 } do P(m, V(0.14, SPRING - SILL, 0.14), WX + s * WR, (SPRING + SILL) / 2, z, DARK, M.Wood) end
	end
	P(m, V(9.8, 0.2, 0.2), WX, 11.3, -9.2, GOLD, M.Metal)
	for s = -1, 1, 2 do P(m, V(0.5, 0.5, 0.5), WX + s * 4.9, 11.3, -9.2, GOLD, M.Metal, 0, 0, 0, "Part", Enum.PartType.Ball) end
	local c = asset(m, 90838194447129, 12.3, WX, 0.5, -9.1, nil, "Drapes")
	if c then
		for _, p in c:GetDescendants() do
			if p:IsA("MeshPart") then
				p.TextureID = ""
				p.Size = V(10, p.Size.Y, p.Size.Z)
				p.Color, p.Material = PURPLE, M.Fabric
			elseif p:IsA("SurfaceAppearance") then p:Destroy() end
		end
	end
	-- pelmet with gold fringe
	for i = 0, 7 do
		local x = WX - 4.2 + 1.2 * i
		blob(m, V(1.35, 1.7, 0.7), x, 11.5, -9, PURPLE, M.Fabric)
		P(m, V(0.14, 0.6, 0.14), x + 0.6, 10.9, -8.8, GOLD, M.Fabric)
	end
	P(m, V(9.8, 0.8, 0.9), WX, 12, -9.2, DARK, M.Wood)
	P(m, V(9.9, 0.14, 1), WX, 11.65, -9.2, GOLD, M.Metal)
end)
section(office, "TownOutside", function(m)
	house(m, -2, -34, 7, 3.6, rgb(232, 176, 96))
	house(m, 5, -38, 6, 4.6, rgb(222, 128, 104))
	house(m, 11, -33, 7, 3.4, rgb(240, 220, 180))
	house(m, 17, -38, 7, 5, rgb(150, 184, 200))
	P(m, V(2.2, 30, 2.2), 12.6, -6, -44, rgb(238, 214, 170), M.Plaster)
	P(m, V(2.8, 0.4, 2.8), 12.6, 9, -44, CREAM, M.Plaster)
	blob(m, V(2.4, 2.4, 2.4), 12.6, 9.6, -44, rgb(196, 92, 54), M.ClayRoofTiles)
end)

local function portrait(m, w, h, back, suit, bald)
	P(m, V(w, h, 0.1), 0, 0, 0.1, back, M.Fabric)
	P(m, V(w * 0.72, h * 0.34, 0.06), 0, -h * 0.3, 0.17, suit, M.Fabric)
	P(m, V(w * 0.16, h * 0.42, 0.06), 0, -h * 0.3, 0.2, PURPLE, M.Fabric, 0, 0, 32)
	disk(m, w * 0.4, 0.08, 0, h * 0.06, 0.18, rgb(216, 158, 122), M.SmoothPlastic)
	for s = -1, 1, 2 do
		P(m, V(w * 0.2, h * 0.04, 0.05), s * w * 0.09, h * 0.01, 0.24, DARK, M.Fabric, 0, 0, s * 20)
		P(m, V(w * 0.05, h * 0.03, 0.05), s * w * 0.08, h * 0.1, 0.24, DARK)
	end
	if not bald then P(m, V(w * 0.3, h * 0.2, 0.07), 0, h * 0.25, 0.19, DARK, M.Fabric) P(m, V(w * 0.5, h * 0.03, 0.07), 0, h * 0.16, 0.2, DARK, M.Fabric) end
	for s = -1, 1, 2 do
		P(m, V(0.34, h + 0.68, 0.32), s * (w / 2 + 0.17), 0, 0.16, GOLD)
		P(m, V(w, 0.34, 0.32), 0, s * (h / 2 + 0.17), 0.16, GOLD)
		P(m, V(0.12, h, 0.4), s * (w / 2 + 0.04), 0, 0.2, DARK, M.Wood)
		for t = -1, 1, 2 do P(m, V(0.5, 0.5, 0.4), s * (w / 2 + 0.17), t * (h / 2 + 0.17), 0.2, GOLD, nil, 0, 0, 45) end
	end
end
local function at(x, y, z, ry, fn)
	local home = O
	O = O * CFrame.new(x, y, z) * yaw(ry or 0)
	fn()
	O = home
end
local function bookcase(m, w, h)
	P(m, V(w, h, 0.2), 0, h / 2, 0.1, DARK, M.Wood)
	for s = -1, 1, 2 do P(m, V(0.35, h, 1.4), s * (w / 2 - 0.17), h / 2, 0.7, WOOD, M.Wood) end
	P(m, V(w + 0.5, 0.45, 1.7), 0, h, 0.8, WOOD, M.Wood)
	P(m, V(w + 0.5, 0.12, 1.75), 0, h - 0.28, 0.8, GOLD, M.Metal)
	P(m, V(w, 0.7, 1.5), 0, 0.35, 0.75, WOOD, M.Wood)
	local spines = { rgb(140, 36, 34), rgb(38, 74, 120), rgb(190, 138, 52), rgb(54, 100, 60), rgb(100, 44, 120), rgb(206, 184, 140), rgb(96, 50, 30) }
	local n = math.floor(h / 1.9)
	local gap = (h - 0.9) / n
	for r = 0, n - 1 do
		local y = 0.7 + r * gap
		if r > 0 then P(m, V(w - 0.6, 0.16, 1.3), 0, y - 0.08, 0.7, WOOD, M.Wood) end
		local x = -w / 2 + 0.4
		while x < w / 2 - 0.75 do
			local t, bh = rng:NextNumber(0.22, 0.42), gap * rng:NextNumber(0.62, 0.86)
			if rng:NextNumber() < 0.1 then x += 0.4 continue end
			P(m, V(t, bh, 0.85), x + t / 2, y + bh / 2, 0.75, spines[rng:NextInteger(1, #spines)], M.Leather, 0, 0, rng:NextNumber() < 0.12 and -7 or 0)
			if rng:NextNumber() < 0.3 then P(m, V(t * 0.96, 0.08, 0.87), x + t / 2, y + bh * 0.75, 0.75, GOLD, M.Metal) end
			x += t + 0.03
		end
	end
end
section(office, "Portraits", function(m)
	at(-3.2, 8.5, -10, 0, function() portrait(m, 2.5, 3.7, rgb(110, 40, 38), rgb(236, 220, 186), true) end)
	at(-12, 8.3, 1.5, 90, function() portrait(m, 3, 4, rgb(52, 62, 46), rgb(70, 44, 60), false) end)
end)
section(office, "Bookcases", function(m)
	at(-7.3, 0, -9.7, 0, function() bookcase(m, 4.4, 10) end)
	asset(m, 11312820132, 9.5, -11.3, 0, -6, yaw(90))
	asset(m, 11312820132, 9.5, -11.3, 0, 8.2, yaw(90))
	asset(m, 11312820132, 9.5, 11.3, 0, 3.5, yaw(-90))
end)
section(office, "Rug", function(m)
	local z = 2.6
	local function layer(w, d, y, c) P(m, V(w, 0.05, d), 0, y, z, c, M.Carpet) end
	layer(13, 9, 0.03, GOLD) layer(12.6, 8.6, 0.05, rgb(84, 26, 92)) layer(11.4, 7.4, 0.07, rgb(224, 190, 130)) layer(11, 7, 0.09, rgb(112, 22, 40))
	for i = 0, 3 do P(m, V(4 - i, 0.05, 4 - i), 0, 0.11 + 0.02 * i, z, ({ GOLD, rgb(60, 20, 74), rgb(206, 168, 110), rgb(112, 22, 40) })[i + 1], M.Carpet, 0, 45, 0) end
	for s = -1, 1, 2 do for t = -1, 1, 2 do
		P(m, V(1.3, 0.05, 1.3), s * 4.2, 0.11, z + t * 2.2, rgb(84, 26, 92), M.Carpet, 0, 45, 0)
		P(m, V(0.7, 0.05, 0.7), s * 4.2, 0.13, z + t * 2.2, GOLD, M.Carpet, 0, 45, 0)
	end end
	for x = -4.8, 4.8, 1.2 do for s = -1, 1, 2 do P(m, V(0.34, 0.05, 0.34), x, 0.11, z + s * 3.1, rgb(206, 168, 110), M.Carpet, 0, 45, 0) end end
	for x = -6.3, 6.3, 0.63 do P(m, V(0.2, 0.04, 0.5), x, 0.02, z + 4.7, CREAM, M.Fabric) end
end)
local TOP = 3.1 -- desk surface
section(office, "Desk", function(m)
	P(m, V(10, 0.3, 3.7), 0, TOP - 0.15, -3, WOOD, M.Wood)
	P(m, V(10.2, 0.12, 3.9), 0, TOP - 0.34, -3, GOLD, M.Metal)
	P(m, V(7, 0.03, 2.4), 0, TOP + 0.005, -3, rgb(74, 28, 96), M.Leather)
	P(m, V(4.4, 2.3, 0.3), 0, 1.5, -1.6, DARK, M.Wood)
	for s = -1, 1, 2 do
		P(m, V(2.8, 2.4, 3.2), s * 3.5, 1.5, -3, WOOD, M.Wood)
		P(m, V(3.1, 0.4, 3.6), s * 3.5, 0.3, -3, DARK, M.Wood)
		for t = -1, 1, 2 do
			can(m, 0.42, 2.2, s * 3.5 + t * 1.32, 0.5, -1.35, DARK, M.Wood)
			for _, y in { 0.55, 1.5, 2.5 } do can(m, 0.54, 0.14, s * 3.5 + t * 1.32, y, -1.35, GOLD, M.Metal) end
			P(m, V(0.7, 0.35, 0.7), s * 3.5 + t * 1.3, 0.17, -1.3, GOLD, M.Metal, 0, 0, 0, "Part", Enum.PartType.Ball)
		end
		for i = 0, 2 do
			if not (s == 1 and i == 1) then
				P(m, V(2, 0.62, 0.16), s * 3.5, 0.86 + 0.72 * i, -1.36, rgb(124, 68, 38), M.Wood)
				P(m, V(0.5, 0.1, 0.16), s * 3.5, 0.86 + 0.72 * i, -1.22, GOLD, M.Metal)
			end
		end
	end
	-- the town seal on the front
	disk(m, 2.1, 0.2, 0, 1.55, -1.42, GOLD, M.Metal)
	disk(m, 1.75, 0.2, 0, 1.55, -1.38, PURPLE, M.Fabric)
	for a = 0, 330, 30 do P(m, V(0.16, 0.16, 0.16), math.cos(rad(a)) * 0.96, 1.55 + math.sin(rad(a)) * 0.96, -1.3, CREAM, M.Metal, 0, 0, 45 + a) end
	P(m, V(0.5, 0.75, 0.12), 0, 1.45, -1.27, GOLD, M.Metal)
	P(m, V(0.66, 0.12, 0.14), 0, 1.84, -1.27, GOLD, M.Metal)
	for i = -1, 1 do P(m, V(0.14, 0.16, 0.14), i * 0.25, 1.96, -1.27, GOLD, M.Metal) end
	P(m, V(0.16, 0.32, 0.14), 0, 1.24, -1.25, PURPLE)
	for s = -1, 1, 2 do P(m, V(0.09, 0.9, 0.1), s * 0.5, 1.42, -1.27, GOLD, M.Metal, 0, 0, s * -28) end
end)
section(office, "StringDrawer", function(m) -- clue: offcuts of balloon string
	local y, x = 1.58, 3.5
	P(m, V(2, 0.62, 0.16), x, y, -0.75, rgb(124, 68, 38), M.Wood)
	P(m, V(0.5, 0.1, 0.16), x, y, -0.61, GOLD, M.Metal)
	for s = -1, 1, 2 do P(m, V(0.1, 0.5, 0.8), x + s * 0.92, y - 0.04, -1.2, DARK, M.Wood) end
	P(m, V(1.9, 0.08, 0.8), x, y - 0.28, -1.2, DARK, M.Wood)
	P(m, V(2, 0.66, 0.05), x, y, -1.38, rgb(20, 10, 8), M.Wood)
	for i = 1, 11 do
		local sx, hang = x + rng:NextNumber(-0.75, 0.75), i <= 7
		local p0, p1, p2, p3 = V(sx, y + 0.1, -1.25), V(sx + rng:NextNumber(-0.3, 0.3), y + 0.75, -0.85), V(sx + rng:NextNumber(-0.5, 0.5), y + 0.5, -0.4),
			V(sx + rng:NextNumber(-0.5, 0.5), y - rng:NextNumber(0.5, 1.1), -0.5)
		if not hang then p2, p3 = V(sx + rng:NextNumber(-0.6, 0.6), y + 0.7, -0.9), V(sx + rng:NextNumber(-0.6, 0.6), y + 0.2, -1) end
		local pts, n = {}, hang and 7 or 4
		for k = 0, n do -- cubic curve over the drawer front
			local u = k / n
			pts[k + 1] = p0 * (1 - u) ^ 3 + p1 * (3 * u * (1 - u) ^ 2) + p2 * (3 * u * u * (1 - u)) + p3 * u ^ 3
		end
		rope(m, 0.04, i % 4 == 0 and rgb(214, 40, 40) or rgb(250, 244, 226), pts)
	end
end)
section(office, "DeskProps", function(m)
	for i = 0, 7 do P(m, V(1, 0.03, 1.35), -2.2, TOP + 0.03 + 0.03 * i, -3 + 0.02 * i, i % 2 == 0 and CREAM or rgb(252, 244, 222), nil, 0, rng:NextNumber(-14, 14), 0) end
	P(m, V(1.1, 0.03, 1.4), 0.1, TOP + 0.04, -3.1, rgb(252, 240, 210), nil, 0, 8, 0)
	for i = 0, 4 do P(m, V(0.75 - 0.1 * (i % 3), 0.01, 0.05), 0.1, TOP + 0.06, -3.55 + 0.2 * i, rgb(70, 50, 60), nil, 0, 8, 0) end
	disk(m, 0.3, 0.06, 0.45, TOP + 0.07, -2.65, rgb(176, 28, 32)).CFrame = O * CFrame.new(0.45, TOP + 0.07, -2.65) * CFrame.Angles(0, 0, rad(90))
	can(m, 0.4, 0.35, -2.4, TOP, -4.2, rgb(24, 24, 44))
	blob(m, V(0.3, 1.5, 0.05), -2.2, TOP + 0.95, -4.2, rgb(252, 244, 226), nil, 15, -18)
	local books = { rgb(140, 36, 34), rgb(38, 74, 120), rgb(190, 138, 52) }
	for i = 1, 3 do P(m, V(1.5 - 0.15 * i, 0.3, 1.1), -4, TOP - 0.15 + 0.3 * i, -3.2, books[i], M.Leather, 0, 15 * i - 30, 0) end
	asset(m, 13543144177, 2.4, 4.3, TOP, -3.5, nil, "Candelabra")
	asset(m, 11838381880, 4, -8, 0, -6.2, yaw(20), "Globe")
	local chair = asset(m, 13292963760, 7.4, 0, 0, -8.1, nil, "MayorChair")
	for _, d in chair and chair:GetDescendants() or {} do
		if d:IsA("MeshPart") and d.Name:find("seat") then d.Color, d.Material = PURPLE, M.Fabric end
	end
end)
section(office, "Glass", function(m) -- murky water; move with Glass:PivotTo
	local x, z = 1.15, -2.3
	local shell = can(m, 1, 1.45, x, TOP + 0.02, z, rgb(214, 236, 240), M.Glass)
	shell.Transparency, shell.CastShadow, shell.Name = 0.6, false, "Shell"
	can(m, 0.94, 0.86, x, TOP + 0.12, z, rgb(104, 68, 30)).Name = "Water"
	can(m, 0.945, 0.2, x, TOP + 0.11, z, rgb(84, 54, 24)).Name = "Sludge"
	can(m, 0.94, 0.03, x, TOP + 0.98, z, rgb(84, 56, 26), M.Neon).Name = "Scum" -- neon: no white glare off the surface
	for i = 1, 6 do local a = i * 2.4 P(m, V(0.07, 0.05, 0.07), x + math.cos(a) * 0.2, TOP + 1.02, z + math.sin(a) * 0.2, rgb(40, 44, 14), nil, 0, i * 40, 0) end
	for _, e in { { "Base", 0.02, 0.07 }, { "Rim", 1.43, 0.04 } } do
		local p = can(m, 1.01, e[3], x, TOP + e[2], z, rgb(214, 236, 240))
		p.Name, p.Transparency = e[1], 0.6
	end
	m.PrimaryPart = shell
end)
section(office, "ScissorStand", function(m)
	can(m, 1.1, 0.16, 2.7, TOP, -3.2, DARK, M.Wood)
	can(m, 0.9, 0.1, 2.7, TOP + 0.16, -3.2, GOLD, M.Metal)
	can(m, 0.14, 1.1, 2.7, TOP + 0.2, -3.42, GOLD, M.Metal)
end)
section(office, "Scissors", function(m) -- BladeA and BladeB each pivot on the screw: rotate about Z to snap shut
	local px, py, pz = 2.7, TOP + 1.3, -3.2
	local STEEL = rgb(206, 214, 224)
	for s = -1, 1, 2 do
		local b = Instance.new("Model")
		b.Name = s == -1 and "BladeA" or "BladeB"
		at(px, py, pz + s * 0.035, 0, function()
			O = O * CFrame.Angles(0, 0, rad(s * -15))
			P(b, V(0.06, 1.75, 0.34), 0, 0.8, 0, STEEL, M.Metal, 0, s * -90, 0, "WedgePart").Reflectance = 0.15
			P(b, V(0.2, 0.75, 0.07), s * -0.12, -0.3, 0, STEEL, M.Metal, 0, 0, s * -18)
			for a = 0, 330, 30 do
				P(b, V(0.13, 0.2, 0.13), s * -0.34 + math.cos(rad(a)) * 0.3, -0.84 + math.sin(rad(a)) * 0.34, 0, GOLD, M.Metal, 0, 0, a)
			end
		end)
		b.Parent = m
		b.WorldPivot = O * CFrame.new(px, py, pz)
	end
	disk(m, 0.2, 0.2, px, py, pz, GOLD, M.Metal).Name = "Screw"
	m.WorldPivot = O * CFrame.new(px, py, pz)
end)
section(office, "Chandelier", function(m)
	local c = asset(m, 6166806365, 3.6, -0.6, 8.9, -1.5)
	for _, p in c and c:GetDescendants() or {} do
		if p:IsA("BasePart") and p.Color.B > 0.6 and p.Size.Magnitude < 1.4 then -- a candle: give it a flame
			local top = O:PointToObjectSpace(p.Position)
			blob(m, V(0.14, 0.34, 0.14), top.X, top.Y + math.max(p.Size.X, p.Size.Y, p.Size.Z) / 2 + 0.14, top.Z, rgb(255, 190, 90), M.Neon)
		end
	end
end)
section(office, "Corner", function(m) -- town banner beside the window
	can(m, 0.9, 0.2, 9.6, 0, -8.6, GOLD, M.Metal)
	can(m, 0.16, 11, 9.6, 0, -8.6, GOLD, M.Metal)
	P(m, V(2, 5.5, 0.12), 9.6, 7.6, -8.4, PURPLE, M.Fabric)
	P(m, V(2.1, 0.25, 0.16), 9.6, 4.85, -8.4, GOLD, M.Fabric)
	disk(m, 1.3, 0.2, 9.6, 8, -8.32, GOLD, M.Metal)
	disk(m, 1, 0.22, 9.6, 8, -8.3, CREAM, M.Fabric)
end)
section(office, "Lights", function(m)
	light(m, "SpotLight", 4.5, 10.5, 7, { Color = rgb(255, 214, 160), Brightness = 0.95, Range = 36, Angle = 85, Shadows = true }, V(-1, 3.5, -5))
	light(m, "PointLight", -7, 7, 6, { Color = rgb(255, 200, 160), Brightness = 0.75, Range = 24 })
	light(m, "PointLight", 1.5, 5, 0, { Color = rgb(255, 214, 176), Brightness = 0.18, Range = 12 }) -- Juno's face in reverse angles
	light(m, "PointLight", -0.6, 9.6, -2.5, { Color = rgb(255, 196, 110), Brightness = 0.35, Range = 18 })
	light(m, "SpotLight", WX + 0.5, 9.5, -12, { Color = rgb(190, 220, 255), Brightness = 1.6, Range = 24, Angle = 70, Shadows = true }, V(-1, 2.5, -3))
	light(m, "PointLight", 4.3, 6, -3.2, { Color = rgb(255, 170, 80), Brightness = 0.25, Range = 9 })
end)

---------------------------------------------------------------- BAKERY
O = CFrame.new(700, 0, 0)
local bakery = Instance.new("Model")
bakery.Name = "Bakery"
bakery.Parent = root
local PLASTER, BRICK, PINE, OAK = rgb(222, 192, 146), rgb(184, 92, 62), rgb(176, 116, 66), rgb(104, 62, 36)
local BX, BH, BSILL, BTOP = 6.2, 1.75, 5, 9.4
local LOAF, BASKET, BAGUETTES = 80978146775497, 11686154113, 5153953381

local function bricks(m, w, h, seed) -- ragged patch of exposed brick on the wall plane z = 0
	local r = Random.new(seed)
	for row = 0, math.floor(h / 0.42) do
		local y = -h / 2 + row * 0.42
		local half = w / 2 * math.sqrt(math.max(0, 1 - (y / (h / 2 + 0.3)) ^ 2)) + r:NextNumber(-0.7, 0.5)
		local x = -half + (row % 2) * 0.45
		P(m, V(math.max(1, 2 * half + r:NextNumber(0.5, 1.1)), 0.46, 0.06), 0, y, 0, rgb(178, 142, 102), M.Sandstone)
		while x < half do
			P(m, V(0.84, 0.36, 0.12), x, y, 0.02 + r:NextNumber(0, 0.05), BRICK:Lerp(r:NextNumber() < 0.5 and rgb(140, 62, 44) or rgb(214, 132, 92), r:NextNumber(0, 0.7)), M.Brick)
			x += 0.9
		end
	end
end
section(bakery, "Floor", function(m)
	P(m, V(26, 1, 26), 0, -0.56, 2, rgb(150, 110, 84), M.Concrete)
	for i = 0, 13 do for j = 1, 13 do
		P(m, V(1.6, 0.1, 1.6), -11.05 + 1.7 * i, -0.05 + rng:NextNumber(-0.02, 0), -9.1 + 1.7 * j, rgb(170, 106, 78):Lerp(rng:NextNumber() < 0.5 and rgb(138, 82, 60) or rgb(200, 146, 110), rng:NextNumber(0, 0.7)), M.Limestone)
	end end
end)
section(bakery, "Walls", function(m)
	wallWithHole(m, BX, BH, BSILL, BTOP, nil, PLASTER, M.Plaster)
	for s = -1, 1, 2 do P(m, V(1, 13, 26), s * 12.5, 6.5, 2, PLASTER, M.Plaster) end
	at(0, 1.5, -10, 0, function() P(m, V(24, 3, 0.2), 0, 0, 0.1, rgb(206, 168, 118), M.Plaster) P(m, V(24, 0.16, 0.3), 0, 1.5, 0.15, OAK, M.Wood) end)
	for s = -1, 1, 2 do P(m, V(0.2, 3, 25), s * 11.9, 1.5, 2.5, rgb(206, 168, 118), M.Plaster) P(m, V(0.3, 0.16, 25), s * 11.85, 3, 2.5, OAK, M.Wood) end
	at(-0.4, 10.6, -10, 0, function() bricks(m, 4.2, 2.4, 11) end)
	at(8.8, 10.4, -10, 0, function() bricks(m, 3.4, 2.6, 12) end)
	at(12, 8.4, 3.6, -90, function() bricks(m, 4.5, 3.4, 13) end)
end)
section(bakery, "Ceiling", function(m)
	P(m, V(26, 0.6, 26), 0, 13.3, 2, rgb(206, 158, 104), M.WoodPlanks)
	for z = -9.5, 15, 3.8 do P(m, V(24, 0.9, 0.8), 0, 12.6, z, OAK, M.Wood) end
	P(m, V(0.9, 0.7, 25), -3.4, 12, 2.5, OAK, M.Wood)
	P(m, V(0.9, 0.7, 25), 3.8, 12, 2.5, OAK, M.Wood)
end)
section(bakery, "Oven", function(m)
	local cx, z0, r, sp = -6.1, -7.3, 1.45, 3.6 -- centre, front face, arch radius, arch spring
	local w = 5.2
	local L, R = cx - w / 2, cx + w / 2
	P(m, V(w, 2.5, 2.7), cx, 1.25, -8.65, BRICK, M.Brick)
	for s = -1, 1, 2 do P(m, V(w / 2 - r, 4.5, 2.7), cx + s * (r + w / 2) / 2, 4.75, -8.65, BRICK, M.Brick) end
	for i = 1, 14 do
		local x = -r + (i - 0.5) * 2 * r / 14
		local y = sp + math.sqrt(r * r - x * x)
		P(m, V(2 * r / 14, 7 - y, 2.7), cx + x, (7 + y) / 2, -8.65, BRICK, M.Brick)
	end
	P(m, V(w + 0.5, 0.4, 3.2), cx, 7.15, -8.5, OAK, M.Wood)
	P(m, V(w - 0.9, 5.6, 2), cx, 10.1, -9, PLASTER, M.Plaster)
	at(cx - 0.6, 9.4, -8, 0, function() bricks(m, 2.6, 2.4, 15) end)
	archTrim(m, cx, sp, r, 0.5, 0.3, z0 + 0.08, 11, rgb(204, 112, 78), M.Brick, true)
	P(m, V(w + 0.4, 0.35, 1.3), cx, 2.45, z0 + 0.25, rgb(200, 180, 150), M.Slate)
	P(m, V(2 * r, 3, 0.1), cx, 4, -9.9, rgb(70, 22, 10), M.Slate)
	for i = -3, 3 do -- tongues of flame
		local h = 1.5 - 0.3 * math.abs(i) + (i % 2) * 0.35
		blob(m, V(0.42, h, 0.3), cx + i * 0.3, 2.8 + h / 2, -9.4, rgb(255, 96, 24), M.Neon, 0, i * -5)
		if i % 2 == 0 then blob(m, V(0.24, h * 0.6, 0.3), cx + i * 0.3, 2.8 + h * 0.3, -9.25, rgb(255, 190, 80), M.Neon, 0, i * -5) end
	end
	for i = -1, 1 do P(m, V(1.5, 0.34, 0.34), cx + i * 0.45, 2.8 + 0.12 * (i % 2), -9, rgb(60, 32, 22), M.Wood, 0, 24 * i, 8 * i, "Part", Enum.PartType.Cylinder) end
	asset(m, LOAF, 0.55, cx - 0.5, 2.62, -7.9, yaw(30))
	asset(m, LOAF, 0.55, cx + 0.6, 2.62, -8.1, yaw(-20))
	-- alcove of firewood below
	P(m, V(2.6, 1.5, 0.1), cx, 1, z0 + 0.02, rgb(40, 20, 14), M.Brick)
	for row = 0, 2 do for i = 0, 4 - row % 2 do disk(m, 0.48, 0.5, cx - 1 + 0.5 * i + 0.25 * (row % 2), 0.5 + 0.44 * row, z0 + 0.05, rgb(196, 142, 88):Lerp(OAK, rng:NextNumber(0, 0.4)), M.Wood) end end
	-- mantel things and the peel
	asset(m, 12868013844, 0.8, cx - 1.6, 7.35, -7.6)
	can(m, 0.6, 0.9, cx + 1.7, 7.35, -7.6, rgb(70, 122, 140), M.SmoothPlastic)
	P(m, V(0.16, 7, 0.16), L - 0.3, 3.6, -6.9, PINE, M.Wood, -6, 0, 4)
	P(m, V(1.2, 1.5, 0.1), L - 0.6, 7.4, -7.3, PINE, M.Wood, -6, 0, 4)
	light(m, "PointLight", cx, 3.9, -7.6, { Color = rgb(255, 140, 60), Brightness = 1.5, Range = 9 })
end)
section(bakery, "Window", function(m)
	for s = -1, 1, 2 do P(m, V(0.35, BTOP - BSILL + 0.7, 0.5), BX + s * (BH + 0.1), (BTOP + BSILL) / 2, -9.9, PINE, M.Wood) end
	P(m, V(2 * BH + 0.9, 0.4, 0.55), BX, BTOP + 0.15, -9.9, PINE, M.Wood)
	P(m, V(2 * BH + 1.2, 0.3, 1.5), BX, BSILL, -9.6, PINE, M.Wood)
	P(m, V(0.18, BTOP - BSILL, 0.18), BX, (BTOP + BSILL) / 2, -10.3, PINE, M.Wood)
	P(m, V(2 * BH, 0.18, 0.18), BX, 7.6, -10.3, PINE, M.Wood)
	P(m, V(2 * BH + 1.6, 0.14, 0.14), BX, BTOP + 0.1, -9.4, OAK, M.Wood)
	for i = 0, 8 do -- short gingham valance
		P(m, V(0.46, 1.1, 0.14), BX - 1.9 + 0.475 * i, BTOP - 0.45, -9.4, i % 2 == 0 and rgb(70, 122, 168) or rgb(246, 240, 226), M.Fabric, 0, i % 2 == 0 and 14 or -14, 0)
	end
	for i = -1, 1, 2 do
		can(m, 0.6, 0.55, BX + i * 0.9, BSILL + 0.15, -9.4, rgb(196, 98, 60), M.Limestone)
		for k = -3, 3 do blob(m, V(0.2, 0.62, 0.12), BX + i * 0.9 + k * 0.1, BSILL + 0.98 - 0.03 * math.abs(k), -9.4 + 0.1 * (k % 2), rgb(74, 122, 58):Lerp(rgb(132, 166, 84), rng:NextNumber()), M.Fabric, 0, k * -14) end
	end
	house(m, 8, -34, 7, 3.6, rgb(226, 140, 110))
	house(m, 15, -36, 7, 4.8, rgb(240, 210, 140))
	house(m, 21, -33, 6, 3.4, rgb(150, 184, 200))
end)
section(bakery, "DadClues", function(m) -- empty hook, pale patch where a picture hung, the photo face down below it
	P(m, V(1.5, 1.9, 0.04), 2.7, 7.6, -9.97, rgb(255, 244, 216), M.Plaster)
	P(m, V(0.08, 0.08, 0.25), 2.7, 8.35, -9.9, rgb(60, 50, 46), M.Metal)
	P(m, V(2.2, 0.16, 1), 2.7, 5.4, -9.5, PINE, M.Wood)
	for s = -1, 1, 2 do P(m, V(0.14, 0.5, 0.5), 2.7 + s * 0.8, 5.1, -9.75, PINE, M.Wood) end
	P(m, V(1.3, 0.12, 1), 2.6, 5.56, -9.5, rgb(150, 104, 50), M.Wood, 0, 12, 0) P(m, V(1.1, 0.14, 0.8), 2.6, 5.57, -9.5, rgb(66, 44, 34), M.Cardboard, 0, 12, 0)
	P(m, V(0.34, 0.05, 0.6), 2.6, 5.76, -9.5, rgb(70, 46, 34), M.Wood, 24, 12, 0)
	-- peg rail: an apron, and one bare hook over a coat-shaped patch the sun never faded
	P(m, V(2.5, 0.5, 0.16), -2.15, 8, -9.9, OAK, M.Wood)
	for _, x in { -2.9, -1.5 } do
		P(m, V(0.34, 0.5, 0.06), x, 8, -9.8, rgb(34, 30, 32), M.Metal)
		rope(m, 0.15, rgb(34, 30, 32), { V(x, 8, -9.8), V(x, 7.68, -9.6), V(x, 7.62, -9.36), V(x, 7.86, -9.2) }, M.Metal)
	end
	for i = -2, 2 do P(m, V(0.26, 2 - 0.1 * math.abs(i), 0.14), -2.9 + 0.22 * i, 6.1, -9.6 + 0.07 * (i % 2), (i % 2 == 0 and rgb(64, 112, 176) or rgb(50, 94, 154)), M.Fabric, 4, 0, i * 2) end
	P(m, V(0.62, 0.9, 0.16), -2.9, 7.1, -9.62, rgb(64, 112, 176), M.Fabric, 4)
	P(m, V(0.6, 0.5, 0.1), -2.9, 6.1, -9.44, rgb(238, 226, 200), M.Fabric, 4)
	for s = -1, 1, 2 do P(m, V(0.08, 0.5, 0.06), -2.9 + s * 0.14, 7.7, -9.5, rgb(238, 226, 200), M.Fabric, 0, 0, s * 20) end
	P(m, V(1.1, 2, 0.05), -1.5, 6.3, -9.985, rgb(255, 244, 216), M.Plaster)
	P(m, V(0.5, 0.45, 0.05), -1.5, 7.5, -9.985, rgb(255, 244, 216), M.Plaster)
end)
local BT = 3 -- table surface
section(bakery, "Table", function(m)
	for i = 0, 3 do P(m, V(8.6, 0.3, 0.88), 0, BT - 0.15, -4.35 + 0.9 * i, PINE:Lerp(rgb(206, 150, 94), rng:NextNumber(0, 0.7)), M.Wood) end
	P(m, V(8, 0.5, 0.2), 0, BT - 0.55, -1.5, OAK, M.Wood)
	for s = -1, 1, 2 do for t = -1, 1, 2 do P(m, V(0.5, BT - 0.3, 0.5), s * 3.8, (BT - 0.3) / 2, -3 + t * 1.3, OAK, M.Wood) end end
	P(m, V(7.6, 0.2, 2.4), 0, 0.8, -3, PINE, M.WoodPlanks)
	asset(m, BASKET, 1.5, -2.4, 0.9, -2.6)
	asset(m, 9371970094, 1.8, 2.5, 0.9, -2.9, yaw(15))
	for i = 1, 16 do -- flour on the boards
		local d = rng:NextNumber(0.25, 1.3)
		can(m, d, 0.02, rng:NextNumber(-2.6, 2.2), BT + 0.001 * i, rng:NextNumber(-4.2, -1.9), rgb(252, 246, 232), M.Sand)
	end
	blob(m, V(1.5, 0.75, 1.2), 0, BT + 0.3, -3.5, rgb(246, 222, 172), M.SmoothPlastic, 15).Name = "Dough"
	for i = 0, 2 do blob(m, V(0.65, 0.5, 0.62), 1.7 + 0.62 * i, BT + 0.22, -2.1 - 0.25 * (i % 2), rgb(246, 222, 172)) end
	local pin = Instance.new("Model")
	pin.Name = "RollingPin"
	at(-0.5, BT + 0.23, -2.2, 12, function()
		pin.PrimaryPart = P(pin, V(1.5, 0.42, 0.42), 0, 0, 0, rgb(206, 158, 104), M.Wood, 0, 0, 0, "Part", Enum.PartType.Cylinder)
		for s = -1, 1, 2 do P(pin, V(0.42, 0.2, 0.2), s * 0.94, 0, 0, OAK, M.Wood, 0, 0, 0, "Part", Enum.PartType.Cylinder) end
	end)
	pin.Parent = m
	asset(m, 12868013844, 0.85, -2.6, BT, -3.4, nil, "Bowl")
	can(m, 1.2, 0.35, -2.9, BT, -2, rgb(70, 122, 168)) can(m, 1, 0.37, -2.9, BT, -2, rgb(252, 246, 232), M.Sand)
	for i = 0, 2 do blob(m, V(0.3, 0.38, 0.3), -1.75 + 0.3 * i, BT + 0.17, -1.85 + 0.1 * (i % 2), rgb(244, 214, 178), nil, 0, 20 * i) end
	asset(m, LOAF, 0.8, 3.3, BT, -3.5, yaw(20))
	P(m, V(1, 0.05, 2.1), -3.7, BT + 0.03, -2.3, rgb(246, 240, 226), M.Fabric) P(m, V(1, 1.1, 0.06), -3.7, BT - 0.5, -1.2, rgb(246, 240, 226), M.Fabric)
	for i = -1, 1, 2 do P(m, V(0.14, 1.12, 0.07), -3.7 + 0.25 * i, BT - 0.5, -1.19, rgb(190, 60, 50), M.Fabric) end
end)
section(bakery, "BreadRack", function(m) -- low rack behind Mom, top below head height
	for _, y in { 0.5, 2, 3.5 } do P(m, V(5.6, 0.18, 1.5), 0.1, y, -9.1, PINE, M.WoodPlanks) end
	for s = -1, 1, 2 do for t = -1, 1, 2 do P(m, V(0.25, 3.8, 0.25), 0.1 + s * 2.75, 1.9, -9.1 + t * 0.65, OAK, M.Wood) end end
	for _, y in { 0.6, 2.1, 3.6 } do for i = 0, 4 do asset(m, LOAF, rng:NextNumber(0.6, 0.78), -2 + 1.05 * i, y, -9, yaw(rng:NextNumber(60, 110))) end end
end)
local function loafShelf(m, w, ys)
	for k, y in ys do
		P(m, V(w, 0.18, 1.3), 0, y, 0.65, PINE, M.Wood)
		for s = -1, 1, 2 do P(m, V(0.18, 0.7, 0.9), s * (w / 2 - 0.5), y - 0.4, 0.5, OAK, M.Wood) end
	end
end
section(bakery, "Shelves", function(m)
	at(12, 0, -5, -90, function() loafShelf(m, 7, { 4.2, 6.2, 8.2 }) end)
	for k, y in { 4.3, 6.3, 8.3 } do for i = 0, 4 do asset(m, LOAF, rng:NextNumber(0.75, 1), 11.3, y, -7.6 + 1.35 * i, yaw(rng:NextNumber(-20, 20))) end end
	at(-12, 0, -2, 90, function() loafShelf(m, 6, { 5.2, 7.2 }) end)
	for i = 0, 2 do
		asset(m, BASKET, 1.4, -11.3, 5.3, -3.9 + 1.9 * i)
		can(m, 0.8, 1.1, -11.4, 7.3, -3.9 + 1.9 * i, ({ rgb(70, 122, 140), rgb(214, 150, 70), rgb(226, 210, 180) })[i + 1])
	end
	-- under the window
	P(m, V(5, 0.25, 1.9), 6.6, 3, -8.9, PINE, M.WoodPlanks)
	for s = -1, 1, 2 do P(m, V(0.3, 2.9, 1.7), 6.6 + s * 2.3, 1.45, -8.9, OAK, M.Wood) end
	P(m, V(4.6, 0.2, 1.7), 6.6, 1.2, -8.9, PINE, M.WoodPlanks)
	asset(m, BAGUETTES, 2.6, 5, 3.1, -8.8)
	asset(m, BASKET, 1.5, 7, 3.1, -8.7)
	asset(m, BASKET, 1.4, 5.6, 1.3, -8.7)
	asset(m, 9371970094, 1.6, 7.7, 1.3, -8.8)
end)
section(bakery, "Hanging", function(m)
	P(m, V(4.6, 0.14, 0.14), -6.2, 10.6, -5.2, rgb(60, 50, 46), M.Metal)
	for s = -1, 1, 2 do rope(m, 0.06, rgb(60, 50, 46), { V(-6.2 + s * 2, 12.3, -5.2), V(-6.2 + s * 2, 10.6, -5.2) }, M.Metal) end
	for i = 0, 3 do
		local x, d = -7.9 + 1.15 * i, 1.25 - 0.17 * i
		P(m, V(0.12, 0.9, 0.06), x, 10.1, -5.2, rgb(60, 50, 46), M.Metal)
		disk(m, d, 0.25, x, 9.7 - d / 2, -5.2, rgb(198, 108, 62), M.Metal)
		disk(m, d * 0.82, 0.27, x, 9.7 - d / 2, -5.19, rgb(160, 80, 46), M.Metal)
	end
	rope(m, 0.14, rgb(176, 160, 96), { V(11.6, 9.9, -0.45), V(11.6, 6.6, -0.45) })
	for i = 0, 8 do blob(m, V(0.36, 0.34, 0.36), 11.55, 9.3 - 0.3 * i, -0.45 + 0.17 * (i % 2 * 2 - 1), rgb(236, 220, 196)) end -- garlic
	rope(m, 0.1, PINE, { V(4.4, 11.3, -6), V(8.6, 11.3, -6) }, M.Wood)
	asset(m, 14925161106, 2.3, 5.2, 9.1, -6)
	asset(m, 12161990867, 2.2, 7.3, 9.1, -6)
end)
section(bakery, "Sacks", function(m)
	asset(m, 9371970094, 3, -4.9, 0, -5.9, yaw(20))
	asset(m, 9371970094, 2.5, -7.3, 0, -5.3, yaw(-25))
	asset(m, 9371970094, 2.7, 9.3, 0, -5.6, yaw(40))
	for i = 1, 6 do can(m, rng:NextNumber(0.6, 1.8), 0.02, -5.6 + rng:NextNumber(-1.2, 1.6), 0.004 * i, -4.3 + rng:NextNumber(-0.5, 0.7), rgb(250, 242, 226), M.Sand) end
	P(m, V(5, 0.06, 3), 0.4, 0.03, 1.6, rgb(172, 74, 58), M.Carpet, 0, 3, 0)
	for i = -2, 2 do P(m, V(0.35, 0.07, 3), 0.4 + 0.95 * i, 0.035, 1.6, rgb(236, 208, 160), M.Carpet, 0, 3, 0) end
	asset(m, 12060794541, 1.6, -3.4, 0, 0.4)
end)
section(bakery, "Lights", function(m)
	light(m, "SpotLight", -3.5, 10.5, 7, { Color = rgb(255, 226, 186), Brightness = 1.4, Range = 36, Angle = 80, Shadows = true }, V(1, 3, -4))
	light(m, "PointLight", 6, 7, 7, { Color = rgb(255, 222, 196), Brightness = 0.45, Range = 26 })
	light(m, "SpotLight", BX + 0.6, 10, -12.5, { Color = rgb(255, 244, 222), Brightness = 4, Range = 26, Angle = 60, Shadows = true }, V(2.5, 2, -2))
	light(m, "PointLight", 1, 9.5, -3, { Color = rgb(255, 200, 130), Brightness = 0.3, Range = 16 })
end)

local out = {}
for _, room in { office, bakery } do
	local n, l, sh, sc = 0, 0, 0, 0
	for _, d in room:GetDescendants() do
		if d:IsA("BasePart") then n += 1 assert(d.Anchored, d:GetFullName())
		elseif d:IsA("Light") then l += 1 if d.Shadows then sh += 1 end
		elseif d:IsA("LuaSourceContainer") then sc += 1 end
	end
	table.insert(out, `{room.Name}: {n} parts, {l} lights ({sh} with shadows), {sc} scripts`)
end
assert(#failed == 0, "assets that did not load: " .. table.concat(failed, ", "))
return table.concat(out, "\n")
