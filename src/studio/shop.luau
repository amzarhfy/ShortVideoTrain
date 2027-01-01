-- Builds workspace.Shop, Clara's tailor shop (x = 1000), open on the +Z (camera) side.
-- Coordinates are local to the room: x across, y up, back wall face at z = -7.5. The door stands in a wall set across the back left corner.
-- Switch the lamps with:  for _, d in folder:GetDescendants() do if d:IsA("Light") then d.Enabled = on elseif d.Name == "Flame" or d.Name == "Dark" then d.Transparency = on and 0 or 1 end end
local M, rgb, rad = Enum.Material, Color3.fromRGB, math.rad
local rng = Random.new(5)
local old = workspace:FindFirstChild("Shop")
if old then old:Destroy() end
local shop = Instance.new("Model")
shop.Name = "Shop"
shop.Parent = workspace
local O = CFrame.new(1000, 0, 0)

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
local function section(name, fn)
	local m = Instance.new("Model")
	m.Name = name
	fn(m)
	m.Parent = shop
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
local function at(x, y, z, ry, fn)
	local home = O
	O = O * CFrame.new(x, y, z) * CFrame.Angles(0, rad(ry or 0), 0)
	fn()
	O = home
end
local function archTrim(par, cx, cy, r, w, d, z, n, col, mat)
	for i = 1, n do
		local a = 180 * (i - 0.5) / n
		P(par, V(w, math.pi * (r + w / 2) / n * 1.06, d), cx + math.cos(rad(a)) * (r + w / 2), cy + math.sin(rad(a)) * (r + w / 2), z, col, mat, 0, 0, a)
	end
end
local function pick(t) return t[rng:NextInteger(1, #t)] end

local SAGE, SAGE2, CREAM, GOLD = rgb(120, 142, 104), rgb(132, 154, 114), rgb(240, 224, 190), rgb(214, 160, 58)
local OAK, PINE, DARK, IRON = rgb(112, 66, 36), rgb(182, 118, 64), rgb(66, 36, 22), rgb(30, 28, 32)
local LINEN, LEAF = rgb(250, 244, 230), rgb(80, 120, 58)
local CLOTH = { rgb(196, 62, 54), rgb(232, 164, 60), rgb(60, 110, 160), rgb(222, 128, 138), rgb(92, 140, 92), rgb(128, 82, 148), rgb(240, 214, 160), rgb(64, 140, 142), rgb(226, 112, 62) }
local BACK, TOP, H = -7.5, 3, 11.5 -- back wall face, table surface, ceiling
local WX, WR, SILL, SPRING = -0.8, 2.9, 3, 6 -- window centre, half width, sill, start of the arch

section("Floor", function(m)
	P(m, V(22, 1, 23), 0, -0.6, 3.5, DARK, M.Wood)
	for i = 0, 16 do
		local z, far = 14.5 - rng:NextNumber(0, 5), false
		local x = -9.6 + 1.2 * i
		while z > -8 do
			local len = math.min(rng:NextNumber(5, 8), z + 8.2)
			P(m, V(1.16, 0.12, len - 0.04), x, -0.06, z - len / 2, PINE:Lerp(rng:NextNumber() < 0.5 and OAK or rgb(206, 146, 88), rng:NextNumber(0, 0.5)), M.Wood)
			z -= len
		end
	end
end)
section("Walls", function(m)
	local function paper(w, x, skip) -- wallpaper stripes with cream sprigs on a wall plane at z = 0
		for i = 0, math.floor(w / 1.1) - 1 do
			local px = x - w / 2 + 0.55 + 1.1 * i
			if not (skip and skip(px)) then
				P(m, V(0.5, H - 3.6, 0.05), px, (H + 3.6) / 2, 0.02, SAGE2, M.Fabric)
				for y = 4.6, H - 0.8, 1.5 do
					local yy = y + (i % 2) * 0.75
					P(m, V(0.16, 0.16, 0.05), px, yy, 0.05, CREAM, M.Fabric, 0, 0, 45)
					P(m, V(0.06, 0.34, 0.04), px, yy - 0.24, 0.045, rgb(84, 104, 72), M.Fabric)
				end
			end
		end
	end
	local function wainscot(w, x)
		P(m, V(w, 3.3, 0.16), x, 1.65, 0.08, CREAM, M.Wood)
		P(m, V(w, 0.5, 0.3), x, 0.25, 0.15, OAK, M.Wood)
		P(m, V(w, 0.22, 0.4), x, 3.4, 0.2, OAK, M.Wood)
		for i = 0, math.floor(w / 0.8) do P(m, V(0.06, 2.7, 0.05), x - w / 2 + 0.8 * i, 1.85, 0.17, rgb(206, 186, 148), M.Wood) end
	end
	-- back wall with the arched window
	local L, R = WX - WR, WX + WR
	P(m, V(L + 5.6, H, 1), (L - 5.6) / 2, H / 2, BACK - 0.5, SAGE, M.Plaster)
	P(m, V(10.9 - R, H, 1), (R + 10.9) / 2, H / 2, BACK - 0.5, SAGE, M.Plaster)
	P(m, V(2 * WR, SILL, 1), WX, SILL / 2, BACK - 0.5, SAGE, M.Plaster)
	for i = 1, 20 do
		local x = -WR + (i - 0.5) * WR / 10
		local y = SPRING + math.sqrt(WR * WR - x * x)
		P(m, V(WR / 10, H - y, 1), WX + x, (H + y) / 2, BACK - 0.5, SAGE, M.Plaster)
	end
	at(0, 0, BACK, 0, function()
		paper(15, 2.5, function(x) return math.abs(x - WX) < WR + 0.6 end)
		wainscot(L + 5, (L - 5) / 2)
		wainscot(10 - R, (R + 10) / 2)
		P(m, V(2 * WR, SILL - 0.1, 0.16), WX, SILL / 2 - 0.05, 0.08, CREAM, M.Wood)
		P(m, V(2 * WR, 0.5, 0.3), WX, 0.25, 0.14, OAK, M.Wood)
		for i = 0, 7 do P(m, V(0.06, 2.3, 0.05), WX - WR + 0.1 + 0.8 * i, 1.7, 0.17, rgb(206, 186, 148), M.Wood) end
	end)
	-- side walls
	at(10, 0, 3.25, -90, function() P(m, V(23, H, 1), 0, H / 2, -0.5, SAGE, M.Plaster) paper(21, 0) wainscot(21.5, 0) end)
	at(-10, 0, 6, 90, function() P(m, V(17.4, H, 1), 0, H / 2, -0.5, SAGE, M.Plaster) paper(17, 0) wainscot(17, 0) end)
	-- corner wall round the door
	at(-7.5, 0, -5, 45, function()
		for s = -1, 1, 2 do
			P(m, V(1.85, H, 1), s * 3.175, H / 2, -0.5, SAGE, M.Plaster)
			P(m, V(0.95, 3.3, 0.16), s * 3.075, 1.65, 0.08, CREAM, M.Wood)
			P(m, V(0.95, 0.22, 0.4), s * 3.075, 3.4, 0.2, OAK, M.Wood)
			P(m, V(0.95, 0.5, 0.3), s * 3.075, 0.25, 0.15, OAK, M.Wood)
		end
		P(m, V(4.5, H - 7.6, 1), 0, (H + 7.6) / 2, -0.5, SAGE, M.Plaster)
	end)
end)
section("Ceiling", function(m)
	P(m, V(22, 0.6, 23), 0, H + 0.3, 3.5, rgb(198, 146, 92), M.WoodPlanks)
	for z = -6, 13, 3.8 do P(m, V(20, 0.7, 0.7), 0, H - 0.35, z, OAK, M.Wood) end
	for _, x in { -5.2, 4.6 } do P(m, V(0.7, 0.5, 21), x, H - 0.85, 3.5, OAK, M.Wood) end
end)
section("WindowFrame", function(m)
	archTrim(m, WX, SPRING, WR - 0.22, 0.52, 1.2, BACK - 0.34, 24, OAK, M.Wood) -- as deep as the wall, to hide its stepped edge
	for s = -1, 1, 2 do P(m, V(0.52, SPRING - SILL, 1.2), WX + s * (WR + 0.04), (SPRING + SILL) / 2, BACK - 0.34, OAK, M.Wood) end
	P(m, V(2 * WR + 1.4, 0.3, 1.9), WX, SILL, BACK + 0.15, PINE, M.Wood)
	local z = BACK - 0.6 -- glazing bars stand 0.2 in front of the pane
	for _, x in { -1, 1 } do P(m, V(0.16, SPRING + 2.7 - SILL, 0.16), WX + x, (SPRING + 2.7 + SILL) / 2, z, OAK, M.Wood) end
	for _, y in { 4.5, SPRING } do P(m, V(2 * WR, 0.16, 0.18), WX, y, z - 0.02, OAK, M.Wood) end
	-- flower pots
	for _, x in { WX - 2.1, WX + 2.15 } do
		can(m, 0.6, 0.55, x, SILL + 0.15, BACK + 0.55, rgb(196, 98, 60), M.Limestone)
		for k = 1, 9 do
			local a, r = k * 2.4, 0.06 * k ^ 0.8
			blob(m, V(0.3, 0.3, 0.3), x + math.cos(a) * r, SILL + 0.95 + rng:NextNumber(-0.1, 0.16), BACK + 0.55 + math.sin(a) * r, k % 3 == 0 and LEAF or pick { rgb(244, 190, 196), rgb(250, 232, 214), rgb(226, 124, 130) }, M.Fabric)
		end
	end
end)
do -- one clear pane, larger than the arch: the wall hides its corners. Nothing stands behind it for 6 studs.
	local g = P(shop, V(2 * WR + 0.6, SPRING + WR - SILL + 0.4, 0.1), WX, (SPRING + WR + SILL) / 2, BACK - 1.05, rgb(214, 232, 236))
	g.Name, g.Transparency, g.Reflectance, g.CastShadow = "Window", 0.9, 0.02, false
end
section("Curtains", function(m)
	rope(m, 0.14, GOLD, { V(WX - 4, 9.5, BACK + 0.55), V(WX + 4, 9.5, BACK + 0.55) }, M.Metal)
	for s = -1, 1, 2 do
		blob(m, V(0.4, 0.4, 0.4), WX + s * 4.05, 9.5, BACK + 0.55, GOLD, M.Metal)
		for i = 0, 4 do -- folds drawn in to a red tie
			local top, tie = V(WX + s * (3.9 - 0.34 * i), 9.4, BACK + 0.5 + 0.1 * (i % 2)), V(WX + s * (3.75 - 0.12 * i), 5.3, BACK + 0.5 + 0.06 * (i % 2))
			for _, seg in { { top, tie }, { tie, V(WX + s * (3.95 - 0.24 * i), 3.3, BACK + 0.5 + 0.1 * (i % 2)) } } do
				local a, b = O * seg[1], O * seg[2]
				local p = P(m, V(0.44, 0.14, (b - a).Magnitude + 0.1), 0, 0, 0, i % 2 == 0 and LINEN or rgb(236, 224, 200), M.Fabric)
				p.CFrame = CFrame.lookAt((a + b) / 2, b, V(0, 0, 1))
			end
		end
		P(m, V(0.95, 0.24, 0.4), WX + s * 3.5, 5.3, BACK + 0.55, rgb(186, 48, 44), M.Fabric)
	end
end)
section("DoorFrame", function(m)
	at(-7.5, 0, -5, 45, function()
		for s = -1, 1, 2 do P(m, V(0.4, 7.9, 1.3), s * 2.4, 3.95, -0.45, OAK, M.Wood) end
		P(m, V(5.5, 0.45, 1.4), 0, 7.8, -0.45, OAK, M.Wood)
		P(m, V(4.5, 0.1, 1.3), 0, 0.03, -0.5, rgb(170, 150, 120), M.Limestone)
		P(m, V(2.8, 0.08, 1.7), 0, 0.05, 1.3, rgb(150, 108, 60), M.Carpet)
		P(m, V(2.4, 0.08, 1.3), 0, 0.09, 1.3, rgb(176, 134, 80), M.Carpet)
		-- bell on a curl of iron, and a horseshoe-round wreath of cloth flowers above
		rope(m, 0.08, IRON, { V(0.9, 8.05, 0.2), V(0.9, 8.35, 0.7), V(0.9, 8.1, 0.95) }, M.Metal)
		blob(m, V(0.46, 0.5, 0.46), 0.9, 7.86, 0.95, GOLD, M.Metal)
		can(m, 0.56, 0.1, 0.9, 7.6, 0.95, GOLD, M.Metal)
		for a = 0, 330, 30 do blob(m, V(0.5, 0.5, 0.35), -0.3 + math.cos(rad(a)) * 0.75, 9.5 + math.sin(rad(a)) * 0.75, 0.2, a % 90 == 0 and LEAF or CLOTH[a / 30 % 9 + 1], M.Fabric) end
	end)
end)
do -- the leaf: pivot on the hinge. Open it into the room with Door:PivotTo(closed * CFrame.Angles(0, math.rad(-100), 0))
	local m = Instance.new("Model")
	m.Name = "Door"
	at(-7.5, 0, -5, 45, function()
		local GREEN = rgb(44, 104, 100)
		local hinge = P(m, V(0.2, 0.2, 0.2), -2.16, 0.1, -0.15, IRON)
		hinge.Name, hinge.Transparency, m.PrimaryPart = "Hinge", 1, hinge
		P(m, V(4.3, 3.2, 0.24), 0, 1.72, -0.15, GREEN, M.Wood)
		P(m, V(4.3, 0.6, 0.24), 0, 7.24, -0.15, GREEN, M.Wood)
		for s = -1, 1, 2 do
			P(m, V(0.5, 3.64, 0.24), s * 1.9, 5.13, -0.15, GREEN, M.Wood)
			P(m, V(1.6, 2.1, 0.32), s * 1, 1.75, -0.15, GREEN:Lerp(rgb(255, 255, 255), 0.14), M.Wood)
		end
		P(m, V(0.12, 3.64, 0.16), 0, 5.13, -0.15, GREEN, M.Wood)
		P(m, V(3.3, 0.12, 0.18), 0, 5.13, -0.15, GREEN, M.Wood)
		local g = P(m, V(3.3, 3.64, 0.06), 0, 5.13, -0.2, rgb(214, 232, 236))
		g.Transparency, g.CastShadow = 0.85, false
		for s = -1, 1, 2 do blob(m, V(0.3, 0.3, 0.3), 1.88, 3.2, -0.15 + s * 0.28, GOLD, M.Metal) end
		P(m, V(0.3, 0.6, 0.3), 1.88, 3.2, -0.15, GOLD, M.Metal)
	end)
	m.Parent = shop
end
local function house(par, x, z, w, top, col)
	P(par, V(w, 20, 6), x, top - 10, z, col, M.Plaster)
	local roof = rgb(196, 92, 54)
	P(par, V(w + 0.8, 1.6, 3.4), x, top + 0.8, z + 1.7, roof, M.ClayRoofTiles, 0, 180, 0, "WedgePart")
	P(par, V(w + 0.8, 1.6, 3.4), x, top + 0.8, z - 1.7, roof, M.ClayRoofTiles, 0, 0, 0, "WedgePart")
	for i = -1, 1, 2 do P(par, V(0.9, 1.4, 0.1), x + i * w / 4, top - 1.6, z + 3, rgb(52, 92, 110)) end
end
section("Outside", function(m)
	house(m, -9, -31, 7, 4.4, rgb(232, 176, 96))
	house(m, -2, -34, 7.4, 5.4, rgb(222, 128, 104))
	house(m, 5, -31, 7, 4, rgb(240, 220, 180))
	house(m, 12, -33, 8, 5.2, rgb(150, 184, 200))
	house(m, 20, -31, 8, 4.4, rgb(226, 140, 110))
	at(-7.5, 0, -5, 45, function() -- the lane outside the door, kept clear of the window's gap
		P(m, V(13.4, 1, 10.4), -2.3, -0.46, -6.2, rgb(206, 186, 150), M.Cobblestone)
		P(m, V(4.6, 0.3, 1.4), 0, -0.04, -1.7, rgb(200, 180, 144), M.Limestone)
		at(0, 0, -11.2, 0, function()
			P(m, V(18, 13, 1), 0, 6.3, -0.5, rgb(240, 190, 120), M.Plaster)
			P(m, V(18, 1.6, 0.2), 0, 0.6, 0.08, rgb(200, 180, 144), M.Limestone)
			P(m, V(18.6, 0.5, 2.4), 0, 13, 0.4, rgb(196, 92, 54), M.ClayRoofTiles)
			for _, x in { -3.6, 1.6 } do
				P(m, V(2.4, 3.6, 0.2), x, 5.4, 0.05, rgb(52, 92, 110))
				P(m, V(2.4, 0.14, 0.3), x, 5.4, 0.08, CREAM, M.Wood)
				P(m, V(0.14, 3.6, 0.28), x, 5.4, 0.08, CREAM, M.Wood)
				for s = -1, 1, 2 do P(m, V(1.2, 3.8, 0.24), x + s * 1.85, 5.4, 0.12, rgb(56, 110, 120), M.WoodPlanks) end
				P(m, V(3, 0.7, 0.8), x, 3.1, 0.45, rgb(190, 96, 58), M.Slate)
				for k = -4, 4 do blob(m, V(0.6, 0.6, 0.6), x + 0.34 * k, 3.65 + 0.12 * (k % 2), 0.5, k % 3 == 0 and LEAF or pick { rgb(226, 70, 84), rgb(244, 150, 166), rgb(214, 50, 60) }, M.Fabric) end
			end
		end)
	end)
end)
section("Spools", function(m) -- the thread wall behind the table, sorted like a rainbow
	local x0, w = 4.45, 5.3
	P(m, V(w + 0.3, 5.75, 0.12), x0 + w / 2, 6.6, BACK + 0.1, DARK, M.Wood)
	for s = 0, 1 do P(m, V(0.22, 5.9, 0.75), x0 + s * w, 6.6, BACK + 0.38, PINE, M.Wood) end
	P(m, V(w + 0.6, 0.26, 0.95), x0 + w / 2, 9.55, BACK + 0.45, PINE, M.Wood)
	for r = 0, 6 do
		local y = 3.75 + 0.82 * r
		P(m, V(w - 0.2, 0.12, 0.66), x0 + w / 2, y - 0.06, BACK + 0.4, PINE, M.Wood)
		for i = 0, 8 do
			if rng:NextNumber() > 0.05 then
				local x = x0 + 0.42 + 0.563 * i
				local c = Color3.fromHSV((0.98 + 0.9 * i / 8.5 + rng:NextNumber(-0.02, 0.02)) % 1, 0.78 - 0.07 * r, 0.62 + 0.055 * r)
				can(m, 0.42, 0.62, x, y, BACK + 0.45, rgb(214, 170, 112), M.Wood)
				can(m, 0.47, 0.44, x, y + 0.09, BACK + 0.45, c, M.Fabric)
			end
		end
		if r % 3 == 2 then task.wait() end
	end
end)
do -- Clara's own scissors: a separate model so they can vanish and leave the bare hook
	local hx, hy = 3.88, 6.3
	section("Hook", function(m)
		P(m, V(0.5, 0.8, 0.1), hx, hy + 0.06, BACK + 0.08, CREAM, M.Wood)
		rope(m, 0.11, IRON, { V(hx - 0.1, hy + 0.34, BACK + 0.16), V(hx - 0.1, hy - 0.04, BACK + 0.22), V(hx + 0.02, hy - 0.18, BACK + 0.3), V(hx + 0.15, hy - 0.06, BACK + 0.36), V(hx + 0.15, hy + 0.1, BACK + 0.38) }, M.Metal) -- a J seen from the front
	end)
	local s = game.ServerStorage.Props.Scissors:Clone()
	s.Name = "SmallScissors"
	for _, d in s:GetDescendants() do
		if d:IsA("JointInstance") then d:Destroy() elseif d:IsA("BasePart") then inert(d) end
	end
	s:ScaleTo(0.64)
	s:PivotTo(O * CFrame.new(hx, hy, BACK + 0.76)) -- its mesh hangs 0.32 behind the grip
	s.Parent = shop
end
local function jar(m, x, y, z, d, h)
	local g = can(m, d, h, x, y, z, rgb(224, 240, 240))
	g.Transparency, g.CastShadow = 0.72, false
	can(m, d * 0.92, 0.16, x, y + h, z, pick { rgb(190, 60, 50), GOLD, rgb(60, 110, 160) }, M.Fabric)
	for k = 1, 9 do
		local a = k * 2.4
		P(m, V(0.07, 0.24, 0.24), x + math.cos(a) * d * 0.28, y + 0.12 + (k - 1) * h * 0.085, z + math.sin(a) * d * 0.28, pick(CLOTH), nil, rng:NextNumber(0, 180), rng:NextNumber(0, 180), 0, "Part", Enum.PartType.Cylinder)
	end
end
section("Table", function(m)
	local cx, cz = 6.4, -3.4
	for i = 0, 2 do P(m, V(5.7, 0.26, 0.87), cx, TOP - 0.13, cz - 0.9 + 0.9 * i, PINE:Lerp(rgb(206, 150, 94), rng:NextNumber(0, 0.7)), M.Wood) end
	P(m, V(5.2, 0.6, 0.16), cx, TOP - 0.56, cz + 1.1, OAK, M.Wood)
	for s = -1, 1 do
		P(m, V(1.45, 0.42, 0.1), cx + s * 1.65, TOP - 0.56, cz + 1.2, PINE, M.Wood)
		blob(m, V(0.16, 0.16, 0.16), cx + s * 1.65, TOP - 0.56, cz + 1.3, GOLD, M.Metal)
	end
	for s = -1, 1, 2 do for t = -1, 1, 2 do P(m, V(0.4, TOP - 0.26, 0.4), cx + s * 2.5, (TOP - 0.26) / 2, cz + t * 1, OAK, M.Wood) end end
	P(m, V(4.8, 0.14, 1.9), cx, 0.7, cz, PINE, M.WoodPlanks)
	for i = 0, 3 do P(m, V(1.5, 0.28, 1.3), cx - 1.4 + rng:NextNumber(-0.06, 0.06), 0.92 + 0.3 * i, cz, CLOTH[i * 2 + 1], M.Fabric) end -- folded cloth
	for i = 0, 1 do P(m, V(1.4, 0.28, 1.3), cx + 1.2, 0.92 + 0.3 * i, cz, CLOTH[i * 3 + 2], M.Fabric) end
	-- white cloth laid flat for the close shots, hanging over the front edge
	P(m, V(1.9, 0.05, 2.3), 6, TOP + 0.03, cz + 0.2, LINEN, M.Fabric).Name = "WhiteCloth"
	P(m, V(1.9, 0.9, 0.06), 6, TOP - 0.4, cz + 1.36, LINEN, M.Fabric)
	for i = -3, 3 do P(m, V(0.14, 0.14, 0.07), 6 + 0.27 * i, TOP - 0.84, cz + 1.37, LINEN, M.Fabric, 0, 0, 45) end
	-- pin cushion, chalk, tape
	blob(m, V(0.6, 0.46, 0.6), 7.35, TOP + 0.17, cz + 0.85, rgb(200, 48, 44), M.Fabric)
	for k = 0, 5 do
		local a = k * 1.05
		rope(m, 0.03, IRON, { V(7.35 + math.cos(a) * 0.12, TOP + 0.3, cz + 0.85 + math.sin(a) * 0.12), V(7.35 + math.cos(a) * 0.24, TOP + 0.66, cz + 0.85 + math.sin(a) * 0.24) }, M.Metal)
		blob(m, V(0.09, 0.09, 0.09), 7.35 + math.cos(a) * 0.24, TOP + 0.68, cz + 0.85 + math.sin(a) * 0.24, pick(CLOTH))
	end
	jar(m, 4.85, TOP, cz + 0.75, 0.66, 0.9)
	rope(m, 0.05, rgb(244, 206, 74), { V(8.6, TOP + 0.03, cz + 0.6), V(8.1, TOP + 0.04, cz + 1.1), V(8, TOP + 0.02, cz + 1.34), V(8, TOP - 1, cz + 1.4) })
	P(m, V(0.26, 1.1, 0.04), 8, TOP - 0.55, cz + 1.36, rgb(244, 206, 74), M.Fabric)
	for k = 0, 4 do P(m, V(0.13, 0.03, 0.05), 7.95, TOP - 0.2 - 0.18 * k, cz + 1.37, IRON) end
end)
section("SewingMachine", function(m)
	local K = rgb(28, 28, 34)
	at(8, TOP, -3.9, 0, function()
		P(m, V(2.1, 0.22, 0.95), 0, 0.11, 0, OAK, M.Wood)
		P(m, V(1.95, 0.14, 0.8), 0, 0.29, 0, K).Reflectance = 0.05
		P(m, V(0.5, 1.1, 0.5), 0.66, 0.9, 0, K)
		P(m, V(1.5, 0.42, 0.44), 0.05, 1.36, 0, K)
		P(m, V(0.34, 0.8, 0.46), -0.72, 1.18, 0, K)
		blob(m, V(0.6, 0.6, 0.52), 0.66, 1.36, 0, K)
		P(m, V(1.2, 0.05, 0.46), 0.05, 1.42, 0, GOLD, M.Metal)
		P(m, V(0.9, 0.05, 0.46), 0.05, 1.27, 0, GOLD, M.Metal)
		P(m, V(1.7, 0.05, 0.82), 0, 0.3, 0, GOLD, M.Metal)
		for a = 0, 315, 45 do P(m, V(0.14, 0.1, 0.05), 0.66 + math.cos(rad(a)) * 0.15, 0.95 + math.sin(rad(a)) * 0.15, 0.26, GOLD, M.Metal, 0, 0, a) end
		P(m, V(0.16, 1, 1), 1.08, 1.3, 0, K, M.Metal, 0, 0, 0, "Part", Enum.PartType.Cylinder)
		P(m, V(0.2, 0.74, 0.74), 1.08, 1.3, 0, GOLD, M.Metal, 0, 0, 0, "Part", Enum.PartType.Cylinder)
		P(m, V(0.22, 0.6, 0.6), 1.08, 1.3, 0, K, M.Metal, 0, 0, 0, "Part", Enum.PartType.Cylinder)
		can(m, 0.06, 0.5, -0.72, 0.36, 0, rgb(210, 212, 216), M.Metal)
		P(m, V(0.24, 0.05, 0.3), -0.72, 0.39, 0.02, rgb(210, 212, 216), M.Metal)
		can(m, 0.3, 0.42, 0.2, 1.57, 0, rgb(196, 40, 40), M.Fabric)
		P(m, V(1.1, 0.04, 1), -0.75, 0.39, 0.1, rgb(222, 128, 138), M.Fabric)
	end)
end)
section("OilLamp", function(m)
	at(4.15, TOP, -3.9, 0, function()
		can(m, 0.62, 0.14, 0, 0, 0, GOLD, M.Metal)
		blob(m, V(0.66, 0.56, 0.66), 0, 0.38, 0, GOLD, M.Metal)
		can(m, 0.36, 0.16, 0, 0.6, 0, GOLD, M.Metal)
		for _, c in { { 0.42, 0.5, 0.76 }, { 0.3, 0.5, 1.24 } } do
			local g = can(m, c[1], c[2], 0, c[3], 0, rgb(255, 236, 200))
			g.Transparency, g.CastShadow = 0.72, false
		end
	end)
end)
section("DressForm", function(m) -- stands at the edge of the window: a friendly outline by day, a watcher by night
	at(-3.75, 0, -5.9, 18, function()
		for a = 0, 240, 120 do rope(m, 0.16, DARK, { V(0, 0.9, 0), V(math.cos(rad(a)) * 0.95, 0.1, math.sin(rad(a)) * 0.95) }, M.Wood) end
		can(m, 0.2, 2.4, 0, 0.7, 0, DARK, M.Wood)
		-- skirt of overlapping panels, waist, chest, neck
		for a = 0, 330, 30 do
			local p = P(m, V(0.62, 1.9, 0.12), 0, 0, 0, a % 60 == 0 and rgb(206, 92, 84) or rgb(220, 112, 100), M.Fabric)
			p.CFrame = O * CFrame.Angles(0, rad(a), 0) * CFrame.new(0, 2.55, 0.78) * CFrame.Angles(rad(-20), 0, 0)
		end
		blob(m, V(1.5, 1, 1.15), 0, 3.35, 0, rgb(206, 92, 84), M.Fabric)
		blob(m, V(1.7, 1.9, 1.2), 0, 4.35, 0, LINEN, M.Fabric)
		blob(m, V(1.95, 0.8, 0.95), 0, 4.95, 0, LINEN, M.Fabric)
		can(m, 0.56, 0.5, 0, 5.15, 0, LINEN, M.Fabric)
		can(m, 0.66, 0.12, 0, 5.62, 0, DARK, M.Wood)
		blob(m, V(0.24, 0.34, 0.24), 0, 5.88, 0, DARK, M.Wood)
		can(m, 1.24, 0.2, 0, 3.5, 0, rgb(244, 206, 74), M.Fabric)
		-- tape measure round the neck
		for s = -1, 1, 2 do P(m, V(0.2, 1.5, 0.05), s * 0.4, 4.5, 0.62, rgb(244, 206, 74), M.Fabric, 4, 0, s * 4) end
	end)
end)
section("ClothShelf", function(m) -- rolls end-on in a rack on the left wall, z = 0 to 6
	at(-10, 0, 3, 90, function()
		P(m, V(6, 8.4, 0.12), 0, 4.2, 0.28, DARK, M.Wood)
		for s = -1, 1 do P(m, V(0.24, 8.4, 1.8), s * 2.95, 4.2, 1.1, PINE, M.Wood) end
		for r = 0, 4 do P(m, V(5.9, 0.2, 1.8), 0, 0.3 + 2 * r, 1.1, PINE, M.Wood) end
		for r = 0, 3 do
			for i = 0, 6 do
				local row = i < 4 and 0 or 1
				local x, y = (row == 0 and -1.05 + 0.84 * i - 0.9 or -1.53 + 0.84 * (i - 4)) + (r % 2) * 0.9, 0.83 + 2 * r + row * 0.72
				local d = rng:NextNumber(0.78, 0.82)
				local zz = 1.3 + rng:NextNumber(0, 0.25)
				disk(m, d, 1.6, x, y, zz, CLOTH[rng:NextInteger(1, #CLOTH)], M.Fabric)
				disk(m, d * 0.5, 1.64, x, y, zz, LINEN, M.Fabric)
				disk(m, d * 0.3, 1.7, x, y, zz, OAK, M.Cardboard)
			end
		end
	end)
end)
section("ClothBarrel", function(m) -- standing rolls at the near end of the table
	can(m, 1.9, 1.7, 9, 0, -0.9, PINE, M.WoodPlanks)
	for _, y in { 0.25, 1.3 } do can(m, 1.98, 0.16, 9, y, -0.9, IRON, M.Metal) end
	for i = 0, 5 do
		local a = i * 1.05
		local x, z, h = 9 + math.cos(a) * 0.5, -0.9 + math.sin(a) * 0.5, rng:NextNumber(3.4, 4.8)
		rope(m, 0.1, OAK, { V(x, 1, z), V(x + math.cos(a) * 0.3, h + 0.2, z + math.sin(a) * 0.2) }, M.Wood)
		local p, q = O * V(x, 0.8, z), O * V(x + math.cos(a) * 0.3, h, z + math.sin(a) * 0.2)
		local c = P(m, V((q - p).Magnitude, 0.5, 0.5), 0, 0, 0, CLOTH[i + 1], M.Fabric, 0, 0, 0, "Part", Enum.PartType.Cylinder)
		c.CFrame = CFrame.lookAt((p + q) / 2, q) * CFrame.Angles(0, rad(90), 0)
	end
end)
section("RightShelves", function(m)
	at(10, 0, -3.6, -90, function()
		for _, y in { 5, 7 } do
			P(m, V(5.4, 0.18, 1), 0, y, 0.5, PINE, M.Wood)
			for s = -1, 1, 2 do P(m, V(0.16, 0.6, 0.7), s * 2.3, y - 0.36, 0.42, OAK, M.Wood) end
		end
		for i = 0, 4 do jar(m, -2.1 + 1.05 * i, 5.09, 0.5, 0.74, 1.05) end
		for i = 0, 2 do -- hat boxes
			can(m, 1.3 - 0.15 * (i % 2), 0.8, -1.8 + 1.7 * i, 7.09, 0.55, CLOTH[i * 2 + 3], M.Fabric)
			can(m, 1.4 - 0.15 * (i % 2), 0.2, -1.8 + 1.7 * i, 7.89, 0.55, LINEN, M.Fabric)
		end
		for i = 0, 3 do -- tapes and ribbons on pegs
			local c = ({ rgb(244, 206, 74), rgb(226, 124, 130), rgb(244, 206, 74), rgb(64, 140, 142) })[i + 1]
			for s = 0, 1 do P(m, V(0.2, 1.3 - 0.3 * s, 0.04), -1.5 + i, 4.15 + 0.15 * s, 0.5 + 0.1 * s, c, M.Fabric, 0, 0, 3 - 6 * s) end
		end
	end)
	-- embroidery hoops further along the wall: a balloon, a button, a flower
	for i, c in { rgb(200, 30, 36), rgb(232, 164, 60), rgb(222, 128, 138) } do
		at(10, ({ 6.3, 8.1, 5.6 })[i], 1.2 + 1.5 * i, -90, function()
			disk(m, 1.7, 0.14, 0, 0, 0.12, PINE, M.Wood)
			disk(m, 1.48, 0.16, 0, 0, 0.14, LINEN, M.Fabric)
			blob(m, V(0.62, 0.74, 0.1), 0, 0.2, 0.22, c, M.Fabric)
			rope(m, 0.04, DARK, { V(0, -0.15, 0.24), V(0.08, -0.35, 0.24), V(-0.04, -0.58, 0.24) })
		end)
	end
end)
section("Mirror", function(m) -- stands free and faces the window. Hide Shop.MirrorGlass, put the camera behind the frame: that is the shot "in the mirror"
	at(6.5, 0, 2.9, 222, function()
		for s = -1, 1, 2 do
			P(m, V(0.3, 6.6, 0.3), s * 1.62, 3.5, 0, OAK, M.Wood)
			blob(m, V(0.46, 0.46, 0.46), s * 1.62, 6.95, 0, GOLD, M.Metal)
			P(m, V(0.34, 0.34, 2), s * 1.62, 0.3, 0, OAK, M.Wood)
			blob(m, V(0.36, 0.36, 0.36), s * 1.4, 3.9, 0, GOLD, M.Metal)
			P(m, V(0.28, 5.2, 0.3), s * 1.24, 3.5, 0, GOLD, M.Wood)
		end
		P(m, V(2.76, 0.3, 0.32), 0, 0.95, 0, GOLD, M.Wood)
		archTrim(m, 0, 6.1, 1.1, 0.28, 0.3, 0, 12, GOLD, M.Wood)
		for i = -1, 1 do blob(m, V(0.5, 0.5, 0.36), i * 0.42, 7.62 - 0.1 * math.abs(i), 0, i == 0 and rgb(200, 48, 44) or rgb(232, 150, 150), M.Fabric) end
		P(m, V(3, 0.16, 0.2), 0, 0.62, 0, OAK, M.Wood)
	end)
end)
do
	local m = Instance.new("Model")
	m.Name = "MirrorGlass"
	at(6.5, 0, 2.9, 222, function()
		local a = P(m, V(2.3, 5, 0.08), 0, 3.6, 0, rgb(170, 196, 200))
		local b = P(m, V(0.07, 2.3, 2.3), 0, 6.1, 0, rgb(170, 196, 200), nil, 0, 90, 0, "Part", Enum.PartType.Cylinder)
		a.Reflectance, b.Reflectance = 0.25, 0.25
		for _, k in { { -0.3, 0.3, 2.6 }, { 0.15, 0.12, 2.6 } } do P(m, V(k[2], k[3], 0.1), k[1], 4.2, 0, rgb(226, 240, 240), nil, 0, 0, -24).Transparency = 0.55 end
	end)
	m.Parent = shop
end
section("Rug", function(m)
	for i, c in { rgb(150, 54, 48), rgb(238, 212, 160), rgb(70, 120, 118), rgb(238, 212, 160), rgb(196, 92, 70), rgb(238, 212, 160) } do
		can(m, 7.4 - 1.15 * (i - 1), 0.05 + 0.03 * i, -0.3, 0, 1.6, c, M.Carpet)
	end
end)
section("Bunting", function(m) -- cloth scraps strung under the beams
	for _, g in { { -4.6, 10.3, 9.9 } } do
		local a, b, n = V(-9.6, g[2], g[1]), V(9.6, g[3], g[1]), 17
		local function f(u) return a:Lerp(b, u) - V(0, 1.1 * 4 * u * (1 - u), 0) end
		for i = 0, n - 1 do
			local p, q = f(i / n), f((i + 1) / n)
			rope(m, 0.06, LINEN, { p, q })
			local mid = (p + q) / 2
			for s = 0, 1 do P(m, V(0.05, 1, 0.42), mid.X + (s * 2 - 1) * 0.21, mid.Y - 0.5, mid.Z, CLOTH[(i * 4 + 1) % 9 + 1], M.Fabric, 180, s == 0 and 90 or -90, 0, "WedgePart") end
		end
	end
end)
section("Pendant", function(m)
	rope(m, 0.06, IRON, { V(6.3, H - 0.7, -2.6), V(6.3, 9.2, -2.6) })
	can(m, 0.7, 0.3, 6.3, 8.95, -2.6, GOLD, M.Metal)
	can(m, 1.5, 0.5, 6.3, 8.5, -2.6, rgb(206, 92, 84), M.Fabric)
	can(m, 1.6, 0.1, 6.3, 8.42, -2.6, LINEN, M.Fabric)
end)
section("Scraps", function(m) -- offcuts swept to the edges, clear of the actors
	for i = 1, 14 do
		local x = i <= 8 and rng:NextNumber(4.4, 8.6) or rng:NextNumber(-4, 2.6)
		P(m, V(rng:NextNumber(0.25, 0.6), 0.03, rng:NextNumber(0.1, 0.35)), x, 0.02 + 0.004 * i, i <= 8 and rng:NextNumber(-1.7, -0.6) or rng:NextNumber(-6.6, -5.4), pick(CLOTH), M.Fabric, 0, rng:NextNumber(0, 180), 0)
	end
	P(m, V(1.5, 1, 1.2), -1.9, 0.5, -6.4, rgb(176, 128, 76), M.WoodPlanks) -- mending box under the window
	for i = 0, 4 do blob(m, V(0.7, 0.5, 0.6), -2.35 + 0.24 * i, 1.05 + 0.08 * (i % 2), -6.4 + 0.15 * (i % 2), CLOTH[i + 2], M.Fabric) end
end)

---------------------------------------------------------------- lamps
local day, night = Instance.new("Folder"), Instance.new("Folder")
day.Name, night.Name = "DayLights", "NightLights"
light(day, "SpotLight", WX - 0.6, 13, -17, { Color = rgb(255, 206, 124), Brightness = 7, Range = 34, Angle = 50, Shadows = true }, V(0.4, 0, 0.5))
light(day, "SpotLight", 2.5, 10, 9, { Color = rgb(255, 222, 176), Brightness = 1.3, Range = 34, Angle = 85, Shadows = true }, V(0, 3, -5))
light(day, "PointLight", 6.2, 7.6, -2, { Color = rgb(255, 206, 140), Brightness = 0.7, Range = 14 })
light(day, "PointLight", -5, 7, 3, { Color = rgb(255, 214, 166), Brightness = 0.5, Range = 18 })
light(night, "PointLight", 4.15, TOP + 1.3, -3.55, { Color = rgb(255, 150, 62), Brightness = 0.35, Range = 11, Shadows = true })
light(night, "SpotLight", 0.5, 6.5, 4, { Color = rgb(255, 120, 90), Brightness = 0.22, Range = 18, Angle = 44 }, V(WX, 6, -9)) -- just enough to read what is at the glass
blob(night, V(0.16, 0.42, 0.16), 4.15, TOP + 1.02, -3.9, rgb(255, 176, 84), M.Neon).Name = "Flame"
-- at night nothing shows outside: a black sheet just past the balloons' gap, and one behind the door
P(night, V(26, 22, 0.2), 1, 6, -15.2, rgb(4, 4, 8)).Name = "Dark"
at(-7.5, 0, -5, 45, function() P(night, V(5.2, 8.4, 0.1), 0, 4, -1.25, rgb(4, 4, 8)).Name = "Dark" end)
for _, d in night:GetDescendants() do
	if d:IsA("Light") then d.Enabled = false elseif d:IsA("BasePart") and d.Name ~= "LightHolder" then d.Transparency, d.CastShadow = 1, false end
end
day.Parent, night.Parent = shop, shop

---------------------------------------------------------------- self-check
local n = 0
for _, d in shop:GetDescendants() do
	assert(not d:IsA("LuaSourceContainer"), "script left in the shop")
	if d:IsA("BasePart") then
		n += 1
		assert(d.Anchored, "loose part " .. d:GetFullName())
		local c, s = O:ToObjectSpace(d.CFrame), d.Size / 2
		local function half(k) return math.abs(c.RightVector[k]) * s.X + math.abs(c.UpVector[k]) * s.Y + math.abs(c.LookVector[k]) * s.Z end
		local function within(x1, x2, y1, y2, z1, z2) -- does the part's box reach into this one
			return c.X + half("X") > x1 and c.X - half("X") < x2 and c.Y + half("Y") > y1 and c.Y - half("Y") < y2 and c.Z + half("Z") > z1 and c.Z - half("Z") < z2
		end
		assert(d.Name == "LightHolder" or not within(-4, 4, 0.3, 7, -1.4, 5), "in the actors' way: " .. d:GetFullName())
		assert(not within(WX - 3.3, WX + 3.3, 2, 9.5, -14.6, -8.65), "in the balloons' gap: " .. d:GetFullName())
	end
end
assert(n <= 1500, "too many parts: " .. n)
for _, name in { "Window", "SmallScissors", "DayLights", "NightLights", "Door", "MirrorGlass" } do assert(shop:FindFirstChild(name), name) end
return "Shop parts: " .. n
