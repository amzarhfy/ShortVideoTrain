-- Episode 101: hand props in ServerStorage.Props (the phones are in phone101.luau, which must run first: it draws the potato for the papers).
-- Deletes and rebuilds only the names below. Each is a Model whose PrimaryPart `Grip` is invisible; every other piece is welded to it.
--
-- HELD props: weld.Part0, weld.Part1, weld.C0 = model.RightHand, prop.Grip, CFrame.new(0, -0.16, 0)
--     Made for a forearm that points level and forward: then they stand upright. Their front looks away from the holder, unless it says otherwise.
--     Umbrella101 (yellow, Nell's) and UmbrellaA101 to UmbrellaH101 in other colours. Any other colour: set .Color of the parts named
--         Canopy1 and Canopy2 (every second panel). Roof 3.7 wide, its middle 3.4 and its edge 2.6 above the hand.
--     TinyUmbrella101 (for a drink, or for the potato), Spoon101 (bowl up, hollow side to the holder), Chopsticks101 (tips forward; the parts
--         named Noodle hang from them, hidden: set Transparency = 0), Pen101 (tip down and forward), Sparkler101 (part Tip = where sparks start)
--     Textbook101 (shut, MATH on the front), TextbookOpen101 (open, MATH to the front, pages to the holder; a phone stands in it with
--         phone.Grip welded to TextbookOpen101.Grip, C0 = CFrame.new(0, 0.06, 0.1)), Paper99 (the exam, 99 and a potato), Card99 (99 on both sides)
--     Scissors101: two halves on the parts HalfA and HalfB. Snip: HalfA.Weld.C0 = HalfA:GetAttribute("Shut") * CFrame.Angles(0, 0, a), HalfB the same with
--         -a; a = 0 shut, 0.35 wide open. As built 0.2.
--     Coin101, CalendarPage101 (number: CalendarPage101.Sheet.Front.Number.Text), Towel101 (hangs from the hand)
-- STANDING props: the grip is the middle of the bottom, +Y is up, the front looks to -Z like a person. Put them down with
--     prop:PivotTo(CFrame.new(x, floor, z) * CFrame.Angles(0, math.pi, 0)), which makes them face +Z. On a level hand: C0 = CFrame.new(0, 0, -0.52) * CFrame.Angles(-math.pi / 2, 0, 0)
--     Potato101 (1.3 tall with its leaves, 0.85 wide; the parts named Shades are its sunglasses), NoodleBowl101, PiggyBank101, Cushion101 (0.5 high),
--     PiggyBroken101 (pieces on the floor and Coin1 to Coin3, each a part with its own weld to move)
-- WORN props
--     Medal101: weld to UpperTorso, C0 = CFrame.new(0, 0.11 * n, -0.07 * n) for medal number n = 0, 1, 2 ... so that they pile up to the chin
--     PartyHat101: weld to Head, C0 = CFrame.new(0.12, 0.84, 0) * CFrame.Angles(0, 0, -0.2)
local SS, RS = game:GetService("ServerStorage"), game:GetService("ReplicatedStorage")
local V, CF, ang, rgb, rad = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB, math.rad
local M, Ball, Cyl, Sphere = Enum.Material, Enum.PartType.Ball, Enum.PartType.Cylinder, Enum.MeshType.Sphere
local CREAM, SEA, CORAL, NAVY, GOLD, WHITE, BROWN = rgb(255, 246, 230), rgb(66, 156, 198), rgb(255, 122, 100), rgb(42, 62, 92), rgb(255, 196, 62), rgb(255, 255, 255), rgb(92, 54, 34)
local LILAC, STEEL = rgb(190, 164, 236), rgb(206, 212, 224)
local UP = ang(rad(-90), 0, 0) -- turns something upright so that it stands in a hand whose forearm points forward
local props = SS:FindFirstChild("Props") or Instance.new("Folder")
props.Name, props.Parent = "Props", SS
local made = {}

-- prop(name, turn): returns add(size, cframe, color, name, shape, material), the model and tri(a, b, c, thick, color, name)
local function prop(name, turn)
	while props:FindFirstChild(name) do props[name]:Destroy() end
	table.insert(made, name)
	local m, grip, hold = Instance.new("Model"), Instance.new("Part"), nil
	turn = turn or CF()
	m.Name = name
	grip.Name, grip.Size, grip.Transparency, grip.CanCollide, grip.CanQuery, grip.CanTouch, grip.Massless, grip.Parent = "Grip", V(0.2, 0.2, 0.2), 1, false, false, false, true, m
	m.PrimaryPart = grip
	local function weld(p, cf)
		p.CanCollide, p.CanQuery, p.CanTouch, p.Massless, p.CFrame = false, false, false, true, turn * cf
		local base = hold or grip
		local w = Instance.new("Weld")
		w.Part0, w.Part1, w.C0, w.Parent = base, p, base.CFrame:Inverse() * turn * cf, p
		p.Parent = m
		return p
	end
	local function add(size, cf, color, part, shape, material)
		local p = Instance.new("Part")
		p.Size, p.Color, p.Name, p.Material = size, color, part or "Piece", material or M.SmoothPlastic
		if shape == Sphere then
			local s = Instance.new("SpecialMesh")
			s.MeshType, s.Parent = Sphere, p
		elseif shape then p.Shape = shape end
		return weld(p, cf)
	end
	local function tri(a, b, c, thick, color, part, material) -- a flat triangle out of two wedges
		local ab, ac, bc = b - a, c - a, c - b
		local abd, acd, bcd = ab:Dot(ab), ac:Dot(ac), bc:Dot(bc)
		if abd > acd and abd > bcd then c, a = a, c elseif acd > bcd and acd > abd then a, b = b, a end
		ab, ac, bc = b - a, c - a, c - b
		local right = ac:Cross(ab).Unit
		local up, back = bc:Cross(right).Unit, bc.Unit
		local tall = math.abs(ab:Dot(up))
		for i, q in { { ab, CFrame.fromMatrix((a + b) / 2, right, up, back) }, { ac, CFrame.fromMatrix((a + c) / 2, -right, up, -back) } } do
			local w = Instance.new("WedgePart")
			w.Size, w.Color, w.Name, w.Material = V(thick, tall, math.abs(q[1]:Dot(back))), color, part or "Piece", material or M.SmoothPlastic
			if w.Size.Z > 0.002 then weld(w, q[2]) end
		end
	end
	m.Parent = props
	return add, m, tri, function(p) hold = p end
end
local function rod(add, a, b, thick, color, part, material, ends) -- a round stick from a to b
	local d = b - a
	local p = add(V(d.Magnitude, thick, thick), CFrame.lookAt((a + b) / 2, b, if math.abs(d.Unit.Y) > 0.99 then V(1, 0, 0) else V(0, 1, 0)) * ang(0, rad(90), 0), color, part, Cyl, material)
	if ends then for _, q in { a, b } do add(V(thick, thick, thick), CF(q), color, part, Ball, material) end end
	return p
end
local function tube(add, pts, thick, color, part, material) for i = 1, #pts - 1 do rod(add, pts[i], pts[i + 1], thick, color, part, material, true) end end
local function disc(add, cf, across, thick, color, part, material) return add(V(thick, across, across), cf * ang(0, 0, rad(90)), color, part, Cyl, material) end -- lies flat
local function slab(add, w, h, d, r, cf, color, part) -- a board with round corners, upright, d thick
	add(V(w - 2 * r, h, d), cf, color, part)
	for _, x in { -1, 1 } do
		add(V(r, h - 2 * r, d), cf * CF(x * (w - r) / 2, 0, 0), color, part)
		for _, y in { -1, 1 } do add(V(d, r * 2, r * 2), cf * CF(x * (w / 2 - r), y * (h / 2 - r), 0) * ang(0, rad(90), 0), color, part, Cyl) end
	end
end
local function sheet(part, face, w, h) -- something to draw on; origin top left
	local g = Instance.new("SurfaceGui")
	g.Name, g.Face, g.SizingMode, g.CanvasSize, g.LightInfluence, g.ZIndexBehavior, g.Parent = "Front", face, Enum.SurfaceGuiSizingMode.FixedSize, Vector2.new(w, h), 1, Enum.ZIndexBehavior.Sibling, part
	local function box(x, y, ww, hh, color, r, turn)
		local f = Instance.new("Frame")
		f.AnchorPoint, f.Position, f.Size, f.BackgroundColor3, f.BorderSizePixel, f.Rotation = Vector2.new(0.5, 0.5), UDim2.fromOffset(x, y), UDim2.fromOffset(ww, hh), color, 0, turn or 0
		if r then local c = Instance.new("UICorner") c.CornerRadius, c.Parent = UDim.new(0, r), f end
		f.Parent = g
		return f
	end
	local function text(str, x, y, ww, hh, size, color, turn, font)
		local f, big = Instance.new("TextLabel"), math.max(1, size / 100) -- letters stop growing at 100
		f.AnchorPoint, f.Position, f.Size, f.BackgroundTransparency, f.Rotation, f.ZIndex = Vector2.new(0.5, 0.5), UDim2.fromOffset(x, y), UDim2.fromOffset(ww / big, hh / big), 1, turn or 0, 5
		f.Text, f.TextSize, f.TextColor3, f.FontFace = str, size / big, color, font or Font.fromEnum(Enum.Font.FredokaOne)
		if big > 1 then local u = Instance.new("UIScale") u.Scale, u.Parent = big, f end
		f.Parent = g
		return f
	end
	return g, box, text
end
local AWAY = Enum.NormalId.Front -- the side a held prop shows to everybody else
local draw = RS:WaitForChild("Screen101"):Clone()
draw.Parent = RS
local potato = require(draw).potato
draw:Destroy()

---------------------------------------------------------------- the star
do
	local add, _, tri = prop("Potato101")
	local U, BASE = 0.0055, 0.55 -- studs for one unit of the drawing, and how high its middle is
	local function at(x, y, zz) return V(-x * U, BASE - y * U, zz) end -- the drawing's x runs to the viewer's right, and it looks to -Z
	local lumps, balls = {}, {} -- a row of balls that grow towards the bottom, melted into one smooth body
	for i = 0, 11 do
		local u = i / 11
		local r, y = 53 + 21 * u ^ 0.8, -46 + 73 * u
		local x = 6 - 8 * u + 5 * math.sin(u * 6)
		table.insert(lumps, { x, y, r })
		local b = Instance.new("Part")
		b.Shape, b.Size, b.Position, b.Color, b.Anchored = Ball, V(r, r, r) * 2 * U, at(x, y, 0), rgb(224, 168, 100), true
		b.Material, b.Parent = M.SmoothPlastic, workspace
		balls[i + 1] = b
	end
	local body = balls[1]:UnionAsync({ table.unpack(balls, 2) })
	for _, b in balls do b:Destroy() end
	body.Name, body.Anchored, body.UsePartColor, body.Color, body.SmoothingAngle = "Body", false, true, rgb(224, 168, 100), 80
	local joint = Instance.new("Weld")
	joint.Part0, joint.Part1, joint.C0, joint.Parent = props.Potato101.Grip, body, body.CFrame, body
	body.CanCollide, body.CanQuery, body.CanTouch, body.Massless, body.Parent = false, false, false, true, props.Potato101
	local function skinAt(x, y) -- how far the front of the body stands out at x, y, and a CFrame lying on it there
		local best, from = 0, lumps[1]
		for _, q in lumps do
			local r = q[3] ^ 2 - (x - q[1]) ^ 2 - (y - q[2]) ^ 2
			if r > best ^ 2 then best, from = math.sqrt(r), q end
		end
		local p = at(x, y, -best * U)
		return p.Z, CFrame.lookAt(p, p + p - at(from[1], from[2], 0))
	end
	for _, d in { { -46, 50, 9, 6 }, { 36, 70, 10, 6 }, { -14, 78, 7, 5 }, { 52, 36, 6, 5 }, { -62, 20, 5, 6 }, { 14, 54, 5, 4 }, { -34, -72, 6, 4 }, { 30, -78, 7, 5 } } do
		for turn = 0, 1 do -- and the same behind
			local _, cf = skinAt(d[1], d[2])
			local flip = if turn == 1 then V(1, 1, -1) else V(1, 1, 1)
			add(V(d[3] * U, d[4] * U, 0.016), CFrame.lookAt(cf.Position * flip, (cf.Position + cf.LookVector) * flip), rgb(164, 104, 58), "Spot", Sphere)
		end
	end
	for _, x in { -46, 50 } do
		local _, cf = skinAt(x, 12)
		add(V(25 * U, 15 * U, 0.02), cf, rgb(240, 140, 94), "Blush", Sphere)
	end
	local function line(x0, y0, cx, cy, x1, y1, thick, color, lift)
		local pts = {}
		for i = 0, 6 do
			local u = i / 6
			local x, y = (1 - u) ^ 2 * x0 + 2 * u * (1 - u) * cx + u * u * x1, (1 - u) ^ 2 * y0 + 2 * u * (1 - u) * cy + u * u * y1
			pts[i + 1] = at(x, y, skinAt(x, y) - (lift or 0))
		end
		tube(add, pts, thick * U, color, "Line")
	end
	line(-16, 22, 10, 42, 34, 17, 6, BROWN)
	line(30, 11, 38, 14, 39, 22, 4.5, BROWN)
	line(28, -70, 46, -84, 62, -66, 8, BROWN)
	line(-47, 70, -40, 77, -33, 70, 3.5, rgb(140, 86, 48)) line(39, 56, 46, 63, 53, 56, 3.5, rgb(140, 86, 48)) line(-13, -84, -6, -77, 1, -84, 3.5, rgb(140, 86, 48))
	-- sprout
	tube(add, { at(6, -94, 0), at(10, -106, 0), at(9, -116, 0) }, 0.045, rgb(92, 150, 66), "Leaf")
	for _, s in { -1, 1 } do add(V(0.2, 0.03, 0.12), CF(at(9 + s * 19, -125, 0)) * ang(0.25, 0, s * -0.42), rgb(118, 184, 78), "Leaf", Sphere) end
	-- sunglasses, the same outline as the drawn ones
	local LENS, front = { { 5, -19 }, { 34, -25 }, { 69, -23 }, { 76, -14 }, { 68, 12 }, { 48, 24 }, { 24, 21 }, { 9, 4 } }, skinAt(4, -28) - 0.05
	local tilt = CF(at(0, -32, front)) * ang(rad(-3), 0, rad(-5))
	local function spot(x, y, out) return tilt * V(-x * U * 1.02, -y * U * 1.02, -(out or 0)) end
	for _, s in { -1, 1 } do
		local ringed = {}
		for i = 1, #LENS do
			local a, b, c, d = LENS[(i - 2) % 8 + 1], LENS[i], LENS[i % 8 + 1], LENS[(i + 1) % 8 + 1]
			for j = 0, 2 do
				local u, q = j / 3, {}
				for n = 1, 2 do q[n] = 0.5 * (2 * b[n] + (c[n] - a[n]) * u + (2 * a[n] - 5 * b[n] + 4 * c[n] - d[n]) * u * u + (3 * b[n] - a[n] - 3 * c[n] + d[n]) * u ^ 3) end
				table.insert(ringed, q)
			end
		end
		for i, q in ringed do
			local r = ringed[i % #ringed + 1]
			tri(spot(s * 40, 0), spot(s * q[1], q[2]), spot(s * r[1], r[2]), 0.06, rgb(18, 16, 26), "Shades")
			local function in_(p) return s * (40 + (p[1] - 40) * 0.82), p[2] * 0.8 end
			local qx, qy = in_(q)
			local rx, ry = in_(r)
			tri(spot(s * 40, 0, 0.03), spot(qx, qy, 0.03), spot(rx, ry, 0.03), 0.012, rgb(52, 46, 96), "Shades", M.Glass)
		end
		rod(add, spot(s * 40 - 13, 9, 0.038), spot(s * 40 + 1, -12, 0.038), 0.03, rgb(176, 190, 236), "Shades", nil, true)
		rod(add, spot(s * 40, 9, 0.038), spot(s * 40 + 11, -7, 0.038), 0.014, rgb(176, 190, 236), "Shades", nil, true)
		rod(add, spot(s * 72, -18), spot(s * 66, -18, front * 0.9), 0.045, rgb(18, 16, 26), "Shades")
	end
	rod(add, spot(-72, -20), spot(72, -20), 0.05, rgb(18, 16, 26), "Shades", nil, true)
end

---------------------------------------------------------------- umbrellas
local function umbrella(name, a, b, k, turn)
	local add, _, tri = prop(name, turn)
	local top, R = V(0, 3.4, 0.18) * k, 1.85 * k
	rod(add, V(0, -0.72, 0.18) * k, top, 0.07 * k, rgb(120, 84, 66), "Stick")
	rod(add, top, top + V(0, 0.2, 0) * k, 0.1 * k, rgb(120, 84, 66), "Stick", nil, true)
	local hook = {}
	for i = 0, 5 do local u = i / 5 * math.pi hook[i + 1] = V(0, -0.72 - 0.14 * math.sin(u), 0.18 + 0.14 * (1 - math.cos(u))) * k end
	tube(add, hook, 0.1 * k, rgb(150, 104, 78), "Stick")
	local function on(i, r, sag) local q = i / 8 * 2 * math.pi return top + V(math.cos(q) * R * r, -0.78 * k * r ^ 2.1 + sag * k, math.sin(q) * R * r) end
	for i = 0, 7 do
		local color, part = if i % 2 == 0 then a else b, if i % 2 == 0 then "Canopy1" else "Canopy2"
		local rings = { 0.42, 0.75, 1 }
		tri(top, on(i, 0.42, 0), on(i + 1, 0.42, 0), 0.03 * k, color, part)
		for j = 1, 2 do
			local p, q = rings[j], rings[j + 1]
			local A, B, C, D = on(i, p, 0), on(i + 1, p, 0), on(i, q, 0), on(i + 1, q, 0)
			if j == 2 then -- the edge hangs in a small bow between the ribs
				local mid = (C + D) / 2 + V(0, 0.07 * k, 0)
				tri(A, C, mid, 0.03 * k, color, part) tri(A, mid, B, 0.03 * k, color, part) tri(B, mid, D, 0.03 * k, color, part)
			else tri(A, C, D, 0.03 * k, color, part) tri(A, D, B, 0.03 * k, color, part) end
		end
		add(V(0.07, 0.07, 0.07) * k, CF(on(i, 1, 0)), CREAM, "Stick", Ball)
		rod(add, top - V(0, 0.95, 0) * k, on(i, 0.62, -0.03), 0.025 * k, STEEL, "Stick")
	end
end
umbrella("Umbrella101", rgb(255, 208, 70), rgb(255, 224, 120), 1, UP)
for i, c in { rgb(226, 96, 96), SEA, rgb(104, 176, 128), LILAC, rgb(246, 156, 84), rgb(70, 92, 150), rgb(240, 150, 180), rgb(120, 196, 200) } do
	umbrella(`Umbrella{string.char(64 + i)}101`, c, c:Lerp(WHITE, 0.22), 1, UP)
	task.wait()
end
umbrella("TinyUmbrella101", CORAL, CREAM, 0.3, UP)

---------------------------------------------------------------- table things
do
	local add = prop("Spoon101", UP)
	rod(add, V(0, -0.5, 0.16), V(0, 0.95, 0.12), 0.075, STEEL, "Spoon", M.Metal, true)
	rod(add, V(0, 0.95, 0.12), V(0, 1.14, 0.16), 0.075, STEEL, "Spoon", M.Metal, true)
	add(V(0.36, 0.5, 0.15), CF(0, 1.34, 0.2) * ang(rad(12), 0, 0), STEEL, "Spoon", Sphere, M.Metal)
	add(V(0.27, 0.39, 0.1), CF(0, 1.34, 0.245) * ang(rad(12), 0, 0), rgb(150, 158, 178), "Spoon", Sphere, M.Metal)
end
do
	local add = prop("Chopsticks101", UP)
	for _, s in { -1, 1 } do
		rod(add, V(s * 0.13, 0.28, 0.75), V(s * 0.035, 0.02, -1.15), 0.06, rgb(186, 92, 70), "Stick")
		rod(add, V(s * 0.145, 0.32, 1), V(s * 0.13, 0.28, 0.75), 0.075, GOLD, "Stick")
	end
	for i = -2, 2 do -- lifted noodles
		local x = i * 0.05
		tube(add, { V(x, 0.1, -0.98), V(x * 1.4, -0.1, -1.06), V(x * 1.1, -0.5, -1.02 + i % 2 * 0.05), V(x * 1.6, -0.9 - (i % 2) * 0.12, -1.05) }, 0.05, rgb(255, 222, 130), "Noodle")
	end
	for _, p in props.Chopsticks101:GetChildren() do if p.Name == "Noodle" then p.Transparency = 1 end end
end
do
	local add, _, tri = prop("NoodleBowl101")
	disc(add, CF(0, 0.05, 0), 0.62, 0.1, SEA, "Bowl")
	local rings = { { 0.3, 0.07 }, { 0.47, 0.18 }, { 0.6, 0.34 }, { 0.645, 0.44 }, { 0.68, 0.55 } } -- { how wide, how high }
	for j = 1, 4 do
		for i = 0, 17 do
			local function on(n, q) local a = (i + n) / 18 * 2 * math.pi return V(math.cos(a) * q[1], q[2], math.sin(a) * q[1]) end
			local p, q, color = rings[j], rings[j + 1], if j == 3 then CORAL else CREAM
			tri(on(0, p), on(1, p), on(1, q), 0.04, color, "Bowl") tri(on(0, p), on(1, q), on(0, q), 0.04, color, "Bowl")
			if j == 4 then rod(add, on(0, q), on(1, q), 0.055, CREAM, "Bowl", nil, true) end
		end
		task.wait()
	end
	disc(add, CF(0, 0.512, 0), 1.24, 0.06, rgb(226, 148, 72), "Soup")
	local r = Random.new(5)
	for i = 1, 9 do -- loops of noodles
		local q, out, pts = r:NextNumber(0, 6.28), r:NextNumber(0.08, 0.28), {}
		for j = 0, 6 do local w = q + j * 0.72 pts[j + 1] = V(math.cos(q) * out + math.cos(w) * 0.25, 0.545 + 0.015 * (i % 3), math.sin(q) * out + math.sin(w) * 0.22) end
		tube(add, pts, 0.05, if i % 2 == 0 then rgb(255, 226, 140) else rgb(250, 212, 118), "Noodles")
	end
	add(V(0.34, 0.16, 0.26), CF(-0.27, 0.58, -0.2) * ang(0.2, 0.5, 0), WHITE, "Egg", Sphere)
	add(V(0.18, 0.16, 0.16), CF(-0.27, 0.605, -0.2) * ang(0.2, 0.5, 0), rgb(255, 176, 50), "Egg", Sphere)
	disc(add, CF(0.24, 0.6, -0.26) * ang(0.25, 0, -0.15), 0.27, 0.05, WHITE, "Fishcake")
	disc(add, CF(0.24, 0.604, -0.262) * ang(0.25, 0, -0.15), 0.13, 0.052, rgb(255, 140, 160), "Fishcake")
	add(V(0.36, 0.42, 0.03), CF(0.16, 0.7, 0.38) * ang(-0.25, 0.3, 0.1), rgb(38, 66, 54), "Seaweed")
	for i = 1, 9 do disc(add, CF(r:NextNumber(-0.3, 0.35), 0.6, r:NextNumber(-0.1, 0.3)) * ang(r:NextNumber(-0.5, 0.5), 0, 0.2), 0.09, 0.04, rgb(112, 190, 90), "Onion") end
end

---------------------------------------------------------------- piggy bank, whole and broken
local PINK, ROSE = rgb(255, 176, 190), rgb(240, 130, 156)
local function coin(add, cf, name, across)
	disc(add, cf, across, across * 0.16, rgb(236, 162, 40), name)
	local p = disc(add, cf, across * 0.78, across * 0.2, rgb(255, 212, 86), name .. "Face")
	return p
end
do
	local add = prop("PiggyBank101")
	add(V(1, 0.84, 1.2), CF(0, 0.56, 0), PINK, "Body", Sphere)
	for _, x in { -1, 1 } do
		for _, zz in { -0.3, 0.3 } do rod(add, V(x * 0.25, 0, zz), V(x * 0.24, 0.3, zz), 0.22, ROSE, "Body") end
		add(V(0.24, 0.26, 0.08), CF(x * 0.27, 0.98, -0.3) * ang(-0.3, x * 0.3, x * -0.5), ROSE, "Body", Sphere)
		add(V(0.1, 0.13, 0.07), CF(x * 0.2, 0.7, -0.525), rgb(40, 24, 34), "Eye", Sphere)
		add(V(0.035, 0.045, 0.03), CF(x * 0.2 + 0.02, 0.73, -0.56), WHITE, "Eye", Sphere)
		add(V(0.15, 0.09, 0.05), CF(x * 0.31, 0.58, -0.475) * ang(0, x * -0.5, 0), rgb(255, 130, 140), "Cheek", Sphere)
		add(V(0.05, 0.08, 0.04), CF(x * 0.065, 0.58, -0.705), rgb(190, 80, 110), "Snout", Sphere)
	end
	rod(add, V(0, 0.58, -0.5), V(0, 0.58, -0.7), 0.32, ROSE, "Snout")
	tube(add, { V(-0.1, 0.4, -0.54), V(0, 0.37, -0.55), V(0.1, 0.4, -0.54) }, 0.03, rgb(170, 70, 96), "Mouth")
	add(V(0.06, 0.03, 0.34), CF(0, 0.972, 0.02), rgb(90, 40, 60), "Slot")
	local tail = {}
	for i = 0, 8 do tail[i + 1] = V(0.06 * math.cos(i), 0.62 + 0.06 * math.sin(i), 0.58 + i * 0.022) end
	tube(add, tail, 0.045, ROSE, "Tail")
	for i = 0, 4 do local q = i * 1.256 add(V(0.03, 0.12, 0.12), CF(0.47, 0.62 + math.sin(q) * 0.09, 0.08 + math.cos(q) * 0.09), CREAM, "Flower", Sphere) end
	add(V(0.05, 0.08, 0.08), CF(0.485, 0.62, 0.08), GOLD, "Flower", Sphere)
end
do
	local add, _, tri = prop("PiggyBroken101")
	local r = Random.new(11)
	local function shard(cf, a0, a1, b0, b1, color) -- a curved piece of the shell, cup side up
		local function on(a, b, rr) return cf * V(math.cos(a) * math.sin(b) * 0.5 * rr, 0.42 - math.cos(b) * 0.42 * rr, math.sin(a) * math.sin(b) * 0.58 * rr) end
		for i = 0, 2 do for j = 0, 1 do
			local a, aa, b, bb = a0 + (a1 - a0) * i / 3, a0 + (a1 - a0) * (i + 1) / 3, b0 + (b1 - b0) * j / 2, b0 + (b1 - b0) * (j + 1) / 2
			local jag = if j == 1 then r:NextNumber(-0.16, 0.16) else 0
			tri(on(a, b, 1), on(aa, b, 1), on(aa, bb + jag, 1), 0.05, color, "Shard") tri(on(a, b, 1), on(a, bb - jag, 1), on(aa, bb + jag, 1), 0.05, color, "Shard")
		end end
	end
	shard(CF(0.1, 0.02, 0.1) * ang(0.1, 0.4, 0.08), 0, 2.2, 0.15, 1.45, PINK)
	shard(CF(-0.25, 0.02, 0.35) * ang(-0.15, 2.6, 0.1), 0, 1.8, 0.1, 1.2, PINK)
	shard(CF(0.45, 0.02, -0.45) * ang(0.05, 4, -0.2), 0, 1.5, 0.1, 1, ROSE)
	shard(CF(-0.62, 0.02, -0.1) * ang(0.2, 1, 0.1), 0, 1.3, 0.1, 0.9, PINK)
	for _ = 1, 9 do
		local p = V(r:NextNumber(-1, 1), 0.03, r:NextNumber(-0.9, 0.9))
		local q = r:NextNumber(0, 6)
		tri(p, p + V(math.cos(q) * 0.2, 0.02, math.sin(q) * 0.16), p + V(math.cos(q + 1.3) * 0.15, 0.05, math.sin(q + 1.3) * 0.18), 0.04, if r:NextNumber() < 0.6 then PINK else ROSE, "Shard")
	end
	-- its face lies there and still smiles
	local face = CF(-0.05, 0.1, -0.68) * ang(rad(62), rad(8), 0)
	add(V(0.72, 0.58, 0.2), face, PINK, "Face", Sphere)
	add(V(0.14, 0.3, 0.3), face * CF(0, 0.02, -0.12) * ang(0, rad(90), 0), ROSE, "Face", Cyl)
	for _, x in { -1, 1 } do
		add(V(0.05, 0.08, 0.04), face * CF(x * 0.06, 0.02, -0.195), rgb(190, 80, 110), "Face", Sphere)
		add(V(0.09, 0.12, 0.06), face * CF(x * 0.21, 0.1, -0.075), rgb(40, 24, 34), "Face", Sphere)
		add(V(0.2, 0.2, 0.07), face * CF(x * 0.24, 0.3, 0.02) * ang(0, 0, x * -0.5), ROSE, "Face", Sphere)
	end
	for i, p in { V(0.75, 0.03, 0.35), V(0.3, 0.03, -1.05), V(-0.85, 0.03, -0.62) } do coin(add, CF(p) * ang(0, i, 0), "Coin" .. i, 0.3) end
end
do
	local add = prop("Coin101", UP * ang(rad(90), 0, 0))
	coin(add, CF(0, 0, -0.62), "Coin", 0.32)
end

---------------------------------------------------------------- school things
local function cover(p, face)
	local _, box, text = sheet(p, face, 600, 800)
	box(300, 400, 520, 720, rgb(255, 214, 110), 40) box(300, 400, 496, 696, rgb(52, 84, 146), 30)
	text("MATH", 300, 190, 560, 200, 168, CREAM)
	box(300, 300, 330, 12, rgb(255, 214, 110), 6)
	box(210, 480, 130, 130, CORAL, 20) box(390, 480, 130, 130, rgb(120, 200, 170), 65) -- a square and a circle, as on every maths book
	text("+", 210, 474, 130, 130, 120, CREAM) text("=", 390, 474, 130, 130, 110, CREAM)
	text("for serious people", 300, 650, 500, 60, 42, rgb(190, 208, 240))
end
do
	local add = prop("Textbook101", UP)
	local o = CF(0, 0.78, 0.02)
	local front = add(V(0.96, 1.3, 0.04), o * CF(0, 0, -0.13), rgb(52, 84, 146), "Cover")
	add(V(0.96, 1.3, 0.04), o * CF(0, 0, 0.13), rgb(52, 84, 146), "Cover")
	add(V(0.05, 1.3, 0.3), o * CF(0.48, 0, 0), rgb(38, 62, 116), "Cover")
	add(V(0.9, 1.22, 0.22), o * CF(0, 0, 0), CREAM, "Pages")
	for i = -2, 2 do add(V(0.902, 1.222, 0.006), o * CF(0, 0, i * 0.04), rgb(222, 206, 184), "Pages") end
	add(V(0.09, 0.34, 0.01), o * CF(-0.2, -0.76, 0.03), CORAL, "Ribbon")
	cover(front, AWAY)
end
do
	local add = prop("TextbookOpen101", UP)
	for _, s in { -1, 1 } do
		local o = CF(s * 0.03, 0.8, -0.1) * ang(0, s * rad(-20), 0) * CF(s * 0.49, 0, 0) -- both halves come a little towards the reader
		local back = add(V(0.98, 1.34, 0.04), o, rgb(52, 84, 146), "Cover")
		add(V(0.92, 1.26, 0.1), o * CF(0, 0, 0.07), CREAM, "Pages")
		if s == -1 then cover(back, AWAY) end
		local _, box, text = sheet(add(V(0.9, 1.24, 0.01), o * CF(0, 0, 0.123), rgb(255, 250, 238), "Page"), Enum.NormalId.Back, 600, 830)
		text(if s < 0 then "x + y = ?" else "2(a + b)", 300, 90, 560, 90, 74, NAVY)
		for i = 0, 11 do box(290 - (i % 3) * 18, 190 + i * 50, 460 - (i % 3) * 36, 12, rgb(188, 196, 212), 6) end
	end
	add(V(0.1, 1.34, 0.05), CF(0, 0.8, -0.11), rgb(38, 62, 116), "Cover")
end
do
	local add = prop("Pen101", UP * CF(0, 0, 0.1) * ang(rad(-40), 0, 0))
	rod(add, V(0, -0.5, 0), V(0, 0.55, 0), 0.085, SEA, "Pen", nil, true)
	rod(add, V(0, -0.64, 0), V(0, -0.5, 0), 0.06, GOLD, "Pen")
	add(V(0.03, 0.05, 0.03), CF(0, -0.66, 0), NAVY, "Pen", Sphere)
	add(V(0.03, 0.3, 0.03), CF(0, 0.36, 0.06), GOLD, "Pen")
end
do
	local add = prop("Paper99", UP)
	local p = add(V(1.15, 1.55, 0.02), CF(0, 0.95, 0), rgb(255, 253, 246), "Sheet")
	local g, box, text = sheet(p, AWAY, 1150, 1550)
	text("FINAL EXAM", 400, 110, 700, 120, 92, NAVY)
	text("name:  Tavi", 300, 210, 500, 80, 60, rgb(90, 104, 130), 0, Font.fromEnum(Enum.Font.PatrickHand))
	for q = 0, 3 do
		local y = 420 + q * 235
		text(tostring(q + 1), 90, y, 90, 90, 70, NAVY)
		for i = 0, 2 do box(440 + (i % 2) * 20 - q * 8, y - 40 + i * 52, 560 + (i % 2) * 40 - q * 16, 14, rgb(150, 166, 196), 7) end
		if q < 3 then box(868, y + 8, 22, 56, rgb(80, 180, 120), 8, -42) box(908, y - 8, 22, 104, rgb(80, 180, 120), 8, 38) end -- a tick
	end
	box(905, 190, 380, 290, rgb(226, 50, 62), 145, -8) box(905, 190, 350, 260, rgb(255, 253, 246), 130, -8)
	text("99", 905, 186, 400, 260, 220, rgb(226, 50, 62), -8)
	potato(g, 940, 1310, 165)
	text("-1", 700, 1400, 200, 120, 110, rgb(226, 50, 62), -10)
	local _, bx = sheet(p, Enum.NormalId.Back, 1150, 1550)
	for i = 0, 15 do bx(575, 150 + i * 84, 940, 6, rgb(214, 224, 236)) end
end
do
	local add = prop("Card99", UP)
	local p = add(V(1.5, 1.05, 0.04), CF(0, 0.95, 0), rgb(255, 253, 246), "Card")
	for _, face in { AWAY, Enum.NormalId.Back } do
		local _, box, text = sheet(p, face, 1500, 1050)
		box(750, 525, 1420, 970, CORAL, 90) box(750, 525, 1350, 900, rgb(255, 253, 246), 70)
		text("99", 750, 500, 1400, 1000, 760, rgb(226, 50, 62), -5)
	end
end

---------------------------------------------------------------- the rest
do
	local add = prop("Medal101") -- hangs from the neck of an UpperTorso: 1.94 wide, 1 deep, its top at y = 0.85
	for _, s in { -1, 1 } do
		local a, b, c, d = V(s * 0.56, 0.9, 0.34), V(s * 0.6, 0.95, -0.34), V(s * 0.52, 0.72, -0.62), V(s * 0.05, -0.12, -0.68)
		for i, q in { { a, b }, { b, c }, { c, d } } do
			local cf = CFrame.lookAt((q[1] + q[2]) / 2, q[2], if i == 1 then V(0, 1, 0) else V(0, 0.3, -1))
			local len = (q[1] - q[2]).Magnitude + 0.03
			add(V(0.2, 0.025, len), cf, CORAL, "Ribbon")
			add(V(0.07, 0.03, len), cf, CREAM, "Ribbon")
		end
	end
	local o = CF(0, -0.34, -0.7) * ang(rad(90), 0, 0)
	disc(add, o, 0.56, 0.07, rgb(236, 162, 40), "Medal", M.Metal)
	disc(add, o, 0.45, 0.09, rgb(255, 212, 86), "Medal")
	local _, _, text = sheet(add(V(0.3, 0.3, 0.01), CF(0, -0.34, -0.748), rgb(255, 212, 86), "Medal"), AWAY, 200, 200)
	text("1", 100, 96, 200, 200, 190, rgb(176, 104, 20))
	add(V(0.1, 0.1, 0.04), CF(0, -0.07, -0.69), GOLD, "Medal")
end
do
	local add, m, tri, hold = prop("Scissors101", UP * CF(0, 0.66, 0))
	for i, s in { 1, -1 } do
		hold(nil)
		local hub = add(V(0.06, 0.06, 0.06), CF(0, 0, s * 0.012), STEEL, if i == 1 then "HalfA" else "HalfB")
		hub.Transparency = 1
		hold(hub)
		tri(V(-s * 0.05, -0.02, s * 0.012), V(s * 0.05, -0.02, s * 0.012), V(-s * 0.012, 0.62, s * 0.012), 0.02, STEEL, "Blade", M.Metal)
		tube(add, { V(0, 0, s * 0.012), V(s * 0.06, -0.14, s * 0.012), V(s * 0.1, -0.24, 0) }, 0.05, rgb(255, 150, 70), "Handle")
		local ring = {}
		for j = 0, 10 do local q = j / 10 * 2 * math.pi ring[j + 1] = V(s * 0.13 + math.cos(q) * 0.11, -0.38 + math.sin(q) * 0.15, 0) end
		tube(add, ring, 0.05, rgb(255, 150, 70), "Handle")
		local w = hub:FindFirstChildOfClass("Weld")
		hub:SetAttribute("Shut", w.C0)
		w.C0 *= ang(0, 0, s * 0.2)
	end
	hold(nil)
	add(V(0.06, 0.08, 0.08), CF() * ang(0, rad(90), 0), rgb(150, 158, 178), "Screw", Cyl)
end
do
	local add = prop("Towel101", UP)
	for i = 0, 5 do
		add(V(1.1, 0.36, 0.1), CF(0, 0.3 - i * 0.34, -0.1 - 0.05 * math.sin(i * 1.3)) * ang(0.1 * math.cos(i * 1.3), 0, 0), if i == 4 then CREAM else LILAC, "Towel", nil, M.Fabric)
		if i < 4 then add(V(1.06, 0.36, 0.1), CF(0.03, 0.3 - i * 0.34, 0.36 + 0.03 * math.sin(i)) * ang(-0.06, 0, 0), LILAC:Lerp(NAVY, 0.1), "Towel", nil, M.Fabric) end
	end
	add(V(0.16, 1.1, 0.52), CF(0, 0.5, 0.13) * ang(0, 0, rad(90)), LILAC, "Towel", nil, M.Fabric)
	for i = -5, 5 do add(V(0.05, 0.14, 0.05), CF(i * 0.1, -1.64, -0.08), CREAM, "Towel", nil, M.Fabric) end
end
do
	local add = prop("Sparkler101", UP)
	rod(add, V(0, -0.35, 0.16), V(0, 0.85, 0.1), 0.035, STEEL, "Wire", M.Metal)
	rod(add, V(0, 0.85, 0.1), V(0, 1.55, 0.06), 0.07, rgb(120, 110, 116), "Powder", nil, true)
	add(V(0.12, 0.12, 0.12), CF(0, 1.57, 0.06), rgb(255, 232, 170), "Tip", Ball, M.Neon)
end
do
	local add, _, tri = prop("PartyHat101")
	for i = 0, 11 do
		local a, b, top = i / 12 * 2 * math.pi, (i + 1) / 12 * 2 * math.pi, V(0, 0.95, 0)
		local p, q = V(math.cos(a) * 0.4, 0, math.sin(a) * 0.4), V(math.cos(b) * 0.4, 0, math.sin(b) * 0.4)
		tri(p, q, top, 0.03, if i % 3 == 0 then CORAL elseif i % 3 == 1 then GOLD else SEA, "Hat")
		add(V(0.13, 0.13, 0.13), CF(p), CREAM, "Trim", Ball)
	end
	for i = 0, 5 do add(V(0.16, 0.16, 0.16), CF(V(0, 0.95, 0) + V(math.cos(i) * 0.07, math.sin(i * 2.3) * 0.06, math.sin(i) * 0.07)), CREAM, "Trim", Ball) end
end
do
	local add = prop("Cushion101")
	add(V(1.5, 0.3, 1.5), CF(0, 0.25, 0), CORAL, "Cushion", nil, M.Fabric)
	add(V(1.74, 0.56, 1.74), CF(0, 0.25, 0), CORAL, "Cushion", Sphere, M.Fabric)
	for _, x in { -1, 1 } do
		rod(add, V(x * 0.75, 0.25, -0.75), V(x * 0.75, 0.25, 0.75), 0.3, CORAL, "Cushion", M.Fabric) rod(add, V(-0.75, 0.25, x * 0.75), V(0.75, 0.25, x * 0.75), 0.3, CORAL, "Cushion", M.Fabric)
		for _, y in { -1, 1 } do
			add(V(0.3, 0.3, 0.3), CF(x * 0.75, 0.25, y * 0.75), CORAL, "Cushion", Ball, M.Fabric)
			rod(add, V(x * 0.82, 0.25, y * 0.82), V(x * 0.95, 0.14, y * 0.95), 0.1, CREAM, "Tassel", M.Fabric, true)
		end
	end
	add(V(0.18, 0.08, 0.18), CF(0, 0.52, 0), CREAM, "Button", Sphere)
end
do
	local add = prop("CalendarPage101", UP)
	local p = add(V(0.9, 1, 0.02), CF(0, 0.7, 0), rgb(255, 253, 246), "Sheet")
	local _, box, text = sheet(p, AWAY, 900, 1000)
	box(450, 110, 900, 220, CORAL)
	for _, x in { 250, 650 } do box(x, 60, 60, 60, rgb(200, 84, 70), 30) end
	text("TOMORROW", 450, 125, 880, 160, 118, CREAM)
	text("14", 450, 590, 900, 700, 520, NAVY).Name = "Number"
end
local parts = 0
for _, n in made do for _, d in props[n]:GetDescendants() do if d:IsA("BasePart") then parts += 1 assert(d == props[n].Grip or d:FindFirstChildOfClass("Weld"), n .. " has a loose piece") end end end
return `{#made} props, {parts} parts: {table.concat(made, ", ")}`
