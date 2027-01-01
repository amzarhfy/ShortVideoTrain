-- Builds workspace.Roof at x = 1200: the Seamstress's attic, open on the +Z (camera) side.
-- Local coordinates: x across, y up, back wall at z = -9, open edge at z = 8, ridge along z at y = 18.
local M, rgb, rad = Enum.Material, Color3.fromRGB, math.rad
local V, C = Vector3.new, CFrame.new
local rng = Random.new(5)
local function rnd(a, b) return rng:NextNumber(a, b) end
local old = workspace:FindFirstChild("Roof")
if old then old:Destroy() end
local root = Instance.new("Model")
root.Name = "Roof"
root.Parent = workspace
local O = C(1200, 0, 0)

local WOOD, DARK, BEAM = rgb(104, 66, 46), rgb(58, 36, 32), rgb(82, 50, 38)
local CLAY, WALL, BRICK = rgb(160, 84, 60), rgb(104, 84, 86), rgb(118, 62, 52)
local RED, CREAM, IRON, GOLD = rgb(214, 20, 40), rgb(236, 220, 190), rgb(34, 30, 36), rgb(206, 152, 58)
local REDS = { RED, rgb(178, 12, 32), rgb(236, 36, 50), rgb(140, 8, 26) }
local function red() return REDS[rng:NextInteger(1, #REDS)] end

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
local function disk(par, d, t, x, y, z, col, mat) -- round face towards +Z
	return P(par, V(t, d, d), x, y, z, col, mat, 0, 90, 0, "Part", Enum.PartType.Cylinder)
end
local function blob(par, size, x, y, z, col, mat, ry, rz)
	local p = P(par, size, x, y, z, col, mat, 0, ry, rz)
	local m = Instance.new("SpecialMesh")
	m.MeshType = Enum.MeshType.Sphere
	m.Parent = p
	return p
end
local function bar(par, a, b, d, col, mat, d2) -- straight bar from a to b
	local wa, wb = O * a, O * b
	local p = P(par, V(d, d2 or d, (wb - wa).Magnitude), 0, 0, 0, col, mat or M.Fabric)
	p.CFrame = CFrame.lookAt((wa + wb) / 2, wb)
	return p
end
local function at(x, y, z, ry, fn)
	local home = O
	O = O * C(x, y, z) * CFrame.Angles(0, rad(ry or 0), 0)
	fn()
	O = home
end
local function section(name, fn)
	local m = Instance.new("Model")
	m.Name = name
	fn(m)
	m.Parent = root
	task.wait()
	return m
end

local lights = Instance.new("Folder")
lights.Name = "RoofLights"
lights.Parent = root
local function light(name, x, y, z, col, range, bright, shadows)
	local p = P(lights, V(0.2, 0.2, 0.2), x, y, z, col)
	p.Transparency, p.Name = 1, name
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = col, range, bright, shadows or false, p
end
local function candle(par, x, y, z, h)
	can(par, 0.62, 0.06, x, y, z, rgb(214, 196, 160))
	can(par, 0.34, h, x, y + 0.03, z, rgb(240, 226, 196))
	blob(par, V(0.15, 0.4, 0.15), x, y + h + 0.24, z, rgb(255, 176, 84), M.Neon)
end
local function spool(par, d, h, x, y, z, col)
	can(par, d, h * 0.14, x, y, z, rgb(190, 130, 72), M.Wood)
	can(par, d * 0.8, h * 0.72, x, y + h * 0.14, z, col, M.Fabric)
	can(par, d, h * 0.14, x, y + h * 0.86, z, rgb(190, 130, 72), M.Wood)
end

---------------------------------------------------------------- shell
local HALF, EAVE, RIDGE, BACK, FRONT = 11, 5, 18, -9, 8
local SLOPE = math.atan2(RIDGE - EAVE, HALF)
local RUN = math.sqrt(HALF ^ 2 + (RIDGE - EAVE) ^ 2)
local function roofY(x) return RIDGE - math.abs(x) * (RIDGE - EAVE) / HALF end
local function on(s, u, z, out) -- point on slope s (-1 left, 1 right), u studs up from the eave, `out` studs outside it
	return V(s * (HALF - u * math.cos(SLOPE) + (out or 0) * math.sin(SLOPE)), EAVE + u * math.sin(SLOPE) + (out or 0) * math.cos(SLOPE), z)
end
local function slab(par, s, u0, u1, z0, z1, out, thick, col, mat)
	local p = on(s, (u0 + u1) / 2, (z0 + z1) / 2, out)
	return P(par, V(u1 - u0, thick, z1 - z0), p.X, p.Y, p.Z, col, mat, 0, 0, -s * math.deg(SLOPE))
end

section("Floor", function(m) -- flat tiles, top at y = 0; dull, so that blood and red thread show on them
	P(m, V(22, 0.6, 17.8), 0, -0.36, -0.5, rgb(52, 32, 30), M.Concrete)
	for i = 0, 9 do for j = 0, 7 do
		P(m, V(2.14, 0.2, 2.06), -9.9 + 2.2 * i, -0.1, -7.94 + 2.125 * j, rgb(114, 90, 82):Lerp(rgb(66, 52, 56), rnd(0, 0.7)), M.Concrete).CastShadow = false
	end end
end)
local DOOR, ALCOVE, WINDOW = { -8.3, -3.9, 0, 6.6 }, { -2.1, 2.1, 0, 8 }, { 4.6, 8.6, 2, 7.2 }
section("BackWall", function(m) -- strips, so the top can be broken away
	local w = 0.4
	for i = 0, 54 do
		local x = -10.8 + w * i
		local top = math.min(roofY(math.abs(x) + w / 2), 9 + 0.5 * math.sin(i * 0.9) + 0.35 * math.sin(i * 2.3))
		local y = 0
		for _, h in { DOOR, ALCOVE, WINDOW } do
			if x > h[1] and x < h[2] then
				if h[3] > 0 then P(m, V(w, h[3], 0.8), x, h[3] / 2, BACK - 0.4, WALL, M.Plaster) end
				y = h[4]
			end
		end
		P(m, V(w, top - y, 0.8), x, (top + y) / 2, BACK - 0.4, WALL, M.Plaster)
		if math.abs(x) < 7.6 and i % 2 == 0 then -- bricks along the break
			for k = 0, rng:NextInteger(0, 2) do
				P(m, V(0.78, 0.34, rnd(0.84, 1)), x + rnd(-0.1, 0.1), top + 0.16 + 0.36 * k, BACK - 0.4, BRICK:Lerp(DARK, rnd(0, 0.45)), M.Concrete, 0, rnd(-9, 9), rnd(-3, 3))
			end
		end
	end
	for _, c in { V(3.3, 2.2, 8), V(-9.6, 2.8, 6), V(3.4, 7.9, 5), V(-5, 7.6, 4) } do -- plaster fallen off
		for k = 1, c.Z do
			P(m, V(0.72, 0.3, 0.1), c.X + ((k % 2) - 0.5) * 0.8 + (math.floor(k / 2) % 2) * 0.3, c.Y + math.floor(k / 2) * 0.35, BACK + 0.01, BRICK:Lerp(DARK, rnd(0, 0.4)), M.Concrete)
		end
	end
end)
section("RoofShell", function(m)
	local z0, z1 = BACK - 0.8, FRONT + 0.6
	for s = -1, 1, 2 do
		P(m, V(0.7, 5.2, FRONT - BACK + 0.8), s * (HALF + 0.35), 2.6, -0.9, WOOD:Lerp(DARK, 0.4), M.WoodPlanks)
		-- a hole in each slope lets the sky in
		local hu0, hu1, hz0, hz1 = 8.4, 14, -7.4, -2.6
		if s == -1 then hu0, hu1, hz0, hz1 = 10.6, 14, 1.4, 3.9 end
		for _, k in { { 0.15, 0.25, WOOD:Lerp(DARK, 0.45), M.WoodPlanks }, { 0.5, 0.42, CLAY:Lerp(DARK, 0.15), M.ClayRoofTiles } } do
			slab(m, s, -1.4, hu0, z0, z1, k[1], k[2], k[3], k[4])
			slab(m, s, hu1, RUN, z0, z1, k[1], k[2], k[3], k[4])
			slab(m, s, hu0, hu1, z0, hz0, k[1], k[2], k[3], k[4])
			slab(m, s, hu0, hu1, hz1, z1, k[1], k[2], k[3], k[4])
		end
		for z = hz0 + 0.3, hz1, 0.62 do -- snapped boards round the hole
			local a, b = rnd(0.2, 1.5), rnd(0.2, 1.1)
			slab(m, s, hu0 - 0.3, hu0 + a, z, z + 0.5, -0.06, 0.14, WOOD:Lerp(DARK, rnd(0.2, 0.7)), M.Wood)
			slab(m, s, hu1 - b, hu1 + 0.3, z, z + 0.5, -0.06, 0.14, WOOD:Lerp(DARK, rnd(0.2, 0.7)), M.Wood)
		end
		for u = -0.9, RUN - 0.3, 1.25 do -- barrel tiles up the front edge
			local p = on(s, u, FRONT + 0.55, 0.85)
			P(m, V(1.45, 0.95, 0.95), p.X, p.Y, p.Z, CLAY:Lerp(rgb(120, 52, 40), rnd(0, 0.6)), M.Concrete, 0, 0, -s * math.deg(SLOPE) + 4 * s, "Part", Enum.PartType.Cylinder)
		end
		bar(m, on(s, -1.4, FRONT + 0.5, -0.1), on(s, RUN - 0.2, FRONT + 0.5, -0.1), 0.3, BEAM, M.Wood, 0.8) -- barge board
		P(m, V(0.9, 5.1, 0.9), s * (HALF + 0.3), 2.5, FRONT, BEAM, M.Wood)
	end
	for z = BACK - 0.2, FRONT + 0.4, 1.4 do
		P(m, V(1.6, 1.25, 1.25), 0, RIDGE + 0.55, z, CLAY:Lerp(rgb(120, 52, 40), rnd(0, 0.6)), M.Concrete, 0, 90, 3, "Part", Enum.PartType.Cylinder)
	end
end)
local RAFTERS = { -8.5, -5.3, -2.1, 1.1, 4.3, 7.4 }
section("Beams", function(m)
	for i, z in RAFTERS do
		for s = -1, 1, 2 do bar(m, on(s, 0, z, -0.42), on(s, RUN - 0.2, z, -0.42), 0.55, BEAM:Lerp(DARK, rnd(0, 0.4)), M.Wood, 0.8) end
		if i == 4 or i == 6 then P(m, V(9.4, 0.6, 0.45), 0, 12.7, z, BEAM:Lerp(DARK, 0.3), M.Wood, 0, 0, rnd(-1, 1)) end
	end
	P(m, V(0.7, 0.9, FRONT - BACK), 0, RIDGE - 0.95, -0.5, DARK, M.Wood)
	for s = -1, 1, 2 do for _, u in { 4.6, 8 } do -- purlins sit under the rafters
		local p = on(s, u, -0.5, -1)
		P(m, V(0.5, 0.4, FRONT - BACK - 0.4), p.X, p.Y, p.Z, DARK, M.Wood, 0, 0, -s * math.deg(SLOPE))
	end end
end)
section("Doorway", function(m) -- left: a stair head with real steps going down into the dark
	local cx, d = -6, rgb(50, 34, 36)
	for s = -1, 1, 2 do
		P(m, V(0.35, 6.6, 1), cx + s * 2.35, 3.3, BACK - 0.35, BEAM, M.Wood)
		P(m, V(0.5, 15, 7), cx + s * 2.5, -0.5, BACK - 4.35, d, M.WoodPlanks)
	end
	P(m, V(5.2, 0.45, 1.1), cx, 6.8, BACK - 0.33, BEAM, M.Wood)
	P(m, V(5.5, 15, 0.5), cx, -0.5, BACK - 8.1, d, M.WoodPlanks)
	P(m, V(5.6, 0.5, 7.9), cx, 7.25, BACK - 4.8, CLAY:Lerp(DARK, 0.3), M.ClayRoofTiles)
	P(m, V(4.5, 0.5, 2), cx, -0.27, BACK - 1.5, WOOD, M.WoodPlanks)
	for i = 1, 6 do P(m, V(4.5, 0.5, 0.95), cx, -0.27 - 0.75 * i, BACK - 2 - 0.95 * i, WOOD:Lerp(DARK, i / 8), M.Wood) end
	at(-8.3, 0, BACK + 0.15, 78, function() -- the door, standing open against the wall
		for i = 0, 4 do P(m, V(0.76, 6.3, 0.18), -0.4 - 0.79 * i, 3.25, 0, WOOD:Lerp(DARK, rnd(0.1, 0.45)), M.Wood) end
		for _, y in { 1.2, 5.2 } do P(m, V(3.8, 0.28, 0.28), -1.95, y, 0, IRON, M.Metal) end
		blob(m, V(0.3, 0.3, 0.6), -3.6, 3.1, 0, GOLD, M.Metal)
	end)
end)
section("Alcove", function(m) -- 4.4 wide, 8 high; the stitched Dad stands at (0, 0, -10.8)
	local c = rgb(70, 22, 32)
	for s = -1, 1, 2 do
		P(m, V(0.5, 8.5, 3.6), s * 2.45, 4.1, BACK - 2.6, c, M.Fabric)
		P(m, V(0.4, 8.2, 1), s * 2.4, 4.1, BACK - 0.32, BEAM, M.Wood)
	end
	P(m, V(5.4, 8.5, 0.5), 0, 4.1, BACK - 4.6, c, M.Fabric)
	P(m, V(4.4, 0.5, 3.6), 0, -0.27, BACK - 2.6, rgb(96, 50, 42), M.Concrete)
	P(m, V(5.6, 0.5, 4.3), 0, 8.5, BACK - 2.9, CLAY:Lerp(DARK, 0.3), M.ClayRoofTiles)
	P(m, V(5.2, 0.4, 1.1), 0, 8.32, BACK - 0.3, BEAM, M.Wood)
	for i = 1, 22 do -- threads down the back wall, behind him
		local x = -1.9 + 3.8 * (i - 0.5) / 22
		bar(m, V(x, 8.2, BACK - 4.2 + rnd(0, 0.25)), V(x + rnd(-0.15, 0.15), rnd(0.2, 2.5), BACK - 4.1), 0.06, red())
	end
end)
section("Window", function(m) -- right: no glass left, one casement hanging open
	for s = -1, 1, 2 do P(m, V(0.35, 5.5, 1.05), 6.6 + s * 2.12, 4.6, BACK - 0.33, BEAM, M.Wood) end
	P(m, V(5.3, 0.4, 1.1), 6.6, 7.4, BACK - 0.3, BEAM, M.Wood)
	P(m, V(5.4, 0.35, 1.7), 6.6, 1.85, BACK - 0.1, WOOD, M.Wood)
	at(8.5, 2.1, BACK + 0.1, -62, function()
		for _, x in { -0.1, -1.9 } do P(m, V(0.22, 5, 0.2), x, 2.5, 0, WOOD, M.Wood) end
		for _, y in { 0.11, 1.7, 3.3, 4.89 } do P(m, V(1.58, 0.2, 0.16), -1, y, 0, WOOD, M.Wood) end
	end)
end)
section("LowerRoof", function(m) -- tiles falling away from the open edge, and the house underneath
	local a = math.atan2(4, 8)
	local len = math.sqrt(80)
	P(m, V(25, 0.5, len), 0, -2.75, 12.3, CLAY:Lerp(DARK, 0.35), M.Concrete, math.deg(a))
	for i = 0, 24 do
		for k = 0, 2 do
			local u = -len / 2 + len / 3 * (k + 0.5)
			local p = C(-12 + i, -2.75, 12.3) * CFrame.Angles(a, 0, 0) * C(0, 0.3, u)
			local t = P(m, V(len / 3 + 0.25, 0.86, 0.86), 0, 0, 0, CLAY:Lerp(rgb(104, 46, 40), rnd(0, 0.7)), M.Concrete, 0, 0, 0, "Part", Enum.PartType.Cylinder)
			t.CFrame = O * p * CFrame.Angles(rad(2), 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
		end
	end
	P(m, V(23, 36, 25), 0, -18.9 - 0.9, 3.4, rgb(150, 112, 92), M.Plaster).Name = "HouseBody"
	m.HouseBody.Size, m.HouseBody.CFrame = V(23, 34, 24.4), O * C(0, -22.2, 3.4)
	P(m, V(22.9, 5, 17.4), 0, -3.2, -0.6, rgb(118, 86, 78), M.Plaster)
	for i = -1, 1 do for r = 0, 1 do
		local lit = i + r == 1
		P(m, V(3, 4.4, 0.3), i * 6.6, -12 - 8 * r, 15.65, BEAM, M.Wood)
		P(m, V(2.4, 3.8, 0.3), i * 6.6, -12 - 8 * r, 15.75, lit and rgb(224, 150, 76) or rgb(40, 44, 62), lit and M.Neon or M.SmoothPlastic)
		P(m, V(0.2, 3.8, 0.3), i * 6.6, -12 - 8 * r, 15.82, BEAM, M.Wood)
	end end
end)

---------------------------------------------------------------- town outside
section("Town", function(m)
	P(m, V(190, 1, 240), 0, -42, -50, rgb(54, 46, 60), M.Slate)
	local walls = { rgb(196, 148, 92), rgb(184, 110, 92), rgb(188, 172, 142), rgb(120, 140, 160), rgb(160, 128, 150) }
	local function house(x, z, w, top, d)
		d = d or 8
		local col = walls[rng:NextInteger(1, #walls)]
		P(m, V(w, 30, d), x, top - 15, z, col, M.Plaster)
		local tile, h = CLAY:Lerp(rgb(110, 50, 50), rnd(0, 0.6)), d * 0.36
		P(m, V(w + 1, h, d / 2 + 0.5), x, top + h / 2, z + d / 4 + 0.25, tile, M.ClayRoofTiles, 0, 180, 0, "WedgePart")
		P(m, V(w + 1, h, d / 2 + 0.5), x, top + h / 2, z - d / 4 - 0.25, tile, M.ClayRoofTiles, 0, 0, 0, "WedgePart")
		P(m, V(1.2, h + 1.6, 1.2), x + w * 0.28, top + h / 2 + 0.8, z + 0.3, col:Lerp(DARK, 0.3), M.Brick)
		for i = -1, 1, 2 do for r = 0, 1 do
			local lit = rng:NextNumber() < 0.42
			P(m, V(1.2, 1.9, 0.16), x + i * w / 4, top - 2 - 4 * r, z + d / 2 + 0.05, lit and rgb(255, 184, 96) or rgb(46, 52, 74), lit and M.Neon or M.SmoothPlastic)
		end end
	end
	for _, h in { { -17, -26, 9, 1 }, { -6, -30, 8, -1 }, { 4, -25, 9, -3 }, { 13, -29, 8, 1.5 }, { 22, -24, 9, -2 },
		{ -26, -42, 11, 4 }, { -12, -46, 9, 3.5 }, { 0, -44, 9, 1.5 }, { 10, -48, 10, 5 }, { 30, -44, 11, 4 }, { -4, -62, 11, 7 }, { 15, -66, 10, 8 }, { -20, -66, 12, 8 },
		{ -24, -4, 10, -5, 14 }, { 24, 0, 10, -7, 14 }, { -23, 20, 10, -10, 12 }, { 24, 22, 11, -11, 12 } } do house(unpack(h)) end
	local t = V(-12, 6, -70) -- the bell tower from the square
	P(m, V(5, 46, 5), t.X, t.Y - 7, t.Z, rgb(196, 176, 146), M.Plaster)
	P(m, V(6, 0.7, 6), t.X, t.Y + 16.2, t.Z, rgb(170, 150, 122), M.Plaster)
	for s = -1, 1, 2 do for k = -1, 1, 2 do P(m, V(0.9, 5, 0.9), t.X + s * 2, t.Y + 19, t.Z + k * 2, rgb(196, 176, 146), M.Plaster) end end
	blob(m, V(2, 2.4, 2), t.X, t.Y + 19, t.Z, GOLD, M.Metal)
	P(m, V(6, 0.7, 6), t.X, t.Y + 21.8, t.Z, rgb(170, 150, 122), M.Plaster)
	blob(m, V(5.4, 6, 5.4), t.X, t.Y + 22, t.Z, CLAY, M.Concrete)
	P(m, V(1.1, 2.2, 0.2), t.X, t.Y + 11, t.Z + 2.55, rgb(255, 184, 96), M.Neon)
end)
disk(root, 30, 1, 3, 66, -190, rgb(132, 118, 106), M.Neon).Name = "Moon"

---------------------------------------------------------------- thread
section("Web", function(m) -- spun across the broken gable
	local c, n = V(0.8, 12.7, BACK + 0.05), 17
	local ends = {}
	for i = 1, n do
		local a = 2 * math.pi * (i - 0.5 + rnd(-0.25, 0.25)) / n
		local d = V(math.cos(a), math.sin(a), 0)
		local t = d.Y < 0 and (9.2 - c.Y) / d.Y or 1e9
		for s = -1, 1, 2 do -- the two slopes
			local k = d.Y + s * d.X * 13 / 11
			if k > 0 then t = math.min(t, (RIDGE - 0.9 - c.Y - s * c.X * 13 / 11) / k) end
		end
		ends[i] = d * t
		bar(m, c, c + ends[i], 0.07, red())
		blob(m, V(0.26, 0.26, 0.26), c.X + ends[i].X, c.Y + ends[i].Y, c.Z + 0.1, i % 3 == 0 and GOLD or RED)
	end
	for r, f in { 0.14, 0.28, 0.43, 0.6, 0.79 } do
		for i = 1, n do
			if r < 3 or rng:NextNumber() > 0.14 then bar(m, c + ends[i] * f, c + ends[i % n + 1] * f, 0.055, red()) end
		end
	end
end)
section("Strands", function(m) -- pulled tight between the rafters, over everyone's heads
	for _ = 1, 24 do
		local a = on(-1, rnd(8.5, 15), RAFTERS[rng:NextInteger(2, 6)], -0.9)
		local b = on(1, rnd(8.5, 15), RAFTERS[rng:NextInteger(2, 6)], -0.9)
		bar(m, a, b, rnd(0.04, 0.07), red())
	end
	for _ = 1, 34 do -- down the sides, from the slope to the knee wall
		local s = rng:NextInteger(0, 1) * 2 - 1
		local a, b = on(s, rnd(4.5, 8.5), rnd(-8, 7), -0.9), V(s * 10.95, rnd(0.4, 4.4), rnd(-8, 7.4))
		bar(m, a, b, rnd(0.04, 0.07), red())
	end
end)
local function free(x, z) -- keep balloons' way up, the door and the view to the curtain open
	return not (x > -7.6 and x < -2.4 and z < 6 and z > -6.5) and not (x > 2.6 and x < 7 and z > -1 and z < 5.5) and not (x < -3 and z < -5.5)
end
section("CutStrings", function(m) -- what was left of every balloon
	local n = 0
	while n < 215 do
		local x, z = rnd(-9.8, 9.8), rnd(-8, 7.6)
		if free(x, z) and (math.abs(x) > 3.6 or rng:NextNumber() < 0.12) then -- mostly at the sides, so the web and the sky stay clear
			n += 1
			local top = roofY(x) - 1
			local low = math.abs(x) > (z > 3.5 and 8.8 or 5) and rnd(3, 7.5) or rnd(8.5, 11.5) -- high at the front, where cameras stand
			low = math.min(low, top - 0.8)
			local col = n % 7 == 0 and RED or CREAM:Lerp(rgb(170, 140, 120), rnd(0, 0.7))
			local k = V(x + rnd(-0.12, 0.12), low + 0.5, z + rnd(-0.12, 0.12))
			bar(m, V(x, top, z), k, 0.045, col)
			if n % 2 == 0 then bar(m, k, k + V(rnd(-0.16, 0.16), -0.5, rnd(-0.16, 0.16)), 0.045, col) end
		end
		if n % 80 == 0 then task.wait() end
	end
end)
section("FloorThreads", function(m)
	for i = 1, 11 do
		local y = 0.03 + 0.012 * i -- each at its own height, so crossings never flicker
		local p, dir = V(rnd(-8.5, 8.5), y, rnd(-7.5, 6.5)), rnd(0, 6.28)
		for _ = 1, 7 do
			dir += rnd(-0.9, 0.9)
			local q = V(math.clamp(p.X + math.cos(dir) * 0.75, -10, 10), y, math.clamp(p.Z + math.sin(dir) * 0.75, -8.3, 7.6))
			bar(m, p, q, 0.05, i % 3 == 0 and CREAM or red())
			p = q
		end
	end
end)
for s = -1, 1, 2 do -- slide each half outwards by up to 2, or move its threads one by one
	local m = section(s < 0 and "CurtainLeft" or "CurtainRight", function(m)
		for layer = 0, 2 do for i = 0, 15 do
			local x = s * (0.03 + 0.133 * (i + layer / 3) + 0.05)
			bar(m, V(x, 8.35, BACK + 0.62 + 0.15 * layer), V(x, rnd(0.08, 0.5), BACK + 0.62 + 0.15 * layer), 0.125, red():Lerp(rgb(40, 2, 12), 0.4))
		end end
	end)
	m.WorldPivot = O * C(s * 2.2, 8.35, BACK + 0.77)
end
section("CurtainRail", function(m)
	P(m, V(8.9, 0.22, 0.22), 0, 8.5, BACK + 0.77, GOLD, M.Metal, 0, 0, 0, "Part", Enum.PartType.Cylinder)
	for s = -1, 1, 2 do
		blob(m, V(0.5, 0.5, 0.5), s * 4.5, 8.5, BACK + 0.77, RED)
		P(m, V(0.18, 0.18, 0.8), s * 4.3, 8.5, BACK + 0.35, GOLD, M.Metal)
	end
end)

---------------------------------------------------------------- furniture (each its own model; pivots on the floor)
local function furniture(name, x, z, ry, fn)
	local m
	at(x, 0, z, ry, function() m = section(name, fn) end)
	m.WorldPivot = O * C(x, 0, z) * CFrame.Angles(0, rad(ry), 0)
end
furniture("Chair", -4.6, -3, 28, function(m) -- faces its own +z; seat top 2
	P(m, V(2.5, 0.25, 2.2), 0, 1.875, 0, WOOD, M.Wood)
	for s = -1, 1, 2 do
		P(m, V(0.28, 1.75, 0.28), s * 1.05, 0.875, 0.9, BEAM, M.Wood)
		P(m, V(0.28, 6.6, 0.28), s * 1.05, 3.3, -1.1, BEAM, M.Wood, -3)
		P(m, V(0.16, 0.2, 1.7), s * 1.05, 0.8, -0.05, BEAM, M.Wood)
		blob(m, V(0.42, 0.5, 0.42), s * 1.05, 6.75, -1.28, GOLD, M.Metal)
	end
	P(m, V(2.1, 0.8, 0.16), 0, 6, -1.24, WOOD, M.Wood, -3)
	P(m, V(2.1, 0.3, 0.16), 0, 3, -1.08, WOOD, M.Wood, -3)
	for i = -3, 3 do bar(m, V(i * 0.27, 5.7, -1.22), V(-i * 0.27, 3.1, -1.08 + 0.01 * i), 0.06, red()) end -- thread for a back
	for i = 1, 4 do P(m, V(0.34, 0.07, 0.34), 1.05, 3.6 + 0.1 * i, -1.13, red(), M.Fabric, -3) end
end)
furniture("Stool", 4.6, 2.2, -35, function(m) -- seat top 1.5
	can(m, 1.7, 0.26, 0, 1.24, 0, WOOD, M.Wood)
	for i = 0, 2 do
		local a = rad(120 * i + 30)
		bar(m, V(math.cos(a) * 0.45, 1.25, math.sin(a) * 0.45), V(math.cos(a) * 0.75, 0.02, math.sin(a) * 0.75), 0.22, BEAM, M.Wood)
	end
end)
furniture("NeedleTable", 7.6, 0.4, 0, function(m) -- top 2.6
	can(m, 2.5, 0.2, 0, 2.4, 0, WOOD, M.Wood)
	can(m, 0.34, 2.2, 0, 0.2, 0, BEAM, M.Wood)
	can(m, 1.5, 0.2, 0, 0, 0, BEAM, M.Wood)
	P(m, V(1.7, 0.1, 0.8), -0.1, 2.65, 0.55, rgb(92, 10, 28), M.Fabric) -- the needle's cushion
	blob(m, V(0.9, 0.62, 0.9), 0.45, 2.85, -0.5, RED, M.Fabric)
	for _, p in { V(0.2, 0.5, 0), V(-0.25, 0.5, 0.15), V(0.05, 0.55, -0.25) } do
		bar(m, V(0.45, 2.95, -0.5), V(0.45, 2.95, -0.5) + p * 1.3, 0.03, rgb(220, 224, 236), M.Metal)
		blob(m, V(0.13, 0.13, 0.13), 0.45 + p.X * 1.3, 2.95 + p.Y * 1.3, -0.5 + p.Z * 1.3, p.X > 0.1 and GOLD or CREAM)
	end
	candle(m, -0.55, 2.6, -0.45, 0.9)
end)
local needle = section("Needle", function(m) -- 1.5 long, tip towards its own -z; on the cushion
	local c, steel = C(7.5, 2.78, 0.95) * CFrame.Angles(0, rad(62), 0), rgb(226, 232, 244)
	local function at2(x, y, z) return c * V(x, y, z) end
	local shaft = bar(m, at2(0, 0, 0.45), at2(0, 0, -0.45), 0.075, steel, M.Metal)
	shaft.Name = "Shaft"
	bar(m, at2(0, 0, -0.45), at2(0, 0, -0.75), 0.04, steel, M.Metal)
	for s = -1, 1, 2 do bar(m, at2(s * 0.055, 0, 0.45), at2(s * 0.055, 0, 0.72), 0.035, steel, M.Metal) end
	bar(m, at2(-0.07, 0, 0.73), at2(0.07, 0, 0.73), 0.04, steel, M.Metal)
	local p = at2(0, 0, 0.6)
	for _, q in { at2(-0.3, 0.06, 0.75), at2(-0.6, -0.02, 0.6), at2(-0.85, 0, 0.8) } do
		bar(m, p, q, 0.035, RED)
		p = q
	end
	m.PrimaryPart = shaft
end)
section("Spools", function(m)
	P(m, V(4.2, 0.16, 1.3), 6.6, 1, BACK + 0.66, WOOD, M.Wood) -- shelf under the window
	for s = -1, 1, 2 do P(m, V(0.16, 0.92, 1.2), 6.6 + s * 1.9, 0.46, BACK + 0.66, BEAM, M.Wood) end
	for i = 0, 5 do spool(m, 0.52, 0.66, 4.95 + 0.62 * i, 1.08, BACK + 0.7, i == 3 and CREAM or red()) end
	for i = 0, 2 do spool(m, 0.5, rnd(0.6, 0.8), 5.1 + 0.66 * i, 2.03, BACK + 0.35, red()) end
	for r = 0, 1 do -- shelves on the left knee wall
		P(m, V(1.1, 0.16, 7), -10.4, 1.7 + 1.5 * r, 2.4, WOOD, M.Wood)
		for i = 0, 5 do spool(m, 0.7, rnd(0.8, 1), -10.3, 1.78 + 1.5 * r, -0.5 + 1.12 * i, (i + r) % 4 == 0 and CREAM or red()) end
	end
	spool(m, 2.2, 2.6, -8.3, 0, 0.6, RED)
	spool(m, 1.6, 1.9, -7.2, 0, 2.7, rgb(150, 10, 28))
	spool(m, 1.9, 2.2, 9.2, 0, 4.4, rgb(178, 12, 32))
	spool(m, 1.1, 1.3, 7.7, 0, 5.2, CREAM)
end)
section("Candles", function(m)
	for _, c in { { -2.9, 0, -7.4, 1.3 }, { -3.5, 0, -6.9, 0.7 }, { 3.1, 0, -7.4, 1 }, { 3.8, 0, -7, 1.6 }, { -6.9, 1.9, 2.7, 0.8 }, { -7.5, 0, -3.7, 1.1 }, { -7.9, 0, -3.1, 0.6 },
		{ 7.9, 2.03, BACK + 0.4, 0.7 }, { 9.2, 2.2, 4.4, 0.9 }, { 6.4, 0, 3.6, 0.6 } } do candle(m, unpack(c)) end
end)
local WARM = rgb(255, 172, 104)
light("Key", 1, 8, 5.5, WARM, 18, 0.3, true)
light("CurtainCandlesL", -3.1, 2, -7.2, WARM, 11, 0.45)
light("CurtainCandlesR", 3.5, 2.2, -7.2, WARM, 11, 0.45)
light("TableCandle", 7.1, 4.1, 0.4, WARM, 11, 0.45)
light("ChairCandles", -7.3, 2, -3, WARM, 11, 0.45)
light("AlcoveGlow", 0, 7.2, -9.9, rgb(255, 60, 60), 9, 0.9)
light("StairGlow", -6, -1.5, -14, rgb(255, 130, 70), 9, 0.6)

---------------------------------------------------------------- the older ones, kept in the dark corners
section("DressForms", function(m)
	local function form(x, z, ry, col)
		at(x, 0, z, ry, function()
			can(m, 1.5, 0.16, 0, 0, 0, DARK, M.Wood)
			can(m, 0.18, 2.6, 0, 0.16, 0, DARK, M.Wood)
			blob(m, V(1.9, 1.7, 1.3), 0, 3.1, 0, col, M.Fabric)
			blob(m, V(1.35, 1.9, 0.95), 0, 3.9, 0, col, M.Fabric)
			blob(m, V(1.9, 1.9, 1.2), 0, 4.8, 0, col, M.Fabric)
			can(m, 0.55, 0.75, 0, 5.4, 0, col, M.Fabric)
			blob(m, V(0.65, 0.4, 0.65), 0, 6.2, 0, DARK, M.Wood)
			for i = 0, 6 do P(m, V(0.36, 0.06, 0.06), 0, 3 + i * 0.36, 0.64 - 0.14 * math.sin(i / 6 * math.pi), RED, M.Fabric, 0, 0, i % 2 == 0 and 24 or -24) end
		end)
	end
	form(9.1, -6.2, -35, rgb(88, 64, 66))
	form(-9.3, 5.2, 50, rgb(96, 72, 70))
end)
section("OldFigures", function(m) -- cloth people sewn long ago, held up by their threads
	local function figure(x, z, ry, tilt, col)
		at(x, 0, z, ry, function()
			local head = C(0, 4.55, 0.1) * CFrame.Angles(rad(14), 0, rad(tilt))
			for s = -1, 1, 2 do
				P(m, V(0.9, 2, 0.9), s * 0.5, 1, 0, col:Lerp(DARK, 0.45), M.Fabric)
				P(m, V(0.85, 2.1, 0.85), s * 1.5, 2.85, 0.1, col:Lerp(DARK, 0.2), M.Fabric, 0, 0, s * 5)
				bar(m, V(s * 1.5, 3.9, 0), V(s * 1.3, 6.1, 0), 0.05, RED)
			end
			P(m, V(2, 2, 1), 0, 3, 0, col, M.Fabric)
			local function h(size, px, py, pz, c, rz)
				local p = P(m, size, 0, 0, 0, c, M.Fabric)
				p.CFrame = O * head * C(px, py, pz) * CFrame.Angles(0, 0, rad(rz or 0))
			end
			h(V(1.2, 1.15, 1.15), 0, 0, 0, col:Lerp(CREAM, 0.25))
			for s = -1, 1, 2 do for r = -1, 1, 2 do h(V(0.3, 0.06, 0.05), s * 0.27, 0.15, 0.58 + 0.02 * r, rgb(30, 12, 16), r * 45) end end
			h(V(0.7, 0.05, 0.05), 0, -0.27, 0.585, rgb(120, 8, 24))
			for i = -2, 2 do h(V(0.05, 0.24, 0.05), i * 0.15, -0.27, 0.62, RED) end
		end)
	end
	figure(8.7, -2.6, -62, 16, rgb(92, 74, 76))
	figure(-9.7, -2.6, 74, -14, rgb(84, 66, 72))
end)

local n, bad = 0, 0
for _, d in root:GetDescendants() do
	if d:IsA("BasePart") then n += 1; if not d.Anchored then bad += 1 end elseif d:IsA("LuaSourceContainer") then bad += 1 end
end
assert(bad == 0, "loose parts or scripts in Roof")
return ("Roof: %d parts"):format(n)
