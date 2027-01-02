-- Builds episode 101's sets on Nell's side in ServerStorage.Sets: 101_Street, 101_NellRoom, 101_Wall, 101_NellRoof.
--@LIST@
local ONLY = nil -- { ["101_NellRoom"] = true } builds only those sets

local M, rgb, rad = Enum.Material, Color3.fromRGB, math.rad
local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local WHITE, BLACK = rgb(255, 255, 255), rgb(0, 0, 0)
local R -- Random, seeded anew for each set
local function rnd(a, b) return R:NextNumber(a, b) end
local function pick(t) return t[R:NextInteger(1, #t)] end
local O = CFrame.identity -- the frame everything below is built in

---------------------------------------------------------------- tools
local function P(par, size, x, y, z, col, mat, rx, ry, rz, shape)
	local p = Instance.new(if shape == "Wedge" then "WedgePart" else "Part")
	if shape and shape ~= "Wedge" then p.Shape = Enum.PartType[shape] end
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Size, p.Color, p.Material = size, col, mat or M.SmoothPlastic
	p.CFrame = O * C(x, y, z) * A(rad(rx or 0), rad(ry or 0), rad(rz or 0))
	if size.X * size.Y * size.Z < 0.2 or mat == M.Neon then p.CastShadow = false end
	p.Parent = par
	return p
end
local function can(par, d, h, x, y, z, col, mat) return P(par, V(h, d, d), x, y + h / 2, z, col, mat, 0, 0, 90, "Cylinder") end -- upright, y = its bottom
local function disk(par, d, t, x, y, z, col, mat) return P(par, V(t, d, d), x, y, z, col, mat, 0, 90, 0, "Cylinder") end -- round face to +Z
local function blob(par, size, x, y, z, col, mat, rx, ry, rz)
	local p = P(par, size, x, y, z, col, mat, rx, ry, rz)
	local m = Instance.new("SpecialMesh")
	m.MeshType, m.Parent = Enum.MeshType.Sphere, p
	return p
end
local function bar(par, a, b, d, col, mat, d2)
	local wa, wb = O * a, O * b
	local p = P(par, V(d, d2 or d, (wb - wa).Magnitude), 0, 0, 0, col, mat)
	p.CFrame = CFrame.lookAt((wa + wb) / 2, wb)
	return p
end
local function rod(par, a, b, d, col, mat) -- round bar
	local wa, wb = O * a, O * b
	local p = P(par, V((wb - wa).Magnitude, d, d), 0, 0, 0, col, mat, 0, 0, 0, "Cylinder")
	p.CFrame = CFrame.lookAt((wa + wb) / 2, wb) * A(0, math.pi / 2, 0)
	return p
end
local function tri(par, a, b, c, t, col, mat) -- a flat triangle; the longest side must be b-c
	a, b, c = O * a, O * b, O * c
	local bc = c - b
	local right = (c - a):Cross(b - a).Unit
	local up, back = bc:Cross(right).Unit, bc.Unit
	local h = math.abs((b - a):Dot(up))
	for i, e in { b, c } do
		local s = if i == 1 then 1 else -1
		local w = P(par, V(t, h, math.abs((e - a):Dot(back))), 0, 0, 0, col, mat, 0, 0, 0, "Wedge")
		w.CFrame = CFrame.fromMatrix((a + e) / 2, right * s, up, back * s)
	end
end
local function at(cf, fn)
	local home = O
	O = O * cf
	fn()
	O = home
end
local function puff(par, w, h, d, x, y, z, r, col, mat) -- a soft block with round corners, y = its bottom
	for _, l in { { 0, 0.22, 0.56 }, { 0.16, 0, 1 } } do
		local i, y0, hh = l[1] * math.min(w, d), y + l[2] * h, l[3] * h
		local ww, dd = w - 2 * i, d - 2 * i
		P(par, V(ww - 2 * r, hh, dd), x, y0 + hh / 2, z, col, mat)
		P(par, V(ww, hh - 0.01, dd - 2 * r), x, y0 + hh / 2, z, col, mat)
		for _, a in { -1, 1 } do for _, b in { -1, 1 } do can(par, 2 * r, hh, x + a * (ww / 2 - r), y0, z + b * (dd / 2 - r), col, mat) end end
	end
end
-- A piece that moves or hides. Its attribute Here is its place as built; hidden ones wait 200 studs below.
local DOWN = V(0, -200, 0)
local function named(par, name, x, y, z, fn, hidden)
	local m = Instance.new("Model")
	m.Name = name
	fn(m)
	m.WorldPivot = O * C(x, y, z)
	m:SetAttribute("Here", m.WorldPivot)
	if hidden then m:PivotTo(m.WorldPivot + DOWN) end
	m.Parent = par
	return m
end
local function group(par, name, fn)
	local m = Instance.new("Model")
	m.Name = name
	fn(m)
	m.Parent = par
	return m
end
local function light(par, x, y, z, col, range, bright, shadows)
	local p = P(par, V(0.2, 0.2, 0.2), x, y, z, WHITE)
	p.Transparency, p.CastShadow, p.Name = 1, false, "LightHolder"
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = col, range, bright, shadows or false, p
	return l
end

-- Drawing on a part. Positions are in pixels from the top left corner.
local function gui(part, face, pps, lit)
	local g = Instance.new("SurfaceGui")
	g.Name, g.Face, g.SizingMode, g.PixelsPerStud = "Gui", face or "Front", Enum.SurfaceGuiSizingMode.PixelsPerStud, pps or 60
	g.LightInfluence, g.ClipsDescendants = lit or 1, true
	g.Parent = part
	return g
end
local function box(g, x, y, w, h, col, round, clear, rot) -- x, y = the middle
	local f = Instance.new("Frame")
	f.AnchorPoint, f.Position, f.Size = Vector2.new(0.5, 0.5), UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
	f.BackgroundColor3, f.BackgroundTransparency, f.BorderSizePixel, f.Rotation = col, clear or 0, 0, rot or 0
	if round then
		local c = Instance.new("UICorner")
		c.CornerRadius, c.Parent = if round == true then UDim.new(1, 0) else UDim.new(0, round), f
	end
	f.Parent = g
	return f
end
local function text(g, s, x, y, w, h, col, font, rot)
	local t = Instance.new("TextLabel")
	t.AnchorPoint, t.Position, t.Size = Vector2.new(0.5, 0.5), UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
	t.BackgroundTransparency, t.Text, t.TextColor3, t.TextScaled, t.Font, t.Rotation = 1, s, col, true, font or Enum.Font.FredokaOne, rot or 0
	t.Parent = g
	return t
end
local function fade(f, ...) -- top to bottom
	local k, cols = {}, { ... }
	for i, c in cols do k[i] = ColorSequenceKeypoint.new((i - 1) / (#cols - 1), c) end
	local u = Instance.new("UIGradient")
	u.Rotation, u.Color, u.Parent = 90, ColorSequence.new(k), f
	f.BackgroundColor3 = WHITE
end

---------------------------------------------------------------- small things
local WARM, GLOW = rgb(255, 196, 112), rgb(255, 214, 150)
local WOOD, WOOD2, DARKWOOD, CREAM = rgb(178, 122, 84), rgb(204, 150, 104), rgb(112, 72, 58), rgb(240, 226, 206)
local LILAC, YELLOW, CORAL, TEAL, IRON = rgb(190, 168, 232), rgb(255, 204, 72), rgb(244, 134, 116), rgb(92, 160, 164), rgb(44, 48, 64)
local LEAF = { rgb(104, 168, 104), rgb(84, 148, 100), rgb(138, 190, 112) }
local BOOK = { CORAL, YELLOW, TEAL, LILAC, rgb(88, 116, 176), rgb(244, 226, 196), rgb(126, 176, 130), rgb(214, 96, 110), rgb(240, 170, 90) }

local function plant(par, x, y, z, s, potcol, tall)
	can(par, 0.8 * s, 0.7 * s, x, y, z, potcol or CORAL)
	can(par, 0.92 * s, 0.16 * s, x, y + 0.6 * s, z, (potcol or CORAL):Lerp(WHITE, 0.2))
	for i = 1, 7 do
		local a, l = i * 51 + rnd(-12, 12), rnd(0.8, 1.15) * s * (if tall then 1.5 else 1)
		at(C(x, y + 0.7 * s, z) * A(0, rad(a), 0) * A(rad(rnd(18, 56) * (if tall then 0.6 else 1)), 0, 0), function()
			blob(par, V(0.42 * s, l, 0.14 * s), 0, l / 2, 0, LEAF[i % 3 + 1])
		end)
	end
end
local function trailing(par, x, y, z, s, len) -- a pot with leaves hanging down in front
	can(par, 0.8 * s, 0.6 * s, x, y, z, CREAM)
	for i = 1, 5 do
		local n = math.floor(len * rnd(0.6, 1) / 0.34)
		for k = 0, n do
			blob(par, V(0.3, 0.34, 0.12), x + (i - 3) * 0.17 * s + rnd(-0.06, 0.06), y + 0.6 * s - k * 0.3, z + 0.42 * s + rnd(0, 0.08), LEAF[(i + k) % 3 + 1], nil, rnd(-20, 20), 0, rnd(-35, 35))
		end
	end
end
local function books(par, x0, x1, y, z, depth, top) -- a row standing on a shelf, backs to +Z
	local x = x0
	while x < x1 - 0.2 do
		local w = math.min(rnd(0.16, 0.34), x1 - x)
		local h = rnd(0.72, 1) * top
		local lean = if rnd(0, 1) < 0.12 then 8 else 0
		P(par, V(w - 0.02, h, depth * rnd(0.82, 0.98)), x + w / 2, y + h / 2, z, pick(BOOK), nil, 0, 0, lean)
		x += w + (if lean > 0 then 0.12 else 0)
	end
end
local function pile(par, x, y, z, n, turn) -- books lying on each other
	for i = 1, n do
		P(par, V(rnd(0.9, 1.25), 0.2, rnd(0.7, 0.9)), x + rnd(-0.06, 0.06), y + i * 0.21 - 0.1, z, pick(BOOK), nil, 0, (turn or 0) + rnd(-16, 16), 0)
	end
	return y + n * 0.21
end
local function duck(par, x, y, z, s, ry)
	at(C(x, y, z) * A(0, rad(ry or 0), 0), function()
		blob(par, V(0.8, 0.5, 1) * s, 0, 0.25 * s, 0, YELLOW)
		blob(par, V(0.56, 0.54, 0.54) * s, 0, 0.66 * s, 0.22 * s, YELLOW)
		blob(par, V(0.26, 0.1, 0.24) * s, 0, 0.62 * s, 0.52 * s, rgb(255, 138, 60))
		for _, k in { -1, 1 } do blob(par, V(0.08, 0.1, 0.06) * s, k * 0.15 * s, 0.74 * s, 0.44 * s, IRON) end
		blob(par, V(0.3, 0.3, 0.3) * s, 0, 0.42 * s, -0.46 * s, YELLOW)
	end)
end
local function gull(par, x, y, z, s, ry)
	at(C(x, y, z) * A(0, rad(ry or 0), 0), function()
		blob(par, V(0.7, 0.62, 1.2) * s, 0, 0.6 * s, 0, WHITE)
		blob(par, V(0.5, 0.5, 0.5) * s, 0, 1.06 * s, 0.4 * s, WHITE)
		blob(par, V(0.16, 0.14, 0.36) * s, 0, 1 * s, 0.72 * s, rgb(255, 170, 60))
		for _, k in { -1, 1 } do
			blob(par, V(0.18, 0.42, 1.05) * s, k * 0.33 * s, 0.66 * s, -0.16 * s, rgb(168, 182, 204))
			blob(par, V(0.07, 0.09, 0.07) * s, k * 0.17 * s, 1.12 * s, 0.6 * s, IRON)
			rod(par, V(k * 0.14 * s, 0, 0.05 * s), V(k * 0.14 * s, 0.4 * s, 0), 0.07 * s, rgb(255, 170, 60))
		end
	end)
end
-- Little bulbs on a wire that sags from a to b. Returns the points.
local function swag(par, a, b, sag, n, d, cols, wire)
	local pts = {}
	for i = 0, n do
		local u = i / n
		pts[i] = a:Lerp(b, u) - V(0, sag * 4 * u * (1 - u), 0)
		if i > 0 then bar(par, pts[i - 1], pts[i], 0.05, wire or IRON) end
	end
	if d > 0 then for i = 0, n - 1 do
		local p = (pts[i] + pts[i + 1]) / 2
		P(par, V(d, d, d), p.X, p.Y - d * 0.6, p.Z, cols[i % #cols + 1], M.Neon, 0, 0, 0, "Ball")
	end end
	return pts
end

---------------------------------------------------------------- 101_NellRoom (here x = 0 is the middle of the shared wall)
local WALLPAPER, PANEL = rgb(88, 128, 164), rgb(232, 216, 198)
local function roofY(x) return if x < -4 then 13 - (-4 - x) * 0.55 else 13 - (x + 4) * 0.54 end

local function quilt(par, x0, x1, z0, z1, y, drape) -- patchwork lying on the bed, hanging over its front edge
	local cols = { LILAC, CREAM, rgb(246, 178, 160), rgb(150, 196, 200), rgb(255, 222, 140), rgb(168, 148, 214) }
	local nx, nz = 6, 4
	local w, d = (x1 - x0) / nx, (z1 - z0) / nz
	for i = 0, nx - 1 do
		for j = 0, nz - 1 do
			P(par, V(w - 0.03, 0.16, d - 0.03), x0 + (i + 0.5) * w, y + 0.08 + rnd(0, 0.03), z0 + (j + 0.5) * d, cols[(i * 2 + j * 3) % 6 + 1], M.Fabric)
		end
		for j = 0, 1 do
			P(par, V(w - 0.03, drape / 2, 0.16), x0 + (i + 0.5) * w, y + 0.12 - (j + 0.5) * drape / 2, z1 + 0.06 + 0.05 * (i % 2), cols[(i * 2 + j * 3 + 5) % 6 + 1], M.Fabric)
		end
	end
	P(par, V(x1 - x0, 0.1, z1 - z0), (x0 + x1) / 2, y + 0.05, (z0 + z1) / 2, rgb(150, 130, 190), M.Fabric)
end

local function skyPanel(par, night) -- what the window shows: 8 x 8 studs, drawn
	local p = P(par, V(8, 8, 0.1), -6.4, 6.4, -8.9, if night then rgb(40, 50, 100) else rgb(170, 190, 214), nil, 0, 180, 0)
	p.Name, p.CastShadow = "Panel", false
	local g = gui(p, "Front", 60, 0)
	local sky = box(g, 240, 240, 480, 480, WHITE)
	if night then
		fade(sky, rgb(28, 34, 84), rgb(54, 66, 138), rgb(118, 110, 176))
		for _ = 1, 46 do local s = rnd(2, 6) box(g, rnd(0, 480), rnd(0, 330), s, s, rgb(255, 246, 220), true, rnd(0, 0.5)) end
	else
		fade(sky, rgb(132, 156, 190), rgb(170, 190, 214), rgb(206, 214, 226))
	end
	local orb = box(g, 300, 120, 130, 130, if night then rgb(255, 244, 206) else rgb(255, 248, 226), true, 0.86)
	orb.Name = if night then "Moon" else "Sun"
	box(orb, 65, 65, 96, 96, rgb(255, 244, 206), true, 0.7)
	box(orb, 65, 65, 62, 62, if night then rgb(255, 246, 214) else rgb(255, 252, 240), true, if night then 0 else 0.25)
	if night then box(orb, 76, 58, 12, 12, rgb(236, 222, 184), true) box(orb, 54, 76, 8, 8, rgb(236, 222, 184), true) end
	local cloud = if night then rgb(96, 104, 168) else rgb(226, 232, 242)
	for _, c in { { 110, 150, 1 }, { 380, 220, 1.2 }, { 200, 270, 0.9 } } do
		for _, k in { { 0, 0, 120, 40 }, { -26, -16, 60, 50 }, { 22, -22, 70, 62 } } do box(g, c[1] + k[1] * c[3], c[2] + k[2] * c[3], k[3] * c[3], k[4] * c[3], cloud, true, if night then 0.35 else 0.15) end
	end
	local far = if night then rgb(62, 62, 118) else rgb(138, 154, 180)
	local near = if night then rgb(38, 38, 80) else rgb(104, 122, 152)
	for row, col in { far, near } do -- roofs, each a gable: a turned square on a block
		for i = 0, 6 do
			local x, w = i * 84 + (row - 1) * 36 - 10, rnd(70, 92)
			local y = 330 + row * 44 + rnd(-22, 22)
			box(g, x, y, w * 0.74, w * 0.74, col, nil, 0, 45)
			box(g, x, y + 80, w, 160, col)
			if i % 2 == row % 2 then box(g, x + w * 0.24, y - w * 0.4, 14, 44, col) end
			for k = 0, 1 do
				box(g, x - 15 + k * 30, y + 26, 14, 20, if night or rnd(0, 1) < 0.3 then rgb(255, 206, 120) else rgb(190, 206, 226), 3)
			end
		end
	end
end

local function nellRoom(set)
	group(set, "Shell", function(m)
		-- floor: boards, and the cut edge towards the camera
		local boards = { rgb(190, 136, 96), rgb(178, 124, 86), rgb(200, 148, 106), rgb(184, 130, 94) }
		for i = 0, 11 do P(m, V(1.13, 0.3, 13.2), -13.43 + 1.142 * i, -0.15, -0.6, boards[i * 7 % 4 + 1], M.WoodPlanks) end
		P(m, V(14, 0.5, 13.1), -7, -0.56, -0.6, DARKWOOD)
		P(m, V(14.4, 0.75, 0.35), -7.2, -0.38, 6.15, CREAM)
		P(m, V(14.4, 0.2, 0.6), -7.2, -0.02, 6.2, WOOD2)
		-- back wall in strips below the sloping ceiling, with a hole for the window
		local w = 0.35
		for i = 0, 39 do
			local x = -14 + w * (i + 0.5)
			local top = roofY(x) + 0.1
			if x > -8.6 and x < -4.2 then
				P(m, V(w, 3.8, 0.4), x, 1.9, -7.2, WALLPAPER)
				P(m, V(w, top - 9, 0.4), x, (top + 9) / 2, -7.2, WALLPAPER)
			else
				P(m, V(w, top, 0.4), x, top / 2, -7.2, WALLPAPER)
			end
		end
		local n = 0
		for x = -13.4, -0.6, 0.8 do for y = 3.4, 12.4, 0.8 do -- a pattern of small drops
			n += 1
			if n % 2 == 0 and y < roofY(x) - 0.3 and not (x > -9.2 and x < -3.6 and y > 2.9 and y < 9.8) then blob(m, V(0.15, 0.26, 0.02), x, y, -6.995, rgb(132, 168, 196)) end
		end end
		P(m, V(0.4, 8, 13.6), -14.2, 3.7, -0.7, WALLPAPER)
		-- panelling
		P(m, V(13.7, 2.6, 0.1), -7.15, 1.3, -6.97, PANEL)
		P(m, V(13.7, 0.2, 0.24), -7.15, 2.66, -6.9, WOOD2)
		P(m, V(0.1, 2.6, 13), -13.97, 1.3, -0.5, PANEL)
		P(m, V(0.24, 0.2, 13), -13.9, 2.66, -0.5, WOOD2)
		for z = -6, 5, 1.1 do P(m, V(0.06, 2.3, 0.1), -13.9, 1.3, z, rgb(222, 204, 182)) end
		-- ceiling boards, rafters, tiles outside
		for s, e in { { -14.9, -4 }, { -4, -0.15 } } do
			local a, b = V(e[1], roofY(e[1]), 0), V(e[2], roofY(e[2]), 0)
			local mid, len, ang = (a + b) / 2, (b - a).Magnitude, math.deg(math.atan2(b.Y - a.Y, b.X - a.X))
			at(C(mid.X, mid.Y, -0.5) * A(0, 0, rad(ang)), function()
				P(m, V(len, 0.2, 13.9), 0, 0.15, 0, rgb(238, 218, 192), M.WoodPlanks)
				P(m, V(len + 0.3, 0.5, 14.3), 0, 0.5, 0.1, rgb(88, 92, 134))
				P(m, V(len + 0.1, 0.8, 0.3), 0, 0.3, 7.15, CREAM) -- painted edge of the gable
				for i = 0, math.floor(len / 0.62) do disk(m, 0.56, 0.26, -len / 2 + 0.34 + i * 0.62, -0.08, 7.13, CREAM) end
				for z = -5.4, 6, 2.8 do P(m, V(len, 0.34, 0.34), 0, -0.1, z, WOOD) end
			end)
		end
		P(m, V(0.5, 0.55, 13.9), -4, 12.75, -0.5, DARKWOOD)
		-- chimney, gull, aerial
		P(m, V(1.5, 5, 1.5), -8.6, 12.6, 4.6, rgb(176, 104, 96), M.Brick)
		P(m, V(1.8, 0.35, 1.8), -8.6, 15.2, 4.6, CREAM)
		for _, k in { -0.35, 0.35 } do can(m, 0.5, 0.8, -8.6 + k, 15.3, 4.6, CORAL) end
		gull(m, -2.6, 12.85, 5.6, 1, 20)
		rod(m, V(-5.4, 12.6, 3), V(-5.4, 16.2, 3), 0.1, IRON)
		for i = 0, 2 do bar(m, V(-6.2 + i * 0.15, 15.9 - i * 0.5, 3), V(-4.6 - i * 0.15, 15.9 - i * 0.5, 3), 0.07, IRON) end
		-- the house below, seen when the camera stands far back
		P(m, V(14.4, 9, 0.5), -7.2, -5.2, 5.9, rgb(190, 136, 140), M.Brick)
		for _, x in { -10.4, -4.2 } do
			P(m, V(3, 3.8, 0.2), x, -4.2, 6.2, CREAM)
			P(m, V(2.5, 3.3, 0.2), x, -4.2, 6.27, rgb(226, 140, 70), M.Neon)
			P(m, V(0.14, 3.3, 0.2), x, -4.2, 6.34, CREAM)
			P(m, V(2.5, 0.14, 0.2), x, -3.7, 6.34, CREAM)
			P(m, V(3.3, 0.5, 0.7), x, -6.3, 6.5, WOOD)
			for i = 0, 6 do blob(m, V(0.62, 0.62, 0.62), x - 1.4 + i * 0.47, -5.9 + rnd(-0.06, 0.12), 6.55, if i % 2 == 0 then LEAF[i % 3 + 1] else pick({ CORAL, LILAC, YELLOW })) end
		end
		rod(m, V(-13.6, -9, 6.4), V(-13.6, -0.8, 6.4), 0.3, rgb(88, 92, 134))
		-- round the window outside, so that nothing behind the house shows
		P(m, V(8.4, 0.3, 1.9), -6.4, 2.3, -8.1, IRON)
		P(m, V(8.4, 0.3, 1.9), -6.4, 10.5, -8.1, IRON)
		for _, s in { -1, 1 } do P(m, V(0.3, 8.4, 1.9), -6.4 + s * 4.1, 6.4, -8.1, IRON) end
	end)
	task.wait()

	group(set, "Window", function(m)
		local x, y0, y1, hw = -6.4, 3.8, 9, 2.2
		for _, s in { -1, 1 } do P(m, V(0.3, y1 - y0 + 0.5, 0.3), x + s * (hw + 0.05), (y0 + y1) / 2, -6.95, CREAM) end
		P(m, V(2 * hw + 0.6, 0.35, 0.36), x, y1 + 0.15, -6.95, CREAM)
		P(m, V(0.16, y1 - y0, 0.16), x, (y0 + y1) / 2, -7.15, CREAM)
		for _, y in { 5.7, 7.5 } do P(m, V(2 * hw, 0.14, 0.14), x, y, -7.15, CREAM) end
		P(m, V(2 * hw + 0.9, 0.22, 1), x, y0 - 0.05, -6.7, WOOD2)
		duck(m, x + 1.5, y0 + 0.06, -6.55, 0.85, -20)
		plant(m, x - 1.6, y0 + 0.06, -6.6, 0.75, LILAC)
		can(m, 0.42, 0.5, x - 0.6, y0 + 0.06, -6.5, CREAM) -- a mug
		P(m, V(0.5, 0.62, 0.06), x + 0.5, y0 + 0.36, -6.6, WOOD, nil, -10, 12, 0) -- a small photo
		P(m, V(0.4, 0.5, 0.06), x + 0.5, y0 + 0.37, -6.56, rgb(168, 206, 226), nil, -10, 12, 0)
		-- curtains
		rod(m, V(x - hw - 1.2, y1 + 0.62, -6.6), V(x + hw + 1.2, y1 + 0.62, -6.6), 0.14, WOOD)
		for _, s in { -1, 1 } do
			for i = 0, 4 do
				local cx = x + s * (hw + 0.95 - i * 0.26)
				P(m, V(5.6 - i * 0.12, 0.34, 0.34), cx, y1 + 0.6 - (5.6 - i * 0.12) / 2, -6.62 + 0.07 * (i % 2), if i % 2 == 0 then rgb(255, 212, 124) else rgb(248, 196, 104), nil, 0, 0, 90, "Cylinder")
			end
			P(m, V(1.4, 0.2, 0.44), x + s * (hw + 0.45), 5.8, -6.58, CORAL)
		end
	end)
	named(set, "SkyDay", -6.4, 6.4, -8.9, function(m) skyPanel(m, false) end, true)
	named(set, "SkyNight", -6.4, 6.4, -8.9, function(m) skyPanel(m, true) end)
	named(set, "Rain", -6.4, 6.4, -7.3, function(m)
		local p = P(m, V(4.4, 5.2, 0.05), -6.4, 6.4, -7.3, rgb(170, 200, 236), nil, 0, 180, 0)
		p.Name, p.Transparency, p.CastShadow = "Glass", 0.9, false
		local g = gui(p, "Front", 60, 0)
		for i = 1, 54 do
			local long = i % 3 > 0
			local f = box(g, 0, 0, if long then rnd(2, 4) else rnd(5, 8), if long then rnd(26, 80) else rnd(7, 11), rgb(226, 240, 255), true, if long then 0.5 else 0.25)
			f.Name = "Drop"
			local u = Instance.new("UIGradient") -- thin at the top, bright at the bottom
			u.Rotation, u.Transparency, u.Parent = 90, NumberSequence.new(1, 0), f
			f:SetAttribute("X", rnd(0, 1))
			f:SetAttribute("Y", rnd(0, 1.3))
			f:SetAttribute("Speed", if long then rnd(0.35, 0.8) else rnd(0.03, 0.1))
			f.Position = UDim2.fromScale(f:GetAttribute("X"), f:GetAttribute("Y") - 0.15)
		end
	end)
	task.wait()

	group(set, "Bed", function(m)
		P(m, V(7, 0.7, 4.2), -8.7, 0.75, -4.8, WOOD)
		P(m, V(6.9, 0.12, 4.3), -8.7, 1.06, -4.8, WOOD2)
		puff(m, 6.9, 0.75, 4.15, -8.7, 0.98, -4.8, 0.3, CREAM)
		for _, e in { { -5.1, 3.6 }, { -12.3, 2.5 } } do -- head and foot boards with round tops
			P(m, V(0.3, e[2] - 0.6, 4.4), e[1], (e[2] - 0.6) / 2, -4.8, WOOD)
			P(m, V(0.42, 0.24, 4.5), e[1], e[2] - 0.55, -4.8, WOOD2)
			for _, z in { -6.9, -2.7 } do
				can(m, 0.44, e[2], e[1], 0, z, WOOD2)
				P(m, V(0.56, 0.56, 0.56), e[1], e[2] + 0.2, z, YELLOW, nil, 0, 0, 0, "Ball")
			end
		end
		-- a second cushion and a plush gull at the wall
		at(C(-10.6, 2.1, -6.1) * A(rad(-24), 0, rad(8)), function() puff(m, 1.7, 1.5, 0.6, 0, -0.5, 0, 0.2, CORAL, M.Fabric) end)
		blob(m, V(1, 0.9, 1.1), -9.2, 2.25, -6.3, WHITE, M.Fabric)
		blob(m, V(0.66, 0.62, 0.62), -9.15, 2.85, -6.1, WHITE, M.Fabric)
		blob(m, V(0.2, 0.16, 0.34), -9.15, 2.8, -5.75, rgb(255, 170, 60))
		for _, k in { -1, 1 } do blob(m, V(0.08, 0.1, 0.06), -9.15 + k * 0.17, 2.95, -5.82, IRON) end
		-- things under the bed
		P(m, V(1.6, 0.5, 1), -10.6, 0.25, -3.2, CORAL, nil, 0, 8, 0)
		pile(m, -7.4, 0, -3.1, 2, 10)
	end)
	named(set, "Pillow", -6.35, 1.73, -4.8, function(m)
		puff(m, 1.7, 0.62, 2.7, -6.35, 1.73, -4.8, 0.3, rgb(255, 250, 242))
		P(m, V(0.05, 0.3, 2.2), -7.21, 2.04, -4.8, LILAC)
	end)
	named(set, "Blanket", -9.6, 1.73, -4.8, function(m)
		quilt(m, -12, -7.5, -6.8, -2.68, 1.72, 1.2)
		P(m, V(0.6, 0.2, 4.2), -7.4, 1.86, -4.72, CREAM, M.Fabric) -- the turned-back edge
	end)
	named(set, "BlanketOver", -7.6, 1.7, -4.4, function(m)
		blob(m, V(4.5, 6.6, 3.6), -7.6, 1.7, -4.4, LILAC, M.Fabric)
		for i = 0, 9 do -- folds falling to the mattress
			local a = rad(i * 36)
			blob(m, V(1.7, 3.6, 1.5), -7.6 + math.cos(a) * 1.75, 2.2, -4.4 + math.sin(a) * 1.3, if i % 2 == 0 then LILAC else rgb(178, 156, 222), M.Fabric, math.sin(a) * 14, 0, -math.cos(a) * 16)
		end
		for i, c in { YELLOW, CREAM, CORAL, rgb(150, 196, 200), CREAM, YELLOW, CORAL } do -- patches
			local yaw, up = rad(-70 + i * 21), rad(12 + (i * 37 % 60))
			local d = V(math.sin(yaw) * math.cos(up), math.sin(up), math.cos(yaw) * math.cos(up))
			local pos = V(-7.6, 1.7, -4.4) + V(d.X * 2.25, d.Y * 3.3, d.Z * 1.8)
			local nrm = V(d.X / 2.25, d.Y / 3.3, d.Z / 1.8).Unit
			local p = P(m, V(0.75, 0.75, 0.12), 0, 0, 0, c, M.Fabric)
			p.CFrame = O * CFrame.lookAt(pos, pos + nrm) * A(0, 0, rad(i * 20))
		end
	end, true)
	task.wait()

	group(set, "Right", function(m) -- between the bed and the shared wall: table, bookcase
		can(m, 1.3, 0.14, -4.25, 1.75, -6.15, WOOD2)
		can(m, 0.3, 1.7, -4.25, 0.05, -6.15, WOOD)
		can(m, 0.9, 0.12, -4.25, 0, -6.15, WOOD)
		can(m, 0.34, 0.42, -4.6, 1.89, -5.78, YELLOW)
		local x0, x1, z = -3.35, -0.5, -6.3
		local cx, w = (x0 + x1) / 2, x1 - x0
		for _, y in { 0.12, 1.66, 3.2 } do P(m, V(w, 0.16, 1.35), cx, y, z, WOOD2) end
		for _, x in { x0, x1 } do P(m, V(0.16, 3.2, 1.35), x, 1.6, z, WOOD2) end
		P(m, V(w, 3.1, 0.1), cx, 1.6, -6.9, DARKWOOD)
		books(m, x0 + 0.12, -1.5, 0.2, z + 0.05, 1.05, 1.3)
		books(m, -2.35, x1 - 0.1, 1.74, z + 0.05, 1.05, 1.25)
		plant(m, -2.85, 1.74, z + 0.2, 0.55, TEAL)
		P(m, V(0.9, 0.6, 0.8), -1, 0.5, z + 0.1, CORAL)
		trailing(m, -2.95, 3.28, z + 0.1, 0.8, 1.6)
		local top = pile(m, -2.05, 3.28, z, 3)
		duck(m, -2.05, top, z, 0.55, 25)
		-- above it: photos on a string
		swag(m, V(-3.5, 8.0, -6.9), V(-0.4, 8.2, -6.9), 0.35, 8, 0, nil, WOOD)
		for i, c in { rgb(168, 206, 226), rgb(255, 206, 160), rgb(190, 214, 180), rgb(214, 190, 232) } do
			local x, y = -3.75 + i * 0.72, 7.15 + (if i == 1 or i == 4 then 0.1 else -0.05)
			P(m, V(0.56, 0.68, 0.04), x, y, -6.86, WHITE, nil, 0, 0, (i * 47 % 13) - 6)
			P(m, V(0.44, 0.44, 0.05), x, y + 0.06, -6.85, c, nil, 0, 0, (i * 47 % 13) - 6)
		end
	end)
	named(set, "Lamp", -4.25, 1.9, -6.15, function(m)
		can(m, 0.66, 0.14, -4.25, 1.89, -6.15, CREAM)
		can(m, 0.26, 0.9, -4.25, 2, -6.15, CREAM)
		local b = blob(m, V(1, 0.5, 1), -4.25, 2.86, -6.15, rgb(255, 222, 156), M.Neon)
		b.Name = "Bulb"
		local s = blob(m, V(1.6, 1.1, 1.6), -4.25, 3.12, -6.15, rgb(255, 158, 120))
		s.Name, s.Transparency = "Shade", 0.12
		for i = 0, 5 do blob(m, V(0.26, 0.26, 0.26), -4.25 + math.sin(i * 1.05) * 0.66, 3.3, -6.15 + math.cos(i * 1.05) * 0.66, CREAM) end
		for _, p in m:GetChildren() do p.CastShadow = false end
		light(m, -4.25, 3.3, -5.3, rgb(255, 184, 112), 14, 0.9, true)
	end)
	named(set, "FairyLights", -7, 10, -6.8, function(m)
		local cols = { rgb(255, 186, 92), rgb(255, 160, 84), rgb(255, 204, 120) }
		local pts = { -13.8, -10.6, -7.4, -4, -2, -0.45 }
		for i = 1, #pts - 1 do
			swag(m, V(pts[i], roofY(pts[i]) - 0.5, -6.8), V(pts[i + 1], roofY(pts[i + 1]) - 0.5, -6.8), 0.3, if i < 4 then 7 else 4, 0.24, cols, rgb(90, 110, 110))
		end
		for i = 0, 2 do -- and along the left slope to the front
			swag(m, V(-13.7, 7.1, -6.8 + i * 4), V(-13.7, 7.1, -2.8 + i * 4), 0.4, 7, 0.24, cols, rgb(90, 110, 110))
		end
		light(m, -9.5, 6.4, -2.6, rgb(255, 190, 120), 10, 0.22)
		light(m, -3, 8.2, -2.8, rgb(255, 190, 120), 10, 0.22)
	end)
	named(set, "PaperLantern", -5, 12.2, 2.2, function(m) -- hangs from the ridge and lights the front of the room
		rod(m, V(-5, 9.9, 2.2), V(-5, 12.3, 2.2), 0.06, IRON)
		blob(m, V(2, 1.8, 2), -5, 9, 2.2, rgb(232, 160, 92), M.Neon)
		for i = -2, 2 do local d = 2.04 * math.sqrt(1 - (i * 0.36 / 0.92) ^ 2) can(m, d, 0.04, -5, 8.98 + i * 0.36, 2.2, rgb(236, 176, 120)) end
		for _, p in m:GetChildren() do p.CastShadow = false end
		light(m, -5, 7.6, 2.2, rgb(255, 206, 150), 17, 0.5, true)
	end)
	task.wait()

	named(set, "Jar", -1.15, 3.28, -6.1, function(m)
		local g = can(m, 1.05, 1.35, -1.15, 3.28, -6.1, rgb(214, 236, 244))
		g.Transparency, g.CastShadow = 0.72, false
		can(m, 0.86, 0.16, -1.15, 4.62, -6.1, WOOD2)
		local tag = P(m, V(0.66, 0.34, 0.04), -1.15, 4.05, -5.56, CREAM, nil, 0, 180, 0)
		text(gui(tag, "Front", 150), "TICKET", 50, 26, 92, 46, rgb(112, 72, 58))
	end)
	for k = 1, 6 do
		named(set, "Coins" .. k, -1.15, 3.28, -6.1, function(m)
			for i = 1, 5 do
				local a = i * 1.257 + k
				P(m, V(0.07, 0.34, 0.34), -1.15 + math.cos(a) * 0.27, 3.36 + (k - 1) * 0.15 + (i % 2) * 0.06, -6.1 + math.sin(a) * 0.27, if i % 3 == 0 then rgb(255, 222, 120) else rgb(244, 188, 74), M.Metal, rnd(-14, 14), 0, 90 + rnd(-14, 14), "Cylinder")
			end
		end, true)
	end
	named(set, "Calendar", -2.35, 5.5, -6.9, function(m)
		P(m, V(1.5, 0.3, 0.16), -2.35, 6.42, -6.88, CORAL)
		P(m, V(1.5, 1.7, 0.08), -2.35, 5.5, -6.9, rgb(240, 228, 210))
		local p = P(m, V(1.44, 1.6, 0.06), -2.35, 5.48, -6.83, WHITE, nil, 0, 180, 0)
		p.Name = "Page"
		local g = gui(p, "Front", 100)
		box(g, 72, 22, 144, 44, CORAL)
		text(g, "MARCH", 72, 22, 124, 32, WHITE).Name = "Month"
		text(g, "12", 72, 100, 120, 92, rgb(74, 62, 84)).Name = "Day"
	end)
	group(set, "Clock", function(m)
		disk(m, 1.9, 0.2, -1.75, 9.6, -6.88, YELLOW)
		disk(m, 1.6, 0.24, -1.75, 9.6, -6.86, CREAM)
		for i = 0, 11 do local a = rad(i * 30) P(m, V(0.07, if i % 3 == 0 then 0.24 else 0.13, 0.05), -1.75 + math.sin(a) * 0.66, 9.6 + math.cos(a) * 0.66, -6.73, IRON, nil, 0, 0, -i * 30) end
		for _, k in { -1, 1 } do blob(m, V(0.6, 0.5, 0.3), -1.75 + k * 0.6, 10.5, -6.86, YELLOW, nil, 0, 0, -k * 35) end
		for _, h in { { "HourHand", 0.42, 0.11, -6.69 }, { "MinuteHand", 0.62, 0.07, -6.64 } } do
			named(m, h[1], -1.75, 9.6, h[4], function(n) P(n, V(h[3], h[2], 0.04), -1.75, 9.6 + h[2] / 2 - 0.06, h[4], if h[1] == "HourHand" then IRON else CORAL) end)
		end
		m.HourHand:PivotTo(m.HourHand:GetAttribute("Here") * A(0, 0, rad(-270)))
		disk(m, 0.16, 0.1, -1.75, 9.6, -6.64, IRON)
	end)
	task.wait()

	group(set, "Left", function(m) -- tall shelf, desk corner and posters on the left wall, the mess
		local function wall(z, fn) at(C(-13.9, 0, z) * A(0, rad(90), 0), fn) end -- here +Z comes out of the left wall
		wall(0.4, function()
			for _, y in { 0.12, 1.7, 3.3, 4.9 } do P(m, V(3.2, 0.16, 1.2), 0, y, 0.62, WOOD2) end
			for _, x in { -1.6, 1.6 } do P(m, V(0.16, 5, 1.2), x, 2.5, 0.62, WOOD2) end
			P(m, V(3.2, 5, 0.1), 0, 2.5, 0.08, DARKWOOD)
			books(m, -1.45, 0.5, 0.2, 0.62, 0.95, 1.35)
			books(m, -0.6, 1.45, 1.78, 0.62, 0.95, 1.35)
			books(m, -1.45, 0.2, 3.38, 0.62, 0.95, 1.3)
			P(m, V(0.8, 0.9, 0.8), 1, 0.65, 0.62, YELLOW)
			plant(m, -1.05, 1.78, 0.7, 0.7, YELLOW)
			P(m, V(0.95, 0.95, 0.95), 0.9, 3.9, 0.62, rgb(120, 180, 206), nil, 0, 0, 0, "Ball") -- a globe
			blob(m, V(0.5, 0.6, 0.97), 0.8, 3.95, 0.63, LEAF[1])
			trailing(m, -1, 4.98, 0.62, 1, 2)
			plant(m, 0.9, 4.98, 0.6, 0.9, CORAL)
		end)
		local function poster(z, y, w, h, rot, draw)
			wall(z, function()
				local p = P(m, V(w, h, 0.05), 0, y, 0.06, WHITE, nil, 0, 180, rot)
				draw(gui(p, "Front", 60), w * 60, h * 60)
			end)
		end
		poster(-3.2, 4.9, 2, 2.7, 3, function(g, w, h) -- a cloud that likes the rain
			box(g, w / 2, h / 2, w, h, rgb(120, 140, 196))
			for _, k in { { 0, 0, 80, 40 }, { -18, -14, 44, 44 }, { 16, -18, 52, 52 } } do box(g, w / 2 + k[1], 66 + k[2], k[3], k[4], WHITE, true) end
			for i = 0, 7 do box(g, 20 + i * 12, 100 + (i * 29 % 22), 4, 14, rgb(200, 224, 255), true) end
			text(g, "NICE WEATHER", w / 2, h - 22, w - 14, 24, YELLOW)
		end)
		poster(-5.6, 5, 1.7, 2.2, -4, function(g, w, h)
			box(g, w / 2, h / 2, w, h, rgb(255, 212, 124))
			box(g, w / 2, 56, 60, 60, CORAL, true)
			box(g, w / 2, 92, w, 30, TEAL)
			text(g, "THE PUDDLES", w / 2, h - 16, w - 10, 20, rgb(84, 54, 70))
		end)
		-- coat hooks with a yellow raincoat and a scarf
		wall(3.9, function()
			P(m, V(2.4, 0.3, 0.16), 0, 5.6, 0.12, WOOD2)
			P(m, V(1.5, 2.6, 0.5), -0.4, 4.1, 0.4, YELLOW, M.Fabric)
			blob(m, V(1.5, 0.9, 0.7), -0.4, 5.3, 0.4, YELLOW, M.Fabric)
			P(m, V(0.4, 2.7, 0.24), 0.85, 4.2, 0.3, CORAL, M.Fabric)
		end)
		-- between the bed's foot and the left wall
		plant(m, -13.1, 0, -6.1, 1.6, TEAL, true)
		-- clothes, socks, books, mug and headphones on the floor at the left
		for _, c in { { -12.2, -1.9, CORAL, 20 }, { -11.7, -1.6, rgb(150, 196, 200), 75 }, { -12.4, -1.3, YELLOW, 130 } } do blob(m, V(1.5, 0.55, 0.95), c[1], 0.2, c[2], c[3], M.Fabric, 4, c[4], 5) end
		for _, s in { { -10.1, 2.6, 30 }, { -9.4, 3.1, 100 } } do -- socks
			P(m, V(0.34, 0.16, 0.9), s[1], 0.08, s[2], CREAM, M.Fabric, 0, s[3], 0)
			P(m, V(0.36, 0.18, 0.2), s[1], 0.09, s[2], CORAL, M.Fabric, 0, s[3], 0)
		end
		local top = pile(m, -11.9, 0, 2.5, 5, 20)
		can(m, 0.5, 0.55, -11.9, top, 2.5, LILAC)
		pile(m, -11.5, 0, 4.2, 2, -30)
		for i = 1, 4 do P(m, V(0.3, 0.3, 0.3), -11 + i * 0.5, 0.15, 1.2 + (i * 31 % 9) * 0.16, WHITE, nil, i * 40, i * 20, 0) end -- paper balls
	end)
	group(set, "Rug", function(m)
		for i, c in { { 6.4, LILAC }, { 5.7, CREAM }, { 4.3, rgb(255, 214, 130) }, { 3, CREAM }, { 1.8, LILAC } } do can(m, c[1], 0.05 + i * 0.012, -6.9, 0, 0.9, c[2], M.Fabric).CastShadow = false end
	end)
	named(set, "LowTable", -2.7, 0, 1.5, function(m)
		for _, k in { -0.55, 0, 0.55 } do can(m, 1.7, 0.18, -2.7 + k, 1.05, 1.5, WOOD2) end
		for _, a in { -0.85, 0.85 } do for _, b in { -0.45, 0.45 } do can(m, 0.22, 1.05, -2.7 + a, 0, 1.5 + b, WOOD) end end
	end, true)
end

---------------------------------------------------------------- 101_Wall
local function sharedWall(set)
	local n = P(set, V(0.3, 11, 12.3), -0.15, 5.5, -1.15, WALLPAPER)
	local t = P(set, V(0.3, 11, 12.3), 0.15, 5.5, -1.15, rgb(252, 244, 230))
	n.Name, t.Name = "NellSide", "TaviSide"
	P(n, V(0.08, 2.6, 12.2), -0.33, 1.3, -1.15, PANEL)
	P(n, V(0.2, 0.2, 12.2), -0.37, 2.66, -1.15, WOOD2)
	local k = 0
	for z = -6, 4.4, 0.8 do for y = 3.4, 10.6, 0.8 do k += 1 if k % 2 == 0 then blob(n, V(0.02, 0.26, 0.15), -0.305, y, z, rgb(132, 168, 196)) end end end
	local function frame(y, z, w, h, col, inner) P(n, V(0.1, h, w), -0.35, y, z, col) P(n, V(0.1, h - 0.3, w - 0.3), -0.39, y, z, inner) end
	frame(6.6, -3.6, 1.6, 2, WOOD2, rgb(168, 206, 226))
	frame(5.6, -1.9, 1.1, 1.3, YELLOW, rgb(255, 206, 190))
	frame(7.5, -1.8, 1.2, 1.2, CREAM, rgb(190, 214, 180))
	P(n, V(0.34, 11, 0.2), -0.16, 5.5, 5.08, WOOD2)
	-- his side: white boards, turquoise rail, a few shells
	for i = 1, 13 do P(t, V(0.04, 0.05, 12.2), 0.31, i * 0.82, -1.15, rgb(222, 206, 186)) end
	P(t, V(0.16, 0.24, 12.2), 0.36, 2.9, -1.15, rgb(84, 190, 190))
	P(t, V(0.16, 0.3, 12.2), 0.36, 0.15, -1.15, rgb(84, 190, 190))
	for i, c in { rgb(255, 186, 166), rgb(255, 236, 210), rgb(255, 206, 140) } do blob(t, V(0.14, 0.5, 0.5), 0.36, 6.4 + (i % 2) * 0.5, -4 + i * 0.8, c) end
	P(t, V(0.34, 11, 0.2), 0.16, 5.5, 5.08, rgb(84, 190, 190))
	P(set, V(0.9, 0.25, 12.6), 0, 11.1, -1.15, CREAM)
end

local function street(set) end
local function nellRoof(set) end

---------------------------------------------------------------- build
local SS = game:GetService("ServerStorage")
local sets = SS:FindFirstChild("Sets") or Instance.new("Folder")
sets.Name, sets.Parent = "Sets", SS
local log = {}
for i, s in { { "101_Street", 2100, street }, { "101_NellRoom", 2900, nellRoom }, { "101_Wall", 2900, sharedWall }, { "101_NellRoof", 2300, nellRoof } } do
	if ONLY and not ONLY[s[1]] then continue end
	local t, m = os.clock(), Instance.new("Model")
	m.Name, R, O = s[1], Random.new(100 + i), C(s[2], 0, 0)
	s[3](m)
	while sets:FindFirstChild(s[1]) do sets[s[1]]:Destroy() end
	m.Parent = sets
	local parts = 0
	for _, d in m:GetDescendants() do if d:IsA("BasePart") then parts += 1 end end
	table.insert(log, `{s[1]}: {parts} parts, {math.round((os.clock() - t) * 10) / 10} s`)
	task.wait()
end
return table.concat(log, "\n")
