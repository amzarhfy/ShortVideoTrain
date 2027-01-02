-- HEADER
local ONLY = nil -- { Porch = true } builds only those: Porch, Exam, Kitchen
local M, rgb, rad = Enum.Material, Color3.fromRGB, math.rad
local V, C = Vector3.new, CFrame.new
local SS = game:GetService("ServerStorage")
local sets = SS:FindFirstChild("Sets") or Instance.new("Folder")
sets.Name, sets.Parent = "Sets", SS
local rng, O, root = Random.new(1), C(), nil
local function rnd(a, b) return rng:NextNumber(a, b) end
local function pick(list) return list[rng:NextInteger(1, #list)] end
local WHITE, INK = rgb(255, 255, 255), rgb(52, 40, 48)

---------------------------------------------------------------- parts
local function P(par, size, x, y, z, col, mat, rx, ry, rz, class, shape)
	local p = Instance.new(class or "Part")
	if shape then p.Shape = shape end
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Size, p.Color, p.Material = size, col, mat or M.SmoothPlastic
	p.CFrame = O * C(x, y, z) * CFrame.Angles(rad(rx or 0), rad(ry or 0), rad(rz or 0))
	if size.X * size.Y * size.Z < 0.05 then p.CastShadow = false end
	p.Parent = par
	return p
end
local function can(par, d, h, x, y, z, col, mat) -- upright cylinder, y = its bottom
	return P(par, V(h, d, d), x, y + h / 2, z, col, mat, 0, 0, 90, "Part", Enum.PartType.Cylinder)
end
local function disk(par, d, t, x, y, z, col, mat) -- round face towards +Z
	return P(par, V(t, d, d), x, y, z, col, mat, 0, 90, 0, "Part", Enum.PartType.Cylinder)
end
local function blob(par, size, x, y, z, col, mat, rx, ry, rz)
	local p = P(par, size, x, y, z, col, mat, rx, ry, rz)
	local m = Instance.new("SpecialMesh")
	m.MeshType, m.Parent = Enum.MeshType.Sphere, p
	return p
end
local function bar(par, a, b, d, col, mat, d2) -- straight bar from a to b
	local wa, wb = O * a, O * b
	local p = P(par, V(d, d2 or d, (wb - wa).Magnitude), 0, 0, 0, col, mat)
	p.CFrame = CFrame.lookAt((wa + wb) / 2, wb)
	return p
end
local function at(x, y, z, ry, fn)
	local old = O
	O = O * C(x, y, z) * CFrame.Angles(0, rad(ry or 0), 0)
	fn()
	O = old
end
local function section(name, fn, par) -- pivot: where the model is held or hinged, set with m.WorldPivot
	local m = Instance.new("Model")
	m.Name = name
	fn(m)
	m.Parent = par or root
	task.wait()
	return m
end
local function light(par, class, x, y, z, props)
	local p = P(par, V(0.2, 0.2, 0.2), x, y, z, WHITE)
	p.Transparency, p.CastShadow, p.Name = 1, false, "LightHolder"
	local l = Instance.new(class)
	for k, v in props do l[k] = v end
	l.Parent = p
	return l
end
local function hide(m) -- the same as Moves.show(name, false)
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d:SetAttribute("Clear", d.Transparency)
			d.Transparency = 1
		elseif d:IsA("SurfaceGui") or d:IsA("Light") then
			d.Enabled = false
		end
	end
	return m
end
local LEAF = { rgb(98, 164, 92), rgb(122, 184, 98), rgb(78, 146, 96) }
local function bush(par, w, h, d, x, y, z, col, ry) -- the town's leafy mesh; y = its bottom
	for _, src in SS.TownKit.Bush:GetDescendants() do
		if src:IsA("MeshPart") and src.Name ~= "Trunk" then
			local p = src:Clone()
			p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
			p.Size, p.Color = V(w, h, d), col or pick(LEAF)
			p.CFrame = O * C(x, y + h / 2, z) * CFrame.Angles(0, rad(ry or rnd(0, 360)), 0)
			p.Parent = par
		end
	end
end

---------------------------------------------------------------- drawing on parts
local zi = 0
local function gui(p, face, px) -- px = pixels for each stud
	local g = Instance.new("SurfaceGui")
	g.Face, g.SizingMode, g.PixelsPerStud, g.LightInfluence = face or Enum.NormalId.Back, Enum.SurfaceGuiSizingMode.PixelsPerStud, px or 100, 1
	g.ZIndexBehavior, g.ClipsDescendants, g.Parent = Enum.ZIndexBehavior.Global, true, p
	return g
end
local function box(g, x, y, w, h, col, round, rot) -- x, y = middle
	zi += 1
	local f = Instance.new("Frame")
	f.AnchorPoint, f.Position, f.Size = Vector2.new(0.5, 0.5), UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
	f.BackgroundColor3, f.BorderSizePixel, f.ZIndex, f.Rotation = col, 0, zi, rot or 0
	if round then
		local c = Instance.new("UICorner")
		c.CornerRadius, c.Parent = round == 1 and UDim.new(0.5, 0) or UDim.new(0, round), f
	end
	f.Parent = g
	return f
end
local function text(g, x, y, w, h, s, col, font, rot)
	zi += 1
	local t = Instance.new("TextLabel")
	t.AnchorPoint, t.Position, t.Size, t.BackgroundTransparency = Vector2.new(0.5, 0.5), UDim2.fromOffset(x, y), UDim2.fromOffset(w, h), 1
	t.Text, t.TextColor3, t.Font, t.TextScaled, t.ZIndex, t.Rotation = s, col or INK, font or Enum.Font.FredokaOne, true, zi, rot or 0
	t.Parent = g
	return t
end
local function curve(g, pts, thick, col) -- smooth line through the points { {x, y}, ... }
	zi += 1
	local p, list = Instance.new("Path2D"), {}
	for i, q in pts do
		local a, b = pts[math.max(1, i - 1)], pts[math.min(#pts, i + 1)]
		local tx, ty = (b[1] - a[1]) / 6, (b[2] - a[2]) / 6
		list[i] = Path2DControlPoint.new(UDim2.fromOffset(q[1], q[2]), UDim2.fromOffset(-tx, -ty), UDim2.fromOffset(tx, ty))
	end
	p.Thickness, p.Color3, p.ZIndex = thick, col, zi
	p:SetControlPoints(list)
	p.Parent = g
	return p
end

---------------------------------------------------------------- the module inside every set
local MOVES = [==[
-- Everything is a pure function of its arguments. Require it once for each clone of the set, before anything in it is moved.
local set, home, Moves = script.Parent, {}, {}
local rad, sin, cos, pi = math.rad, math.sin, math.cos, math.pi
for _, d in set:GetDescendants() do
	if d:IsA("PVInstance") then home[d] = d:GetPivot() end
end
Moves.home = home -- [thing] = its pivot as built
local shown = {}
function Moves.show(name, on)
	if shown[name] == on then return end
	shown[name] = on
	for _, d in assert(set:FindFirstChild(name, true), name):GetDescendants() do
		if d:IsA("BasePart") then
			if not d:GetAttribute("Clear") then d:SetAttribute("Clear", d.Transparency) end
			d.Transparency = if on then d:GetAttribute("Clear") else 1
		elseif d:IsA("SurfaceGui") or d:IsA("Light") then
			d.Enabled = on
		end
	end
end
function Moves.light(name, on)
	for _, d in set[name]:GetDescendants() do
		if d:IsA("Light") then d.Enabled = on end
		if d.Name == "Bulb" then
			d.Material = if on then Enum.Material.Neon else Enum.Material.SmoothPlastic
			d.Color = if on then Color3.fromRGB(255, 206, 132) else Color3.fromRGB(246, 232, 208)
		end
	end
end
function Moves.clock(hours)
	local c = set.Clock
	c.HourHand:PivotTo(home[c.HourHand] * CFrame.Angles(0, 0, -rad(hours * 30)))
	c.MinuteHand:PivotTo(home[c.MinuteHand] * CFrame.Angles(0, 0, -rad(hours % 1 * 360)))
end
function Moves.door(u)
	set.HouseDoor:PivotTo(home[set.HouseDoor] * CFrame.Angles(0, rad(-100 * u), 0))
end

-- Dominoes. Each book turns round its bottom edge; a book only falls once the one before it touches it.
local function crossed(a, b, ta, tb) -- do two leaning books overlap? ta, tb = their angles
	local sa, ca, sb, cb = sin(ta), cos(ta), sin(tb), cos(tb)
	local gap = b.x - b.w - a.x -- between their facing sides at the foot
	local qx, qy = gap + b.w - b.w * cb + b.h * sb, b.w * sb + b.h * cb -- top left corner of b, seen from the edge of a
	if qx * ca - qy * sa < 0 and qx * sa + qy * ca < a.h then return true end
	local px, py = a.h * sa - (gap + b.w - b.w * cb), a.h * ca - b.w * sb -- top right corner of a, seen from the left foot of b
	return px * cb - py * sb > 0 and px * sb + py * cb < b.h and px * cb - py * sb < b.w
end
local function free(s) return if s <= 0 then 0 else math.min(pi / 2, 0.06 * (math.exp(7.5 * s) - 1)) end
local books
function Moves.books(t)
	if not books then
		books = {}
		for i = 1, 99 do
			local m = set.BookRow:FindFirstChild("Book" .. i)
			if not m then break end
			books[i] = { m = m, x = home[m].X, w = m:GetAttribute("W"), h = m:GetAttribute("H"), from = 0 }
		end
		for i = 2, #books do
			local a, s = books[i - 1], 0
			while s < 1 and not crossed(a, books[i], free(s), 0) do s += 1 / 240 end
			books[i].from = a.from + s
		end
	end
	local after
	for i = #books, 1, -1 do
		local b = books[i]
		local turn = free(t - b.from)
		if not after then
			turn = math.min(turn, rad(64)) -- the last one comes to rest on the bookend
		elseif crossed(b, after, turn, after.turn) then
			local lo, hi = 0, turn
			for _ = 1, 14 do
				local mid = (lo + hi) / 2
				if crossed(b, after, mid, after.turn) then hi = mid else lo = mid end
			end
			turn = lo
		end
		b.turn, after = turn, b
		b.m:PivotTo(home[b.m] * CFrame.Angles(0, 0, -turn))
	end
	return books[#books].from -- seconds until the last one starts to fall
end

-- The sea. Strokes swell, drift towards the shore and shrink again; the foam slides up the sand and back.
function Moves.waves(t)
	for _, name in { "Waves", "WavesLeft", "MoonPath" } do
		for _, p in set:FindFirstChild(name, true):GetChildren() do
			local k = p:GetAttribute("K") -- width, seconds for one life, phase
			local u = (t / k.Y + k.Z) % 1
			p.Size = Vector3.new(math.max(0.05, k.X * sin(pi * u) ^ 0.6), p.Size.Y, p.Size.Z)
			p.CFrame = home[p] * CFrame.new(0, 0, p:GetAttribute("Drift") * (u - 0.5))
		end
	end
	for _, p in set:FindFirstChild("Glints", true):GetChildren() do
		local k = p:GetAttribute("K")
		local s = k.X * math.max(0, sin(2 * pi * (t / k.Y + k.Z))) ^ 3
		p.Size = Vector3.new(math.max(0.05, s), math.max(0.05, s), 0.05)
	end
	for _, n in { 1, 2, 3 } do -- three lines of foam, each 9 s long, 3 s apart
		local b, u = set.Sea["Breaker" .. n], (t / 9 + n / 3) % 1
		b:PivotTo(home[b] * CFrame.new(sin(t * 0.3 + n) * 0.6, 0, 24 * u ^ 1.25))
		local thick = math.clamp(math.min(u * 5, (1 - u) * 4), 0, 1)
		for _, d in b:GetDescendants() do
			if d:IsA("Path2D") then d.Thickness = d:GetAttribute("Thick") * thick end
		end
	end
	local swash = set.Sea.Swash
	swash:PivotTo(home[swash] * CFrame.new(0, 0, 1.5 * sin(t * 0.7) + 0.35 * sin(t * 1.63 + 1)))
	local boat = set.Sea.Boat
	boat:PivotTo(home[boat] * CFrame.new(0.5 * t, 0.25 * sin(t * 1.1), 0) * CFrame.Angles(0, 0, rad(2.5) * sin(t * 0.9)))
	for i, g in set.Gulls:GetChildren() do
		local a = t * 0.22 + i * 2.1
		local place = home[g] * CFrame.new(16 * sin(a), 1.4 * sin(t * 0.8 + i), 0) * CFrame.Angles(0, 0, -0.25 * cos(a))
		g:PivotTo(place)
		for s, wing in { [-1] = g.WingL, [1] = g.WingR } do
			wing:PivotTo(place * CFrame.Angles(0, 0, s * (0.25 + 0.5 * sin(t * 5 + i))))
		end
	end
end
-- Shot 33: a band of dark sea, `width` studs wide (0 to 6), stands where the wall was.
function Moves.darkSea(width, t)
	Moves.show("DarkSea", width > 0.05)
	for i, p in set.DarkSea:GetChildren() do
		local k = p:GetAttribute("K")
		if p.Name == "Water" then
			p.Size = Vector3.new(math.max(0.05, width), p.Size.Y, p.Size.Z)
		elseif p.Name == "Foam" then -- both edges of the band, bulging in and out
			p.CFrame = home[p] * CFrame.new(k.X * (width / 2 + 0.14 * sin(t * 1.3 + k.Y)), 0, 0)
		else -- small waves inside it
			p.Size = Vector3.new(math.max(0.05, math.min(k.X, width * 0.5) * (0.6 + 0.4 * sin(t * 1.7 + k.Y))), p.Size.Y, p.Size.Z)
			p.CFrame = home[p] * CFrame.new(k.Z * width * 0.3 + 0.15 * sin(t + k.Y), 0.12 * sin(t * 1.2 + k.Y), 0)
		end
	end
end
return Moves
]==]

local function clock(par, x, y, z, d, rim, face, hand) -- faces +Z
	return section("Clock", function(m)
		disk(m, d, 0.24, x, y, z, rim, M.Wood)
		disk(m, d * 0.84, 0.06, x, y, z + 0.13, face)
		for i = 1, 12 do
			local a = rad(i * 30)
			P(m, V(d * (i % 3 == 0 and 0.05 or 0.025), d * 0.08, 0.02), x + math.sin(a) * d * 0.345, y + math.cos(a) * d * 0.345, z + 0.17, hand, nil, 0, 0, -i * 30)
		end
		for name, k in { HourHand = { 0.24, 0.055 }, MinuteHand = { 0.35, 0.035 } } do
			local h = P(m, V(d * k[2], d * k[1], 0.03), x, y + d * k[1] * 0.42, z + (name == "HourHand" and 0.2 or 0.24), hand)
			h.Name = name
			h.PivotOffset = C(0, -d * k[1] * 0.42, 0)
		end
		disk(m, d * 0.09, 0.05, x, y, z + 0.27, rgb(238, 120, 92))
	end, par)
end
local function book(par, w, h, d, x, y, z, col) -- spine towards +Z; x = its right side, y = its bottom
	local m = Instance.new("Model")
	P(m, V(w, h, d), x - w / 2, y + h / 2, z, col)
	P(m, V(w * 0.7, 0.02, d - 0.08), x - w / 2, y + h + 0.005, z - 0.03, rgb(250, 244, 226))
	P(m, V(w + 0.02, h * 0.07, 0.02), x - w / 2, y + h * 0.78, z + d / 2, rgb(255, 236, 190))
	P(m, V(w * 0.56, h * 0.26, 0.02), x - w / 2, y + h * 0.42, z + d / 2, rgb(255, 248, 232))
	m.WorldPivot = O * C(x, y, z)
	m:SetAttribute("W", w)
	m:SetAttribute("H", h)
	m.Parent = par
	return m
end
local BOOKS = { rgb(238, 112, 92), rgb(88, 178, 190), rgb(250, 196, 92), rgb(120, 136, 206), rgb(238, 150, 168), rgb(124, 186, 128), rgb(244, 146, 84), rgb(78, 120, 168) }
local function pot(par, d, x, y, z, col, plant, pcol) -- y = the floor it stands on
	can(par, d * 0.82, d * 0.72, x, y, z, col, M.Plaster)
	can(par, d, d * 0.2, x, y + d * 0.7, z, col:Lerp(WHITE, 0.12), M.Plaster)
	can(par, d * 0.84, 0.05, x, y + d * 0.87, z, rgb(92, 66, 54))
	if plant == "bush" then
		bush(par, d * 1.7, d * 1.5, d * 1.7, x, y + d * 0.7, z, pcol)
	elseif plant then -- long leaves
		for i = 1, 9 do
			local a, h = i * 40 + rnd(-12, 12), plant * rnd(0.7, 1.05)
			local lean = rnd(10, 38)
			at(x, y + d * 0.85, z, a, function() blob(par, V(d * 0.2, h, d * 0.07), 0, h / 2 * math.cos(rad(lean)), h / 2 * math.sin(rad(lean)), pick(LEAF), nil, lean) end)
		end
	end
end
local function finish(name, moves) -- put the built set in its place
	local m = Instance.new("ModuleScript")
	m.Name, m.Source, m.Parent = "Moves", MOVES, root
	local old = sets:FindFirstChild(name)
	if old then old:Destroy() end
	root.Name, root.Parent = name, sets
	local n = 0
	for _, d in root:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
	for _, want in moves do assert(root:FindFirstChild(want, true), name .. " has no " .. want) end
	assert(n <= 2500, name .. " is too heavy: " .. n)
	return name .. " " .. n
end

---------------------------------------------------------------- 101_Porch: x = studs right of the shared wall
local function porch()
	rng, O, root = Random.new(21), C(2900, 0, 0), Instance.new("Model")
	local WOOD, WOOD2, PALE, BEAM = rgb(226, 178, 126), rgb(212, 158, 108), rgb(250, 240, 222), rgb(178, 118, 80)
	local TEAL, CORAL, SAND, CLAY = rgb(92, 184, 190), rgb(244, 132, 106), rgb(252, 230, 188), rgb(226, 128, 90)
	local EDGE = 0.32 -- left of this is Nell's home

	section("Deck", function(m)
		for i = 0, 22 do -- planks along the porch
			P(m, V(13.66, 0.3, 0.64), 7.15, -0.15, 7.6 - i * 0.66, WOOD:Lerp(WOOD2, rnd(0, 1)), M.Wood)
		end
		P(m, V(13.6, 0.1, 15), 7.15, -0.32, 0.4, rgb(120, 78, 58))
		P(m, V(13.9, 0.7, 0.3), 7.2, -0.4, 8.05, PALE, nil)
		for i = 0, 6 do
			for _, z in { 7.6, -6.6 } do P(m, V(0.4, 2.8, 0.4), 0.7 + i * 2.1, -1.8, z, BEAM, M.Wood) end
		end
		for i = 0, 26 do -- lattice under the front edge
			P(m, V(0.1, 2.5, 0.08), 0.6 + i * 0.5, -1.9, 7.75, PALE, nil, 0, 0, 28)
			P(m, V(0.1, 2.5, 0.08), 0.6 + i * 0.5, -1.9, 7.68, PALE, nil, 0, 0, -28)
		end
		P(m, V(13.6, 2.8, 0.1), 7.15, -1.8, 7.2, rgb(110, 88, 92))
		P(m, V(13.6, 2.8, 0.1), 7.15, -1.8, -6.3, rgb(110, 88, 92))
	end)
	section("Rail", function(m)
		for _, x in { 0.5, 4.9, 9.4, 13.8 } do
			P(m, V(0.34, 3, 0.34), x, 1.5, -7, PALE, nil)
			blob(m, V(0.44, 0.44, 0.44), x, 3.14, -7, TEAL)
		end
		P(m, V(13.4, 0.16, 0.3), 7.15, 2.78, -7, PALE, nil)
		P(m, V(13.4, 0.1, 0.12), 7.15, 0.4, -7, PALE, nil)
		for i = 0, 29 do if i % 10 ~= 0 then P(m, V(0.09, 2.3, 0.09), 0.5 + i * 0.443, 1.6, -7, PALE, nil) end end
	end)
	section("Roof", function(m) -- open beams with flowers, so that the sun comes in
		for _, x in { 0.62, 13.72 } do P(m, V(0.4, 9.6, 0.4), x, 4.8, 5.6, PALE, nil) end
		for _, x in { 0.62, 13.72 } do P(m, V(0.36, 6.6, 0.36), x, 6.3, -7, PALE, nil) end
		for _, z in { 5.6, -7 } do P(m, V(14.2, 0.5, 0.4), 7.4, 9.7, z, PALE, nil) end
		for i = 0, 10 do
			local s = P(m, V(0.2, 0.34, 14.6), 0.8 + i * 1.3, 10.05, -0.7, PALE, nil)
			s.CastShadow = false
		end
		for i = 0, 15 do P(m, V(13.8, 0.06, 0.34), 7.4, 10.26, -7 + i * 0.5, rgb(240, 208, 150), M.Fabric).CastShadow = false end -- reed mat over the back half
		local PINK = { rgb(248, 122, 168), rgb(255, 152, 186), rgb(236, 96, 150) }
		for i = 0, 15 do -- bougainvillea along the back and front beams
			local front = i % 2 == 0
			local x = 3.6 + i * 0.68
			bush(m, rnd(1.8, 2.8), rnd(0.8, 1.5), 1.1, x, front and 9.7 or 9.3, front and 5.6 or -7, i % 3 == 0 and pick(LEAF) or pick(PINK))
		end
		for i = 0, 21 do -- hanging trails: leaves, then flowers
			local x, z, l = rnd(3.4, 13.8), i % 2 == 0 and 5.7 or -6.9, rnd(0.7, 2)
			bar(m, V(x, 9.6, z), V(x, 9.6 - l, z), 0.04, LEAF[3])
			for k = 1, math.floor(l * 5) do
				local pink, side = k > l * 2.6, k % 2 * 2 - 1
				blob(m, V(pink and 0.2 or 0.15, pink and 0.24 or 0.32, 0.08), x + side * 0.09, 9.6 - k / 5, z + rnd(-0.06, 0.06), pink and pick(PINK) or pick(LEAF), nil, rnd(-30, 30), 0, side * (pink and 30 or 48))
			end
		end
	end)
	section("Panel", function(m) -- a bit of white wall for the clock, the calendar and the jar
		for i = 0, 3 do P(m, V(0.68, 8.9, 0.2), 0.68 + i * 0.7, 4.75, -6.7, rgb(255, 248, 236):Lerp(rgb(238, 226, 206), rnd(0, 1)), nil) end
		P(m, V(2.9, 0.16, 0.3), 1.73, 9.1, -6.66, TEAL, nil)
		P(m, V(1.1, 0.1, 0.62), 2.45, 3.9, -6.3, BEAM, M.Wood) -- shelf for the jar
		for _, x in { 2.1, 2.8 } do P(m, V(0.08, 0.3, 0.3), x, 3.7, -6.45, BEAM, M.Wood) end
		for i = 0, 2 do -- shells on a string
			bar(m, V(0.5 + i * 0.32, 3.9, -6.5), V(0.5 + i * 0.32, 3.2 - i % 2 * 0.3, -6.5), 0.03, PALE)
			blob(m, V(0.26, 0.24, 0.12), 0.5 + i * 0.32, 3.15 - i % 2 * 0.3, -6.48, ({ rgb(255, 196, 180), rgb(255, 236, 214), rgb(250, 170, 160) })[i + 1])
		end
	end)
	clock(root, 1.72, 7.1, -6.5, 1.9, CORAL, rgb(255, 252, 242), INK)
	section("Calendar", function(m)
		local p = P(m, V(1.3, 1.7, 0.06), 1.1, 5.05, -6.56, WHITE)
		p.Name = "Page"
		local g = gui(p)
		box(g, 65, 20, 130, 40, CORAL)
		text(g, 65, 21, 120, 32, "MARCH", WHITE).Name = "Month"
		text(g, 65, 82, 110, 80, "4").Name = "Day"
		for i = 0, 20 do box(g, 17 + i % 7 * 16, 132 + i // 7 * 13, 9, 7, i < 9 and rgb(250, 190, 170) or rgb(206, 214, 220), 2) end
		for _, x in { 0.75, 1.45 } do P(m, V(0.05, 0.16, 0.12), x, 5.92, -6.54, INK) end
	end)
	section("Jar", function(m)
		local glass = can(m, 0.72, 0.8, 2.45, 3.96, -6.28, rgb(206, 240, 244), M.Glass)
		glass.Transparency = 0.62
		can(m, 0.56, 0.1, 2.45, 4.76, -6.28, CORAL)
		P(m, V(0.5, 0.26, 0.02), 2.45, 4.34, -5.9, PALE)
		for k = 1, 6 do
			hide(section("Coins" .. k, function(c)
				for i = 1, 5 do
					local a = i * 72 + k * 31
					local p = P(c, V(0.05, 0.24, 0.24), 2.45 + math.cos(rad(a)) * 0.17, 3.93 + k * 0.1, -6.28 + math.sin(rad(a)) * 0.17, rgb(255, 200, 84), M.SmoothPlastic, 0, rnd(0, 90), 90 + rnd(-14, 14), "Part", Enum.PartType.Cylinder)
					p.Reflectance = 0.1
				end
			end, m))
		end
	end)

	section("Shelf", function(m) -- the long low shelf the row of books stands on
		P(m, V(7.5, 0.14, 1), 7.35, 1.22, -6.1, TEAL, nil)
		P(m, V(7.3, 0.1, 0.9), 7.35, 0.3, -6.1, TEAL, nil)
		for _, x in { 3.7, 7.35, 11 } do P(m, V(0.14, 1.2, 0.9), x, 0.6, -6.1, TEAL:Lerp(WHITE, 0.15), nil) end
		P(m, V(0.14, 0.9, 0.8), 10.95, 1.74, -6.1, CLAY, nil) -- bookend
		blob(m, V(0.6, 0.5, 0.5), 4.6, 0.6, -6, rgb(255, 214, 196)) -- shells, a conch, a starfish and a boat below
		blob(m, V(0.34, 0.3, 0.3), 5.05, 0.5, -5.9, rgb(255, 240, 220))
		P(m, V(1.3, 0.5, 0.7), 6.2, 0.62, -6.1, rgb(236, 200, 140), M.Fabric)
		P(m, V(1.1, 0.16, 0.7), 8.6, 0.44, -6.1, BOOKS[4])
		P(m, V(1, 0.16, 0.66), 8.65, 0.6, -6.1, BOOKS[3], nil, 0, 6)
		can(m, 0.5, 0.5, 9.9, 0.36, -6.1, CORAL)
		bush(m, 0.8, 0.5, 0.8, 9.9, 0.84, -6.1)
	end)
	section("BookRow", function(m)
		for i = 1, 14 do
			local w, h = rnd(0.2, 0.3), rnd(0.98, 1.3)
			book(m, w, h, 0.8, 4.2 + i * 0.44, 1.29, -6.1, BOOKS[(i * 3) % #BOOKS + 1]).Name = "Book" .. i
		end
	end)

	section("Desk", function(m)
		P(m, V(4.8, 0.16, 2.2), 8.3, 2.62, 1, rgb(244, 200, 144), M.Wood)
		P(m, V(4.5, 0.36, 1.9), 8.3, 2.36, 1, WOOD2, M.Wood)
		for _, x in { 6.15, 10.45 } do for _, z in { 0.15, 1.85 } do P(m, V(0.22, 2.3, 0.22), x, 1.15, z, WOOD2, M.Wood) end end
		P(m, V(4.2, 0.12, 0.12), 8.3, 0.6, 1.85, WOOD2, M.Wood)
		can(m, 0.34, 0.5, 6.35, 2.7, 1.5, TEAL) -- pencils
		for i = 0, 3 do P(m, V(0.06, 0.7, 0.06), 6.27 + i * 0.06, 3.3, 1.45 + i % 2 * 0.1, BOOKS[i + 1], nil, rnd(-10, 10), 0, rnd(-12, 12)) end
		P(m, V(0.8, 0.02, 1), 8.9, 2.72, 0.9, WHITE, nil, 0, 8)
		P(m, V(0.8, 0.02, 1), 8.1, 2.71, 0.7, rgb(255, 250, 236), nil, 0, -6)
	end)
	section("Chair", function(m)
		P(m, V(1.7, 0.16, 1.6), 8.3, 1.42, -1.2, CORAL, nil)
		P(m, V(1.5, 0.1, 1.4), 8.3, 1.52, -1.2, rgb(255, 236, 200), M.Fabric)
		for _, x in { 7.58, 9.02 } do
			P(m, V(0.18, 1.4, 0.18), x, 0.7, -0.5, CORAL, nil)
			P(m, V(0.18, 3.1, 0.18), x, 1.55, -1.92, CORAL, nil)
		end
		for i = 0, 2 do P(m, V(1.3, 0.24, 0.1), 8.3, 2.1 + i * 0.42, -1.92, CORAL, nil) end
		m.WorldPivot = O * C(8.3, 0, -2.01)
	end)
	section("DeskLamp", function(m)
		can(m, 0.8, 0.12, 10.1, 2.7, 0.5, TEAL)
		bar(m, V(10.1, 2.8, 0.5), V(10.35, 3.9, 0.3), 0.1, TEAL)
		bar(m, V(10.35, 3.9, 0.3), V(9.75, 4.6, 0.6), 0.1, TEAL)
		P(m, V(0.5, 0.75, 0.75), 9.62, 4.5, 0.66, TEAL, nil, 0, -20, 60, "Part", Enum.PartType.Cylinder)
		P(m, V(0.2, 0.5, 0.5), 9.52, 4.32, 0.7, rgb(246, 232, 208), nil, 0, -20, 60, "Part", Enum.PartType.Cylinder).Name = "Bulb"
		light(m, "PointLight", 9.4, 4.1, 0.9, { Color = rgb(255, 196, 126), Brightness = 1.5, Range = 11, Enabled = false })
		m.WorldPivot = O * C(10.1, 2.7, 0.5)
	end)
	section("Books", function(m)
		for s, k in { { 6.9, 0.45, 5 }, { 9.85, 1.5, 4 }, { 6.75, 1.45, 0 } } do
			if k[3] > 0 then
				section("Pile" .. s, function(p)
					for i = 0, k[3] - 1 do
						local b = book(p, 0.24, rnd(1, 1.2), 0.8, 0, 0, 0, BOOKS[(i * 3 + s * 2) % #BOOKS + 1])
						b.Name = "Book" .. i + 1
						b.WorldPivot = b:GetBoundingBox()
						b:PivotTo(O * C(k[1] + rnd(-0.08, 0.08), 2.83 + i * 0.25, k[2]) * CFrame.Angles(0, rad(rnd(-14, 14)), rad(90)))
					end
				end, m)
			end
		end
	end)
	section("TextbookOpen", function(m) -- stands like a tent with its cover to the camera and room for a phone behind it
		for s = -1, 1, 2 do
			at(8.3, 2.7, 1.25, s * 24, function()
				P(m, V(0.86, 1.3, 0.05), s * 0.44, 0.65, 0, rgb(78, 128, 204))
				P(m, V(0.8, 1.22, 0.07), s * 0.42, 0.65, -0.05, rgb(255, 250, 236))
				if s == 1 then
					local g = gui(P(m, V(0.84, 1.28, 0.02), s * 0.44, 0.65, 0.03, rgb(78, 128, 204)), nil, 150)
					text(g, 63, 48, 112, 50, "MATH", WHITE)
					text(g, 63, 96, 90, 40, "a\u{00B2}+b\u{00B2}", rgb(255, 222, 120))
					box(g, 63, 148, 80, 8, WHITE, 1)
				end
			end)
		end
		P(m, V(0.1, 1.3, 0.1), 8.3, 3.35, 1.24, rgb(60, 104, 176))
		m.WorldPivot = O * C(8.3, 2.7, 1.1)
	end)
	hide(section("TextbookClosed", function(m)
		P(m, V(0.9, 0.2, 1.3), 8.3, 2.8, 1, rgb(255, 250, 236))
		P(m, V(0.94, 0.05, 1.34), 8.3, 2.725, 1, rgb(78, 128, 204))
		local p = P(m, V(0.94, 0.05, 1.34), 8.3, 2.915, 1, rgb(78, 128, 204))
		P(m, V(0.06, 0.24, 1.34), 7.83, 2.82, 1, rgb(60, 104, 176))
		text(gui(p, Enum.NormalId.Top, 150), 70, 60, 120, 54, "MATH", WHITE)
		m.WorldPivot = O * C(8.3, 2.7, 1)
	end))
	section("Cushion", function(m)
		blob(m, V(2.1, 0.44, 2.1), 1.5, 0.16, 0, CORAL, M.Fabric)
		blob(m, V(0.24, 0.1, 0.24), 1.5, 0.38, 0, rgb(255, 224, 190))
	end)
	hide(section("LowTable", function(m)
		P(m, V(2.5, 0.14, 1.5), 2.7, 1.13, 1.5, rgb(244, 200, 144), M.Wood)
		for _, x in { 1.65, 3.75 } do for _, z in { 0.95, 2.05 } do P(m, V(0.16, 1.1, 0.16), x, 0.55, z, WOOD2, M.Wood) end end
	end))
	hide(section("Futon", function(m)
		P(m, V(5.6, 0.34, 2.9), 3.3, 0.17, -2.6, rgb(255, 250, 240), M.Fabric)
		P(m, V(3.4, 0.14, 3), 4.5, 0.41, -2.6, TEAL:Lerp(WHITE, 0.25), M.Fabric)
		for i = 0, 2 do P(m, V(0.24, 0.15, 3.02), 3.4 + i * 0.9, 0.412, -2.6, WHITE, M.Fabric) end
		section("Pillow", function(p) blob(p, V(1.7, 0.7, 2.2), 1.5, 0.52, -2.6, WHITE, M.Fabric) end, m)
	end))
	section("Rug", function(m)
		for i = 0, 8 do P(m, V(0.5, 0.04, 4), 2.9 + (i - 4) * 0.5, 0.02, 0.2, i % 2 == 0 and rgb(255, 238, 208) or i % 4 == 1 and TEAL:Lerp(WHITE, 0.3) or rgb(250, 168, 144), M.Fabric) end
	end)
	section("Lanterns", function(m)
		for i, k in { { 3.9, -5.4, 8 }, { 6.2, -6.2, 7.2 }, { 8.6, -6.2, 8 }, { 11.6, -5.6, 7.2 }, { 4.2, 4.6, 8.6 }, { 10.4, 4.6, 8.7 } } do
			local x, z, y = k[1], k[2], k[3]
			bar(m, V(x, 10, z), V(x, y + 0.5, z), 0.04, INK)
			blob(m, V(0.9, 1, 0.9), x, y, z, rgb(246, 232, 208)).Name = "Bulb"
			can(m, 0.5, 0.1, x, y + 0.44, z, BEAM)
			can(m, 0.5, 0.1, x, y - 0.54, z, BEAM)
			if i ~= 6 then light(m, "PointLight", x, y - 0.8, z, { Color = rgb(255, 190, 118), Brightness = 0.9, Range = 12, Enabled = false }) end
		end
		light(m, "PointLight", 2.2, 3.4, 2.4, { Color = rgb(255, 200, 140), Brightness = 0.6, Range = 8, Enabled = false }).Parent.Name = "NearWall"
	end)
	hide(section("WallGlow", function(m) -- her message: a soft light on his side of the wall
		light(m, "PointLight", 1.6, 2.6, 1.6, { Color = rgb(255, 176, 196), Brightness = 2.2, Range = 9 })
	end))
	section("Dressing", function(m)
		pot(m, 1.3, 12.7, 0, -5.7, CLAY, 3.2)
		pot(m, 0.9, 11.9, 0, -4.7, rgb(250, 240, 224), "bush", rgb(255, 160, 184))
		pot(m, 1, 12.9, 0, 4.9, TEAL, "bush", rgb(250, 200, 96))
		for i = 0, 7 do -- a net drying over the right part of the rail, with floats
			bar(m, V(11.3 + i * 0.32, 2.9, -6.8), V(11.1 + i * 0.36, 1 + i % 2 * 0.3, -6.72), 0.035, rgb(120, 168, 172))
			if i < 6 then bar(m, V(11.3, 2.7 - i * 0.3, -6.78), V(13.5, 2.6 - i * 0.28, -6.78), 0.035, rgb(120, 168, 172)) end
		end
		for i, k in { { 11.5, 2.2 }, { 12.3, 1.5 }, { 13.2, 2.3 } } do blob(m, V(0.42, 0.42, 0.42), k[1], k[2], -6.66, i == 2 and WHITE or CORAL) end
		for i = 0, 4 do P(m, V(0.5, 0.13, 0.1), 12.55 + math.cos(rad(i * 72 + 18)) * 0.2, 2.5 + math.sin(rad(i * 72 + 18)) * 0.2, -6.62, rgb(250, 150, 96), nil, 0, 0, i * 72 + 18) end -- starfish
	end)

	---------------- the house on the right
	section("House", function(m)
		local WALL = rgb(255, 230, 196)
		P(m, V(0.4, 10.2, 1.2), 14.1, 5.1, -2.2, WALL, M.Plaster)
		P(m, V(0.4, 10.2, 5.4), 14.1, 5.1, 5.3, WALL, M.Plaster)
		P(m, V(0.4, 3.2, 4.2), 14.1, 8.6, 0.5, WALL, M.Plaster)
		for _, z in { -1.72, 2.72 } do P(m, V(0.56, 7.3, 0.3), 14.05, 3.65, z, TEAL, nil) end
		P(m, V(0.56, 0.34, 4.74), 14.05, 7.2, 0.5, TEAL, nil)
		P(m, V(12, 13.2, 0.4), 20.1, 3.5, -2.8, WALL, M.Plaster) -- towards the sea
		P(m, V(0.4, 13.2, 10.8), 26, 3.5, 2.6, WALL, M.Plaster)
		P(m, V(12, 13.2, 0.4), 20.1, 3.5, 8, WALL, M.Plaster)
		P(m, V(6, 0.3, 10.4), 17, -0.15, 2.6, rgb(232, 176, 128), M.WoodPlanks) -- the hall behind the door
		P(m, V(0.3, 10, 10.4), 19.6, 5, 2.6, rgb(255, 214, 160), M.Plaster)
		P(m, V(0.1, 1.4, 1.1), 19.4, 5.2, 0.3, CORAL)
		P(m, V(0.1, 1.1, 0.8), 19.34, 5.2, 0.3, rgb(150, 214, 220))
		P(m, V(1, 2.6, 1.8), 18.9, 1.3, 1.9, WOOD2, M.Wood)
		pot(m, 0.7, 18.8, 2.6, 1.9, TEAL, "bush", rgb(255, 160, 184))
		light(m, "PointLight", 17, 6.4, 1, { Color = rgb(255, 200, 134), Brightness = 1.2, Range = 13 })
		for i = 0, 7 do -- roof
			P(m, V(13.4, 0.4, 1.1), 20, 10.3 + i * 0.5, -3.2 + i * 0.86, CLAY:Lerp(rgb(206, 104, 74), i % 2 * 0.6), M.Plaster, 30)
			P(m, V(13.4, 0.4, 1.1), 20, 10.3 + i * 0.5, 8.6 - i * 0.86, CLAY:Lerp(rgb(206, 104, 74), i % 2 * 0.6), M.Plaster, -30)
		end
		for _, x in { 17.4, 22.6 } do -- windows with shutters, seen from the beach
			P(m, V(2, 2.6, 0.1), x, 5.6, -3.02, rgb(146, 206, 222), M.SmoothPlastic)
			P(m, V(0.12, 2.6, 0.14), x, 5.6, -3.06, WHITE)
			P(m, V(2, 0.12, 0.14), x, 5.6, -3.06, WHITE)
			for s = -1, 1, 2 do P(m, V(0.9, 2.8, 0.14), x + s * 1.5, 5.6, -3.08, TEAL, nil) end
			P(m, V(2.6, 0.5, 0.6), x, 4, -3.2, CLAY)
			bush(m, 2.8, 1, 1, x, 4.1, -3.2, pick({ rgb(255, 152, 186), rgb(250, 200, 96) }))
		end
		bush(m, 4, 3.4, 1.6, 24.4, 6.8, -3, rgb(248, 122, 168))
	end)
	section("HouseDoor", function(m)
		P(m, V(0.2, 6.96, 4.1), 14.1, 3.52, 0.5, TEAL:Lerp(WHITE, 0.1), nil)
		for _, y in { 1.7, 5 } do P(m, V(0.26, y < 2 and 2.2 or 3, 3), 14.1, y, 0.5, TEAL:Lerp(WHITE, 0.28)) end
		for i = -2, 2 do P(m, V(0.28, 2.9, 0.05), 14.1, 5, 0.5 + i * 0.5, TEAL) end
		for s = -1, 1, 2 do blob(m, V(0.26, 0.26, 0.26), 14.1 + s * 0.24, 3.3, 2.1, rgb(250, 200, 96)) end
		m.WorldPivot = O * C(14.1, 0, -1.55)
	end)
	section("Steps", function(m)
		P(m, V(4.1, 0.3, 4.2), 16, -0.15, -5.1, WOOD, M.WoodPlanks)
		for i = 1, 6 do
			P(m, V(3.8, 0.2, 1.16), 16, -i * 0.5 - 0.1, -6.7 - i * 1.05, WOOD:Lerp(WOOD2, rnd(0, 1)), M.Wood)
			P(m, V(3.7, 0.36, 0.1), 16, -i * 0.5 + 0.2, -6.3 - i * 1.05, PALE, nil)
		end
		for s = -1, 1, 2 do
			bar(m, V(16 + s * 1.95, -0.3, -7), V(16 + s * 1.95, -3.4, -13.4), 0.24, PALE, nil, 0.5)
			local last
			for i = 0, 3 do
				local y, z = -i * 1.02, -7.2 - i * 2.1
				P(m, V(0.24, 3, 0.24), 16 + s * 2.06, y + 0.9, z, PALE, nil)
				blob(m, V(0.34, 0.34, 0.34), 16 + s * 2.06, y + 2.5, z, TEAL)
				local top = V(16 + s * 2.06, y + 2.1, z)
				if last then
					local mid = (last + top) / 2 - V(0, 0.28, 0)
					bar(m, last, mid, 0.13, rgb(240, 214, 160), M.Fabric)
					bar(m, mid, top, 0.13, rgb(240, 214, 160), M.Fabric)
				end
				last = top
			end
		end
		P(m, V(0.24, 3, 0.24), 18, 1.5, -3.3, PALE, nil)
		P(m, V(0.12, 0.14, 4), 18, 2.8, -5.2, PALE, nil)
		pot(m, 0.9, 17.3, 0, -3.5, CLAY, "bush", rgb(255, 152, 186))
	end)

	---------------- the beach
	local function ground(m, x0, x1)
		P(m, V(x1 - x0, 1, 86), (x0 + x1) / 2, -3.5, 17.5, SAND, M.Sand)
		P(m, V(x1 - x0, 1, 22), (x0 + x1) / 2, -4.8, -36.42, SAND, M.Sand, -6.8) -- slopes under the water
	end
	local STOPS = { { 24, rgb(164, 226, 208) }, { 38, rgb(112, 208, 198) }, { 62, rgb(62, 180, 192) }, { 120, rgb(38, 148, 192) }, { 300, rgb(40, 118, 186) }, { 900, rgb(66, 138, 212) }, { 2100, rgb(120, 180, 226) } }
	local function water(m, x0, x1) -- bands of colour that get longer with the distance, so that they look equally thin
		local d = 27
		while d < 2050 do
			local far, c = d * 1.085, STOPS[#STOPS][2]
			for i = 2, #STOPS do
				if d < STOPS[i][1] then
					c = STOPS[i - 1][2]:Lerp(STOPS[i][2], math.clamp((d - STOPS[i - 1][1]) / (STOPS[i][1] - STOPS[i - 1][1]), 0, 1))
					break
				end
			end
			local p = P(m, V(x1 - x0, 1, far - d), (x0 + x1) / 2, -4.1, -(d + far) / 2, c)
			p.CastShadow, p.Reflectance = false, 0.03
			d = far
		end
	end
	local function strokes(m, n, x0, x1, neon) -- long flat strokes of foam, each swelling and fading in Moves.waves
		for i = 1, n do
			local d = 60 * (neon and 14 or 9) ^ ((i - 0.5) / n)
			local wide = d * rnd(0.05, 0.16)
			local s = rng:NextNumber()
			local col = neon and rgb(255, 240, 196) or s < 0.5 and rgb(244, 254, 252) or s < 0.8 and rgb(132, 222, 226) or rgb(34, 116, 190)
			local x = neon and d * 0.03 + rnd(-1, 1) * (3 + d * 0.03) or rnd(x0, math.min(x1, d * 0.9))
			local p = blob(m, V(neon and wide * 0.6 or wide, 0.12, d * d * 0.00013 * rnd(0.7, 1.3) + 0.2), x, -3.58, -d, col, neon and M.Neon or nil)
			p.CastShadow = false
			p:SetAttribute("K", V(p.Size.X, rnd(5, 9), rng:NextNumber()))
			p:SetAttribute("Drift", d * 0.06)
		end
	end
	section("Sand", function(m)
		ground(m, EDGE, 110)
		for i = 1, 70 do -- shells, pebbles, tufts
			local x, z = rnd(2, 34), rnd(-27, -9)
			blob(m, V(rnd(0.12, 0.3), 0.12, rnd(0.12, 0.26)), x, -2.98, z, pick({ WHITE, rgb(255, 206, 190), rgb(232, 204, 160), rgb(200, 180, 160) }), nil, 0, rnd(0, 180))
		end
		for i = 1, 16 do blob(m, V(rnd(3, 7), rnd(0.3, 0.7), rnd(2, 4)), rnd(3, 44), -3.04, rnd(-22, -9), SAND:Lerp(WHITE, 0.2), M.Sand) end
		for i = 1, 22 do -- beach grass along the porch and the steps
			local x, z = i < 13 and rnd(1, 13) or rnd(18.6, 34), i < 13 and rnd(-9, -7.6) or rnd(-13, -5)
			for k = -2, 2 do blob(m, V(0.12, rnd(1.2, 2.2), 0.06), x + k * 0.12, -2.4, z, pick({ rgb(170, 200, 112), rgb(146, 186, 108) }), nil, rnd(-14, 14), 0, k * -12) end
		end
		for i = 1, 6 do bush(m, 3, 1.9, 2, 1.6 + i * 2.1, -3.1, 9, i % 2 == 0 and rgb(140, 178, 232) or nil) end
	end)
	section("Bench", function(m)
		for i = 0, 3 do P(m, V(5, 0.14, 0.38), 12, -1.57, -23.35 - i * 0.43, rgb(244, 236, 220), nil) end
		for i = 0, 2 do P(m, V(5, 0.34, 0.12), 12, -0.9 + i * 0.46, -23.06 + i * 0.07, rgb(244, 236, 220), nil) end
		for s = -1, 1, 2 do
			P(m, V(0.24, 1.4, 1.7), 12 + s * 2.1, -2.34, -23.95, TEAL, nil)
			P(m, V(0.24, 1.9, 0.2), 12 + s * 2.1, -0.8, -22.98, TEAL, nil, 6)
			P(m, V(0.3, 0.14, 1.6), 12 + s * 2.3, -0.7, -23.95, TEAL, nil)
			P(m, V(0.2, 0.8, 0.2), 12 + s * 2.3, -1.1, -24.6, TEAL, nil)
		end
	end)
	section("Sea", function(m)
		water(m, EDGE, 1020)
		section("Waves", function(w) strokes(w, 120, 2, 260) end, m)
		section("Glints", function(w)
			for i = 1, 70 do
				local d = 50 * 8 ^ rng:NextNumber()
				local p = P(w, V(0.05, 0.05, 0.05), rnd(-0.5, 0.6) * d + 8, -3.5 + d * 0.001, -d, WHITE, M.Neon, 0, 0, 45)
				p:SetAttribute("K", V(d * rnd(0.003, 0.0065), rnd(1.6, 4), rng:NextNumber()))
			end
		end, m)
		for n = 1, 3 do -- a line of foam rolling in
			section("Breaker" .. n, function(b)
				local p = P(b, V(120, 0.05, 6), 30, -3.55, -58, WHITE)
				p.Transparency, p.CastShadow = 1, false
				local g = gui(p, Enum.NormalId.Top, 14)
				for k, c in { { 46, 5, rgb(150, 232, 226) }, { 52, 9, WHITE }, { 62, 3, WHITE } } do
					local pts = {}
					for i = 0, 40 do pts[i + 1] = { i * 42, c[1] + math.noise(i * 0.37, n * 3.3, k < 3 and 0 or 5) * 34 + math.sin(i * 1.3 + n) * 5 } end
					curve(g, pts, c[2], c[3]):SetAttribute("Thick", c[2])
				end
				b.WorldPivot = O * C(30, -3.55, -58)
			end, m)
		end
		section("Swash", function(w) -- a scalloped edge of thin water on the sand
			for i = 0, 26 do
				local x, d = 1 + i * 2.9 + rnd(-0.5, 0.5), rnd(4, 6.4)
				can(w, d + 0.7, 0.03, x, -3.64, -33 + rnd(-0.5, 0.5), rgb(252, 255, 253)).CastShadow = false
				can(w, d, 0.03, x, -3.61 + i % 3 * 0.004, -33.35, rgb(176, 240, 224)).CastShadow = false
			end
			local old = w:GetChildren()
			w.WorldPivot = O * C(30, -3.6, -30.5) * CFrame.Angles(rad(-6.8), 0, 0)
			for _, p in old do p.CFrame = w.WorldPivot * (O * C(30, -3.64, -30.5)):ToObjectSpace(p.CFrame) * C(0.03, 0, 0) end
		end, m)
		section("Islands", function(w)
			for _, k in { { 210, -640, 190, 62, rgb(132, 190, 200) }, { 330, -720, 260, 96, rgb(150, 196, 216) }, { 96, -420, 46, 15, rgb(116, 182, 168) }, { 118, -424, 30, 24, rgb(104, 172, 158) }, { 470, -600, 200, 70, rgb(132, 190, 200) } } do
				blob(w, V(k[3], k[4] * 2, 60), k[1], -6, k[2], k[5])
			end
			can(w, 5, 17, 100, 8, -416, WHITE) -- the lighthouse
			for i = 0, 1 do can(w, 5.1, 3, 100, 12 + i * 6, -416, CORAL) end
			can(w, 3.6, 3, 100, 25, -416, rgb(255, 232, 160))
			blob(w, V(5, 4, 5), 100, 28.4, -416, CORAL)
			for _, k in { { 46, -62, 5 }, { 51, -66, 3.4 }, { 43, -58, 2.4 } } do -- rocks by the shore
				blob(w, V(k[3] * 1.3, k[3] * 1.2, k[3]), k[1], -3.9, k[2], rgb(176, 158, 158), M.Slate, 0, k[3] * 20)
				blob(w, V(k[3] * 1.5, 0.14, k[3] * 1.25), k[1], -3.56, k[2], WHITE)
			end
		end, m)
		section("Boat", function(b)
			local x, z = 26, -170
			blob(b, V(13, 5, 4.6), x, -2.6, z, WHITE)
			P(b, V(11.4, 0.5, 3.6), x, -0.9, z, WOOD2)
			P(b, V(12.6, 0.6, 4.4), x, -2.3, z, CORAL).Transparency = 1
			can(b, 0.5, 18, x + 0.6, -1, z, WOOD2)
			P(b, V(0.3, 14, 6.6), x - 3, 8.5, z, rgb(255, 250, 240), nil, 0, 90, 0, "WedgePart")
			P(b, V(0.3, 11, 4.4), x + 3.1, 7, z, CORAL, nil, 0, -90, 0, "WedgePart")
			b.WorldPivot = O * C(x, -3, z)
		end, m)
	end)
	section("Gulls", function(m)
		for i = 1, 3 do
			section("Gull" .. i, function(g)
				local x, y, z = ({ 20, 4, 34 })[i], ({ 22, 30, 26 })[i], ({ -70, -95, -90 })[i]
				blob(g, V(0.7, 0.7, 2), x, y, z, WHITE)
				for s, name in { [-1] = "WingL", [1] = "WingR" } do
					local w = blob(g, V(2.8, 0.14, 0.8), x + s * 1.3, y, z, WHITE)
					w.Name, w.PivotOffset = name, C(-s * 1.3, 0, 0)
				end
				g.WorldPivot = O * C(x, y, z)
			end, m)
		end
	end)
	section("SeaLeft", function(m) -- everything behind and beside Nell's home
		ground(m, -110, EDGE)
		water(m, -1020, EDGE)
		section("WavesLeft", function(w) strokes(w, 70, -260, 0) end, m)
		for _, k in { { -150, -560, 190, 50, rgb(140, 194, 210) }, { -60, -700, 150, 30, rgb(156, 202, 220) }, { -330, -600, 260, 90, rgb(132, 190, 200) } } do blob(m, V(k[3], k[4] * 2, 60), k[1], -6, k[2], k[5]) end
		for i = 1, 9 do bush(m, rnd(5, 9), rnd(3, 6), 5, -3 - i * 3.2, -3.4, rnd(-10, -4), i % 3 == 0 and rgb(255, 160, 190) or nil) end
		for i = 1, 20 do for k = -1, 1 do blob(m, V(0.14, rnd(1.2, 2.2), 0.06), -i * 1.4 + k * 0.16, -2.4, -13 + rnd(-2, 2), rgb(160, 194, 112), nil, 0, 0, k * -14) end end
	end)
	section("Village", function(m) -- Costa Lume on its hill, far behind the camera: only the beach shots see it
		for _, k in { { -40, 84, 130, 20 }, { 40, 96, 150, 34 }, { 110, 84, 120, 22 }, { -100, 96, 120, 30 } } do blob(m, V(k[3], k[4] * 2, 60), k[1], -4, k[2], rgb(140, 190, 120)) end
		for i = 0, 20 do
			local x, row = -52 + i * 7 + rnd(-1, 1), i % 3
			local y, z, w, h = row * 7 - 2, 56 + row * 7, rnd(5.4, 7), rnd(7, 10)
			P(m, V(w, h + 6, 6), x, y + h / 2 - 3, z, pick({ rgb(255, 246, 232), rgb(255, 214, 190), rgb(255, 232, 176), rgb(190, 226, 226), rgb(255, 196, 190) }), M.Plaster)
			for s = -1, 1, 2 do P(m, V(w + 0.6, 1.9, 3.4), x, y + h + 0.95, z + s * 1.7, CLAY, M.Plaster, 0, s * 90 - 90, 0, "WedgePart") end
			for k = 0, 3 do
				local p = P(m, V(0.9, 1.4, 0.1), x + (k % 2 - 0.5) * w * 0.5, y + h - 2 - k // 2 * 3, z - 3.02, rgb(110, 160, 182))
				p.Name = "Window"
			end
			if i % 2 == 0 then bush(m, 5, 4, 4, x + 3.4, y - 1, z - 4) end
		end
	end)
	hide(section("Night", function(m)
		local moon = disk(m, 54, 1, 40, 170, -900, rgb(255, 246, 214), M.Neon)
		moon.Name = "Moon"
		section("MoonPath", function(w) strokes(w, 60, 0, 1, true) end, m)
		for _, w in root.Village:GetChildren() do -- lit windows
			if w.Name == "Window" and rng:NextNumber() < 0.7 then
				local p = P(m, V(0.92, 1.42, 0.06), 0, 0, 0, pick({ rgb(255, 208, 120), rgb(255, 190, 104), rgb(255, 226, 160) }), M.Neon)
				p.CFrame = w.CFrame * C(0, 0, -0.06)
			end
		end
		blob(m, V(4, 4, 4), 100, 26.5, -414, rgb(255, 232, 160), M.Neon)
		for _, x in { 17.4, 22.6 } do for s = -1, 1, 2 do for k = -1, 1, 2 do P(m, V(0.86, 1.16, 0.04), x + s * 0.5, 5.6 + k * 0.66, -3.09, rgb(255, 208, 120), M.Neon) end end end
		for _, x in { 13.9, 18.1 } do -- lanterns at the foot of the steps
			can(m, 0.5, 0.7, x, -3, -14.2, rgb(255, 206, 132), M.Neon)
			light(m, "PointLight", x, -1.9, -14.4, { Color = rgb(255, 190, 118), Brightness = 1.2, Range = 12 })
		end
		can(m, 0.5, 0.7, 15.4, -3, -23.4, rgb(255, 206, 132), M.Neon)
		light(m, "PointLight", 15.2, -1.6, -24.6, { Color = rgb(255, 190, 118), Brightness = 1.2, Range = 11 })
	end))
	hide(section("DarkSea", function(m) -- stands in front of the shared wall, z 5.3
		local w = P(m, V(0.05, 15, 0.1), 0, 5.6, 5.3, rgb(20, 44, 88))
		w.Name = "Water"
		for s = -1, 1, 2 do for i = 0, 29 do
			local p = blob(m, V(0.34, 0.72, 0.16), 0, -1.6 + i * 0.5, 5.36, rgb(226, 244, 250))
			p.Name = "Foam"
			p:SetAttribute("K", V(s, i * 0.9 + s, 0))
		end end
		for i = 0, 27 do
			local p = blob(m, V(0.05, 0.07, 0.06), 0, -1.6 + i * 0.53, 5.4, i % 3 == 0 and rgb(150, 196, 226) or rgb(48, 86, 142))
			p.Name = "Wavelet"
			p:SetAttribute("K", V(rnd(0.7, 1.7), i * 2.4, rnd(-1, 1)))
		end
	end))
	return finish("101_Porch", { "Clock", "HourHand", "MinuteHand", "Calendar", "Jar", "Coins1", "Coins6", "BookRow", "Book14", "Chair", "DeskLamp", "Books", "Pile2", "TextbookOpen", "TextbookClosed",
		"Cushion", "LowTable", "Futon", "Pillow", "Lanterns", "WallGlow", "HouseDoor", "Bench", "Sea", "SeaLeft", "Village", "Night", "DarkSea", "Gulls" })
end

---------------------------------------------------------------- run
local out = {}
for name, fn in { Porch = porch } do
	if not ONLY or ONLY[name] then table.insert(out, fn()) end
end
assert(not workspace:FindFirstChild("101_Porch"))
return table.concat(out, "\n")
