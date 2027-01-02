-- Builds episode 101's sets on Nell's side in ServerStorage.Sets: 101_Street, 101_NellRoom, 101_Wall, 101_NellRoof.
--
-- LIST OF EVERYTHING THAT MOVES, HIDES OR LIGHTS UP (world coordinates; turn 0 faces +Z)
-- Every named piece is a Model (only the Puddles are parts). Its attribute `Here` is its pivot as it should stand, and one rule works for all of them:
--   show   p:PivotTo(p:GetAttribute("Here"))          hide   p:PivotTo(p:GetAttribute("Here") - Vector3.new(0, 200, 0))
--   move   p:PivotTo(p:GetAttribute("Here") + offset)  turn   p:PivotTo(p:GetAttribute("Here") * CFrame.Angles(...))
-- "hidden" below means: it starts 200 studs under the set. Never set Transparency; some pieces are half clear.
-- Lights off: in the piece, Light.Enabled = false, and its Neon parts to SmoothPlastic. Nothing else gives light in the room.
--
-- 101_Street  (x 2087 to 2113, road x 2097 to 2104, pavement and road both y = 0; looks: rain by day, starry or cosy for New Year)
--   Umbrellas      24 people in raincoats under umbrellas, Models U1 to U24, pivot at the feet. Hide the whole Model for every other shot.
--                  Made to be seen from above or from far; their faces are only two dots. Walk them with PivotTo(Here + ...).
--   NellWindow     her lit window, glass at (2090, 16.8, -12.1), facing +Z. Floor behind it y 12.6: she stands at (2090.3, 12.6, -13.7) turn 15.
--                  Part Glass is the pane, 5 x 5.2. It does not open.
--   PotatoReflection  hidden. The potato in sunglasses, mirrored faintly in that glass, at (2091.6, 16.4, -12).
--   Bus            Here (2100.4, 0, -80), front to +Z, waiting beyond the arch where you see it small. 5.2 wide, 10.4 high, 10.6 long.
--                  Drive: PivotTo(CFrame.new(2100.4, 0, z)); free lane from z -80 to +20 (the street ends there; no camera may look towards +Z); its side passes 1.5 from someone at the stop.
--                  Passenger: sits at the bus pivot * CFrame.new(0.4, 0.9, -0.4), facing forward; legs are inside the floor and do not show.
--   LampPost       (2096, 0, -2), 9.4 high, post 0.42 thick, two flower baskets at y 6.5. Shake it with small turns round its foot.
--   NewYear        hidden. Bunting, string lights, paper lanterns, banner HAPPY NEW YEAR, lights. One Model.
--   Puddles        parts Puddle1 to Puddle8; centres x, z: 2101.2, 1.4 | 2093.8, 2.4 | 2106.6, 2 | 2098.8, -9 | 2102.2, -19 | 2093.6, -24 | 2100.2, -33 | 2099.4, 9
--   Not moving: BusStop (sign GREYWICK at (2105, 9.8, -1.7), bench seat 1.5 high at x 2106.4 to 2111, z -5.5, facing +Z), Lamps, Houses, Ground
--                  (the street stands upside down under the half clear road: that is the wet reflection. It does not mirror people.)
--
-- 101_NellRoom  (x 2886 to 2899.7, back wall z -7, open at z 6; ridge 13 high at x 2896. Looks: cosy at night, rain by day)
--   Bed: mattress x 2888 to 2894.8, z -6.9 to -2.7, top y 1.73, head end at the right (x 2894.9). Free floor x 2894.6 to 2899.7, z -5 to 5,
--        and the rug in front of the bed, centre (2893.1, 0, 0.9), 6.4 wide.
--   Pillow         (2893.65, 1.73, -4.8), 1.7 x 2.7 x 0.62. Blanket (2890.4, 1.73, -4.8) flat patchwork. 
--   BlanketOver    hidden. The lump, middle (2892.4, 1.7, -4.6). Hide Blanket when it shows. Sitting at z -4.7 she is covered; at z -3.5 her face looks out.
--   Lamp           (2895.75, 1.9, -6.15), part Bulb and a light. FairyLights, PaperLantern (hangs at (2895, 9, 2.2)): the other two light sources.
--   SkyNight, SkyDay (hidden)  behind the window; show one. In Panel.Gui the frame Moon or Sun can travel: .Position = UDim2.fromOffset(x, y),
--                  x 30 to 450 (right to left is 450 to 30), y 60 to 200.
--   Rain           Rain.Glass.Gui has 54 frames Drop. At time t: d.Position = UDim2.fromScale(d:GetAttribute("X"), (d:GetAttribute("Y") + t * d:GetAttribute("Speed")) % 1.3 - 0.15)
--   Clock          centre (2898.25, 9.6), Models HourHand and MinuteHand inside it. Here is twelve o'clock:
--                  PivotTo(Here * CFrame.Angles(0, 0, -math.rad(degrees))). It starts at nine.
--   Calendar       (2897.65, 5.5, -6.9). Text of Page.Gui.Month and Page.Gui.Day.
--   Jar            (2898.85, 3.28, -6.1), open at the top, y 4.6. Coins1 to Coins6, hidden: show them one after another, they add up.
--   LowTable       hidden. (2897.3, 0, 1.5), 2.8 x 1.7, top y 1.78. She sits behind it at z -0.9 with her legs under it.
--
-- 101_Wall  (shared wall, x 2899.7 to 2900.3, z -7.3 to 5, y 0 to 11): parts NellSide and TaviSide, pictures and rails are their children.
--   Leave the set out of a shot, or hide the whole Model with the same rule, when the wall turns into sea.
--
-- 101_NellRoof  (floor y 0, x 2292 to 2308, z -6.5 to 9; looks: starry)
--   RoofDoor       pivot is the hinge (2302.8, 0, 4.5). Here is closed. Opens outward to -Z: PivotTo(Here * CFrame.Angles(0, math.rad(0 to 110), 0)).
--   Lantern        on the crate (2304.1, 1.3, -2.8), with a light. StringLights: bulbs on wires, with two lights.
--   Not moving: Bench (seat 1.5 high, x 2296.8 to 2303.2, z -3.8 to -2.2, facing -Z), Hut, Things (chimneys, tank, washing, cat), Town.
--                  The wall at the front is 1.7 high at z -7.3. Open sky above everything for the fireworks; best place (2300, 24 to 40, -90).
--
-- SHOTS: camera = look-at = fov, then the person (feet x, y, z, turn). Sitting: feet given for the unbent body, so the seat meets the legs.
--    1  start 2100,24,8 = 2099,4,-8 = 50 (crowd from above), past 2097,20,4, end 2095,17.5,-3 = 2090.6,16.9,-13 = 40; stands 2089.7, 12.6, -13.9, turn 15; PotatoReflection shown at the end
--    2  2104.9,4.8,12 = 2104.9,5.8,-3 = 46; stands 2107, 0, -3.4, turn -10; Bus drives from z -40 to +20 and passes at the left edge, close to the camera
--    3  2893,5,14 = 2893,4.8,0 = 45; runs in from 2898.5, 0, 3, jumps on the bed at 2892, 1.73, -4.8
--    9  2892.8,4.4,5.5 = 2892.8,4.3,-4 = 46; sits on the edge of the bed 2892.6, -0.1, -3.4, turn 5.    
--   10  2893.6,7.6,1.5 = 2892.6,2.4,-5 = 50, or as 9; lies with the head on the Pillow at x 2893.8, feet to -X, middle of the body 2891.9, 2.3, -4.8
--   13  2893.4,3.6,0.6 = 2893.4,4,-6 = 56 (pillow below, window above); the phone lies at 2893.5, 2.5, -4.4; swap SkyDay and SkyNight
--   14  bus: 2104.8,5.4,6.2 = 2100.4,5.1,2 = 42 with Bus at z 2 (she sits 2100.8, 0.9, 1.6); rain: camera of 23, she walks at 2102.5, 0, 2;
--       lamp post: 2098.8,4.9,5 = 2096.3,5,-2.8 = 44, she comes from behind it towards the camera along x 2096.1 and stops at z -2.9
--   16  2892.6,4.6,7.5 = 2892.6,4,-4 = 45; sits 2892.4, -0.1, -3.5 (face looks out) or 2892.4, -0.4, -4.7 with the arms close to the body (hidden); BlanketOver shown, Blanket hidden
--   19, 26, 27, 33, 38, 39, 40, 41  both homes: 2900,5,26 = 2900,5,0 = 45; she sits on the floor 2897.3, -1.5, -0.4, turn 10 (39: z -0.9, LowTable shown; 41: stands 2896.8, 0, 0.5)
--       39 and 40 closer: 2897.2,3.9,10 = 2897.2,4,0 = 45
--   20  2895.4,3.6,6.5 = 2897,2.8,-0.8 = 45; 36 the same with fov 36; sits as in 19
--   21, 22  2893.4,3.2,8.5 = 2893.2,2.9,-1 = 45; falls from the bed edge to the rug, sits 2893.3, -1.5, -0.4, turn 10
--   23  2101,5.5,17 = 2104.5,5,-3 = 50; dances on the road round 2102.5, 0, 2; people at the stop x 2106.8 to 2109.5, 0, -3.2
--   45  2100.4,4.6,12 = 2100.4,6.4,-4 = 50, going backwards before her; she runs along x 2100.4 from z -12 to +4, turn 0; NewYear shown, Umbrellas hidden
--   46  2303.6,4.6,-5 = 2304.6,4.4,5 = 50; she comes out of the door from 2304.7, 0, 6 to z 1, turn 180. The town: 2300,6,8 = 2300,6,-20 = 55
--   51  2299.6,4,-9.6 = 2299.7,4.6,-3 = 45; sits on the bench 2299.6, -0.2, -2.9, turn 180 (the camera floats outside the wall). From behind: as the town in 46
-- Drawn surfaces (window sky, signs, calendar, PotatoReflection) stay blank the first time the camera looks at them, even 3 s after the set
-- came in; the second picture from the same place has them. So let the camera look at the place once before you film.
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
	local p = P(par, V(8, 8, 0.1), -6.4, 6.4, -8.9, if night then rgb(30, 36, 76) else rgb(140, 160, 186), M.Neon, 0, 180, 0)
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
			P(m, V(2.5, 3.3, 0.2), x, -4.2, 6.27, rgb(216, 112, 50), M.Neon)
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
	named(set, "BlanketOver", -7.6, 1.7, -4.6, function(m)
		blob(m, V(5.8, 6.2, 4), -7.6, 2.6, -4.6, LILAC, M.Fabric)
		for i = 0, 15 do -- the hem lies in folds on the mattress
			local a = rad(i * 22.5)
			blob(m, V(1.5, 0.8 + 0.3 * (i % 2), 1.3), -7.6 + math.cos(a) * 2.7, 1.9, -4.6 + math.sin(a) * 1.85, if i % 2 == 0 then LILAC else rgb(178, 156, 222), M.Fabric, 0, -i * 22.5, 0)
		end
		for i, c in { YELLOW, CREAM, CORAL, rgb(150, 196, 200), CREAM, YELLOW, CORAL } do -- patches
			local yaw, up = rad(-70 + i * 21), rad(12 + (i * 37 % 60))
			local d = V(math.sin(yaw) * math.cos(up), math.sin(up), math.cos(yaw) * math.cos(up))
			local pos = V(-7.6, 2.6, -4.6) + V(d.X * 2.86, d.Y * 3.06, d.Z * 1.96)
			local nrm = V(d.X / 2.9, d.Y / 3.1, d.Z / 2).Unit
			local p = P(m, V(0.66, 0.66, 0.1), 0, 0, 0, c, M.Fabric)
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
		local b = blob(m, V(1, 0.5, 1), -4.25, 2.86, -6.15, rgb(240, 150, 84), M.Neon)
		b.Name = "Bulb"
		local s = blob(m, V(1.6, 1.1, 1.6), -4.25, 3.12, -6.15, rgb(255, 158, 120))
		s.Name, s.Transparency = "Shade", 0.12
		for i = 0, 5 do blob(m, V(0.26, 0.26, 0.26), -4.25 + math.sin(i * 1.05) * 0.66, 3.3, -6.15 + math.cos(i * 1.05) * 0.66, CREAM) end
		for _, p in m:GetChildren() do p.CastShadow = false end
		light(m, -4.25, 3.3, -5.3, rgb(255, 184, 112), 14, 0.9, true)
	end)
	named(set, "FairyLights", -7, 10, -6.8, function(m)
		local cols = { rgb(236, 134, 58), rgb(230, 116, 56), rgb(240, 150, 74) }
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
		blob(m, V(2, 1.8, 2), -5, 9, 2.2, rgb(226, 130, 66), M.Neon)
		for i = -2, 2 do local d = 2.04 * math.sqrt(1 - (i * 0.36 / 0.92) ^ 2) can(m, d, 0.04, -5, 8.98 + i * 0.36, 2.2, rgb(236, 176, 120)) end
		for _, p in m:GetChildren() do p.CastShadow = false end
		light(m, -4.2, 6.8, 4.6, rgb(255, 210, 160), 17, 0.75, true) -- forward of the lantern, so that it lights faces
	end)
	task.wait()

	named(set, "Jar", -1.15, 3.28, -6.1, function(m)
		local g = can(m, 1.05, 1.35, -1.15, 3.28, -6.1, rgb(214, 236, 244))
		g.Transparency, g.CastShadow = 0.72, false
		can(m, 1.12, 0.14, -1.15, 4.5, -6.1, rgb(214, 236, 244)).Transparency = 0.5 -- rim; there is no lid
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
		for _, k in { -0.55, 0.55 } do can(m, 1.7, 0.18, -2.7 + k, 1.6, 1.5, WOOD2) end
		P(m, V(1.1, 0.17, 1.7), -2.7, 1.69, 1.5, WOOD2)
		for _, a in { -1.1, 1.1 } do for _, b in { -0.4, 0.4 } do can(m, 0.22, 1.6, -2.7 + a, 0, 1.5 + b, WOOD) end end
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
	P(set, V(0.62, 1.5, 12.4), 0, -0.77, -1.1, WOOD2) -- closes the slit between the two floors
	set.WorldPivot = O
	set:SetAttribute("Here", O)
end

---------------------------------------------------------------- 101_Street
local LIT = { rgb(226, 118, 48), rgb(232, 132, 62), rgb(214, 102, 44) }
local SLATE = { rgb(78, 84, 122), rgb(92, 86, 124), rgb(70, 92, 118), rgb(104, 88, 112) }
local HOUSE = { rgb(128, 156, 184), rgb(176, 150, 176), rgb(204, 190, 184), rgb(120, 168, 172), rgb(204, 156, 148), rgb(150, 160, 204), rgb(222, 200, 168) }

-- In these, x runs along the wall, y up, +z out into the street.
local function pane(m, x, y, w, h, fine, lit, trim)
	local glass = P(m, V(w, h, 0.12), x, y + h / 2, 0.04, if lit then pick(LIT) else rgb(74, 96, 136), if lit then M.Neon else nil)
	if not lit then glass.Reflectance = 0.15 end
	if fine then
		P(m, V(w + 0.4, 0.24, 0.3), x, y + h + 0.1, 0.1, trim)
		P(m, V(w + 0.7, 0.24, 0.5), x, y - 0.1, 0.2, trim)
		P(m, V(w + 0.4, h, 0.08), x, y + h / 2, 0.02, trim)
		P(m, V(0.12, h, 0.2), x, y + h / 2, 0.08, trim)
		P(m, V(w, 0.12, 0.2), x, y + h * 0.6, 0.08, trim)

	else
		P(m, V(w + 0.4, h + 0.4, 0.08), x, y + h / 2, 0.02, trim)
		P(m, V(0.14, h, 0.16), x, y + h / 2, 0.06, trim)
	end
end
local function flowers(m, x, y, w)
	P(m, V(w, 0.45, 0.6), x, y, 0.55, WOOD)
	local c = pick({ CORAL, LILAC, YELLOW, rgb(255, 176, 196) })
	local n = math.floor(w / 0.58)
	for i = 0, n do blob(m, V(0.74, 0.54, 0.62), x - w / 2 + 0.16 + i * (w - 0.32) / n, y + 0.36 + rnd(-0.06, 0.1), 0.6, if i % 2 == 0 then c else LEAF[i % 3 + 1]) end
end
local function gable(m, w, d, y, h, col, roof) -- pointed end towards the street
	for s = -1, 1, 2 do
		P(m, V(d, h, w / 2), s * w / 4, y + h / 2, -d / 2, col, nil, 0, -s * 90, 0, "Wedge")
		local len = math.sqrt(h * h + w * w / 4) + 0.9
		local ang = math.deg(math.atan2(h, w / 2))
		local nx, ny = math.sin(rad(ang)), math.cos(rad(ang))
		P(m, V(len, 0.45, d + 1.2), s * (w / 4 + nx * 0.22 + math.cos(rad(ang)) * 0.25), y + h / 2 + ny * 0.22 - math.sin(rad(ang)) * 0.25, -d / 2 + 0.2, roof, nil, 0, 0, -s * ang)
	end
end
local function sign(m, s, x, y, w, h, col, ink)
	P(m, V(w + 0.3, h + 0.3, 0.3), x, y, 0.2, WOOD2)
	text(gui(P(m, V(w, h, 0.34), x, y, 0.22, col, nil, 0, 180, 0), "Front", 50), s, w * 25, h * 25, w * 46, h * 40, ink or CREAM)
end
local function shop(m, w, name, c1, c2, goods)
	P(m, V(w - 0.6, 7.6, 0.3), 0, 3.8, 0.05, c1)
	local ww = w - 4.6
	P(m, V(ww + 0.5, 4.4, 0.2), -1.6, 3.4, 0.2, CREAM)
	P(m, V(ww, 3.9, 0.2), -1.6, 3.4, 0.27, LIT[2], M.Neon)
	P(m, V(ww, 0.14, 0.5), -1.6, 2.6, 0.45, WOOD)
	for i = 0, math.floor(ww / 0.8) - 1 do goods(m, -1.6 - ww / 2 + 0.5 + i * 0.8, 1.5, i) goods(m, -1.6 - ww / 2 + 0.5 + i * 0.8, 2.68, i + 1) end
	for i = 1, 2 do P(m, V(0.14, 3.9, 0.24), -1.6 - ww / 2 + i * ww / 3, 3.4, 0.33, CREAM) end
	local dx = w / 2 - 1.9
	P(m, V(2.6, 6.2, 0.2), dx, 3.1, 0.2, CREAM)
	P(m, V(2.1, 5.8, 0.24), dx, 2.9, 0.26, c2)
	P(m, V(1.4, 2.6, 0.2), dx, 4.1, 0.34, LIT[1], M.Neon)
	P(m, V(0.24, 0.24, 0.24), dx - 0.75, 2.6, 0.45, YELLOW, nil, 0, 0, 0, "Ball")
	sign(m, name, 0, 7.8, w - 2, 1.1, c2)
	local n = math.floor(w / 0.9) -- striped awning with round ends
	for i = 1, n do
		local x, c = -w / 2 + (i - 0.5) * w / n, if i % 2 == 0 then CREAM else c1:Lerp(CORAL, 0.55)
		P(m, V(w / n, 0.14, 2.6), x, 6.3, 1.3, c, nil, 24, 0, 0)
		disk(m, w / n, 0.12, x, 5.72, 2.5, c)
	end
end
local GOODS = {
	bread = function(m, x, y) blob(m, V(0.62, 0.42, 0.4), x, y + 0.2, 0.5, rgb(206, 128, 66)) end,
	book = function(m, x, y, i) for k = -1, 1 do P(m, V(0.2, 0.7 - 0.1 * ((i + k) % 2), 0.3), x + k * 0.23, y + 0.35, 0.5, BOOK[(i * 3 + k) % 9 + 1]) end end,
	tea = function(m, x, y, i) blob(m, V(0.56, 0.5, 0.4), x, y + 0.25, 0.5, BOOK[i % 9 + 1]) P(m, V(0.14, 0.14, 0.14), x, y + 0.54, 0.5, CREAM) end,
	sock = function(m, x, y, i) P(m, V(0.24, 0.7, 0.2), x, y + 0.45, 0.5, BOOK[i * 2 % 9 + 1]) P(m, V(0.44, 0.24, 0.2), x + 0.1, y + 0.14, 0.5, BOOK[i * 2 % 9 + 1]) end,
	brolly = function(m, x, y, i) P(m, V(0.34, 0.9, 0.3), x, y + 0.45, 0.5, BOOK[i % 9 + 1], nil, 0, 0, 6) end,
}
-- A narrow house with its front at z = 0. o: w, floors, fine, col, roof, shop = {name, c1, c2, goods}
local function house(m, o)
	local w, fine, d = o.w, o.fine, 7
	local base, h = 9, 9 + o.floors * 5.6
	local trim = CREAM
	P(m, V(w, h, d), 0, h / 2, -d / 2, o.col)
	gable(m, w, d, h, w * 0.72, o.col, o.roof)
	if fine then
		P(m, V(w + 0.2, 0.3, 0.5), 0, base - 0.2, 0.1, trim)
		P(m, V(w + 0.2, 0.3, 0.5), 0, h, 0.1, trim)
	end
	if o.shop then shop(m, w, table.unpack(o.shop)) else
		P(m, V(w, 1.2, 0.3), 0, 0.6, 0.05, o.col:Lerp(IRON, 0.35))
		P(m, V(2.8, 6.4, 0.2), w / 4, 3.2, 0.1, trim)
		P(m, V(2.2, 5.9, 0.24), w / 4, 2.95, 0.16, pick({ CORAL, TEAL, YELLOW, LILAC }))
		pane(m, -w / 5, 2.6, 2.6, 3.4, fine, true, trim)
		if fine then flowers(m, -w / 5, 2.2, 2.8) end
	end
	local n = math.max(2, math.floor(w / 3.4))
	for f = 0, o.floors - 1 do for i = 1, n do
		local x, y = (i - 0.5) * w / n - w / 2, base + 0.9 + f * 5.6
		pane(m, x, y, 1.8, 3.1, fine, rnd(0, 1) < 0.72, trim)
		if fine and rnd(0, 1) < 0.25 then flowers(m, x, y - 0.35, 2.2) end
	end end
	disk(m, 1.7, 0.3, 0, h + w * 0.26, 0.05, trim)
	disk(m, 1.3, 0.3, 0, h + w * 0.26, 0.1, pick(LIT), M.Neon)
	P(m, V(1.1, 4, 1.1), w * 0.28, h + w * 0.5, -d * 0.6, rgb(150, 104, 112))
	for _, k in { -0.25, 0.25 } do can(m, 0.4, 0.6, w * 0.28 + k, h + w * 0.5 + 2, -d * 0.6, CORAL) end
end
local function lantern(m, x, y, z, s) -- a glass lantern, y = its bottom
	P(m, V(0.9, 1.2, 0.9) * s, x, y + 0.7 * s, z, rgb(232, 126, 54), M.Neon)
	P(m, V(1.1, 0.16, 1.1) * s, x, y + 0.06 * s, z, IRON)
	P(m, V(1.3, 0.18, 1.3) * s, x, y + 1.36 * s, z, IRON)
	P(m, V(0.8, 0.26, 0.8) * s, x, y + 1.56 * s, z, IRON)
	for _, a in { -1, 1 } do P(m, V(0.1, 1.3, 1.02) * s, x + a * 0.46 * s, y + 0.7 * s, z, IRON) end
end
local function streetLamp(m, x, z, h)
	can(m, 1, 0.5, x, 0, z, IRON)
	can(m, 0.7, 0.5, x, 0.5, z, IRON)
	can(m, 0.42, h - 1, x, 1, z, IRON)
	can(m, 0.7, 0.2, x, h * 0.72, z, IRON)
	lantern(m, x, h, z, 1.1)
	light(m, x, h - 0.3, z + 0.2, rgb(255, 186, 110), 16, 0.4)
end

local function street(set)
	local houses = Instance.new("Model")
	houses.Name = "Houses"
	local function row(side, x, z, o) at(C(side * x, 0, z) * A(0, rad(-side * 90), 0), function() house(houses, o) end) task.wait() end
	local function H(w, floors, col, roof, shp, fine) return { w = w, floors = floors, col = HOUSE[col], roof = SLATE[roof], shop = shp, fine = fine ~= false } end
	-- the square round the bus stop is wide; behind it the street gets narrow, so that houses show on both sides of an upright picture
	row(1, 13, -6, H(10, 2, 5, 1, { "THE DRY SOCK", TEAL, rgb(60, 96, 120), GOODS.sock }))
	row(1, 12, -16.5, H(10, 3, 1, 2, { "PUDDLE BOOKS", rgb(88, 116, 176), rgb(66, 66, 116), GOODS.book }))
	row(1, 9.5, -27, H(10, 2, 3, 3, { "BUNS & RAIN", CORAL, rgb(150, 76, 84), GOODS.bread }))
	row(1, 8.6, -37, H(9, 3, 4, 4))
	row(1, 8, -46, H(9, 2, 2, 1, { "TEA, AGAIN", rgb(126, 176, 130), rgb(70, 110, 96), GOODS.tea }, false))
	row(1, 7.6, -55.2, H(9, 3, 7, 2, nil, false))
	row(-1, 13, -5.4, H(10, 2, 3, 4, { "UMBRELLAS & SONS", LILAC, rgb(96, 80, 140), GOODS.brolly }))
	row(-1, 9.4, -28, H(10, 3, 5, 3, { "SOUP OF THE DAY", YELLOW, rgb(150, 92, 60), GOODS.tea }))
	row(-1, 8.6, -38, H(9, 2, 6, 2))
	row(-1, 8, -47, H(9, 3, 7, 1, { "DRY CLEANERS", TEAL, rgb(60, 96, 120), GOODS.sock }, false))
	row(-1, 7.6, -56, H(9, 2, 1, 4, nil, false))
	for i, z in { 5.2, 15.6 } do -- beside and behind the camera
		row(1, 13, z, H(10, 2 + i % 2, i + 1, i, nil, i == 1))
		row(-1, 13, z, H(10, 2 + (i + 1) % 2, 7 - i, i + 1, nil, i == 1))
	end

	-- the end of the street: a house with an arch to drive through, and the clock tower behind it
	at(C(0, 0, -61), function()
		local col = HOUSE[1]
		for _, s in { -1, 1 } do P(houses, V(4.5, 13, 5), 0.4 + s * 6.2, 6.5, -2.5, rgb(168, 150, 160)) end
		for i = 0, 8 do -- arch
			local a = math.pi * (i + 0.5) / 9
			P(houses, V(0.9, 1.6, 5.3), 0.4 + math.cos(a) * 4.3, 8.6 + math.sin(a) * 4.3, -2.5, if i % 2 == 0 then CREAM else rgb(206, 190, 184), nil, 0, 0, math.deg(a))
		end
		P(houses, V(17, 7.5, 5), 0.4, 16.8, -2.5, col)
		at(C(0.4, 0, 0), function() gable(houses, 11, 5, 20.4, 7.5, col, SLATE[1]) end)
		for i = -2, 2 do pane(houses, 0.4 + i * 3, 15, 1.8, 3.2, true, true, CREAM) end
		flowers(houses, 0.4, 14.5, 9)
		sign(houses, "MIND YOUR HEAD", 0.4, 13.6, 6.4, 0.9, rgb(66, 66, 116))
		disk(houses, 2, 0.3, 0.4, 23.6, 0.05, CREAM)
		disk(houses, 1.6, 0.3, 0.4, 23.6, 0.1, LIT[2], M.Neon)
	end)
	at(C(-3.2, 0, -96), function()
		P(houses, V(9, 40, 9), 0, 20, 0, rgb(150, 150, 184))
		P(houses, V(10, 0.8, 10), 0, 30, 0, CREAM)
		P(houses, V(10, 0.8, 10), 0, 40, 0, CREAM)
		disk(houses, 7, 0.4, 0, 35, 4.5, IRON)
		disk(houses, 6.2, 0.5, 0, 35, 4.55, rgb(255, 196, 120), M.Neon)
		bar(houses, V(0, 35, 4.95), V(0, 37.4, 4.95), 0.35, IRON, nil, 0.1)
		bar(houses, V(0, 35, 4.95), V(1.5, 34.2, 4.95), 0.4, IRON, nil, 0.1)
		for i = 0, 3 do P(houses, V(10 - i * 2.4, 3, 10 - i * 2.4), 0, 41.9 + i * 3, 0, SLATE[1]) end
		rod(houses, V(0, 52, 0), V(0, 57, 0), 0.3, IRON)
	end)

	-- Nell's house leans out over the pavement on posts, her window looking up the street to the camera
	at(C(-10, 0, -12), function()
		local col, w, d, y0, y1 = rgb(214, 176, 186), 11, 10, 10.4, 22
		P(houses, V(w, 2.2, d), 0, y0 + 1.1, -d / 2, col)
		for _, s in { -1, 1 } do P(houses, V(0.5, y1 - y0, d), s * (w / 2 - 0.25), (y0 + y1) / 2, -d / 2, col) end
		P(houses, V(w, y1 - y0, 0.5), 0, (y0 + y1) / 2, -d + 0.25, col)
		P(houses, V(w, 0.6, d), 0, y1 - 0.2, -d / 2, col)
		for _, s in { -1, 1 } do P(houses, V(w / 2 - 2.5, 9.6, 0.5), s * (w / 4 + 1.25), 17.2, -0.25, col) end
		P(houses, V(5, 1.6, 0.5), 0, 13.4, -0.25, col)
		P(houses, V(5, 2.6, 0.5), 0, 20.7, -0.25, col)
		gable(houses, w, d, y1, 8.4, col, SLATE[2])
		for _, b in { { -5.3, 10.6, -5.3, 22 }, { 5.3, 10.6, 5.3, 22 }, { -5.5, 12.3, 5.5, 12.3 }, { -5.5, 21.8, 5.5, 21.8 }, { -5.2, 12.5, -2.9, 15.4 }, { 5.2, 12.5, 2.9, 15.4 } } do bar(houses, V(b[1], b[2], 0.06), V(b[3], b[4], 0.06), 0.4, WOOD) end
		disk(houses, 2, 0.3, 0, 25, 0.05, CREAM)
		disk(houses, 1.6, 0.3, 0, 25, 0.1, LIT[2], M.Neon)
		flowers(houses, 0, 13.8, 5.4)
		P(houses, V(5.8, 0.3, 0.9), 0, 14.1, 0.2, CREAM)
		P(houses, V(5.8, 0.4, 0.5), 0, 19.6, 0.1, CREAM)
		for _, s in { -1, 1 } do
			P(houses, V(0.4, 5.3, 0.5), s * 2.65, 16.8, 0.1, CREAM)
			P(houses, V(1.5, 5, 0.2), s * 3.7, 16.8, 0.15, TEAL)
			for k = 0, 6 do P(houses, V(1.2, 0.2, 0.1), s * 3.7, 14.9 + k * 0.62, 0.28, TEAL:Lerp(WHITE, 0.25)) end
		end
		for _, x in { -5, 5 } do can(houses, 0.7, 10.4, x, 0, -0.6, WOOD) bar(houses, V(x, 8.4, -0.6), V(x - math.sign(x) * 2, 10.4, -0.6), 0.4, WOOD) end
		P(houses, V(3, 10.4, d), -4, 5.2, -d / 2 - 1, HOUSE[4])
		P(houses, V(8, 10.4, 3), 1.4, 5.2, -d + 1.5, HOUSE[4])
		at(C(1.5, 0, -7), function() shop(houses, 7.6, "LOST & FOUND", rgb(150, 160, 204), rgb(96, 80, 140), GOODS.brolly) end)
		P(houses, V(1.2, 4.5, 1.2), -2.6, 28, -6, rgb(150, 104, 112))
		gull(houses, 0, 30.6, -0.3, 1, -30)
	end)
	named(set, "NellWindow", -10, 12.6, -14.6, function(m) -- the room behind it, like 101_NellRoom
		P(m, V(10, 0.2, 9.2), -10, 12.5, -17, WOOD)
		local paper = rgb(206, 156, 132) -- the lamp's warm light on her wallpaper
		P(m, V(10, 9, 0.2), -10, 17, -21.3, paper)
		for _, s in { -1, 1 } do P(m, V(0.2, 9, 9.2), -10 + s * 4.8, 17, -17, paper) end
		P(m, V(10, 0.2, 9.2), -10, 21.4, -17, CREAM)
		P(m, V(2.6, 0.16, 0.9), -11.6, 17, -20.8, WOOD2)
		books(m, -12.8, -10.6, 17.08, -20.8, 0.8, 1)
		P(m, V(1.5, 2, 0.06), -8, 17.6, -21.15, CORAL, nil, 0, 0, 4)
		blob(m, V(0.9, 0.7, 0.06), -8, 17.9, -21.1, WHITE)
		plant(m, -13.4, 12.6, -19.5, 1.5, TEAL, true)
		can(m, 1.2, 2.2, -7, 12.6, -18.5, WOOD)
		duck(m, -7, 14.8, -18.5, 0.8, 10)
		swag(m, V(-14.5, 20.6, -20.9), V(-10, 20.9, -20.9), 0.4, 6, 0.26, LIT)
		swag(m, V(-10, 20.9, -20.9), V(-5.5, 20.6, -20.9), 0.4, 5, 0.26, LIT)
		for _, s in { -1, 1 } do for i = 0, 2 do P(m, V(5.2, 0.34, 0.34), -10 + s * (2.5 - i * 0.28), 17, -12.75 + 0.06 * (i % 2), if i % 2 == 0 then rgb(255, 212, 124) else rgb(248, 196, 104), nil, 0, 0, 90, "Cylinder") end end
		blob(m, V(1.5, 1.4, 1.5), -7.6, 19.9, -16.5, rgb(255, 176, 100), M.Neon)
		light(m, -11.4, 18, -12.5, rgb(255, 176, 104), 13, 1.6)
		local g = P(m, V(5, 5.2, 0.05), -10, 16.8, -12.1, rgb(226, 236, 250), nil, 0, 180, 0)
		g.Name, g.Transparency, g.CastShadow = "Glass", 0.94, false
		P(m, V(5, 0.14, 0.14), -10, 18.5, -12.3, CREAM)
		P(m, V(0.14, 0.9, 0.14), -10, 19, -12.3, CREAM)
	end)
	named(set, "PotatoReflection", -8.4, 16.4, -12.02, function(m) -- what her phone shows, mirrored faintly in the glass
		local p = P(m, V(1.5, 1.9, 0.02), -8.4, 16.4, -12.02, WHITE, nil, 0, 180, 0)
		p.Transparency, p.CastShadow = 1, false
		local g = gui(p, "Front", 100, 0)
		box(g, 75, 98, 104, 142, rgb(222, 176, 112), true, 0.35)
		box(g, 62, 66, 44, 46, rgb(250, 214, 156), true, 0.5)
		for _, k in { { 44, 130 }, { 104, 120 }, { 86, 148 } } do box(g, k[1], k[2], 8, 6, rgb(150, 100, 60), true, 0.35) end
		for _, s in { -1, 1 } do box(g, 75 + s * 25, 82, 44, 32, rgb(24, 22, 40), 12, 0.12) box(g, 68 + s * 25, 76, 12, 7, WHITE, true, 0.3, -20) end
		box(g, 75, 74, 20, 6, rgb(24, 22, 40), nil, 0.12)
		box(g, 77, 120, 30, 5, rgb(110, 62, 48), true, 0.2, -6)
	end, true)
	task.wait()

	-- wet ground: the road is half clear, and under it stands the street upside down
	group(set, "Ground", function(m)
		local stone = rgb(104, 116, 142)
		for z = 27.5, -100, -7.5 do
			local road = P(m, V(7, 0.3, 7.5), 0.5, -0.15, z, rgb(52, 62, 90))
			road.Transparency, road.Reflectance, road.CastShadow = 0.34, 0.06, false
			for _, s in { -1, 1 } do
				local p = P(m, V(10, 0.3, 7.46), 0.5 + s * 8.5, -0.15, z, stone:Lerp(rgb(84, 98, 128), rnd(0, 0.6)))
				p.Transparency, p.Reflectance, p.CastShadow = 0.16, 0.05, false
				for k = 0, 1 do P(m, V(9.8, 0.02, 0.06), 0.5 + s * 8.6, 0, z - 1.87 + k * 3.75, rgb(74, 84, 112)) end
				P(m, V(0.5, 0.24, 7.4), 0.5 + s * 3.7, -0.02, z, rgb(146, 156, 178))
			end
		end
		for z = 30, -60, -5 do P(m, V(0.24, 0.02, 1.8), 0.5, 0.01, z, rgb(226, 228, 236)) end
		P(m, V(60, 1, 150), 0, -46, -35, rgb(40, 48, 74))
		for _, s in { -1, 1 } do P(m, V(1, 46, 150), s * 20, -23, -35, rgb(48, 56, 84)) end
		P(m, V(60, 46, 1), 0, -23, -106, rgb(60, 68, 100))
		for _, p in houses:GetDescendants() do -- the mirrored street
			if p:IsA("BasePart") and p.Name ~= "LightHolder" and p.Position.Z > -58 and p.Position.Z < 12 and (p.Material == M.Neon or p.Size.X * p.Size.Y * p.Size.Z > 30) then
				local q = p:Clone()
				for _, d in q:GetChildren() do if d:IsA("SurfaceGui") then d:Destroy() end end
				local x, y, z, a, b, c, d, e, f, g, h, i = p.CFrame:GetComponents()
				q.CFrame = C(x, -y - 0.3, z, a, -b, c, -d, e, -f, g, -h, i) * (if p:IsA("WedgePart") then A(0, 0, math.pi) else C())
				q.CastShadow, q.Parent = false, m
			end
		end
	end)
	task.wait()
	group(set, "Puddles", function(m)
		for i, p in { { 1.2, 1.4, 4.6, 3.2 }, { -6.2, 2.4, 3.6, 2.6 }, { 6.6, 2, 3.4, 2.4 }, { -1.2, -9, 4, 2.8 }, { 2.2, -19, 4.4, 2.6 }, { -6.4, -24, 3, 2.2 }, { 0.2, -33, 4, 2.4 }, { -0.6, 9, 4, 3 } } do
for k, o in { { 0, 0, 1 }, { 0.62, 0.3, 0.26 }, { -0.56, 0.42, 0.16 } } do
				local q = P(m, V(0.03, p[4] * o[3], p[3] * o[3]), p[1] + o[1] * p[3], 0.02 + k * 0.004, p[2] + o[2] * p[4], rgb(150, 178, 220), nil, 0, 0, 90)
				local mesh = Instance.new("SpecialMesh")
				mesh.MeshType, mesh.Parent = Enum.MeshType.Cylinder, q
				q.Transparency, q.Reflectance, q.CastShadow, q.Name = 0.72, 0.45, false, "Puddle" .. i
			end
		end
	end)
	houses.Parent = set

	group(set, "BusStop", function(m)
		-- shelter, open to the camera
		for _, p in { { 5, -6.8 }, { 11.3, -6.8 }, { 11.3, -2.6 } } do can(m, 0.26, 8, p[1], 0, p[2], TEAL) end
		for i, r in { { 7.4, 5.4, 0.3 }, { 7, 5, 0.3 }, { 6.2, 4.2, 0.26 } } do P(m, V(r[1], r[3], r[2]), 8.1, 7.9 + i * 0.24, -4.7, if i == 1 then CREAM else TEAL) end
		local back = P(m, V(6.2, 5.6, 0.1), 8.1, 4.2, -6.8, rgb(196, 222, 240))
		back.Transparency, back.CastShadow = 0.7, false
		local side = P(m, V(0.1, 5.6, 4), 11.3, 4.2, -4.7, rgb(196, 222, 240))
		side.Transparency, side.CastShadow = 0.7, false
		for _, y in { 1.4, 7 } do P(m, V(6.4, 0.2, 0.2), 8.1, y, -6.8, TEAL) P(m, V(0.2, 0.2, 4.2), 11.3, y, -4.7, TEAL) end
		-- bench
		for k = 0, 2 do P(m, V(4.6, 0.16, 0.46), 8.7, 1.42, -6 + k * 0.5, WOOD2) end
		P(m, V(4.6, 0.6, 0.16), 8.7, 2.7, -6.4, WOOD2)
		for _, x in { 6.8, 10.6 } do P(m, V(0.2, 1.4, 1.3), x, 0.7, -5.6, IRON) P(m, V(0.16, 1.6, 0.16), x, 2.1, -6.45, IRON) end
		-- the poster of a place where it never rains
		P(m, V(2.5, 3.5, 0.14), 9.4, 4.9, -6.66, CREAM)
		local g = gui(P(m, V(2.2, 3.2, 0.1), 9.4, 4.9, -6.6, WHITE, nil, 0, 180, 0), "Front", 60)
		fade(box(g, 66, 96, 132, 192, WHITE), rgb(120, 206, 240), rgb(196, 236, 244), rgb(255, 226, 170))
		box(g, 92, 46, 44, 44, rgb(255, 220, 90), true)
		box(g, 66, 128, 132, 50, rgb(40, 166, 190))
		box(g, 40, 168, 150, 54, rgb(255, 222, 158), true)
		for i = 0, 4 do box(g, 36 + math.cos(i * 0.9) * 16, 84 + math.sin(i * 0.9) * 8, 40, 10, rgb(70, 150, 96), true, 0, i * 52) end
		box(g, 40, 116, 7, 62, rgb(150, 100, 70), 3, 0, 6)
		text(g, "COSTA LUME", 66, 20, 118, 26, CORAL)
		text(g, "where it never rains", 66, 178, 112, 16, rgb(120, 84, 70))
		-- the sign, clear of the bus
		can(m, 0.3, 10.6, 5, 0, -1.7, IRON)
		can(m, 0.9, 0.4, 5, 0, -1.7, IRON)
		disk(m, 3.5, 0.3, 5, 9.8, -1.7, TEAL)
		disk(m, 3.1, 0.34, 5, 9.8, -1.7, rgb(255, 214, 104))
		for _, f in { 1, -1 } do -- a little umbrella over the name, on both sides
			local b = P(m, V(3, 3, 0.02), 5, 9.8, -1.7 + f * 0.19, WHITE, nil, 0, if f == 1 then 180 else 0, 0)
			b.Transparency, b.CastShadow = 1, false
			local g, blue = gui(b, "Front", 60), rgb(60, 72, 130)
			local top = box(g, 90, 46, 76, 36, blue)
			top.BackgroundTransparency, top.ClipsDescendants = 1, true
			box(top, 38, 36, 76, 72, blue, true)
			for i = 0, 3 do box(top, 9.5 + i * 19, 37, 19, 12, rgb(255, 214, 104), true) end
			box(g, 90, 72, 5, 34, blue)
			box(g, 84, 88, 16, 5, blue, true)
			text(g, "GREYWICK", 90, 116, 168, 42, blue)
		end
		P(m, V(1.2, 0.7, 0.14), 5, 7.6, -1.55, CREAM)
		text(gui(P(m, V(1.1, 0.6, 0.1), 5, 7.6, -1.5, CREAM, nil, 0, 180, 0), "Front", 80), "LATE", 44, 24, 76, 38, IRON)
		P(m, V(4, 0.14, 0.3), 8.1, 7.7, -5.4, rgb(255, 196, 130), M.Neon)
		light(m, 8, 7.2, -3.6, rgb(255, 200, 140), 11, 0.35)
		can(m, 1.1, 1.8, 11.9, 0, -1.6, TEAL) -- bin
		can(m, 1.2, 0.2, 11.9, 1.8, -1.6, IRON)
	end)
	named(set, "LampPost", -4, 0, -2, function(m)
		streetLamp(m, -4, -2, 9.4)
		for _, s in { -1, 1 } do
			bar(m, V(-4, 7.4, -2), V(-4 + s * 1.05, 7.4, -2), 0.12, IRON)
			blob(m, V(1.1, 0.7, 1.1), -4 + s * 1.05, 6.5, -2, LEAF[2])
			for i = 0, 12 do blob(m, V(0.3, 0.26, 0.3), -4 + s * 1.05 + math.cos(i * 2.4) * (0.2 + i * 0.026), 6.8 - i * 0.022, -2 + math.sin(i * 2.4) * (0.2 + i * 0.026), if i % 3 == 0 then YELLOW else CORAL) end
		end
	end)
	group(set, "Lamps", function(m)
		for _, p in { { 5.4, -20 }, { -4.6, -30 }, { 5, -41 }, { -4.6, -52 }, { -9, 10 }, { 9.6, 12 } } do streetLamp(m, p[1], p[2], 9) end
		can(m, 1, 2.4, -10.6, 0, 0.8, CORAL) -- letter box
		blob(m, V(1, 0.6, 1), -10.6, 2.4, 0.8, CORAL)
		P(m, V(0.6, 0.1, 0.1), -10.6, 1.95, 1.28, IRON)
		for _, p in { { -11.6, -2.6 }, { 11.8, -11.4 }, { 7.6, -32 } } do plant(m, p[1], 0, p[2], 1.8, pick({ CORAL, LILAC, YELLOW }), true) end
	end)
	task.wait()

	named(set, "Bus", 0.4, 0, -80, function(m)
		local c1, c2 = rgb(244, 172, 60), CREAM
		at(C(0.4, 0, -80), function()
			P(m, V(5.2, 2.7, 10.6), 0, 2, 0, c1)
			P(m, V(5.3, 0.3, 10.7), 0, 2.9, 0, c2)
			P(m, V(5, 0.3, 10.4), 0, 0.7, 0, IRON)
			for _, s in { -1, 1 } do
				for _, z in { -5.1, -1.9, 1.5, 5.1 } do P(m, V(0.3, 3.4, 0.4), s * 2.42, 5, z, c1) end
				for _, z in { -3.3, 3.4 } do
					P(m, V(0.5, 2, 2), s * 2.45, 1, z, IRON, nil, 0, 0, 0, "Cylinder")
					P(m, V(0.56, 1.1, 1.1), s * 2.46, 1, z, c2, nil, 0, 0, 0, "Cylinder")
				end
				for _, z in { -3.6, 0, 3.6 } do -- upper windows
					P(m, V(0.1, 1.7, 2.9), s * 2.6, 8.6, z, c2)
					P(m, V(0.14, 1.4, 2.6), s * 2.61, 8.6, z, LIT[2], M.Neon)
				end
				local ad = P(m, V(7.6, 0.8, 0.1), s * 2.62, 7.1, 0, c2, nil, 0, -s * 90, 0)
				text(gui(ad, "Front", 50), "TRY SMILING. IT MIGHT STOP.", 190, 20, 360, 34, rgb(60, 72, 130))
				disk(m, 1, 0.2, s * 1.7, 2.1, 5.34, c2) -- eyes for headlights
				disk(m, 0.72, 0.24, s * 1.7, 2.1, 5.36, rgb(255, 236, 190), M.Neon)
				P(m, V(0.24, 1, 0.6), s * 3, 5.2, 5.2, IRON)
				bar(m, V(s * 2.4, 5.6, 5.1), V(s * 3, 5.6, 5.2), 0.1, IRON)
			end
			P(m, V(5.2, 1.5, 10.6), 0, 7.1, 0, c1)
			P(m, V(5.1, 2.2, 10.5), 0, 8.8, 0, c1)
			for _, e in { { 5.2, 0.3, 10.7, 10 }, { 4.6, 0.3, 10.1, 10.25 } } do P(m, V(e[1], e[2], e[3]), 0, e[4], 0, c2) end
			P(m, V(4.5, 1.4, 0.1), 0, 8.7, 5.28, LIT[2], M.Neon)
			P(m, V(0.3, 3.4, 0.3), -2.42, 5, 5.15, c1)
			for _, k in { -1, 1 } do bar(m, V(k * 1.4, 3.5, 5.36), V(k * 0.4, 4.9, 5.36), 0.08, IRON) end
			P(m, V(2.6, 0.16, 0.2), 0, 1.5, 5.36, IRON) -- a smile of a bumper
			for _, k in { -1, 1 } do P(m, V(0.7, 0.16, 0.2), k * 1.55, 1.3 + 0.36, 5.36, IRON, nil, 0, 0, k * 32) end
			P(m, V(5.4, 0.4, 0.4), 0, 0.8, 5.3, c2)
			P(m, V(3.6, 0.9, 0.2), 0, 7.1, 5.34, IRON)
			text(gui(P(m, V(3.4, 0.8, 0.1), 0, 7.1, 5.42, IRON, nil, 0, 180, 0), "Front", 60, 0), "99 LATE", 102, 24, 180, 42, rgb(255, 206, 110))
			for _, z in { -4.2, -1.4 } do P(m, V(3.4, 1.4, 0.4), 0.2, 3.9, z, CORAL) P(m, V(3.4, 0.2, 0.5), 0.2, 4.6, z, c2) end
			P(m, V(0.6, 0.12, 9), 0, 6.3, 0, rgb(240, 160, 84), M.Neon)
			light(m, 0, 5.9, 2, rgb(255, 206, 150), 9, 0.35)
		end)
	end)

	local crowd = Instance.new("Model")
	crowd.Name = "Umbrellas"
	local spots = {}
	for try = 1, 900 do
		if #spots == 24 then break end
		local x, z = rnd(-11, 11), rnd(-25, 9)
		local ok = not (x > 2.6 and z < 0.4 and z > -8) and not (x < 7 and x > -5 and z < -26) and math.abs(x) < (if z < -20 then 6.5 else 11) and not (x < -2 and z < -9 and z > -23) and (V(x, 0, z) - V(-4, 0, -2)).Magnitude > 2.8
		for _, s in spots do if (s - V(x, 0, z)).Magnitude < 3.9 then ok = false break end end
		if ok then table.insert(spots, V(x, 0, z)) end
	end
	local UMB = { CORAL, YELLOW, TEAL, LILAC, rgb(98, 130, 206), rgb(255, 176, 196), rgb(240, 236, 226), rgb(126, 190, 140), rgb(226, 92, 108) }
	local COAT = { rgb(74, 82, 124), rgb(120, 96, 120), rgb(170, 130, 100), rgb(84, 116, 128), rgb(140, 84, 96) }
	for i, s in spots do
		local walk = if i % 3 == 0 then 180 else 0
		at(C(s.X, 0, s.Z) * A(0, rad(walk + rnd(-25, 25)), 0), function()
			named(crowd, "U" .. i, 0, 0, 0, function(m)
				local c, coat = UMB[i % 9 + 1], COAT[i % 5 + 1]
				P(m, V(1.9, 1.5, 0.95), 0, 0.75, 0, IRON)
				P(m, V(2.1, 2.9, 1.1), 0, 2.7, 0, coat)
				P(m, V(3.9, 1.7, 0.95), 0, 3.25, 0, coat:Lerp(BLACK, 0.12))
				P(m, V(1.5, 1.4, 1.4), 0, 4.8, -0.05, coat) -- hood up
				P(m, V(1.1, 0.9, 0.1), 0, 4.75, 0.66, rgb(244, 204, 180))
				for _, k in { -1, 1 } do P(m, V(0.14, 0.26, 0.05), k * 0.26, 4.78, 0.71, IRON) end
				at(C(0.3, 5.3, 0.35) * A(rad(rnd(-6, 8)), rad(rnd(0, 45)), rad(rnd(-7, 7))), function()
					rod(m, V(0, -2, 0), V(0, 1.9, 0), 0.12, IRON)
					local r, c2 = 2.4, if i % 2 == 0 then c:Lerp(WHITE, 0.3) else c:Lerp(BLACK, 0.08)
					for k = 0, 7 do
						local a, b = rad(k * 45), rad(k * 45 + 45)
						tri(m, V(0, 1.6, 0), V(math.cos(a) * r, 0.55, math.sin(a) * r), V(math.cos(b) * r, 0.55, math.sin(b) * r), 0.08, if k % 2 == 0 then c else c2)
					end
				end)
			end)
		end)
		if i % 6 == 0 then task.wait() end
	end
	crowd.WorldPivot = O
	crowd:SetAttribute("Here", O)
	crowd.Parent = set

	named(set, "NewYear", 0, 0, -20, function(m)
		local cols = { rgb(230, 120, 44), rgb(220, 66, 66), rgb(228, 150, 50), rgb(60, 110, 220), rgb(136, 72, 214) }
		for i, l in { { -13, 11.6, 4, 13, 12.6, 2 }, { -4.6, 13, -11.8, 13, 12, -8 }, { -4.6, 14, -14, 12, 13, -17 }, { -9.4, 13, -26, 9.5, 12.4, -27 }, { -9.2, 12, -33, 8.6, 13.4, -35 }, { -8.4, 13, -42, 8, 12, -44 }, { -8, 12.4, -51, 7.6, 13, -52 } } do
			swag(m, V(l[1], l[2], l[3]), V(l[4], l[5], l[6]), 1, 11, 0.42, cols)
		end
		for _, l in { { -13, 10, 6, 13, 10.6, -1 }, { -4.6, 11.6, -13, 13, 10.4, -12 }, { -9.4, 10.6, -24, 9.5, 11, -23 }, { -8.6, 10.6, -37, 8.4, 11, -38 } } do -- bunting
			local pts = swag(m, V(l[1], l[2], l[3]), V(l[4], l[5], l[6]), 1.1, 11, 0, cols)
			for k = 0, 10 do
				local a, b = pts[k], pts[k + 1]
				local u = (b - a) * 0.12
				tri(m, (a + b) / 2 - V(0, 1.25, 0), a + u, b - u, 0.05, UMB[(k * 2) % 9 + 1])
			end
		end
		for i, p in { { 7, 10.8, -14 }, { -2, 11.2, -17 }, { 3, 11, -29 }, { -4, 11.4, -35 }, { 4.6, 10.8, -40 }, { 0, 11, -47 }, { 1, 10.9, 2.5 }, { -7.6, 10.6, 3 } } do -- paper lanterns
			rod(m, V(p[1], p[2], p[3]), V(p[1], p[2] + 1.9, p[3]), 0.05, IRON)
			blob(m, V(1.7, 1.5, 1.7), p[1], p[2], p[3], cols[i % 5 + 1], M.Neon)
			can(m, 0.7, 0.14, p[1], p[2] + 0.7, p[3], IRON)
			can(m, 0.7, 0.14, p[1], p[2] - 0.84, p[3], IRON)
		end
		light(m, 1, 9.6, 2.5, rgb(255, 176, 110), 16, 0.3)
		light(m, 2, 9.6, -15, rgb(255, 176, 110), 18, 0.3)
		light(m, 0, 9.6, -32, rgb(255, 176, 110), 18, 0.3)
		local b = P(m, V(7.4, 1.5, 0.16), 0.4, 11.4, -20.6, rgb(60, 72, 130), nil, 0, 180, 0)
		text(gui(b, "Front", 50), "HAPPY NEW YEAR", 185, 37, 340, 60, rgb(255, 222, 140))
		for _, s in { -1, 1 } do rod(m, V(0.4 + s * 3.6, 12, -20.6), V(0.4 + s * 11, 14, -20.6), 0.06, IRON) end
	end, true)
end
---------------------------------------------------------------- 101_NellRoof
local function nellRoof(set)
	local NIGHT = { rgb(112, 120, 184), rgb(146, 120, 178), rgb(104, 138, 186), rgb(168, 130, 172), rgb(130, 148, 204), rgb(182, 150, 170) }
	local TILES = { rgb(72, 76, 134), rgb(90, 76, 136), rgb(66, 92, 140), rgb(108, 80, 128) }
	group(set, "Floor", function(m)
		for i = 0, 7 do for j = 0, 7 do P(m, V(1.98, 0.3, 1.98), -7 + 2 * i, -0.15, -6 + 2 * j, rgb(150, 126, 146):Lerp(rgb(126, 112, 146), rnd(0, 1))) end end
		P(m, V(16.4, 22, 16.4), 0, -11.35, 1, rgb(150, 110, 130), M.Brick)
		for _, w in { { 0, -7.3, 16.6, 0.6 }, { 0, 9.3, 16.6, 0.6 }, { -8, 1, 0.6, 16 }, { 8, 1, 0.6, 16 } } do -- low wall
			P(m, V(w[3], 1.5, w[4]), w[1], 0.75, w[2], rgb(186, 132, 142), M.Brick)
			P(m, V(w[3] + 0.3, 0.24, w[4] + 0.3), w[1], 1.6, w[2], CREAM)
		end
		P(m, V(17.2, 0.6, 17.2), 0, -0.8, 1, CREAM)
	end)
	group(set, "Bench", function(m) -- you sit looking at -Z
		for k = 0, 2 do P(m, V(6.4, 0.18, 0.5), 0, 1.41, -3.55 + k * 0.55, WOOD2) end
		for k = 0, 1 do P(m, V(6.4, 0.5, 0.18), 0, 2.15 + k * 0.62, -2.05 + k * 0.12, WOOD2, nil, 10, 0, 0) end
		for _, x in { -2.8, 2.8 } do
			P(m, V(0.24, 1.35, 1.6), x, 0.67, -3, IRON)
			bar(m, V(x, 1.3, -2.1), V(x, 3.1, -1.8), 0.22, IRON)
			bar(m, V(x, 2.3, -3.7), V(x, 2.3, -2), 0.2, WOOD)
			bar(m, V(x, 1.4, -3.6), V(x, 2.3, -3.6), 0.16, IRON)
		end
		at(C(-2, 1.5, -2.5) * A(rad(14), 0, 0), function() puff(m, 1.5, 1.4, 0.5, 0, 0, 0, 0.18, CORAL) end)
	end)
	group(set, "Hut", function(m) -- the stairs come up in here; the door looks at -Z
		local col = rgb(206, 160, 166)
		P(m, V(0.4, 8, 4.6), 2, 4, 6.7, col)
		P(m, V(0.4, 8, 4.6), 7.4, 4, 6.7, col)
		P(m, V(5.8, 8, 0.4), 4.7, 4, 8.8, col)
		P(m, V(0.9, 8, 0.4), 2.25, 4, 4.6, col)
		P(m, V(0.9, 8, 0.4), 7.15, 4, 4.6, col)
		P(m, V(4, 1, 0.4), 4.7, 7.5, 4.6, col)
		P(m, V(6.6, 0.4, 5.4), 4.7, 8.4, 6.5, TILES[1], nil, -7, 0, 0)
		P(m, V(6.8, 0.3, 0.3), 4.7, 8.05, 3.85, CREAM)
		for _, s in { -1, 1 } do P(m, V(0.3, 7.2, 0.6), 4.7 + s * 2.05, 3.5, 4.55, CREAM) end
		P(m, V(4.4, 0.3, 0.6), 4.7, 7.1, 4.55, CREAM)
		P(m, V(4.6, 7.9, 0.1), 4.7, 3.95, 8.5, rgb(206, 132, 92))
		for i = 0, 3 do P(m, V(4.6, 0.3, 0.9), 4.7, -0.3 - i * 0.1, 5.3 + i * 0.9, WOOD) end
		light(m, 4.7, 5.6, 6.6, rgb(255, 180, 104), 9, 0.3)
		-- lamp over the door
		bar(m, V(4.7, 7.9, 4.5), V(4.7, 7.9, 3.5), 0.12, IRON)
		blob(m, V(0.9, 0.6, 0.9), 4.7, 7.75, 3.5, TEAL)
		blob(m, V(0.5, 0.5, 0.5), 4.7, 7.5, 3.5, LIT[2], M.Neon)
		light(m, 4.7, 6.9, 3, rgb(255, 186, 112), 12, 0.25)
		rod(m, V(4.7, 8.4, 6.8), V(4.7, 9.8, 6.8), 0.12, IRON)
		gull(m, 4.7, 9.7, 6.8, 0.9, 150)
		plant(m, 2.6, 0, 3.7, 1.2, LILAC, true)
	end)
	named(set, "RoofDoor", 2.8, 0, 4.5, function(m)
		P(m, V(3.8, 6.9, 0.25), 4.7, 3.47, 4.5, TEAL)
		for _, y in { 1.7, 4.3 } do P(m, V(2.8, 1.9, 0.35), 4.7, y, 4.5, TEAL:Lerp(WHITE, 0.2)) end
		P(m, V(1.6, 0.9, 0.38), 4.7, 6, 4.5, LIT[2], M.Neon)
		for _, z in { 4.25, 4.75 } do P(m, V(0.3, 0.3, 0.3), 6.2, 3.3, z, YELLOW, nil, 0, 0, 0, "Ball") end
	end)
	group(set, "Things", function(m)
		for _, c in { { -4.9, 8, 2, 7.5 }, { -7, -5.6, 1.5, 5 } } do -- chimneys
			P(m, V(c[3], c[4], c[3]), c[1], c[4] / 2, c[2], rgb(190, 116, 112), M.Brick)
			P(m, V(c[3] + 0.4, 0.35, c[3] + 0.4), c[1], c[4], c[2], CREAM)
			for _, k in { -0.4, 0.4 } do can(m, 0.55, 0.9, c[1] + k, c[4] + 0.1, c[2], CORAL) end
		end
		gull(m, -7, 6, -5.6, 0.9, 60)
		-- water tank
		for _, a in { -1, 1 } do for _, b in { -1, 1 } do P(m, V(0.3, 4, 0.3), -6.2 + a * 1.2, 2, 2.4 + b * 1.2, WOOD) end end
		can(m, 3.6, 3.6, -6.2, 4, 2.4, rgb(150, 112, 104))
		for _, y in { 4.5, 5.8, 7.1 } do can(m, 3.7, 0.16, -6.2, y, 2.4, IRON) end
		for i = 0, 3 do can(m, 3.9 - i * 1.1, 0.5, -6.2, 7.6 + i * 0.42, 2.4, TILES[2]) end
		-- washing line from the chimney to the hut
		local pts = swag(m, V(-3.8, 6.6, 8.3), V(1.9, 6.8, 8.3), 0.35, 8, 0, LIT)
		for i, c in { LILAC, YELLOW, rgb(150, 196, 200), CREAM, CORAL } do
			local p = pts[i + 1]
			if i % 2 == 1 then
				P(m, V(1.1, 1.5, 0.1), p.X, p.Y - 0.8, p.Z, c)
				P(m, V(1.9, 0.5, 0.11), p.X, p.Y - 0.3, p.Z, c)
			else
				for _, k in { -0.2, 0.2 } do P(m, V(0.24, 0.9, 0.1), p.X + k, p.Y - 0.5, p.Z, c) P(m, V(0.4, 0.24, 0.1), p.X + k + 0.08, p.Y - 0.9, p.Z, c) end
			end
		end
		-- crate with a lantern and a thermos, plants, books
		P(m, V(1.6, 1.3, 1.5), 4.4, 0.65, -3, WOOD)
		for y = 0.25, 1.1, 0.42 do P(m, V(1.7, 0.3, 1.6), 4.4, y, -3, WOOD2) end
		can(m, 0.45, 0.9, 4.8, 1.3, -3.2, CORAL)
		pile(m, 5.9, 0, -2.6, 3, 20)
		for _, p in { { -7, -2.4, 1.5 }, { 6.9, -6, 1.5 }, { 6.8, -4.4, 1.1 }, { -7.2, -0.8, 1 }, { 6.9, 1.4, 1.3 } } do plant(m, p[1], 0, p[2], p[3], pick({ CORAL, YELLOW, LILAC, TEAL }), p[3] > 1.2) end
		for i = 0, 5 do blob(m, V(0.7, 0.6, 0.7), -3.3 + i * 0.5, 2, -7.3, if i % 2 == 0 then LEAF[1] else pick({ CORAL, LILAC, YELLOW })) end
		P(m, V(3.2, 0.5, 0.7), -2.1, 1.85, -7.3, WOOD)
		-- a cat asleep on the wall
		blob(m, V(1.3, 0.62, 0.8), 5.2, 1.98, -7.3, rgb(240, 170, 110))
		blob(m, V(0.56, 0.5, 0.56), 4.6, 2, -7.05, rgb(240, 170, 110))
		for _, k in { -0.14, 0.14 } do P(m, V(0.1, 0.18, 0.14), 4.56 + k, 2.28, -7.05, rgb(226, 146, 90), nil, 0, 0, 45) end
		blob(m, V(0.9, 0.24, 0.26), 5.1, 1.84, -6.86, rgb(252, 220, 180))
	end)
	named(set, "Lantern", 4.1, 1.3, -2.8, function(m)
		lantern(m, 4.1, 1.3, -2.8, 0.6)
		light(m, 3.6, 2.6, -4, rgb(255, 186, 112), 11, 0.3)
	end)
	named(set, "StringLights", 0, 8, 0, function(m)
		for _, p in { { -7.6, -6.9 }, { 7.6, -6.9 }, { -7.6, 8.8 }, { 7.6, 1 } } do can(m, 0.24, 9, p[1], 0, p[2], WOOD) end
		for _, l in { { -7.6, 8.9, -6.9, 7.6, 8.9, -6.9, 1.5, 15 }, { -7.6, 8.9, -6.9, -7.6, 8.9, 8.8, 1, 10 }, { -7.6, 8.9, 8.8, 4.7, 9, 5, 1.4, 11 }, { 7.6, 8.9, -6.9, 4.7, 9, 5, 1.2, 10 }, { -7.6, 8.9, -0.5, 7.6, 8.9, 1, 1.4, 14 } } do
			swag(m, V(l[1], l[2], l[3]), V(l[4], l[5], l[6]), l[7], l[8], 0.34, LIT)
		end
		light(m, 0, 7, 1, rgb(255, 190, 124), 15, 0.2)
		light(m, -4, 7, 5, rgb(255, 190, 124), 12, 0.15)
	end)
	task.wait()

	group(set, "Town", function(m) -- rows of houses climbing away on both sides
		P(m, V(300, 1, 300), 0, -30, 0, rgb(44, 48, 92))
		local function home(x, y, z, w, h, turn, rows)
			at(C(x, y, z) * A(0, rad(turn + rnd(-7, 7)), 0), function()
				local col, roof, d = pick(NIGHT), pick(TILES), rnd(7, 9)
				local point = R:NextInteger(0, 1) == 0
				P(m, V(w, h + 14, d), 0, (h - 14) / 2, -d / 2, col)
				local rh = rnd(0.5, 0.75) * w
				if point then
					for _, s in { -1, 1 } do P(m, V(d + 0.8, rh, w / 2 + 0.4), s * (w / 4 + 0.2), h + rh / 2, -d / 2, roof, nil, 0, -s * 90, 0, "Wedge") end
				else
					for _, s in { -1, 1 } do P(m, V(w + 0.6, rh * 0.8, d / 2 + 0.4), 0, h + rh * 0.4, -d / 2 + s * (d / 4 + 0.2), roof, nil, 0, if s == 1 then 180 else 0, 0, "Wedge") end
				end
				P(m, V(1, 2.6, 1), w * 0.26, h + rh * 0.75, -d * 0.6, rgb(112, 84, 116))
				local n = math.max(2, math.floor(w / 2.8))
				for f = 1, rows do for i = 1, n do
					if rnd(0, 1) < 0.78 then P(m, V(0.95, 1.4, 0.1), (i - 0.5) * w / n - w / 2, h + 0.9 - f * 2.5, 0.03, pick(LIT), M.Neon) end
				end end
				if point and rnd(0, 1) < 0.6 then P(m, V(0.9, 1.1, 0.1), 0, h + rh * 0.3, 0.44, pick(LIT), M.Neon) end
			end)
		end
		for i, r in { { -19, -12, 24 }, { -31, -10, 30 }, { -45, -8.5, 36 }, { -61, -6, 42 }, { -79, -3, 50 }, { -99, 1, 58 }, { -121, 6, 64 } } do -- z, height of the eaves, half the width
			local x = -r[3] + rnd(0, 4)
			while x < r[3] do
				local w = rnd(6.5, 10)
				home(x + w / 2, -16 + (r[2] + 16) - 8, r[1] + rnd(-1.5, 1.5), w, 8 + rnd(-2, 2.5), 0, 3)
				x += w + rnd(0.3, 2.4)
			end
			for k = -2, 2 do P(m, V(0.6, 0.6, 0.6), k * r[3] * 0.4 + rnd(-3, 3), r[2] - 7.5, r[1] + 2.6, rgb(255, 178, 96), M.Neon, 0, 0, 0, "Ball") end -- street lamps
			task.wait()
		end
		for i, r in { { 22, -6.5, 22 }, { 36, -2, 28 }, { 52, 3, 32 }, { 70, 9, 38 } } do
			local x = -r[3] + rnd(0, 4)
			while x < r[3] do
				local w = rnd(7, 10.5)
				home(x + w / 2, r[2] - 8, r[1], w, 8 + rnd(-2, 2.5), 180, 2)
				x += w + rnd(0.3, 2)
			end
			task.wait()
		end
		for _, s in { -1, 1 } do for _, x in { 22, 38, 56 } do for z = -12, 16, 11 do home(s * x, -18 + x * 0.1, z, 9, 8 + rnd(-2, 2), -s * 90, 2) end end end
		-- the clock tower of the street, seen over the roofs
		at(C(-9, 0, -66), function()
			P(m, V(7, 40, 7), 0, -6, 0, rgb(112, 104, 158))
			P(m, V(7.8, 0.7, 7.8), 0, 5.5, 0, rgb(180, 166, 196))
			P(m, V(7.8, 0.7, 7.8), 0, 14, 0, rgb(180, 166, 196))
			disk(m, 5.6, 0.3, 0, 9.8, 3.5, IRON)
			disk(m, 5, 0.4, 0, 9.8, 3.55, rgb(238, 156, 84), M.Neon)
			bar(m, V(0, 9.8, 3.85), V(0, 11.8, 3.85), 0.3, IRON, nil, 0.1)
			bar(m, V(0, 9.8, 3.85), V(-0.6, 11.1, 3.85), 0.36, IRON, nil, 0.1)
			for i = 0, 3 do P(m, V(7.6 - i * 1.9, 2.6, 7.6 - i * 1.9), 0, 15.6 + i * 2.6, 0, TILES[1]) end
			rod(m, V(0, 25, 0), V(0, 29, 0), 0.24, IRON)
		end)
	end)
end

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
