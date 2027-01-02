local ONLY = nil -- "set" or "fx" rebuilds only that half
local SS, RS = game:GetService("ServerStorage"), game:GetService("ReplicatedStorage")
local GAP, HALF = 4, 4.8 -- studs between the two half benches, and the length of each half
local report = {}

local function buildSet()
	local V3, CF, ang, rgb = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
	local M = Enum.Material
	local O = V3(3700, 0, 0) -- everything below is measured from here
	local r = Random.new(101)
	local count = 0
	local sets = SS:FindFirstChild("Sets") or Instance.new("Folder")
	sets.Name, sets.Parent = "Sets", SS
	if sets:FindFirstChild("101_Skies") then sets["101_Skies"]:Destroy() end
	local set = Instance.new("Model")
	set.Name = "101_Skies"
	local function group(name, parent)
		local m = Instance.new("Model")
		m.Name, m.Parent = name, parent or set
		return m
	end
	local function place(p, parent, size, cf, color, material)
		p.Size, p.CFrame, p.Color, p.Material, p.Anchored = size, typeof(cf) == "Vector3" and CF(O + cf) or cf + O, color, material or M.SmoothPlastic, true
		p.CanCollide, p.CanTouch, p.CanQuery, p.TopSurface, p.BottomSurface = false, false, false, Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Parent = parent
		count += 1
		if count % 250 == 0 then task.wait() end
		return p
	end
	local function box(...) return place(Instance.new("Part"), ...) end
	local function wedge(...) return place(Instance.new("WedgePart"), ...) end
	local function round(shape, ...)
		local p = Instance.new("Part")
		p.Shape = shape
		return place(p, ...)
	end
	local function ball(parent, d, pos, color, material) return round(Enum.PartType.Ball, parent, V3(d, d, d), pos, color, material) end
	local function egg(parent, size, cf, color, material) -- a squashed ball
		local p = box(parent, size, cf, color, material)
		local m = Instance.new("SpecialMesh")
		m.MeshType, m.Parent = Enum.MeshType.Sphere, p
		return p
	end
	local function disc(parent, d, thick, cf, color, material) -- a disc whose flat side is the front (Z)
		return round(Enum.PartType.Cylinder, parent, V3(thick, d, d), (typeof(cf) == "Vector3" and CF(cf) or cf) * ang(0, math.pi / 2, 0), color, material)
	end
	local function rod(parent, a, b, d, color, material) -- a round bar from a to b
		return round(Enum.PartType.Cylinder, parent, V3((b - a).Magnitude, d, d), CFrame.lookAt(a:Lerp(b, 0.5), b) * ang(0, math.pi / 2, 0), color, material)
	end
	local function shade(c, k) return c:Lerp(k > 0 and rgb(255, 255, 255) or rgb(0, 0, 0), math.abs(k)) end
	local function light(parent, pos, color, range, power)
		local p = box(parent, V3(0.1, 0.1, 0.1), pos, color)
		p.Transparency, p.CastShadow = 1, false
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = color, range, power, false, p
	end

	local WARM, NAVY = rgb(255, 176, 84), rgb(13, 17, 52)
	local WOOD, IRON = rgb(150, 98, 62), rgb(40, 44, 66)
	local TILE, SAND = rgb(40, 50, 92), rgb(138, 110, 116)
	local WALLS = { rgb(44, 50, 96), rgb(54, 46, 94), rgb(36, 50, 90), rgb(64, 50, 94), rgb(46, 60, 102) }
	local ROOFS = { rgb(30, 28, 66), rgb(48, 30, 70), rgb(26, 36, 74) }

	-- A house: walls from y0 up to y1, a pointed roof, lit windows on the side that faces the camera (side 1 = +Z, -1 = -Z)
	local function house(parent, x, z, w, d, y0, y1, side)
		local wall, roof = WALLS[r:NextInteger(1, #WALLS)], ROOFS[r:NextInteger(1, #ROOFS)]
		box(parent, V3(w, y1 - y0, d), V3(x, (y0 + y1) / 2, z), wall)
		local tall = w * r:NextNumber(0.45, 0.8)
		for s = -1, 1, 2 do -- the gable faces the camera
			wedge(parent, V3(d + 0.5, tall, w / 2 + 0.3), CF(x + s * (w / 4 + 0.15), y1 + tall / 2, z) * ang(0, s * math.pi / 2, 0) * ang(0, math.pi, 0), roof)
		end
		if r:NextNumber() < 0.6 then box(parent, V3(0.8, tall + 0.9, 0.8), V3(x + w * 0.28, y1 + tall / 2 + 0.5, z), shade(roof, -0.15)) end
		local cols = math.max(1, math.floor(w / 1.7))
		for row = 0, math.floor((y1 - math.max(y0, -2)) / 2.3) - 1 do
			for c = 1, cols do
				if r:NextNumber() < 0.62 then
					local glow = ({ rgb(226, 112, 34), rgb(214, 92, 30), rgb(236, 138, 58), rgb(196, 76, 44) })[r:NextInteger(1, 4)]
					local p = box(parent, V3(0.66, 1, 0.12), V3(x + (c - (cols + 1) / 2) * w / cols, y1 - 1.1 - row * 2.3, z + side * (d / 2 + 0.03)), glow, M.Neon)
					p.CastShadow = false
				end
			end
		end
		return y1 + tall
	end
	local function palm(parent, base, top, k)
		local last = base
		for i = 1, 7 do
			local u = i / 7
			local p = base:Lerp(top, u) + V3((1 - (2 * u - 1) ^ 2) * -0.5 * k, 0, 0)
			rod(parent, last, p, (0.62 - 0.24 * u) * k, rgb(92, 70, 84))
			last = p
		end
		for i = 1, 9 do
			local a, droop = i * 2 * math.pi / 9 + 0.3, r:NextNumber(0.5, 0.95)
			local from = top
			for j = 1, 4 do -- a leaf is four boards that bend down more and more
				local pitch = 0.45 - j * droop * 0.42
				local to = from + V3(math.cos(a) * math.cos(pitch), math.sin(pitch), math.sin(a) * math.cos(pitch)) * 1.05 * k
				box(parent, V3((({ 0.5, 0.8, 0.66, 0.34 })[j]) * k, 0.07, 1.15 * k), CFrame.lookAt(from:Lerp(to, 0.5), to), j % 2 == 0 and rgb(50, 96, 92) or rgb(44, 86, 88))
				from = to
			end
		end
		for i = 1, 3 do ball(parent, 0.42 * k, top + V3(math.cos(i * 2.1) * 0.35, -0.35, math.sin(i * 2.1) * 0.35) * k, rgb(112, 76, 62)) end
	end
	-- half a bench: dir -1 = the left half, 1 = the right half; its open end is at x = dir * GAP / 2
	local function bench(parent, dir)
		local b = group("Bench", parent)
		local inner = dir * GAP / 2
		local mid = inner + dir * HALF / 2
		for i = 0, 2 do box(b, V3(HALF, 0.2, 0.5), V3(mid, 1.4, -0.55 + i * 0.55), shade(WOOD, (i % 2) * 0.06)) end
		box(b, V3(HALF, 0.18, 0.12), V3(mid, 1.21, 0.72), shade(WOOD, -0.2))
		for _, x in { inner + dir * 0.9, inner + dir * (HALF - 0.55) } do
			box(b, V3(0.26, 1.3, 0.3), V3(x, 0.65, 0.5), IRON)
			box(b, V3(0.26, 1.3, 0.3), V3(x, 0.65, -0.5), IRON)
			box(b, V3(0.24, 0.16, 1.5), V3(x, 1.22, 0), IRON)
		end
		return b
	end
	-- a station clock; its hands turn round the middle of `Face`
	local function clock(parent, name, pos, rim, arm)
		local c = group(name, parent)
		disc(c, 2.4, 0.5, pos, rim)
	disc(c, 2.1, 0.1, pos - V3(0, 0, 0.24), rgb(214, 180, 132)) -- its back always shows twelve, for the shots from the front
	for _, h in { { 0.15, 0.62 }, { 0.07, 0.9 } } do box(c, V3(h[1], h[2], 0.03), pos + V3(0, h[2] / 2, -0.3), IRON) end
		local face = box(c, V3(0.2, 0.2, 0.02), pos + V3(0, 0, 0.36), rim)
		face.Name = "Face"
		local dial = disc(c, 2.1, 0.1, pos + V3(0, 0, 0.24), rgb(214, 180, 132))
		dial.Name, dial.CastShadow = "Dial", false
		for i = 1, 12 do
			local a = i * math.pi / 6
			box(c, V3(i % 3 == 0 and 0.12 or 0.06, i % 3 == 0 and 0.26 or 0.16, 0.05), CF(pos + V3(0, 0, 0.3)) * ang(0, 0, a) * CF(0, 0.86, 0), IRON)
		end
		for _, h in { { "HourHand", 0.56, 0.15, 0.345 }, { "MinuteHand", 0.86, 0.09, 0.39 } } do
			local p = box(c, V3(h[3], h[2] + 0.12, 0.04), pos + V3(0, h[2] / 2 - 0.06, h[4]), IRON)
			p.Name, p.PivotOffset = h[1], CF(0, 0.06 - h[2] / 2, 0)
		end
		disc(c, 0.22, 0.05, pos + V3(0, 0, 0.42), IRON)
		rod(c, pos + V3(0, 1.1, 0), arm, 0.16, IRON)
		light(c, pos + V3(0, 0, 1.2), rgb(255, 196, 120), 6, 0.6)
		return c
	end

	---------------------------------------------------------------- Left: Nell's roof, always wet
	local left = group("Left")
	local L = -GAP / 2
	box(left, V3(17, 13, 37), V3(L - 8.9, -6.85, 11.5), rgb(74, 62, 96)) -- the house under the roof
	for i = 0, 17 do
		for j = 0, 7 do
			local w = j == 0 and r:NextNumber(1.6, 2.7) or 2
			local x1 = L - j * 2 + (j == 0 and w - 2 or 0)
			local p = box(left, V3(w + (j == 0 and 0 or 0) - 0.06, 0.34, 1.94), CF(x1 - w / 2, -0.17 + r:NextNumber(-0.02, 0.02), -6 + i * 2) * ang(0, 0, r:NextNumber(-0.006, 0.006)), shade(TILE, r:NextNumber(-0.16, 0.14)))
			p.Reflectance = r:NextNumber(0.1, 0.24)
		end
	end
	for _, p in { { -4.2, 3.4, 3, 1.5 }, { -7.3, 1.5, 2.2, 1.3 }, { -3.4, -3.8, 2.4, 1.1 }, { -7, 6.5, 3.4, 1.9 }, { -5, 11, 4, 2 } } do -- puddles
		egg(left, V3(p[3], 0.06, p[4]), V3(p[1] - 1, 0.02, p[2]), rgb(40, 54, 110)).Reflectance = 0.35
	end
	box(left, V3(15, 0.5, 0.5), V3(L - 8.6, 0.06, -7.2), shade(TILE, -0.3)) -- gutter along the front
	bench(left, -1)
	-- chimney with the clock, string lights
	local brick = rgb(112, 74, 98)
	box(left, V3(2, 5.2, 2), V3(-10.2, 2.6, -4.4), brick)
	for i = 0, 7 do box(left, V3(2.06, 0.05, 2.06), V3(-10.2, 0.6 + i * 0.58, -4.4), shade(brick, -0.3)) end
	box(left, V3(2.5, 0.4, 2.5), V3(-10.2, 5.3, -4.4), shade(brick, -0.2))
	for i = -1, 1, 2 do round(Enum.PartType.Cylinder, left, V3(1.1, 0.7, 0.7), CF(-10.2 + i * 0.5, 6, -4.4) * ang(0, 0, math.pi / 2), rgb(150, 86, 84)) end
	clock(left, "ClockLeft", V3(-6.4, 8.2, 1.4), IRON, V3(-6.4, 9.9, 1.4))
	local function bulbs(parent, a, b, sag, n)
		local last = a
		for i = 1, n do
			local u = i / n
			local p = a:Lerp(b, u) - V3(0, sag * 4 * u * (1 - u), 0)
			rod(parent, last, p, 0.05, IRON).CastShadow = false
			if i < n then ball(parent, 0.26, p - V3(0, 0.16, 0), i % 3 == 0 and rgb(255, 120, 110) or i % 3 == 1 and WARM or rgb(150, 190, 255), M.Neon).CastShadow = false end
			last = p
		end
	end
	rod(left, V3(-9.4, 0, 9), V3(-9.4, 8.4, 9), 0.2, IRON)
	rod(left, V3(-8.6, 0, 1.4), V3(-8.6, 10.4, 1.4), 0.3, IRON)
	rod(left, V3(-8.9, 9.9, 1.4), V3(-5.8, 9.9, 1.4), 0.2, IRON)
	bulbs(left, V3(-8.6, 9.6, 1.4), V3(-9.4, 8.3, 9), 1, 10)
	light(left, V3(-8, 5.4, 3), WARM, 13, 0.7)
	for i, c in { rgb(222, 128, 88), rgb(178, 106, 128), rgb(214, 150, 92) } do -- flower pots beside the chimney
		round(Enum.PartType.Cylinder, left, V3(0.7, 0.7, 0.7), CF(-7.5 - (i % 2) * 0.15, 0.35, -2.9 + i * 0.95) * ang(0, 0, math.pi / 2), c)
		for j = 1, 4 do egg(left, V3(0.55, 0.5, 0.55), V3(-7.5 - (i % 2) * 0.15 + math.cos(j * 1.6) * 0.24, 0.85 + (j % 2) * 0.2, -2.9 + i * 0.95 + math.sin(j * 1.6) * 0.24), rgb(62, 118, 104)) end
		ball(left, 0.26, V3(-7.4, 1.3, -2.8 + i * 0.95), ({ rgb(255, 170, 190), rgb(255, 214, 120), rgb(200, 170, 255) })[i])
	end
	-- seen from the front: the little stair house with its door
	box(left, V3(5, 6.4, 4), V3(-9, 3.2, 20), rgb(86, 78, 128))
	wedge(left, V3(5.6, 1.5, 4.8), CF(-9, 7.1, 20) * ang(0, math.pi, 0), ROOFS[2])
	box(left, V3(2.3, 4.4, 0.14), V3(-8.4, 2.2, 17.95), rgb(196, 96, 92))
	box(left, V3(1, 1.1, 0.16), V3(-8.4, 3.3, 17.9), rgb(232, 128, 44), M.Neon)
	ball(left, 0.36, V3(-8.4, 5, 17.7), rgb(240, 150, 64), M.Neon)
	light(left, V3(-8.2, 4.6, 16.6), WARM, 12, 1)

	---------------------------------------------------------------- Right: Tavi's beach
	local right = group("Right")
	local R = GAP / 2
	box(right, V3(18, 13, 37), V3(R + 9, -6.56, 11.5), SAND, M.Sand)
	wedge(right, V3(18, 3.6, 9), CF(R + 9, -1.86, -11.5), SAND, M.Sand) -- down to the water
	for i = 1, 16 do -- low dunes and footprints keep the sand from looking flat
		local d = r:NextNumber(2, 5)
		egg(right, V3(d, r:NextNumber(0.16, 0.4), d * 0.5), CF(R + r:NextNumber(d / 2, 15), -0.08, r:NextNumber(-5, 26)) * ang(0, r:NextNumber(-0.5, 0.5), 0), shade(SAND, r:NextNumber(-0.06, 0.08)), M.Sand)
	end
	for i = 0, 9 do egg(right, V3(0.5, 0.05, 0.8), CF(5.2 + (i % 2) * 0.7 + i * 0.12, -0.05, 2.4 + i * 1.1), shade(SAND, -0.3), M.Sand) end
	for i = 0, 1 do -- foam where the sea ends
		for j = 0, 8 do egg(right, V3(2.6, 0.12, 0.5 - i * 0.16), CF(R + 1 + j * 2, -2.74 + i * 0.5, -13.5 + i * 1.2 + math.sin(j * 1.3) * 0.5) * ang(0, math.cos(j * 1.3) * 0.25, 0), rgb(214, 232, 255)) end
	end
	bench(right, 1)
	palm(right, V3(10.4, -0.3, -5), V3(9.2, 12.4, -7), 1.25)
	local post = rgb(128, 92, 80)
	rod(right, V3(8.6, -0.3, 1.4), V3(8.6, 10.4, 1.4), 0.4, post)
	rod(right, V3(8.9, 9.9, 1.4), V3(5.8, 9.9, 1.4), 0.24, post)
	clock(right, "ClockRight", V3(6.4, 8.2, 1.4), rgb(150, 62, 60), V3(6.4, 9.9, 1.4))
	-- lantern on the sand
	box(right, V3(0.7, 0.1, 0.7), V3(7.4, 0.05, 1.2), IRON)
	box(right, V3(0.44, 0.6, 0.44), V3(7.4, 0.4, 1.2), rgb(236, 130, 44), M.Neon)
	box(right, V3(0.7, 0.12, 0.7), V3(7.4, 0.76, 1.2), IRON)
	light(right, V3(7.1, 1.4, 2), WARM, 11, 0.9)
	for i, s in { { 3.4, -4.4, rgb(255, 190, 170) }, { 7.8, -5.6, rgb(250, 232, 214) }, { 6.4, 4.5, rgb(255, 150, 120) }, { 3.2, 6, rgb(240, 214, 230) } } do -- shells
		egg(right, V3(0.5, 0.2, 0.4), CF(s[1], 0, s[2]) * ang(0.1, i, 0), s[3])
	end
	-- seen from the front: a beach hut with a lamp, and palms
	local hut = rgb(96, 130, 150)
	box(right, V3(5.4, 4.6, 4), V3(9.6, 2.3, 21), hut)
	for i = 0, 8 do box(right, V3(0.3, 4.6, 0.08), V3(7.2 + i * 0.6, 2.3, 18.97), i % 2 == 0 and rgb(226, 214, 214) or rgb(226, 130, 118)) end
	for s = -1, 1, 2 do wedge(right, V3(5, 1.7, 3.1), CF(9.6 + s * 1.55, 5.4, 20.6) * ang(0, s * math.pi / 2, 0) * ang(0, math.pi, 0), rgb(120, 70, 84)) end
	box(right, V3(1.5, 1.4, 0.16), V3(9.3, 2.9, 18.9), rgb(232, 128, 44), M.Neon)
	ball(right, 0.36, V3(6.7, 4.3, 18.3), rgb(240, 150, 64), M.Neon)
	light(right, V3(6.6, 4, 17), WARM, 12, 1)
	palm(right, V3(13.5, -0.3, 15), V3(12, 11, 14), 1.3)

	---------------------------------------------------------------- Far: what both of them look at, and what lies behind them
	local far = group("Far")
	local sea = box(far, V3(900, 1, 620), V3(0, -3.5, -317), NAVY)
	sea.Name, sea.Reflectance, sea.CastShadow = "Sea", 0.04, false
	box(far, V3(900, 1, 800), V3(0, -14, -110), rgb(8, 8, 26)) -- the dark under everything
	-- the town of Greywick runs out into the sea on the left
	for i = 1, 34 do
		local u = (i - 1) / 33
		local z = -13 - 92 * u ^ 1.25
		local edge = -7.5 - (28 - z - 41) * 0.055
		for row = 0, 1 do
			local w = r:NextNumber(3.2, 5.4)
			house(far, edge - w / 2 - row * 5.6 - r:NextNumber(0, 2), z - row * 1.5, w, r:NextNumber(3, 4), -3.4, -2.2 + row * 2 + u * 6.5 + r:NextNumber(0, 2.6), 1)
		end
	end
	local tower = V3(-22, 0, -84) -- church tower
	box(far, V3(4, 19, 4), tower + V3(0, 6, 0), WALLS[2])
	for s = 0, 7 do box(far, V3(4.8 - s * 0.58, 1.05, 4.8 - s * 0.58), tower + V3(0, 16 + s, 0), ROOFS[1]) end -- spire
	disc(far, 2.4, 0.3, tower + V3(0, 12.4, 2.1), rgb(226, 150, 74), M.Neon)
	-- headland with a lighthouse on the right
	for i, h in { { 44, -112, 46, 8 }, { 62, -118, 56, 14 }, { 34, -106, 22, 5 } } do egg(far, V3(h[3], h[4] * 2, 26), V3(h[1], -4, h[2]), shade(rgb(40, 44, 96), i * 0.03)) end
	for i = 0, 3 do round(Enum.PartType.Cylinder, far, V3(3, 3.1 - i * 0.35, 3.1 - i * 0.35), CF(32, 1.6 + i * 3, -104) * ang(0, 0, math.pi / 2), i % 2 == 0 and rgb(210, 206, 232) or rgb(196, 84, 92)) end
	ball(far, 2, V3(32, 13.6, -104), rgb(240, 160, 70), M.Neon)
	egg(far, V3(3, 1.8, 3), V3(32, 15, -104), IRON)
	for i = 1, 9 do box(far, V3(0.8, 0.8, 0.2), V3(38 + i * 3.1, 1 + r:NextNumber(0, 4), -98.5 + i * 0.4), rgb(226, 112, 34), M.Neon) end
	for _, b in { { 9, -46, 0.3 }, { -5, -78, -0.5 }, { 19, -88, 0.9 } } do -- little boats with a lamp
		local cf = CF(b[1], -2.7, b[2]) * ang(0, b[3], 0)
		egg(far, V3(4.4, 1.5, 1.5), cf, rgb(96, 60, 84))
		rod(far, cf * V3(0, 0, 0), cf * V3(0, 3.4, 0), 0.14, IRON)
		wedge(far, V3(0.1, 2.5, 1.7), cf * CF(0.9, 1.9, 0) * ang(0, -math.pi / 2, 0), rgb(176, 170, 214))
		ball(far, 0.6, cf * V3(-0.9, 1.3, 0), rgb(236, 130, 50), M.Neon)
	end
	-- behind them: more of the town on the left, a hill with cottages and palms on the right
	for i = 1, 22 do
		local u = (i - 1) % 11
		local row = (i - 1) // 11
		house(far, -3.4 - u * 3.9 - row * 1.5, 36 + row * 9 + r:NextNumber(0, 2), r:NextNumber(3.4, 4.6), 4, -12, 4 + row * 4.5 + u * 0.5 + r:NextNumber(0, 3), -1)
	end
	for i, h in { { 22, 62, 44, 9 }, { 44, 66, 50, 15 }, { 12, 52, 22, 5.5 } } do egg(far, V3(h[3], h[4] * 2, 26), V3(h[1], -1, h[2]), shade(rgb(52, 50, 104), i * 0.03)) end
	for i = 1, 7 do house(far, 5 + i * 4.6, 42 + (i % 2) * 2.5, 3.2, 3, -3, 2.4 + i * 0.75 + (i % 3), -1) end

	-- the sky: soft clouds of stars, drawn as pictures that face the camera
	local sky = group("Sky", far)
	local hub = box(sky, V3(0.1, 0.1, 0.1), CF(-O), NAVY)
	hub.Name, hub.Transparency = "Hub", 1
	local function cloud(x, y, z, size, color, strength, turn)
		local a0, a1, b = Instance.new("Attachment"), Instance.new("Attachment"), Instance.new("Beam")
		local half = V3(math.cos(turn or 0), math.sin(turn or 0), 0) * size / 2
		a0.Position, a1.Position, a0.Parent, a1.Parent = O + V3(x, y, z) - half, O + V3(x, y, z) + half, hub, hub
		b.Attachment0, b.Attachment1, b.FaceCamera, b.Width0, b.Width1, b.Segments = a0, a1, true, size * 0.6, size * 0.6, 1
		b.Texture, b.TextureMode, b.TextureLength, b.TextureSpeed = "rbxasset://textures/particles/explosion01_implosion_main.dds", Enum.TextureMode.Stretch, 1, 0
		b.LightInfluence, b.LightEmission, b.Color, b.Transparency = 0, 1, ColorSequence.new(color), NumberSequence.new(1 - strength)
		b.Parent = sky
	end
	for _, back in { -1, 1 } do -- one sky in front of them (-Z), one behind
		local z = back * 300
		for i = 0, 8 do -- the milky way climbs from the lower left to the upper right
			local u = i / 8
			cloud(-95 + 190 * u + r:NextNumber(-8, 8), 45 + 130 * u + r:NextNumber(-8, 8), z, r:NextNumber(85, 120), i % 2 == 0 and rgb(96, 84, 220) or rgb(150, 80, 200), 0.2, 0.6)
			cloud(-95 + 190 * u, 48 + 130 * u, z + back, 46, rgb(190, 170, 255), 0.14, 0.6)
		end
		cloud(0, 4, z, 560, rgb(70, 90, 230), 0.25)
		cloud(-60, 8, z, 220, rgb(190, 90, 190), 0.22)
		cloud(70, 6, z, 200, rgb(70, 150, 230), 0.2)
	end
	set.Parent = sets
	return count
end

local SOURCE = [==[
local V3, CF, ang, rgb = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, pi, clamp, noise, exp, floor = math.sin, math.cos, math.pi, math.clamp, math.noise, math.exp, math.floor
local Neon, Smooth = Enum.Material.Neon, Enum.Material.SmoothPlastic
local UP, WHITE, WATER = V3(0, 1, 0), rgb(255, 255, 255), rgb(196, 222, 244)
-- pictures that ship with Roblox itself, so nothing is uploaded
local GLINT = "rbxasset://textures/particles/sparkles_main.dds"
local SOFT = "rbxasset://textures/particles/explosion01_implosion_main.dds"
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local FX = {}

-- Helpers ---------------------------------------------------------------------------------------------------
local function smooth(u)
	u = clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end
local function pop(u) -- 0 to 1 with a small overshoot
	if u <= 0 then return 0 elseif u >= 1 then return 1 end
	return 1 - exp(-6 * u) * cos(u * 7.5) * (1 - u)
end
local function rnd(a, b, c) -- the same numbers always give the same "random" number from 0 to 1
	local x = sin(a * 12.9898 + (b or 0) * 78.233 + (c or 0) * 37.719) * 43758.5453
	return x - floor(x)
end
local function value(v, t) -- an option that may be a function of t
	if type(v) == "function" then return v(t) end
	return v
end
local function part(folder, size, color, material, mesh)
	local p = Instance.new("Part")
	p.Size, p.Color, p.Material, p.Anchored = size, color, material or Smooth, true
	p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
	if mesh then
		local s = Instance.new("SpecialMesh")
		s.MeshType, s.Name, s.Parent = mesh, "Mesh", p
	end
	p.Parent = folder
	return p
end
local function hubOf(folder) -- holds every attachment; it sits at the origin, so their positions are world positions
	local hub = folder:FindFirstChild("Hub")
	if not hub then
		hub = part(folder, V3(0.05, 0.05, 0.05), WHITE)
		hub.Name, hub.Transparency, hub.CFrame = "Hub", 1, CF()
	end
	return hub
end
local function beam(folder, hub, glow, image)
	local b = Instance.new("Beam")
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	a0.Parent, a1.Parent = hub, hub
	b.Attachment0, b.Attachment1, b.FaceCamera, b.TextureSpeed = a0, a1, true, 0
	b.LightInfluence, b.LightEmission, b.Enabled = 0, glow, false
	if image then b.Texture, b.TextureMode, b.TextureLength, b.Segments = image, Enum.TextureMode.Stretch, 1, 1 end
	b.Parent = folder
	return b, a0, a1
end
local function aim(pos, x) -- an attachment whose X axis points along x
	x = x.Magnitude > 1e-5 and x.Unit or UP
	return CFrame.fromMatrix(pos, x, x:Cross(math.abs(x.Y) > 0.95 and V3(1, 0, 0) or UP).Unit)
end
-- One curved streak of light: set(from, its direction, to, its direction, width at from, width at to). set() hides it.
local function streak(folder, glow, segments)
	local b, a0, a1 = beam(folder, hubOf(folder), glow)
	b.Segments = segments or 6
	return function(p, pd, q, qd, w0, w1)
		b.Enabled = p ~= nil
		if not p then return end
		a0.CFrame, a1.CFrame = aim(p, pd), aim(q, qd)
		local c = (q - p).Magnitude / 3
		b.CurveSize0, b.CurveSize1, b.Width0, b.Width1 = c, c, w0, w1
	end, b
end
-- A soft round picture that always faces the camera: set(position, size, strength 0 to 1, color). glow 1 adds light, 0 covers.
local function sprite(folder, image, glow)
	local b, a0, a1 = beam(folder, hubOf(folder), glow, image)
	return function(pos, size, strength, color)
		b.Enabled = strength > 0.004 and size > 0.001
		if not b.Enabled then return end
		a0.Position, a1.Position = pos - UP * size / 2, pos + UP * size / 2
		b.Width0, b.Width1, b.Transparency = size, size, NumberSequence.new(1 - math.min(1, strength))
		if color then b.Color = ColorSequence.new(color) end
	end, b
end
local function lamp(folder, color, range)
	local p = part(folder, V3(0.05, 0.05, 0.05), WHITE)
	p.Transparency = 1
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = color, range, 0, false, p
	return function(pos, power)
		p.Position, l.Brightness, l.Enabled = pos, power, power > 0.001
	end, l
end
local function around(i, n, r) -- n directions spread evenly over a ball, a little untidy
	local y = 1 - 2 * (i - 0.5) / n
	local a, q = i * 2.39996 + r:NextNumber(-0.25, 0.25), math.sqrt(1 - y * y)
	return V3(cos(a) * q, y, sin(a) * q)
end

function FX.firework(folder, o)
	local at, when, size, color, r = o.at, o.when or 0, o.size or 14, o.color or rgb(255, 176, 64), Random.new(o.seed or 1)
	local willow = o.style == "willow"
	local n, rise, life = o.stars or 80, o.rise or 1.1, o.life or (willow and 4.2 or 2.8)
	local from, second = o.from or at - V3(size * 0.25, size * 2.6, 0), o.color2 or color
	local pale = color:Lerp(WHITE, 0.45)
	local k, drop, long = willow and 1.5 or 2.4, size * (willow and 0.085 or 0.05), willow and 1.3 or 0.75
	local fine = size / 14
	local stars, glitter, mirrors = {}, {}, {}
	for i = 1, n do
		local inner = i % 4 == 0 -- a smaller flower inside the big one
		local s = { dir = around(i, n, r), reach = size * (inner and 0.5 or 1) * r:NextNumber(0.86, 1.06), late = r:NextNumber(0.8, 1), seed = r:NextNumber(0, 99), c = inner and second or color }
		s.set, s.beam = streak(folder, 1, 6)
		s.beam.Brightness = o.bright or 1.3
		stars[i] = s
	end
	for i = 1, o.glitter or floor(n * 0.6) do
		glitter[i] = { star = stars[r:NextInteger(1, n)], age = r:NextNumber(0.25, life * 0.62), seed = r:NextNumber(0, 99), set = sprite(folder, GLINT, 1) }
	end
	local halo, heart, head = sprite(folder, SOFT, 1), sprite(folder, SOFT, 1), sprite(folder, GLINT, 1)
	local tail, tailBeam = streak(folder, 1, 8)
	tailBeam.Color, tailBeam.Transparency, tailBeam.Brightness = ColorSequence.new(rgb(255, 170, 80)), NumberSequence.new(1, 0.1), 1.5
	local light = o.light and lamp(folder, color:Lerp(WHITE, 0.15), o.range or 50)
	for _, m in o.mirror or {} do
		for i = 1, m.count or 14 do
			local b, a0, a1 = beam(folder, hubOf(folder), 1)
			b.FaceCamera, b.Segments, b.Brightness = false, 1, 1.4
			table.insert(mirrors, { b = b, a0 = a0, a1 = a1, u = (i - 0.5) / (m.count or 14), m = m, seed = r:NextNumber(0, 99) })
		end
	end
	local function spot(s, age) -- where a star is `age` seconds after the burst
		return at + s.dir * (s.reach * (1 - exp(-k * age))) - UP * (drop * age * age)
	end
	local function speed(s, age) return s.dir * (s.reach * k * exp(-k * age)) - UP * (2 * drop * age) end
	local function climb(u) -- the rocket slows down as it nears the top
		u = clamp(u, 0, 1)
		return from:Lerp(at, 1 - (1 - u) ^ 2) + V3(sin(u * 9) * 0.02 * size * (1 - u), 0, 0)
	end
	return function(t)
		local age = t - when
		-- going up
		local u = age / rise + 1
		local up = u > 0 and u < 1
		head(climb(u), fine * (1.5 + 0.5 * sin(t * 50)), up and 0.9 or 0, rgb(255, 214, 150))
		if up then
			local p, q = climb(u - 0.3), climb(u)
			tail(p, climb(u - 0.28) - p, q, q - climb(u - 0.02), 0.05 * fine, 0.3 * fine)
		else
			tail()
		end
		-- open
		local on = age > 0 and age < life
		local level = on and smooth(age / 0.06) * (0.62 * exp(-age * 1.3) + 0.38 * (1 - age / life)) * (1 + 0.08 * sin(t * 31)) or 0
		halo(at - UP * drop * age * age * 0.5, size * 3.4, level * 0.7, color)
		heart(at, size * (0.5 + age * 2), on and 0.9 * (1 - age / 0.45) or 0, pale)
		for _, s in stars do
			local left = on and 1 - smooth((age / life / s.late - 0.45) / 0.55) or 0
			if left > 0.01 then
				local back = math.max(0, age - long * (0.35 + 0.65 * smooth(age)))
				local p, q = spot(s, back), spot(s, age)
				local flick = age > life * 0.45 and 0.55 + 0.45 * sin(t * 38 + s.seed) or 1
				s.set(p, speed(s, back), q, speed(s, age), 0.05 * fine, (willow and 0.3 or 0.4) * fine * (0.5 + 0.5 * left))
				s.beam.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.6, 1 - 0.55 * left), NumberSequenceKeypoint.new(1, 1 - left * flick) })
				s.beam.Color = ColorSequence.new(s.c, s.c:Lerp(WHITE, 0.5 * exp(-age * 2.5) + 0.06))
			else
				s.set()
			end
		end
		for _, g in glitter do
			local a = age - g.age
			local v = on and a > 0 and a < 1.3 and (1 - a / 1.3) * math.max(0, sin(a * 24 + g.seed)) or 0
			g.set(on and a > 0 and spot(g.star, g.age) - UP * (a * size * 0.06) or at, fine * (1 + rnd(g.seed)), v, pale)
		end
		if light then light(o.light, level * (o.power or 1)) end
		-- its light lies broken on the water
		for _, d in mirrors do
			local m = d.m
			local z = m.z0 + (m.z1 - m.z0) * d.u ^ (m.bend or 1.7) -- closer together near the camera
			local eye = o.eye or V3(at.X, 8, 30)
			local x = eye.X + (at.X - eye.X) * (z - eye.Z) / (at.Z - eye.Z)
			local far = math.abs(z - eye.Z)
			local wave = noise(t * 1.1, d.seed, d.u * 5)
			local w = far * 0.11 * (m.wide or 1) * (0.45 + 0.9 * math.abs(noise(t * 1.7, d.seed + 7)) + 0.3 * sin(d.u * pi))
			x += wave * far * 0.05
			local x0, x1 = math.max(x - w, m.x0 or -1e9), math.min(x + w, m.x1 or 1e9)
			local v = level * (m.power or 0.75) * clamp(0.65 + 0.9 * noise(t * 2.3, d.seed + 3), 0.1, 1)
			d.b.Enabled = x1 - x0 > 0.05 and v > 0.01
			if d.b.Enabled then
				d.a0.CFrame, d.a1.CFrame = CFrame.fromMatrix(V3(x0, m.y, z), V3(1, 0, 0), V3(0, 0, -1)), CFrame.fromMatrix(V3(x1, m.y, z), V3(1, 0, 0), V3(0, 0, -1))
				local wide = far * far * 0.0009 * (m.thick or 1) -- a flat line far away needs more depth to be seen
				d.b.Width0, d.b.Width1 = wide, wide
				d.b.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 1 - v), NumberSequenceKeypoint.new(1, 1) })
				d.b.Color = ColorSequence.new(color)
			end
		end
	end
end

function FX.stars(folder, o)
	local r, all = Random.new(o.seed or 1), {}
	local a, b = o.from, o.to
	for i = 1, o.count or 90 do
		local big = i % 9 == 0
		all[i] = { set = sprite(folder, big and GLINT or SOFT, 1), p = V3(r:NextNumber(a.X, b.X), a.Y + (b.Y - a.Y) * r:NextNumber() ^ 0.8, r:NextNumber(a.Z, b.Z)),
			size = (o.size or 1) * (big and r:NextNumber(2, 3.6) or r:NextNumber(0.5, 1.1)), rate = r:NextNumber(0.8, 2.6), seed = r:NextNumber(0, 99),
			c = r:NextInteger(1, 4) == 1 and rgb(255, 224, 190) or rgb(205, 222, 255) }
	end
	return function(t)
		for _, s in all do
			local v = 0.72 + 0.28 * sin(t * s.rate + s.seed) + 0.25 * noise(t * 2.4, s.seed)
			s.set(s.p, s.size * (0.8 + 0.2 * v), clamp(v, 0.08, 1) * (o.power or 1), s.c)
		end
	end
end

function FX.sea(folder, o)
	local r, all = Random.new(o.seed or 1), {}
	local eyeZ = o.eyeZ or 30
	for i = 1, o.count or 110 do
		local b, a0, a1 = beam(folder, hubOf(folder), 1)
		b.Segments, b.Brightness, b.Color = 1, 1, ColorSequence.new(o.color or rgb(120, 150, 255))
		b.FaceCamera = false
		local u = (i - 0.5) / (o.count or 110)
		local z = o.z0 + (o.z1 - o.z0) * u ^ 2
		all[i] = { b = b, a0 = a0, a1 = a1, z = z, x = r:NextNumber(o.x0, o.x1), far = math.abs(z - eyeZ), seed = r:NextNumber(0, 99), rate = r:NextNumber(0.5, 1.4), long = r:NextNumber(0.5, 1.5) }
	end
	return function(t)
		for _, d in all do
			local v = (o.power or 0.5) * math.max(0, sin(t * d.rate + d.seed)) ^ 1.5
			d.b.Enabled = v > 0.01
			if d.b.Enabled then
				local w, x = d.far * 0.035 * d.long, d.x + noise(t * 0.25, d.seed) * d.far * 0.06
				d.a0.CFrame, d.a1.CFrame = CFrame.fromMatrix(V3(x - w, o.y, d.z), V3(1, 0, 0), V3(0, 0, -1)), CFrame.fromMatrix(V3(x + w, o.y, d.z), V3(1, 0, 0), V3(0, 0, -1))
				local wide = d.far * d.far * 0.0005
				d.b.Width0, d.b.Width1 = wide, wide
				d.b.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 1 - v), NumberSequenceKeypoint.new(1, 1) })
			end
		end
	end
end

return FX
]==]

if ONLY ~= "fx" then table.insert(report, `101_Skies {buildSet()} parts`) end
if ONLY ~= "set" then
	if RS:FindFirstChild("FX101") then RS.FX101:Destroy() end
	local m = Instance.new("ModuleScript")
	m.Name, m.Source, m.Parent = "FX101", SOURCE, RS
	table.insert(report, "FX101 installed")
end
return table.concat(report, "; ")
