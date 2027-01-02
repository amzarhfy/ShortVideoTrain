-- Builds the set ServerStorage.Sets["101_Skies"] and installs ModuleScript ReplicatedStorage.FX101 (effects), then checks the effects.
local ONLY = nil -- "set" or "fx" rebuilds only that half
--
-- ============ THE SET, 101_Skies. All x are measured from 3700; floor y = 0; look "starry" ============
-- Two half benches 4 studs apart over a dark gap: Nell's wet roof on the left (-X), Tavi's beach on the right (+X). Both face -Z and the sea.
--   Left   Model: roof, `Bench`, chimney, string lights, flower pots, `ClockLeft`; seen from the front also the stair house.
--   Right  Model: sand, `Bench`, palms, lantern, `ClockRight`; seen from the front also a beach hut.
--   Far    Model: sea, town, lighthouse, boats, hills, sky. Never moves.
-- ONE BENCH: each half slides 2 studs to the middle, and then the two benches are one:
--   set.Left:PivotTo(set.Left:GetPivot() + Vector3.new(2, 0, 0))   set.Right:PivotTo(set.Right:GetPivot() - Vector3.new(2, 0, 0))
-- CLOCKS: built at twelve. Keep each hand's pivot first (after any slide), then turn it clockwise by `a` radians (minus = before twelve):
--   local home = hand:GetPivot()   hand:PivotTo(home * CFrame.Angles(0, 0, -a))      `HourHand` and `MinuteHand`, both clocks face +Z.
--   Their backs always show twelve, for shots from the front.
-- WHERE THEY SIT (top of the seat y 1.5; both turned 180, so they face -Z; HumanoidRootPart at y 3.0, z 0.25; feet hang 0.7 above the floor):
--              apart                joined (slid by 2)
--   Nell       x -5.1               x -3.1
--   potato     x -2.55 (on y 1.5)   x -0.55
--   Tavi       x +4.3               x +2.3
--   From behind Nell is on the left of the picture; from the front (camera at -Z) she is on the right.
--
-- ============ THE EFFECTS, FX101 ============
-- require(FX101).KIND(folder, options) builds the effect inside `folder` and returns step(t): a pure function of t seconds, so any t in any
-- order gives the same picture. Destroy `folder` and nothing is left; take it out of the workspace and it is hidden. Use one folder for each.
-- Positions are world Vector3s. Every default is in brackets. "f(t)" = a fixed value or a function of t. Cameras may stand anywhere, but
-- the soft pictures (glow, steam, puff, glints) stand upright, so don't film them from straight above.
-- GLASS: nothing see-through (no effect, and no SurfaceGui such as a drawn face) shows behind a part of Material Glass. Use `solid` rain there.
--
-- firework { at, color (gold), color2 = the small inner flower (color), when = the second it OPENS (0); it rises for `rise` (1.1) before that,
--     size = radius (14), style = "willow" for long falling gold (round), life (2.8, willow 4.2), stars (80), seed, from = where it starts,
--     light = where its light stands: put it about 9 studs from the people, not up in the sky. power (1; 0.55 on faces in "starry"), range (50),
--     mirror = { { y, z0, z1, x0, x1, count, power, wide, thick, bend } }: its light lying broken on water or wet ground from z0 (near) to z1,
--     eye = the camera (needed for the mirror),
--     again = seconds (at least rise + life): start again and again; `at` and the colours may then be functions of the round number }
-- finale { } made for this set: nine fireworks that fill the sky for ever, at any t. Options: eye = the camera, seam = x where the roof ends
--     (3700 joined, 3698 apart), front = true puts them behind the two people (camera at -Z), power = of the light on them (1) }
-- stars { from, to = two corners of a box, count (90), size (1), power (1) } twinkling, on top of the look's own stars.
-- sea { y, z0, z1, x0, x1, count (110), power (0.5), color, eyeZ = z of the camera (30) } glints that come and go on the water.
-- rain { at = middle of the box, size = Vector3, count (260), speed (34), wind (Vector3, sideways drift for each stud it falls), strength (0.55),
--     long (1.5), color, solid = true behind glass (then count is 120) }. Keep the box a little away from the camera.
-- ripples { spots = { { centre, radius, squash in z (1) }, ... }, count (16), size (0.7) } rings on puddles; the centre is the water's surface.
-- splash { at = puddle at the wheel, to = feet of the person, when, width (5), high (5), reach (0.5 s until it hits), count (130) } over in 1.5 s.
-- steam { at f(t), on f(t) 0 to 1 (1), height (2), width (0.5), strength (0.5), count (9) }
-- puff { at, when, size (1.5), life (0.9), color } dust
-- notes, hearts { at f(t), when, every (0.4, 0.7), total = how many in all (no end), size (0.55, 0.4), height (2.2), width (1), life (1.8) }
-- pages { at = CFrame of the calendar's page whose LookVector points out of the wall, when, count (10), every (0.22), first = number on the
--     first page (1), size = Vector2 (1.5, 1.8), wind = Vector3 speed, color } each page lies there until it flies.
-- sparks { at f(t) = tip of the sparkler, on f(t) (1), size (1), power (1) }
-- coins { a, b = from, to, when, count (5), every (0.35), fall (0.5 s), hop (0.6), size (1) } a coin vanishes at b with a glint.
-- confetti { at, floor = y (at - 5), when, count (90), spread (Vector3 5, 1, 3), up (13; 0 = it only falls, from a box as big as spread),
--     length = seconds until all are out (0.15) } it lies on the floor in the end.
-- glow { at f(t) = the phone's screen, face f(t) = the face (moves the light a little towards it), on f(t) 0 to 1 (1), range (6),
--     power (1 in "cosy"; about 0.35 in "starry", which is a much brighter look),
--     color (pale blue-white), size = a soft shine round the phone (0 = none) }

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
		box(parent, V3(0.7, 0.9, 0.12), V3(x, y1 + tall * 0.3, z + side * (d / 2 + 0.3)), rgb(226, 112, 34), M.Neon)
		for row = 0, math.floor((y1 - y0) / 2.3) - 1 do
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
			local p = box(left, V3(w - 0.06, 0.34, 1.94), CF(x1 - w / 2, -0.17 + r:NextNumber(-0.02, 0.02), -6 + i * 2) * ang(0, 0, r:NextNumber(-0.006, 0.006)), shade(TILE, r:NextNumber(-0.16, 0.14)))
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
	for i = 1, 17 do
		local u = (i - 1) / 16
		local z = -13 - 92 * u ^ 1.25
		local edge = -7.5 - (28 - z - 41) * 0.055
		for row = 0, 1 do
			local w = r:NextNumber(3.2, 5.4)
			house(far, edge - w / 2 - row * 5.6 - r:NextNumber(0, 2), z - row * 1.5, w, r:NextNumber(3, 4), -3.4, -1.6 + row * 2.6 + u * 7.5 + r:NextNumber(0, 2.4), 1)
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
local function streak(folder, glow, segments, image)
	local b, a0, a1 = beam(folder, hubOf(folder), glow, image)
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
	return function(pos, power, c)
		p.Position, l.Brightness, l.Enabled, l.Color = pos, power, power > 0.001, c or color
	end, l
end
local function around(i, n, r) -- n directions spread evenly over a ball, a little untidy
	local y = 1 - 2 * (i - 0.5) / n
	local a, q = i * 2.39996 + r:NextNumber(-0.25, 0.25), math.sqrt(1 - y * y)
	return V3(cos(a) * q, y, sin(a) * q)
end

function FX.firework(folder, o)
	local when, size, r = o.when or 0, o.size or 14, Random.new(o.seed or 1)
	local at, color, pale, from -- set at the start of every step, as `again` can change them
	local willow = o.style == "willow"
	local n, rise, life = o.stars or 80, o.rise or 1.1, o.life or (willow and 4.2 or 2.8)
	assert(not o.again or rise + life <= o.again + 1e-6, "again must be at least rise + life")
	local k, drop, long = willow and 1.5 or 2.4, size * (willow and 0.085 or 0.05), willow and 1.3 or 0.75
	local fine = size / 14
	local stars, glitter, mirrors = {}, {}, {}
	for i = 1, n do
		local inner = i % 4 == 0 -- a smaller flower inside the big one
		local s = { dir = around(i, n, r), reach = size * (inner and 0.5 or 1) * r:NextNumber(0.86, 1.06), late = r:NextNumber(0.8, 1), seed = r:NextNumber(0, 99), inner = inner }
		s.set, s.beam = streak(folder, 1, 10)
		s.beam.Brightness = o.bright or 1.3
		stars[i] = s
	end
	for i = 1, o.glitter or floor(n * 0.6) do
		glitter[i] = { star = stars[r:NextInteger(1, n)], age = r:NextNumber(0.25, life * 0.62), seed = r:NextNumber(0, 99), set = sprite(folder, GLINT, 1) }
	end
	local halo, heart, head = sprite(folder, SOFT, 1), sprite(folder, SOFT, 1), sprite(folder, GLINT, 1)
	local tail, tailBeam = streak(folder, 1, 8)
	tailBeam.Color, tailBeam.Transparency, tailBeam.Brightness = ColorSequence.new(rgb(255, 170, 80)), NumberSequence.new(1, 0.1), 1.5
	local light = o.light and lamp(folder, WHITE, o.range or 50)
	for _, m in o.mirror or {} do
		for i = 1, m.count or 20 do
			local b, a0, a1 = beam(folder, hubOf(folder), 1)
			b.FaceCamera, b.Segments, b.Brightness = false, 6, 1.2
			table.insert(mirrors, { b = b, a0 = a0, a1 = a1, u = (i - r:NextNumber(0.1, 0.9)) / (m.count or 20), m = m, fat = r:NextNumber(0.5, 1.4), seed = r:NextNumber(0, 99) })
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
		local round = o.again and floor((t - when + rise) / o.again) or 0
		local age = t - when - round * (o.again or 0)
		at, color = value(o.at, round), value(o.color or rgb(255, 140, 40), round)
		from, pale = o.from or at - V3(size * 0.25, size * 2.6, 0), color:Lerp(WHITE, 0.45)
		local second = value(o.color2 or color, round)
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
				local c = s.inner and second or color
				s.beam.Color = ColorSequence.new(c, c:Lerp(WHITE, 0.5 * exp(-age * 3)))
			else
				s.set()
			end
		end
		for _, g in glitter do
			local a = age - g.age
			local v = on and a > 0 and a < 1.3 and (1 - a / 1.3) * math.max(0, sin(a * 24 + g.seed)) or 0
			g.set(on and a > 0 and spot(g.star, g.age) - UP * (a * size * 0.06) or at, fine * (1 + rnd(g.seed)), v, pale)
		end
		if light then light(o.light, level * (o.power or 1), color:Lerp(WHITE, 0.15)) end
		-- its light lies broken on the water
		for _, d in mirrors do
			local m = d.m
			local z = m.z0 + (m.z1 - m.z0) * d.u ^ (m.bend or 1.7) -- closer together near the camera
			local eye = o.eye or V3(at.X, 8, 30)
			local x = eye.X + (at.X - eye.X) * (z - eye.Z) / (at.Z - eye.Z)
			local far = math.abs(z - eye.Z)
			local wave = noise(t * 1.1, d.seed, d.u * 5)
			local w = far * 0.06 * (m.wide or 1) * (0.45 + 0.9 * math.abs(noise(t * 1.7, d.seed + 7)) + 0.3 * sin(d.u * pi))
			x += wave * far * 0.05
			x = clamp(x, (m.x0 or -1e9) + w, (m.x1 or 1e9) - w)
			local x0, x1 = x - w, x + w
			local v = math.min(1, level * (m.power or 1.5) * clamp(0.65 + 0.9 * noise(t * 2.3, d.seed + 3), 0.1, 1))
			d.b.Enabled = v > 0.01
			if d.b.Enabled then
				d.a0.CFrame, d.a1.CFrame = CFrame.fromMatrix(V3(x0, m.y, z), V3(1, 0, 0), V3(0, 0, -1)), CFrame.fromMatrix(V3(x1, m.y, z), V3(1, 0, 0), V3(0, 0, -1))
				local wide = far * far * 0.0006 * (m.thick or 1) * d.fat -- a flat line far away needs more depth to be seen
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
		b.Segments, b.Brightness, b.Color = 6, 1, ColorSequence.new(o.color or rgb(120, 150, 255))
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

function FX.finale(folder, o)
	o = o or {}
	local mid, seam, side = o.at or V3(3700, 0, 0), o.seam or 3700, o.front and 1 or -1
	local eye = o.eye or V3(3699.6, 7.6, 25)
	local sea, wet = { y = -2.9, z0 = -16, z1 = -150, count = 14, thick = 1.3 }, { y = 0.07, z0 = 14, z1 = -6, x0 = 3680, x1 = seam, count = 9, power = 0.9, bend = 1, thick = 1.5, wide = 1.3 }
	local GOLD, ROSE, BLUE, VIOLET, MINT, CORAL = rgb(255, 128, 24), rgb(255, 44, 110), rgb(56, 110, 255), rgb(150, 60, 255), rgb(30, 210, 170), rgb(255, 74, 44)
	local turn = { GOLD, ROSE, BLUE, GOLD, VIOLET, MINT, GOLD, CORAL }
	local slots = { -- x, y, how far away, size, style, seconds into the round
		{ -10, 36, 78, 20, nil, -0.5 }, { 14, 31, 88, 14, nil, 0.3 }, { -18, 61, 96, 16, nil, 2.2 }, { 12, 58, 96, 23, "willow", -1.3 },
		{ -19, 23, 92, 11, nil, 1.5 }, { 19, 45, 92, 15, nil, 2.9 }, { -5, 55, 100, 21, "willow", 0.9 }, { 4, 24, 90, 12, nil, 1.9 }, { 1, 43, 104, 15, nil, 3.1 } }
	local steps = {}
	for i, k in slots do
		steps[i] = FX.firework(folder, {
			at = function(n) return mid + V3(k[1] + 7 * (rnd(i, n) - 0.5), k[2] + 7 * (rnd(i, n, 2) - 0.5), side * k[3]) end,
			color = function(n) return k[5] and GOLD or turn[(i * 3 + n * 5) % 8 + 1] end,
			color2 = function(n) return turn[(i + n * 3) % 8 + 1] end,
			when = k[6], again = 4, size = k[4], style = k[5], life = k[5] and 2.9 or 2.7, stars = k[4] > 14 and 72 or 52, glitter = 14, seed = i, eye = eye, bright = o.bright,
			light = mid + V3(k[1] * 0.35, 12, i % 3 == 0 and 9 or side * 9), power = (o.power or 1) * k[4] / 26,
			mirror = not o.front and { sea, k[4] > 11 and wet or nil } or nil })
	end
	return function(t)
		for _, step in steps do step(t) end
	end
end

function FX.rain(folder, o)
	local r, size, mid = Random.new(o.seed or 1), o.size, o.at
	local count, wind, all = o.count or (o.solid and 120 or 260), o.wind or V3(-0.12, 0, 0.04), {}
	local H = size.Y
	local layers = {}
	for k = 1, 3 do -- three layers at their own speed; each one moves as a whole, so a step costs next to nothing
		local hub = part(folder, V3(0.05, 0.05, 0.05), WHITE)
		hub.Transparency = 1
		layers[k] = { hub = hub, speed = (o.speed or 34) * (0.85 + k * 0.12), list = {} }
	end
	local dir = (wind - UP)
	if o.solid then -- thin parts, because glass hides every beam behind it
		for i = 1, count do
			local d = part(folder, V3(1, r:NextNumber(0.7, 1.3) * (o.long or 1.5), 1) * V3(o.thin or 0.04, 1, o.thin or 0.04), o.color or rgb(178, 198, 226))
			all[i] = { d = d, p = V3((r:NextNumber() - 0.5) * size.X, 0, (r:NextNumber() - 0.5) * size.Z), y = r:NextNumber() * H, speed = (o.speed or 34) * r:NextNumber(0.9, 1.15) }
		end
		local turn = aim(V3(), dir) * ang(0, 0, pi / 2)
		return function(t)
			for _, k in all do k.d.CFrame = turn + mid + k.p + UP * H / 2 + dir * ((k.y + t * k.speed) % H) end
		end
	end
	for i = 1, count do
		local near = r:NextNumber()
		local y0 = r:NextNumber() * H
		local p = V3((r:NextNumber() - 0.5) * size.X, 0, (r:NextNumber() - 0.5) * size.Z)
		local long, thin = (o.long or 1.5) * (0.6 + 0.7 * near), (o.thin or 0.045) * (0.7 + 0.6 * near)
		local clear = 1 - (o.strength or 0.55) * (0.45 + 0.55 * near)
		for copy = 0, 1 do -- the second copy follows one box height behind
			local b, a0, a1 = beam(folder, layers[i % 3 + 1].hub, 0.3)
			local top = p + dir * (H - y0 - copy * H)
			a0.Position, a1.Position = top - dir.Unit * long, top
			b.Width0, b.Width1, b.Segments, b.Color = thin * 0.5, thin, 2, ColorSequence.new(o.color or rgb(214, 228, 250))
			b.Transparency = NumberSequence.new(1, clear)
			table.insert(layers[i % 3 + 1].list, { b = b, down = H - y0 - copy * H })
		end
	end
	return function(t)
		for _, l in layers do
			local fallen = (t * l.speed) % H
			l.hub.CFrame = CF(mid + UP * H / 2 + dir * fallen)
			for _, d in l.list do
				local y = d.down + fallen
				d.b.Enabled = y >= 0 and y <= H
			end
		end
	end
end

-- A flat ring lying on the ground: set(centre, radius, width, strength)
local function ring(folder, color)
	local hub, halves = hubOf(folder), {}
	for s = -1, 1, 2 do
		local b, a0, a1 = beam(folder, hub, 0.5)
		b.FaceCamera, b.Segments, b.Color = false, 14, ColorSequence.new(color)
		halves[s] = { b, a0, a1 }
	end
	return function(c, radius, width, strength)
		for s, h in halves do
			h[1].Enabled = strength > 0.01
			if h[1].Enabled then
				h[2].CFrame = CFrame.fromMatrix(c - V3(radius, 0, 0), V3(0, 0, s), V3(s, 0, 0))
				h[3].CFrame = CFrame.fromMatrix(c + V3(radius, 0, 0), V3(0, 0, -s), V3(-s, 0, 0))
				h[1].CurveSize0, h[1].CurveSize1, h[1].Width0, h[1].Width1 = radius * 4 / 3, radius * 4 / 3, width, width
				h[1].Transparency = NumberSequence.new(1 - strength)
			end
		end
	end
end

function FX.ripples(folder, o)
	local all = {}
	for i = 1, o.count or 16 do
		all[i] = { set = ring(folder, o.color or rgb(206, 224, 248)), drop = sprite(folder, GLINT, 0.6), period = 0.8 + 0.5 * rnd(i, 3), late = rnd(i, 4) }
	end
	return function(t)
		for i, k in all do
			local x = t / k.period + k.late
			local n, u = floor(x), x % 1
			local s = o.spots[floor(rnd(i, n, 1) * #o.spots) + 1]
			local a, far, big = rnd(i, n, 2) * 2 * pi, math.sqrt(rnd(i, n, 3)) * 0.75, 0.5 + 0.5 * rnd(i, n, 5)
			local c = s[1] + V3(cos(a) * far * s[2], 0.03, sin(a) * far * s[2] * (s[3] or 1))
			k.set(c, 0.06 + (o.size or 0.7) * big * (1 - (1 - u) ^ 2), 0.05 * (1 - u) + 0.015, 0.75 * (1 - u) ^ 1.3)
			k.drop(c + UP * (0.05 + 0.5 * u), 0.22 * big, u < 0.35 and 0.8 * (1 - u / 0.35) or 0, WHITE)
		end
	end
end

function FX.splash(folder, o)
	local r, when, high = Random.new(o.seed or 1), o.when or 0, o.high or 5
	local way = (o.to - o.at) * V3(1, 0, 1)
	local side = way.Unit:Cross(UP) * (o.width or 5)
	local hit, G = o.reach or 0.5, 26 -- seconds until the water reaches them
	local base = o.at.Y
	local function throw(j, top, spread) -- start and speed of one bit of water
		local p = o.at + side * (j - 0.5)
		local q = o.to + side * ((j - 0.5) * 0.45) + V3(0, top, 0) + way.Unit * spread
		return p, (q - p) / hit + UP * G * hit / 2
	end
	local sheets, drops, mist = {}, {}, {}
	for i = 1, 30 do
		local j = (i - 0.5) / 30
		local p, v = throw(j + r:NextNumber(-0.03, 0.03), high * (0.55 + 0.45 * sin(j * pi)) * r:NextNumber(0.75, 1.1), r:NextNumber(-0.4, 0.5))
		local set, b = streak(folder, 0.35, 8, i % 3 == 0 and SOFT or SMOKE)
		b.Color = ColorSequence.new(WATER, WHITE)
		sheets[i] = { set = set, b = b, p = p, v = v, late = r:NextNumber(0, 0.07), wide = (o.width or 5) / 12 * r:NextNumber(1.4, 2.6) }
	end
	for i = 1, o.count or 130 do
		local p, v = throw(r:NextNumber(), high * r:NextNumber(0.15, 1.35), r:NextNumber(-1.6, 1.2))
		local d = 0.05 + 0.17 * r:NextNumber() ^ 2.2
		local b = part(folder, V3(d, d, d), i % 3 == 0 and WHITE or WATER, nil, Enum.MeshType.Sphere)
		drops[i] = { b = b, p = p, v = v * r:NextNumber(0.85, 1.1), late = r:NextNumber(0, 0.16) }
	end
	for i = 1, 7 do mist[i] = { set = sprite(folder, SMOKE, 0.3), v = throw((i - 0.5) / 7, high * 0.6, 0), seed = i } end
	local function fly(p, v, a) -- slowed down once it has hit somebody
		local after = math.max(0, a - hit)
		local flat = math.min(a, hit) + 0.25 * (1 - exp(-4 * after))
		return V3(p.X + v.X * flat, p.Y + v.Y * a - G * a * a / 2, p.Z + v.Z * flat)
	end
	return function(t)
		local age = t - when
		for _, s in sheets do
			local a = age - s.late
			local v = a > 0 and 1 - smooth((a - hit * 0.75) / 0.4) or 0
			if v > 0.01 then
				local back = math.max(0, a - 0.34)
				local p, q = fly(s.p, s.v, back), fly(s.p, s.v, a)
				if q.Y < base then q = V3(q.X, base, q.Z) end
				s.set(p, fly(s.p, s.v, back + 0.02) - p, q, fly(s.p, s.v, a + 0.02) - fly(s.p, s.v, a), s.wide * 0.9, s.wide * (0.5 + a))
				s.b.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1 - 0.5 * v), NumberSequenceKeypoint.new(0.6, 1 - 0.75 * v), NumberSequenceKeypoint.new(1, 1 - 0.4 * v) })
			else
				s.set()
			end
		end
		for _, d in drops do
			local a = age - d.late
			local p = fly(d.p, d.v, math.max(a, 0))
			local seen = a > 0 and p.Y > base
			d.b.Transparency = seen and 0.1 or 1
			d.b.Position = seen and p or d.p
		end
		for i, m in mist do
			local a = math.max(0, age)
			local p = o.at + side * ((i - 0.5) / 7 - 0.5)
			m.set(p:Lerp(o.to + UP * high * 0.5, 0.75 * (1 - exp(-a * 5))) + UP * (0.5 + 0.6 * a), 1.4 + 2.6 * (1 - exp(-a * 3)), age > 0 and 0.34 * smooth(a / 0.1) * (1 - smooth((a - 0.3) / 0.8)) or 0, WHITE)
		end
	end
end

function FX.steam(folder, o)
	local all, n = {}, o.count or 9
	for i = 1, n do all[i] = sprite(folder, SMOKE, 0.35) end
	return function(t)
		local at, on = value(o.at, t), value(o.on or 1, t)
		for i, set in all do
			local x = t / (o.slow or 2.6) + i / n
			local k, u = floor(x), x % 1
			local w = o.width or 0.5
			local p = at + V3((rnd(i, k) - 0.5) * w + noise(t * 0.5, i) * w * 1.4 * u, u * (o.height or 2), (rnd(i, k, 2) - 0.5) * w * 0.6)
			set(p, w * (0.7 + 1.5 * u), on * (o.strength or 0.5) * smooth(u / 0.2) * (1 - u) ^ 1.2, o.color or WHITE)
		end
	end
end

function FX.puff(folder, o)
	local all, when, size = {}, o.when or 0, o.size or 1.5
	for i = 1, o.count or 10 do all[i] = { set = sprite(folder, SMOKE, 0.1), a = i * 2.39996, out = 0.5 + 0.5 * rnd(i, 1), up = rnd(i, 2) } end
	return function(t)
		local a = math.max(0, t - when)
		local u = a / (o.life or 0.9)
		for _, k in all do
			local far = size * k.out * (1 - exp(-5 * a))
			local p = o.at + V3(cos(k.a) * far, size * (0.15 + 0.35 * k.up * (1 - exp(-3 * a))), sin(k.a) * far * 0.7)
			k.set(p, size * (0.35 + 0.6 * (1 - exp(-4 * a))), t > when and u < 1 and 0.6 * (1 - u) ^ 1.5 or 0, o.color or rgb(226, 212, 198))
		end
	end
end

-- Small flat drawings that face the camera. Shapes are { x, y, width, height, turn, rounded } in a square of 1 x 1.
local SHAPES = {
	heart = { { 0.34, 0.37, 0.44, 0.44, 0, 1 }, { 0.66, 0.37, 0.44, 0.44, 0, 1 }, { 0.5, 0.525, 0.44, 0.44, 45, 0 } },
	note = { { 0.34, 0.76, 0.36, 0.26, -20, 1 }, { 0.48, 0.45, 0.07, 0.62, 0, 0 }, { 0.58, 0.22, 0.26, 0.1, 35, 0 } },
	notes = { { 0.22, 0.78, 0.3, 0.22, -20, 1 }, { 0.72, 0.7, 0.3, 0.22, -20, 1 }, { 0.335, 0.48, 0.07, 0.62, 0, 0 }, { 0.835, 0.4, 0.07, 0.62, 0, 0 }, { 0.585, 0.15, 0.57, 0.13, -9, 0 } },
}
local function drawing(folder, shape, color)
	local p = part(folder, V3(0.05, 0.05, 0.05), WHITE)
	p.Transparency = 1
	local g = Instance.new("BillboardGui")
	g.LightInfluence, g.Brightness = 0, 1
	local all = Instance.new("Frame")
	all.Size, all.BackgroundTransparency, all.AnchorPoint, all.Position = UDim2.fromScale(1, 1), 1, Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	for _, s in SHAPES[shape] do
		local f = Instance.new("Frame")
		f.AnchorPoint, f.Position, f.Size, f.Rotation = Vector2.new(0.5, 0.5), UDim2.fromScale(s[1], s[2]), UDim2.fromScale(s[3], s[4]), s[5]
		f.BackgroundColor3, f.BorderSizePixel = color, 0
		local c = Instance.new("UICorner")
		c.CornerRadius, c.Parent = UDim.new(s[6] == 1 and 0.5 or 0.12, 0), f
		f.Parent = all
	end
	all.Parent, g.Parent = g, p
	return function(pos, size, tilt)
		g.Enabled = size > 0.01
		p.Position, g.Size, all.Rotation = pos, UDim2.fromScale(math.max(size, 0.01), math.max(size, 0.01)), tilt or 0
	end
end
local function risers(folder, o, shapes, colors, size, every) -- drawings that float up one after another
	local all, life = {}, o.life or 1.8
	local slots = math.ceil(life / every) + 1
	for i = 1, slots * #shapes do all[i] = drawing(folder, shapes[(i - 1) % #shapes + 1], colors[(i - 1) % #colors + 1]) end
	return function(t)
		local newest = floor((t - (o.when or 0)) / every)
		for i, set in all do
			local n = newest - (newest - i) % #all -- the latest turn of this drawing
			local a = t - (o.when or 0) - n * every
			local seen = n >= 0 and a >= 0 and a < life and n < (o.total or 1e9)
			local u = seen and a / life or 0
			local from = value(o.at, t - a)
			local w = o.width or 1
			set(from + V3((rnd(n, 1) - 0.5) * w + sin(a * 2.6 + n) * 0.16 * w, u * (o.height or 2.2) * (1.3 - 0.3 * u), (rnd(n, 2) - 0.5) * w * 0.4),
				seen and size * (0.8 + 0.4 * rnd(n, 3)) * pop(a / 0.35) * (1 - smooth((u - 0.72) / 0.28)) or 0, sin(a * 3.1 + n * 2) * 13)
		end
	end
end
function FX.notes(folder, o)
	local colors = o.colors or { rgb(255, 150, 170), rgb(255, 200, 90), rgb(130, 190, 255), rgb(170, 150, 255) }
	return risers(folder, o, { "note", "notes" }, colors, o.size or 0.55, o.every or 0.4)
end
function FX.hearts(folder, o)
	return risers(folder, o, { "heart" }, { o.color or rgb(255, 92, 128), rgb(255, 140, 160) }, o.size or 0.4, o.every or 0.7)
end

function FX.pages(folder, o)
	local count, every, size, all = o.count or 10, o.every or 0.22, o.size or Vector2.new(1.5, 1.8), {}
	local wind, life = o.wind, o.life or 1.5
	for i = 1, count do
		local p = part(folder, V3(size.X, size.Y, 0.03), rgb(252, 248, 240))
		p.CastShadow = true
		local g, top, n = Instance.new("SurfaceGui"), Instance.new("Frame"), Instance.new("TextLabel")
		g.Name, g.SizingMode, g.PixelsPerStud, g.LightInfluence = "Gui", Enum.SurfaceGuiSizingMode.PixelsPerStud, 100, 1
		top.Size, top.BackgroundColor3, top.BorderSizePixel, top.Parent = UDim2.fromScale(1, 0.24), o.color or rgb(236, 98, 96), 0, g
		n.Size, n.Position, n.BackgroundTransparency, n.TextScaled = UDim2.fromScale(0.8, 0.6), UDim2.fromScale(0.1, 0.32), 1, true
		n.Font, n.TextColor3, n.Text, n.Parent = Enum.Font.FredokaOne, rgb(70, 60, 84), tostring(((o.first or 1) + i - 2) % 31 + 1), g
		g.Parent = p
		all[i] = { p = p, a = rnd(i, 1), b = rnd(i, 2) - 0.5, c = rnd(i, 3) - 0.5 }
	end
	return function(t)
		for i, k in all do
			local a = t - (o.when or 0) - (i - 1) * every
			local seen = a < life and a > -every + 1e-6 or (i == 1 and a <= 0) -- each one lies there until it goes
			k.p.Transparency = seen and 0 or 1
			k.p.Gui.Enabled = seen
			local cf, x = o.at, math.max(a, 0)
			local go = x * x / (x + 0.25) -- it peels off slowly, then the wind has it
			local push = wind or o.at.LookVector * 4 + o.at.RightVector * -3 + UP * 2.5
			local away = o.at.LookVector * (-0.012 * i) + push * go * (0.8 + 0.5 * k.a) + UP * (sin(go * 5 + i) * 0.35 + k.b * 2.5 * go) + o.at.RightVector * k.c * 2 * go
			k.p.CFrame = (cf.Rotation + cf.Position + away) * CF(0, size.Y / 2, 0) * ang(-1.9 * go, k.c * 3 * go, k.b * 4 * go + 0.4 * sin(go * 7)) * CF(0, -size.Y / 2, 0)
		end
	end
end

function FX.sparks(folder, o)
	local all, n, size = {}, o.count or 34, o.size or 1
	for i = 1, n do
		local set, b = streak(folder, 1, 2)
		b.Color, b.Transparency, b.Brightness = ColorSequence.new(rgb(255, 120, 30), rgb(255, 226, 160)), NumberSequence.new(1, 0), 1.6
		all[i] = { set = set, glint = i % 3 == 0 and sprite(folder, GLINT, 1), life = 0.22 + 0.3 * rnd(i, 1), late = rnd(i, 2) }
	end
	local core, halo = sprite(folder, GLINT, 1), sprite(folder, SOFT, 1)
	local light = lamp(folder, rgb(255, 180, 100), o.range or 9)
	return function(t)
		local on = value(o.on or 1, t)
		local p = value(o.at, t)
		for i, k in all do
			local x = t / k.life + k.late
			local round, u = floor(x), x % 1
			local a, y = rnd(i, round, 1) * 2 * pi, rnd(i, round, 2) * 1.7 - 0.7
			local d = V3(cos(a), y, sin(a)).Unit * size * (0.6 + 0.8 * rnd(i, round, 3))
			local age = u * k.life
			local born = value(o.at, t - age) -- a spark starts where the tip was then
			local function where(s) return born + d * (1 - exp(-7 * s)) - UP * 4 * size * s * s end
			if on > 0.02 then
				local q, back = where(age), where(math.max(0, age - 0.07))
				k.set(back, d, q, q - back + d * 0.01, 0.01 * size, 0.055 * size * (1 - u) * on)
			else
				k.set()
			end
			if k.glint then k.glint(where(age), 0.42 * size * (1 - 0.5 * u), on * (1 - u), rgb(255, 206, 130)) end
		end
		local flick = 0.85 + 0.15 * sin(t * 47) * sin(t * 29)
		core(p, 1.1 * size * flick, on, rgb(255, 232, 190))
		halo(p, 2.6 * size * flick, on * 0.45, rgb(255, 150, 60))
		light(p, on * (o.power or 1) * flick)
	end
end

function FX.coins(folder, o)
	local all, fall = {}, o.fall or 0.5
	for i = 1, o.count or 5 do
		local p = part(folder, V3(0.06, 0.42, 0.42) * (o.size or 1), rgb(250, 190, 62))
		p.Shape, p.Reflectance = Enum.PartType.Cylinder, 0.15
		all[i] = { p = p, glint = sprite(folder, GLINT, 1), x = rnd(i, 1) - 0.5, z = rnd(i, 2) - 0.5, turn = 6 + 5 * rnd(i, 3) }
	end
	return function(t)
		for i, k in all do
			local a = t - (o.when or 0) - (i - 1) * (o.every or 0.35)
			local u = clamp(a / fall, 0, 1)
			local seen = a >= 0 and a < fall + 0.02
			local p = o.a:Lerp(o.b, u) + UP * ((o.hop or 0.6) * 4 * u * (1 - u)) + V3(k.x, 0, k.z) * 0.3 * (1 - u)
			p = V3(p.X, p.Y - (o.a.Y - o.b.Y) * (u * u - u), p.Z)
			k.p.Transparency = seen and 0 or 1
			k.p.CFrame = CF(p) * ang(a * k.turn, i + a * k.turn * 0.7, 0)
			k.glint(o.b + UP * 0.1, 0.9 * (o.size or 1), a > fall and a < fall + 0.25 and 1 - (a - fall) / 0.25 or 0, rgb(255, 220, 130))
		end
	end
end

function FX.confetti(folder, o)
	local r, all, when = Random.new(o.seed or 1), {}, o.when or 0
	local colors = o.colors or { rgb(255, 110, 130), rgb(255, 204, 80), rgb(96, 180, 255), rgb(130, 220, 170), rgb(190, 150, 255), rgb(255, 150, 90) }
	local spread, K = o.spread or V3(5, 1, 3), 2.2
	for i = 1, o.count or 90 do
		local k = { p = part(folder, V3(r:NextNumber(0.1, 0.18), 0.015, r:NextNumber(0.18, 0.3)) * (o.size or 1), colors[i % #colors + 1]), slow = r:NextNumber(1.5, 2.6), late = r:NextNumber(0, o.length or 0.15), seed = r:NextNumber(0, 99), turn = r:NextNumber(4, 9) }
		k.from = o.at + (o.up == 0 and V3(r:NextNumber(-0.5, 0.5), r:NextNumber(-0.5, 0.5), r:NextNumber(-0.5, 0.5)) * spread or V3())
		k.v = V3(r:NextNumber(-0.5, 0.5) * spread.X, 0, r:NextNumber(-0.5, 0.5) * spread.Z) * (o.up == 0 and 0.2 or 1) * K + UP * (o.up or 13) * r:NextNumber(0.5, 1.1)
		all[i] = k
	end
	local function fly(k, a)
		local e = (1 - exp(-K * a)) / K
		return k.from + k.v * e - UP * k.slow * (a - e) + V3(noise(a * 0.9, k.seed), 0, noise(a * 0.8, k.seed + 5)) * math.min(a, 1)
	end
	for _, k in all do -- when does it touch the floor?
		local lo, hi = 0, 60
		for _ = 1, 24 do
			local mid = (lo + hi) / 2
			if fly(k, mid).Y > (o.floor or o.at.Y - 5) + 0.02 then lo = mid else hi = mid end
		end
		k.land = hi
	end
	return function(t)
		for _, k in all do
			local a = clamp(t - when - k.late, 0, k.land)
			k.p.Transparency = t > when + k.late and 0 or 1
			local flat = smooth((a - k.land + 0.15) / 0.15)
			k.p.CFrame = CF(fly(k, a)) * ang(0, k.seed, 0) * ang((a * k.turn % (2 * pi)) * (1 - flat), 0, sin(a * 3 + k.seed) * 0.8 * (1 - flat))
		end
	end
end

function FX.glow(folder, o)
	local light = lamp(folder, o.color or rgb(196, 214, 255), o.range or 6)
	local halo = sprite(folder, SOFT, 1)
	return function(t)
		local at, face, on = value(o.at, t), value(o.face, t), value(o.on or 1, t)
		local p = face and at:Lerp(face, 0.25) or at
		on *= 1 + 0.05 * noise(t * 1.7, 3)
		light(p, on * (o.power or 1))
		halo(at, o.size or 0, on * 0.25, o.color or rgb(196, 214, 255))
	end
end

return FX
]==]

if ONLY ~= "fx" then table.insert(report, `101_Skies {buildSet()} parts`) end
if ONLY == "set" then return report[1] end

if RS:FindFirstChild("FX101") then RS.FX101:Destroy() end
local module = Instance.new("ModuleScript")
module.Name, module.Source, module.Parent = "FX101", SOURCE, RS

-- Self-check: the same t gives the same picture in any order and in a fresh copy ------------------------------------------------
local copy = module:Clone()
copy.Parent = RS
local FX = require(copy)
copy:Destroy()
local V = Vector3.new
local O = V(3700, 0, 0)
local KINDS = {
	firework = { at = O + V(0, 30, -70), light = O + V(0, 9, -8), mirror = { { y = -3, z0 = -16, z1 = -100 } } },
	finale = {},
	stars = { from = O, to = O + V(50, 50, 5) },
	sea = { y = -3, z0 = -16, z1 = -100, x0 = 3680, x1 = 3720 },
	rain = { at = O, size = V(20, 12, 10) },
	ripples = { spots = { { O, 2 }, { O + V(5, 0, 0), 1, 0.5 } } },
	splash = { at = O, to = O + V(0, 0, 5) },
	steam = { at = O },
	puff = { at = O },
	notes = { at = function(t) return O + V(t, 0, 0) end },
	hearts = { at = O },
	pages = { at = CFrame.new(O) },
	sparks = { at = function(t) return O + V(math.sin(t), 0, 0) end },
	coins = { a = O + V(0, 3, 0), b = O },
	confetti = { at = O },
	glow = { at = O, face = O + V(0, 2, 0), on = function(t) return t % 1 end },
}
local function text(v)
	if typeof(v) == "CFrame" then
		local out = { v:GetComponents() }
		for i, n in out do out[i] = text(n) end
		return table.concat(out, ",")
	elseif typeof(v) == "Vector3" then
		return text(v.X) .. "," .. text(v.Y) .. "," .. text(v.Z)
	end
	return if type(v) == "number" then string.format("%.3f", math.abs(v) < 5e-4 and 0 or v) else tostring(v)
end
local function picture(folder) -- everything that a step can change and that can be seen, as text
	local out = {}
	local function add(...)
		for _, v in { ... } do table.insert(out, text(v)) end
	end
	for _, d in folder:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 then
			add("part", d.CFrame, d.Transparency)
		elseif d:IsA("Beam") and d.Enabled then
			add("beam", d.Attachment0.WorldCFrame, d.Attachment1.WorldCFrame, d.CurveSize0, d.CurveSize1, d.Width0, d.Width1, d.Color, d.Transparency)
		elseif d:IsA("PointLight") and d.Enabled then
			add("light", d.Parent.Position, d.Brightness, d.Color)
		elseif d:IsA("LayerCollector") and d.Enabled then
			add("gui", d.Parent.CFrame, d:IsA("BillboardGui") and d.Size or "", d:GetChildren()[1] and d:GetChildren()[1].Rotation or "")
		end
	end
	return table.concat(out, " ")
end
for kind in FX do assert(KINDS[kind], kind .. " is not checked") end
for kind, options in KINDS do
	local a, b = Instance.new("Folder"), Instance.new("Folder")
	local stepA, stepB = FX[kind](a, options), FX[kind](b, options)
	local times, first = { -1, 0, 0.13, 0.7, 1.5, 3.1, 9 }, {}
	local moves = false
	for i, t in times do
		stepA(t)
		first[i] = picture(a)
		assert(not first[i]:find("nan") and not first[i]:find("inf"), kind .. " has a bad number at t = " .. t)
		moves = moves or first[i] ~= first[1]
	end
	assert(moves, kind .. " never changes")
	for _, i in { 6, 2, 5, 1, 7, 3, 4, 1 } do
		stepA(times[i])
		stepB(times[i])
		assert(picture(a) == first[i], kind .. " depends on what was shown before, t = " .. times[i])
		assert(picture(b) == first[i], kind .. " differs in a fresh copy, t = " .. times[i])
	end
	local parts, beams = 0, 0
	for _, d in a:GetDescendants() do
		if d:IsA("BasePart") then parts += 1 elseif d:IsA("Beam") then beams += 1 end
	end
	table.insert(report, `{kind} {parts} parts {beams} beams`)
	a:Destroy()
	b:Destroy()
	task.wait()
end
return table.concat(report, "; ")
