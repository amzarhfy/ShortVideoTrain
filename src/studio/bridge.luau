-- Builds workspace.Bridge at x = 1400: a small stone bridge at night over a narrow brown river.
-- Local coordinates: the river runs along z towards the camera (+Z), the deck runs along x with its top at y = 0 and z from -6 to 0.
-- Code turns two things on: BloodTrail (parts 1..n, Transparency 1 -> 0 in order) and WaterDark (Transparency 1 -> 0).
local M, rgb, rad = Enum.Material, Color3.fromRGB, math.rad
local V, C = Vector3.new, CFrame.new
local rng = Random.new(9)
local function rnd(a, b) return rng:NextNumber(a, b) end
local old = workspace:FindFirstChild("Bridge")
if old then old:Destroy() end
local root = Instance.new("Model")
root.Name = "Bridge"
root.Parent = workspace
local O = C(1400, 0, 0)

local STONE, STONE2, DARK = rgb(128, 120, 130), rgb(98, 92, 106), rgb(46, 42, 54)
local MUD, GRASS, IRON, WOOD = rgb(70, 54, 46), rgb(52, 74, 50), rgb(30, 28, 36), rgb(84, 56, 42)
local CLAY, BLOOD = rgb(150, 74, 54), rgb(66, 2, 8)
local WATER = -4 -- top of the normal water

local function P(par, size, x, y, z, col, mat, rx, ry, rz, class, shape)
	local p = Instance.new(class or "Part")
	if shape then p.Shape = shape end
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Size, p.Color, p.Material = size, col, mat or M.SmoothPlastic
	p.CFrame = O * C(x, y, z) * CFrame.Angles(rad(rx or 0), rad(ry or 0), rad(rz or 0))
	if size.X * size.Y * size.Z < 0.25 then p.CastShadow = false end
	p.Parent = par
	return p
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
local function bar(par, a, b, d, col, mat)
	local wa, wb = O * a, O * b
	local p = P(par, V(d, d, (wb - wa).Magnitude), 0, 0, 0, col, mat)
	p.CFrame = CFrame.lookAt((wa + wb) / 2, wb)
	return p
end
local function section(name, fn, class)
	local m = Instance.new(class or "Model")
	m.Name = name
	fn(m)
	m.Parent = root
	task.wait()
	return m
end
local function shade(c, a, b) return c:Lerp(DARK, rnd(a, b)) end

---------------------------------------------------------------- bridge
local SPAN, CROWN = 5.2, -1.3 -- half width of the arch, height of its top
local function archY(x) return -5 + (CROWN + 5) * math.sqrt(math.max(0, 1 - (x / SPAN) ^ 2)) end
section("Arch", function(m)
	for i = 0, 25 do -- strips between the arch and the deck
		local x = -SPAN + 0.2 + 0.4 * i
		local y = archY(math.abs(x) - 0.2)
		P(m, V(0.4, -0.5 - y, 5.6), x, (-0.5 + y) / 2, -3, shade(STONE2, 0.1, 0.3), M.Concrete)
	end
	for s = -1, 1, 2 do
		P(m, V(16, 8.5, 5.6), s * (SPAN + 8), -4.76, -3, STONE2:Lerp(DARK, 0.2), M.Concrete)
		for r = 0, 4 do for k = 0, 2 do -- courses of blocks on the face beside the arch
			local w = (r + k) % 2 == 0 and 1.5 or 1.1
			P(m, V(w - 0.08, 0.68, 0.3), s * (SPAN + 1.35 + 1.34 * k + (r % 2) * 0.25), -0.95 - 0.74 * r, -0.16 + rnd(-0.04, 0.05), shade(STONE, 0, 0.45), M.Slate)
		end end
	end
	for i = 0, 14 do -- ring of wedge stones round the arch, front face
		local a = math.pi * (i + 0.5) / 15
		local x, y = math.cos(a) * (SPAN + 0.1), -5 + math.sin(a) * (CROWN + 5.1)
		P(m, V(i == 7 and 1.25 or 1, 1, 0.5 + (i % 2) * 0.08), x, y + 0.15, -0.1, shade(STONE, 0, 0.35), M.Slate, 0, 0, math.deg(math.atan2(math.sin(a) * SPAN, math.cos(a) * 3.7)))
	end
	P(m, V(30, 0.34, 0.5), 0, -0.4, 0.05, STONE:Lerp(DARK, 0.2), M.Slate) -- string course under the kerb
	for s = -1, 1, 2 do P(m, V(0.8, 1.3, 0.6), s * 2.86, -1.22, -0.03, STONE:Lerp(DARK, 0.25), M.Slate) end -- the right one carries the blood down
end)
section("Deck", function(m)
	P(m, V(44, 0.4, 6), 0, -0.29, -3, rgb(40, 36, 46), M.Concrete) -- wet mortar, 0.09 below the stones
	local z = -5.55
	for r = 0, 6 do
		local flat = r == 3 -- the smooth flagstones the glass rolls along
		local d = flat and 1.5 or 0.66
		local x = -12 + (r % 2) * 0.4
		z += r == 0 and 0 or (flat or r == 4) and 1.11 or 0.69
		while x < 12 do
			local w = flat and 1.9 or rnd(0.75, 1.15)
			local y = flat and 0 or rnd(-0.045, 0.045)
			local p = P(m, V(w - 0.05, 0.3, d), x + w / 2, y - 0.15, z, shade(STONE, 0.1, 0.55), flat and M.SmoothPlastic or M.Slate)
			p.Reflectance = flat and 0.05 or rnd(0.03, 0.12)
			x += w
		end
		for s = -1, 1, 2 do P(m, V(9.9, 0.3, d), s * 17.2, -0.16, z, shade(STONE, 0.3, 0.5), M.Cobblestone) end
	end
	for _, q in { { 5.6, -4.6, 1.9, 1 }, { -5.3, -1.2, 1.6, 0.9 }, { 8, -1.5, 2, 1.1 } } do -- puddles
		blob(m, V(q[3], 0.09, q[4]), q[1], 0.045, q[2], rgb(58, 56, 78)).Reflectance = 0.25
	end
end)
section("Parapet", function(m)
	local function course(x0, x1, r, z) -- one row of blocks, joints staggered
		P(m, V(x1 - x0 - 0.1, 0.84, 0.5), (x0 + x1) / 2, 0.42 + 0.84 * r, z, DARK, M.Concrete) -- core, so no light shows through the joints
		local x = x0
		while x < x1 - 0.05 do
			local w = math.min(x == x0 and r % 2 == 1 and 0.8 or 1.5, x1 - x)
			P(m, V(w - 0.05, 0.8, 0.72 + rnd(-0.06, 0.06)), x + w / 2, 0.41 + 0.84 * r, z, shade(STONE, 0.05, 0.45), M.Slate)
			x += w
		end
	end
	for r = 0, 2 do -- the front wall has fallen away in the middle, so the glass can be seen from the river side
		course(4.8 + 0.9 * r, 13.8, r, -0.36)
		course(-13.8, -4.8 - 0.9 * r, r, -0.36)
		course(-14, 14, r, -5.64)
	end
	for i = 0, 7 do P(m, V(1.18, 0.27, 0.56), -4.2 + 1.2 * i, -0.1, 0.06, shade(STONE, 0, 0.35), M.Slate) end -- kerb
	for s = -1, 1, 2 do P(m, V(7.2, 0.32, 1), s * 10.2, 2.68, -0.36, STONE:Lerp(DARK, 0.15), M.Slate) end
	P(m, V(28.4, 0.32, 1), 0, 2.68, -5.64, STONE:Lerp(DARK, 0.2), M.Slate)
end)
section("Lamp", function(m)
	local x, z = 3.9, -4.7
	can(m, 1.1, 0.5, x, 0, z, IRON, M.Metal)
	can(m, 0.7, 0.8, x, 0.5, z, IRON, M.Metal)
	can(m, 0.3, 7.4, x, 1.3, z, IRON, M.Metal)
	blob(m, V(0.6, 0.5, 0.6), x, 4.6, z, IRON, M.Metal)
	P(m, V(1.8, 0.14, 0.14), x, 8, z, IRON, M.Metal)
	can(m, 0.8, 0.18, x, 8.7, z, IRON, M.Metal)
	local glass = P(m, V(0.8, 1.25, 0.8), x, 9.5, z, rgb(255, 190, 108), M.Neon)
	glass.Name, glass.CastShadow = "Glass", false
	for a = -1, 1, 2 do for b = -1, 1, 2 do P(m, V(0.1, 1.3, 0.1), x + a * 0.43, 9.5, z + b * 0.43, IRON, M.Metal) end end
	P(m, V(1.15, 0.16, 1.15), x, 10.2, z, IRON, M.Metal)
	P(m, V(0.75, 0.3, 0.75), x, 10.43, z, IRON, M.Metal)
	blob(m, V(0.28, 0.45, 0.28), x, 10.75, z, IRON, M.Metal)
	local p = P(m, V(0.2, 0.2, 0.2), x - 0.2, 8.4, z + 0.9, rgb(255, 180, 110))
	p.Transparency, p.Name = 1, "LampLight"
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = rgb(255, 176, 104), 26, 0.9, true, p
end)

---------------------------------------------------------------- river and banks
local water = P(root, V(24, 1, 100), 0, WATER - 0.5, -15, rgb(60, 51, 40), M.SmoothPlastic)
water.Name, water.Reflectance = "Water", 0.06
local dark = P(root, V(24, 0.05, 100), 0, WATER + 0.065, -15, rgb(44, 3, 8), M.Plaster) -- rough: on a glossy red the lamp glares like lava
dark.Name, dark.Transparency, dark.CastShadow = "WaterDark", 1, false
section("Ripples", function(m) -- between the two surfaces, so WaterDark covers them
	for i = 1, 60 do
		local z = i <= 42 and rnd(0.6, 24) or rnd(-40, -7)
		P(m, V(rnd(1, 3.4), 0.02, rnd(0.03, 0.07)), rnd(-3.4, 5.6), WATER + 0.008, z, rgb(96, 84, 74):Lerp(rgb(60, 51, 40), rnd(0.2, 0.8)))
	end
	for i = 0, 9 do -- the lamp's reflection, broken up by the current
		P(m, V(rnd(0.5, 1.5) * (1 - i * 0.05), 0.03, 0.16), 3.5 + rnd(-0.25, 0.25), WATER + 0.02, 1 + i * 0.62 + rnd(-0.1, 0.1), rgb(255, 184, 112), M.Neon).Transparency = 0.25 + i * 0.06
	end
end)
section("Banks", function(m)
	-- left: low bank half a stud above the water, then grass up to the street
	P(m, V(9, 3, 31), -9.4, -5, 15.6, MUD, M.Ground)
	P(m, V(3, 3.46, 31), -9.5, -1.75, 15.6, GRASS, M.Grass, 0, -90, 0, "WedgePart").Size = V(31, 3.46, 3)
	P(m, V(20, 7, 31), -21, -3.52, 15.6, GRASS, M.Grass)
	for i = 0, 22 do -- stones along the water's edge, left open where someone kneels (z 5 to 9)
		local z = 0.9 + i * 1.32
		if z < 4.6 or z > 9.4 then blob(m, V(rnd(0.9, 1.5), rnd(0.7, 1.2), rnd(0.9, 1.5)), -4.9 + rnd(-0.25, 0.2), -3.75, z, shade(STONE2, 0, 0.5), M.Slate, rnd(0, 90)) end
	end
	-- right: a stone embankment
	P(m, V(20, 8, 31), 17.3, -4.15, 15.6, STONE2:Lerp(DARK, 0.4), M.Concrete)
	for r = 0, 4 do for k = 0, 11 do
		P(m, V(0.3, 0.72, 2.32), 7.25 + rnd(-0.05, 0.05), -3.9 + 0.78 * r, 1.6 + 2.4 * k + (r % 2) * 1.1, shade(STONE2, 0, 0.5), M.Slate)
	end end
	P(m, V(1.2, 0.3, 31), 7.6, 0.02, 15.6, STONE:Lerp(DARK, 0.2), M.Slate)
	-- behind the bridge: both sides walled, streets at y = 0
	for s = -1, 1, 2 do
		P(m, V(24, 8, 59), s * 19.2, -4.2, -35.6, STONE2:Lerp(DARK, 0.45), M.Cobblestone)
		P(m, V(0.5, 1.1, 59), s * 7.4, 0.3, -35.6, STONE:Lerp(DARK, 0.3), M.Slate)
	end
	P(m, V(64, 8, 20), 0, -4.3, -75, DARK, M.Slate) -- the river bends away
end)
section("Reeds", function(m)
	local function clump(x, z, n, h)
		for _ = 1, n do
			local a, b = V(x + rnd(-0.6, 0.6), WATER - 0.3, z + rnd(-0.8, 0.8)), rnd(0.65, 1.1) * h
			local top = a + V(rnd(-0.5, 0.5), b, rnd(-0.4, 0.4))
			bar(m, a, top, 0.09, GRASS:Lerp(rgb(128, 120, 70), rnd(0, 0.7)), M.Grass)
			if rng:NextNumber() < 0.4 then blob(m, V(0.24, 0.8, 0.24), top.X, top.Y, top.Z, rgb(88, 54, 36), M.Fabric) end
		end
	end
	clump(6.3, 1.6, 13, 4) clump(6.4, 4, 9, 3.2) clump(6.3, 10.5, 14, 4.2) clump(6.4, 14, 10, 3.4)
	clump(-5.6, 1.5, 12, 3.8) clump(-5.2, 11.6, 9, 3) clump(-5.4, 14, 13, 4)
	for _ = 1, 46 do -- grass tufts on the slope
		local z, x = rnd(1, 20), rnd(-10.8, -8.4)
		local y = -3.5 + (-8 - x) * 1.15
		bar(m, V(x, y - 0.1, z), V(x + rnd(-0.25, 0.25), y + rnd(0.5, 1), z + rnd(-0.25, 0.25)), 0.1, GRASS:Lerp(rgb(110, 120, 80), rnd(0, 0.6)), M.Grass)
	end
end)

---------------------------------------------------------------- the town behind
section("Town", function(m)
	local walls = { rgb(196, 148, 92), rgb(184, 110, 92), rgb(188, 172, 142), rgb(120, 140, 160), rgb(160, 128, 150) }
	local function house(x, z, w, h, d)
		local col = walls[rng:NextInteger(1, #walls)]
		P(m, V(w, h, d), x, h / 2 - 0.1, z, col, M.Plaster)
		local r, tile = d * 0.34, CLAY:Lerp(rgb(96, 46, 52), rnd(0, 0.6))
		P(m, V(w + 1, r, d / 2 + 0.5), x, h + r / 2 - 0.1, z + d / 4 + 0.25, tile, M.ClayRoofTiles, 0, 180, 0, "WedgePart")
		P(m, V(w + 1, r, d / 2 + 0.5), x, h + r / 2 - 0.1, z - d / 4 - 0.25, tile, M.ClayRoofTiles, 0, 0, 0, "WedgePart")
		P(m, V(1.2, r + 1.4, 1.2), x + w * 0.26, h + r / 2 + 0.6, z + 0.4, col:Lerp(DARK, 0.3), M.Brick)
		local side = x > 0 and -1 or 1
		for f = 0, math.floor((h - 3) / 4.4) do for i = -1, 1, 2 do
			for _, face in { 1, 2 } do -- towards the camera, towards the river
				local lit = rng:NextNumber() < 0.34
				local c, mat = lit and rgb(255, 176, 88) or rgb(42, 48, 68), lit and M.Neon or M.SmoothPlastic
				local y = 3.1 + 4.4 * f
				local px, pz, ry = x + i * w / 4, z + d / 2, 0
				if face == 2 then px, pz, ry = x + side * w / 2, z + i * d / 4, 90 end
				P(m, V(1.9, 2.7, 0.16), px, y, pz, WOOD:Lerp(DARK, 0.3), M.Wood, 0, ry)
				P(m, V(1.3, 2.1, 0.28), px, y, pz, c, mat, 0, ry)
			end
		end end
	end
	for _, h in { { -12.6, -12, 9, 13, 8 }, { -13, -21, 9, 17, 9 }, { -12.4, -31, 8.5, 12, 9 }, { -13, -42, 9, 19, 10 }, { 12.8, -13, 9, 16, 9 }, { 12.5, -23, 8.5, 12, 9 }, { 13, -33, 9, 18, 9 }, { 12.5, -44, 9, 14, 10 },
		{ -5, -70, 9, 12, 8 }, { 4.5, -72, 9, 16, 8 } } do house(unpack(h)) end
	P(m, V(5, 34, 5), -3, 15, -88, rgb(196, 176, 146), M.Plaster) -- the bell tower
	P(m, V(6, 0.7, 6), -3, 32.3, -88, rgb(170, 150, 122), M.Plaster)
	blob(m, V(5.2, 7, 5.2), -3, 33.4, -88, CLAY, M.Concrete)
	P(m, V(1.1, 2.4, 0.2), -3, 27, -85.45, rgb(255, 184, 96), M.Neon)
end)
P(root, V(1, 26, 26), 12, 78, -190, rgb(132, 118, 106), M.Neon, 0, 90, 0, "Part", Enum.PartType.Cylinder).Name = "Moon"

---------------------------------------------------------------- blood: 1..n from the rolling glass to the edge, then down into the river
section("BloodTrail", function(f)
	local n = 0
	local function add(p)
		n += 1
		p.Name, p.Transparency, p.CastShadow, p.Reflectance = tostring(n), 1, false, 0.08
	end
	local function spot(d, w, x, z, lift, ry) -- a flat oval on the stones
		add(blob(f, V(d, 0.05, w), x, 0.02 + lift, z, BLOOD, nil, ry))
	end
	spot(1, 0.7, -3.1, -2.7, 0.03, 10)
	local x, z = -2.9, -2.68
	for i = 1, 14 do -- neighbours overlap at different heights, so nothing flickers
		local nx, nz = x + 0.44, -2.62 + 0.16 * math.sin(i * 0.8)
		if i > 11 then nx, nz = x + 0.24, z + 0.42 end
		local y = (i > 10 and 0.06 or 0.014) + (i % 2) * 0.012 -- the stones beyond the flat strip are up to 0.045 proud
		local p = bar(f, V(x, y, z), V(nx, y, nz), 0.1, BLOOD)
		p.Size = V(rnd(0.12, 0.24), 0.014, p.Size.Z + 0.08)
		add(p)
		x, z = nx, nz
		if i == 8 then spot(0.3, 0.24, 0.4, -1.98, 0.05, 0) end -- a stray drop
	end
	spot(0.9, 0.55, x + 0.1, z + 0.15, 0.07, 40)
	-- over the kerb, down the stone and into the river
	add(P(f, V(0.22, 0.014, 1.55), 2.86, 0.062, -0.42, BLOOD))
	add(P(f, V(0.22, 0.64, 0.03), 2.86, -0.255, 0.36, BLOOD))
	add(P(f, V(0.19, 0.03, 0.12), 2.86, -0.585, 0.315, BLOOD))
	add(P(f, V(0.17, 1.28, 0.03), 2.87, -1.23, 0.29, BLOOD))
end, "Folder")

local n, bad = 0, 0
for _, d in root:GetDescendants() do
	if d:IsA("BasePart") then n += 1; if not d.Anchored then bad += 1 end elseif d:IsA("LuaSourceContainer") then bad += 1 end
end
assert(bad == 0, "loose parts or scripts in Bridge")
return ("Bridge: %d parts, %d blood pieces"):format(n, #root.BloodTrail:GetChildren())
