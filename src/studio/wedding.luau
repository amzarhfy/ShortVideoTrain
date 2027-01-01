-- Builds ServerStorage.Sets.Wedding: flowers, altar and benches that dress the town street (workspace.Town), in world coordinates.
-- Show it with Wedding.Parent = workspace, and put it back in ServerStorage.Sets afterwards. Town itself is never touched.
local M, rgb, rad = Enum.Material, Color3.fromRGB, math.rad
local rng = Random.new(8)
local SS = game:GetService("ServerStorage")
local sets = SS:FindFirstChild("Sets") or Instance.new("Folder")
sets.Name, sets.Parent = "Sets", SS
for _, home in { sets, workspace } do
	local old = home:FindFirstChild("Wedding")
	if old then old:Destroy() end
end
local wedding = Instance.new("Model")
wedding.Name = "Wedding"
wedding.Parent = sets
local O = CFrame.identity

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
local function section(name, fn)
	local m = Instance.new("Model")
	m.Name = name
	fn(m)
	m.Parent = wedding
	task.wait()
	return m
end
local function at(x, y, z, ry, fn)
	local home = O
	O = O * CFrame.new(x, y, z) * CFrame.Angles(0, rad(ry or 0), 0)
	fn()
	O = home
end

local WHITE, IVORY, BLUSH, GOLD, LEAF = rgb(252, 248, 240), rgb(244, 228, 200), rgb(246, 200, 196), rgb(214, 170, 84), rgb(92, 132, 74)
local function leaves(par, w, h, d, x, y, z, rz) -- the town's leafy bush mesh, stretched to fit round a centre point
	for _, src in SS.TownKit.Bush:GetDescendants() do
		if src:IsA("MeshPart") and src.Name ~= "Trunk" then
			local p = src:Clone()
			inert(p)
			p.Size = V(w, h, d)
			p.CFrame = O * CFrame.new(x, y, z) * CFrame.Angles(0, rng:NextInteger(0, 1) * math.pi, rad(rz or 0))
			p.Parent = par
		end
	end
end
local function rose(par, s, x, y, z, f, n) -- an open bloom of 2n petals; f = 1 or -1: the side it looks to
	local c, turn, tip = rng:NextNumber(), rng:NextNumber(0, 180), rng:NextNumber(-25, 25)
	local col = c < 0.6 and WHITE or c < 0.82 and IVORY or BLUSH
	n = n or 3
	for i = 1, n do blob(par, V(s * 1.15, s * (n == 3 and 0.5 or 0.66), s * 0.34), x, y, z + f * s * 0.04 * i, i == n and col or col:Lerp(rgb(206, 170, 150), 0.14 * (n - i)), nil, tip, turn + 180 / n * i) end
	blob(par, V(s * 0.3, s * 0.3, s * 0.3), x, y, z + f * s * 0.2, GOLD)
end
local function bow(par, s, x, y, z)
	for i = -1, 1, 2 do
		blob(par, V(s, s * 0.56, s * 0.3), x + i * s * 0.48, y + s * 0.1, z, WHITE, M.Fabric, 0, i * 20)
		P(par, V(s * 0.28, s * 2.2, 0.05), x + i * s * 0.28, y - s * 1.1, z, WHITE, M.Fabric, 0, 0, i * 11)
	end
	blob(par, V(s * 0.4, s * 0.4, s * 0.4), x, y, z, IVORY, M.Fabric)
end

local AZ, STEP = -16, 0.6 -- arch plane, height of the altar floor
section("Altar", function(m)
	P(m, V(12.4, 0.34, 7.4), 0, 0.13, -14.6, rgb(232, 216, 184), M.Limestone)
	P(m, V(10.8, 0.3, 6), 0, 0.45, -14.8, rgb(246, 236, 214), M.Marble)
	P(m, V(10.9, 0.08, 6.1), 0, 0.5, -14.8, GOLD, M.Metal)
	P(m, V(3.2, 0.06, 5.9), 0, STEP + 0.03, -14.75, WHITE, M.Fabric)
end)
section("Arch", function(m) -- flowers on both faces: reverse and orbiting shots see the back too
	local R, SP = 4.1, 6
	for s = -1, 1, 2 do
		for _, z in { -0.35, 0.35 } do P(m, V(0.26, SP - STEP, 0.26), s * R, (SP + STEP) / 2, AZ + z, WHITE, M.Wood) end
		for y = 1.4, SP, 1.2 do P(m, V(0.16, 0.16, 0.7), s * R, y, AZ, WHITE, M.Wood) end
	end
	for i = 1, 14 do
		local a = 180 * (i - 0.5) / 14
		for _, z in { -0.35, 0.35 } do P(m, V(0.26, math.pi * R / 14 * 1.06, 0.26), math.cos(rad(a)) * R, SP + math.sin(rad(a)) * R, AZ + z, WHITE, M.Wood, 0, 0, a) end
	end
	local function spot(u) -- u from 0 (left foot) to 1 (right foot), with the angle of the arch there
		local leg, arc = SP - STEP, math.pi * R
		local d = u * (2 * leg + arc)
		if d < leg then return -R, STEP + d, 0 elseif d > leg + arc then return R, STEP + 2 * leg + arc - d, 0 end
		local a = math.pi - (d - leg) / R
		return math.cos(a) * R, SP + math.sin(a) * R, math.deg(a) - 180
	end
	for i = 0, 20 do
		local x, y, a = spot(i / 20)
		leaves(m, 1.7 + rng:NextNumber(0, 0.5), 1.9, 1.7, x, y + 0.1, AZ, a)
	end
	task.wait()
	for i = 0, 65 do
		local x, y = spot(i / 65)
		local a, r = rng:NextNumber(0, 6.28), rng:NextNumber(0.1, 0.75)
		local f = i % 3 == 0 and -1 or 1
		rose(m, rng:NextNumber(0.55, 1.05), x + math.cos(a) * r, math.max(STEP + 0.3, y + math.sin(a) * r), AZ + f * rng:NextNumber(0.6, 0.95), f)
	end
	for s = -1, 1, 2 do -- long ribbons down the legs
		for k = 0, 1 do P(m, V(0.34, 5.6 - k, 0.05), s * (R - 0.95 - 0.28 * k), 5.6 + k * 0.5, AZ + 0.8 + 0.08 * k, k == 0 and WHITE or IVORY, M.Fabric, 0, s * 12, s * (3 + 3 * k)) end
		bow(m, 1.1, s * (R - 0.95), 8.3, AZ + 1)
	end
end)
section("Hedge", function(m) -- low flowers behind the couple, which also hide the parked cars down the street
	for i = -3, 3 do leaves(m, 2.1, 3.2, 1.6, i * 1.45, 1.5, -18.9) end
	for i = 0, 27 do
		local f = i % 3 == 0 and -1 or 1
		rose(m, rng:NextNumber(0.5, 0.9), -4.9 + i * 0.363, rng:NextNumber(0.9, 3), -18.9 + f * 0.8, f)
	end
end)
section("Urns", function(m)
	for s = -1, 1, 2 do for _, z in { -17.2, -11.2 } do
		local x = s * 6.9
		can(m, 1.5, 0.3, x, 0, z, WHITE, M.Marble)
		can(m, 0.7, 0.9, x, 0.3, z, WHITE, M.Marble)
		can(m, 1.5, 0.9, x, 1.1, z, WHITE, M.Marble)
		can(m, 1.75, 0.18, x, 1.95, z, GOLD, M.Metal)
		leaves(m, 2.5, 2, 2.5, x, 2.8, z)
		for k = 1, 11 do
			local a = k * 2.4
			rose(m, rng:NextNumber(0.6, 0.95), x + math.cos(a) * 0.9, 2.7 + rng:NextNumber(0, 1.2), z + math.sin(a) * 0.9, math.sin(a) < 0 and -1 or 1)
		end
	end end
end)
local function candles(m, x, y, z)
	for a = 0, 240, 120 do rope(m, 0.1, GOLD, { O * V(x, y + 0.5, z), O * V(x + math.cos(rad(a)) * 0.5, y + 0.05, z + math.sin(rad(a)) * 0.5) }, M.Metal) end
	can(m, 0.14, 3, x, y + 0.45, z, GOLD, M.Metal)
	P(m, V(1.3, 0.1, 0.1), x, y + 3.3, z, GOLD, M.Metal)
	for i = -1, 1 do
		local h = i == 0 and 1 or 0.75
		can(m, 0.42, 0.08, x + i * 0.6, y + 3.4, z, GOLD, M.Metal)
		can(m, 0.24, h, x + i * 0.6, y + 3.45, z, WHITE, M.SmoothPlastic)
		blob(m, V(0.15, 0.36, 0.15), x + i * 0.6, y + 3.6 + h, z, rgb(255, 146, 54), M.Neon)
	end
end
section("Candles", function(m)
	for s = -1, 1, 2 do
		candles(m, s * 4.6, STEP, -12.8)
		for _, z in { -7.6, 0.4 } do candles(m, s * 2.35, 0, z) end
	end
	for _, g in { { -3.6, 5.2, -12, 0.6, 13 }, { 3.6, 5.2, -12, 0.6, 13 }, { 0, 8, -5, 1, 17 }, { 0, 8, 4, 1, 17 } } do
		local glow = P(m, V(0.2, 0.2, 0.2), g[1], g[2], g[3], WHITE)
		glow.Transparency, glow.CastShadow, glow.Name = 1, false, "LightHolder"
		local l = Instance.new("PointLight")
		l.Color, l.Brightness, l.Range, l.Parent = rgb(255, 196, 120), g[4], g[5], glow
	end
end)
section("Aisle", function(m)
	P(m, V(3.2, 0.1, 21.2), 0, 0.06, -0.3, WHITE, M.Fabric)
	for s = -1, 1, 2 do P(m, V(0.16, 0.14, 21.2), s * 1.6, 0.07, -0.3, GOLD, M.Fabric) end
	for i = 1, 150 do -- petals: thickest along the edges of the runner
		local side = rng:NextInteger(0, 1) * 2 - 1
		local x, z = side * (1.45 + rng:NextNumber(-0.5, 0.5) + (i % 5 == 0 and rng:NextNumber(-1, 0.3) or 0)), rng:NextNumber(-10.6, 9.5)
		P(m, V(rng:NextNumber(0.16, 0.32), 0.03, rng:NextNumber(0.12, 0.22)), x, (math.abs(x) > 1.72 and 0.04 or 0.17) + 0.0006 * i, z, rng:NextNumber() < 0.45 and BLUSH or rng:NextNumber() < 0.3 and rgb(226, 120, 128) or WHITE, M.Fabric, rng:NextNumber(-10, 10), rng:NextNumber(0, 180), rng:NextNumber(-10, 10)).CastShadow = false
	end
end)
local ROWS = { -8.6, -4.6, -0.6, 3.4 } -- where the guests' feet go; each bench stands behind them
section("Benches", function(m)
	for _, z0 in ROWS do
		for s = -1, 1, 2 do
			local cx, z = s * 6.4, z0 + 1.55
			P(m, V(7.2, 0.22, 1.2), cx, 1.65, z, WHITE, M.Wood)
			for _, y in { 2.35, 2.95 } do P(m, V(7.2, 0.34, 0.14), cx, y, z + 0.62, WHITE, M.Wood) end
			P(m, V(7.4, 0.2, 0.3), cx, 3.3, z + 0.62, WHITE, M.Wood)
			for k = -1, 1 do
				P(m, V(0.24, 3.3, 0.24), cx + k * 3.45, 1.65, z + 0.6, WHITE, M.Wood)
				P(m, V(0.24, 1.6, 0.24), cx + k * 3.45, 0.8, z - 0.45, WHITE, M.Wood)
			end
			-- bow and posy on the aisle end, seen from behind the guests
			bow(m, 0.72, s * 3, 3.1, z + 0.86)
			for k = 0, 4 do rose(m, rng:NextNumber(0.4, 0.6), s * 3 + math.cos(k * 1.25) * 0.36, 3.5 + math.sin(k * 1.25) * 0.26, z + 0.66 + (k % 2) * 0.2, k % 2 * 2 - 1, 2) end
		end
		task.wait()
	end
end)
section("Garlands", function(m) -- from house to house, never over the altar
	for _, g in { { -3, 13.4, -6, 13, 2.8 }, { 11.5, 15.2, 13.5, 14.8, 2.6 }, { -29.4, 15.6, -31.6, 16.4, 3 } } do
		local a, b, n = V(-12.9, g[2], g[1]), V(12.9, g[4], g[3]), 22
		local function f(u) return a:Lerp(b, u) - V(0, g[5] * 4 * u * (1 - u), 0) end
		for i = 0, n - 1 do
			local p, q = f(i / n), f((i + 1) / n)
			local mid = (p + q) / 2
			rope(m, 0.1, LEAF, { p, q })
			local tilt = math.deg(math.atan2(q.Y - p.Y, q.X - p.X))
			if i % 2 == 0 then leaves(m, 1.5, 0.9, 0.9, mid.X, mid.Y, mid.Z, tilt) end
			rose(m, rng:NextNumber(0.5, 0.75), mid.X, mid.Y - 0.1, mid.Z + 0.35, 1, 2)
			if i % 3 == 1 then -- ribbons hanging between the flowers
				for s = -1, 1, 2 do P(m, V(0.26, 2.2 + 0.5 * s, 0.05), mid.X + s * 0.17, mid.Y - 1.2 - 0.25 * s, mid.Z + 0.05 * s, s == 1 and WHITE or IVORY, M.Fabric, 0, 0, s * 4) end
			end
		end
		task.wait()
	end
end)

---------------------------------------------------------------- self-check
local n = 0
for _, d in wedding:GetDescendants() do
	assert(not d:IsA("LuaSourceContainer"), "script left in the wedding")
	if d:IsA("BasePart") then
		n += 1
		assert(d.Anchored, "loose part " .. d:GetFullName())
		if d.Name ~= "LightHolder" and d.Position.Y < 5 and d.Position.Y > 1 then
			for _, z in ROWS do -- a guest is 4 wide and 1 deep
				assert(math.abs(d.Position.Z - z) - d.Size.Z / 2 > 0.5 or math.abs(d.Position.X) < 2.6, "in the guests' way: " .. d:GetFullName())
			end
		end
	end
end
assert(n <= 1500, "too many parts: " .. n)
return "Wedding parts: " .. n
