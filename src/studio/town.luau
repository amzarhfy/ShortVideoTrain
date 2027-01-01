-- Builds workspace.Town from nothing. Needs ServerStorage.Kit (kit.py) and ServerStorage.TownKit (town_kit.py).
local SS = game:GetService("ServerStorage")
local Kit, TKit = SS:WaitForChild("Kit", 5), SS:WaitForChild("TownKit", 5)
assert(Kit and TKit, "run kit.py and town_kit.py first")
local old = workspace:FindFirstChild("Town")
if old then old:Destroy() end
local Town = Instance.new("Folder")
Town.Name = "Town"
Town.Parent = workspace

local R = Random.new(7)
local M = Enum.Material
local rgb = Color3.fromRGB
local PI = math.pi
local A, V, C = CFrame.Angles, Vector3.new, CFrame.new
local function rnd(a, b) return R:NextNumber(a, b) end

local IMG = { -- free Creator Store decals, resolved to their image ids
	pave = "rbxassetid://120559250542350", grille = "rbxassetid://125526488707547",
	boug1 = "rbxassetid://133536145055462", boug2 = "rbxassetid://73084355064151",
	red1 = "rbxassetid://115407821414517", red2 = "rbxassetid://1457439533",
	azulejo = "rbxassetid://101168917842843",
}
local STONE, STONE2, IRON, GLASS = rgb(222, 203, 168), rgb(200, 180, 144), rgb(26, 26, 30), rgb(38, 62, 88)
local CLAY, GREEN = rgb(190, 96, 58), rgb(62, 110, 48)

local cur -- the model being filled; flushed into Town one building at a time
local function begin(name)
	cur = Instance.new("Model")
	cur.Name = name
end
local function flush()
	cur.Parent = Town
	task.wait()
end

local function tame(p)
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
	local s = p.Size
	if s.X * s.Y * s.Z < 0.25 then p.CastShadow = false end
end
local function P(size, cf, color, mat, shape)
	local p = Instance.new(shape == "Wedge" and "WedgePart" or "Part")
	if shape and shape ~= "Wedge" then p.Shape = Enum.PartType[shape] end
	p.Size, p.CFrame, p.Color, p.Material = size, cf, color, mat or M.SmoothPlastic
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	tame(p)
	p.Parent = cur
	return p
end
local function rod(a, b, d, color, mat) -- round bar from a to b
	return P(V((b - a).Magnitude, d, d), CFrame.lookAt((a + b) / 2, b) * A(0, PI / 2, 0), color or IRON, mat or M.Metal, "Cylinder")
end
local function bar(a, b, d, color, mat) -- square bar from a to b
	return P(V(d, d, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), color or IRON, mat or M.SmoothPlastic)
end
local function card(cf, w, h, img, tint) -- cut-out picture, seen from both sides
	local p = P(V(w, h, 0.05), cf, Color3.new(1, 1, 1))
	p.Transparency, p.CastShadow = 1, false
	for _, f in { "Front", "Back" } do
		local d = Instance.new("Decal")
		d.Face, d.Texture, d.Color3 = f, img, tint or Color3.new(1, 1, 1)
		d.Parent = p
	end
	return p
end
local function clone(src, cf, scale) -- bottom centre of the model lands on cf
	local m = src:Clone()
	m:ScaleTo(m:GetScale() * scale)
	local box, size = m:GetBoundingBox()
	m:PivotTo(cf * C(0, size.Y / 2, 0) * box:ToObjectSpace(m:GetPivot()))
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then tame(d) elseif d:IsA("Light") then d.Enabled = false; d:AddTag("TownLight") end
	end
	m.Parent = cur
	return m
end
local function bush(cf, w, h, d, tall) -- leafy flower mesh stretched to fit, bottom centre on cf
	for _, src in TKit[tall and "BushTall" or "Bush"]:GetDescendants() do
		if src:IsA("MeshPart") and src.Name ~= "Trunk" then
			local p = src:Clone()
			p.Size = V(w, h, d)
			p.CFrame = cf * C(0, h / 2, 0) * A(0, R:NextInteger(0, 1) * PI, 0)
			tame(p)
			p.CastShadow = true
			p.Parent = cur
		end
	end
end
local function label(part, face, text, color, size)
	local g = Instance.new("SurfaceGui")
	g.Face, g.SizingMode, g.PixelsPerStud, g.LightInfluence = face, Enum.SurfaceGuiSizingMode.PixelsPerStud, 60, 1
	local t = Instance.new("TextLabel")
	t.Size, t.BackgroundTransparency, t.Text, t.TextColor3 = UDim2.fromScale(1, 1), 1, text, color
	t.Font, t.TextSize, t.TextScaled = Enum.Font.Antique, size or 60, true
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0.07, 0), UDim.new(0.07, 0)
	pad.PaddingTop, pad.PaddingBottom = UDim.new(0.1, 0), UDim.new(0.1, 0)
	pad.Parent = t
	t.Parent = g
	g.Parent = part
end

---------------------------------------------------------------- facade pieces
-- F is a facade frame: x along the wall, y up, +z out into the street.

local function surround(F, x, y, w, h, arched, sill) -- y is the bottom of the opening
	local t = 0.6
	local top = arched and y + h - w / 2 or y + h
	for _, s in { -1, 1 } do
		if arched then -- jambs of separate blocks
			local n = math.max(2, math.floor((top - y) / 1.5))
			for i = 1, n do
				local bh = (top - y) / n
				P(V(t + (i % 2) * 0.35, bh - 0.05, 0.36), F * C(x + s * (w / 2 + t / 2 + (i % 2) * 0.17), y + (i - 0.5) * bh, 0.18), STONE, M.Limestone)
			end
		else
			P(V(t, h, 0.36), F * C(x + s * (w / 2 + t / 2), y + h / 2, 0.18), STONE, M.Limestone)
		end
	end
	if arched then
		local n, r = 9, w / 2 + 0.45
		for i = 1, n do
			local a = (i - 0.5) / n * PI
			local key = i == 5
			P(V(PI * (r + 0.4) / n - 0.05, key and 1.35 or 0.95, key and 0.6 or 0.36),
				F * C(x + math.cos(a) * r, top + math.sin(a) * (key and r + 0.2 or r), 0.18) * A(0, 0, a - PI / 2), i % 2 == 0 and STONE or STONE2, M.Limestone)
		end
	else
		P(V(w + 2 * t + 0.3, 0.8, 0.5), F * C(x, y + h + 0.4, 0.25), STONE, M.Limestone)
		P(V(w + 2 * t + 0.7, 0.22, 0.75), F * C(x, y + h + 0.9, 0.37), STONE, M.Limestone)
	end
	if sill then
		P(V(w + 2 * t + 0.6, 0.35, 0.9), F * C(x, y - 0.17, 0.45), STONE, M.Limestone)
	end
end

local function panel(F, x, y, w, h, arched, color, mat)
	local top = arched and y + h - w / 2 or y + h
	local p = P(V(w, top - y, 0.12), F * C(x, (y + top) / 2, 0.06), color, mat)
	if arched then P(V(0.1, w, w), F * C(x, top, 0.06) * A(0, PI / 2, 0), color, mat, "Cylinder") end
	return p
end

local function door(F, x, w, h, arched, color)
	F *= C(0, 0, 0.2) -- clear of the plinth
	surround(F, x, 0.35, w, h, arched)
	panel(F, x, 0.35, w, h, arched, color:Lerp(Color3.new(), 0.35), M.Wood)
	local top = arched and h - w / 2 or h
	local n = 6
	for i = 1, n do -- planks
		P(V(w / n - 0.06, top - 0.15, 0.16), F * C(x - w / 2 + (i - 0.5) * w / n, 0.35 + top / 2, 0.14), color, M.Wood)
	end
	P(V(w, 0.3, 0.3), F * C(x, 0.35 + top, 0.18), color:Lerp(Color3.new(), 0.25), M.Wood)
	for _, yy in { 0.22, 0.8 } do P(V(w - 0.3, 0.22, 0.06), F * C(x, 0.35 + top * yy, 0.25), IRON, M.Metal) end
	P(V(0.3, 0.3, 0.3), F * C(x + w * 0.1, 0.35 + top * 0.48, 0.35), rgb(190, 150, 70), M.Metal, "Ball")
	P(V(w + 2.2, 0.35, 1.9), F * C(x, 0.17, 0.95), STONE2, M.Limestone)
end

local function shutters(F, x, y, w, h, color, detail)
	local sw = w / 2
	for _, s in { -1, 1 } do
		-- the leaf on the far side opens wider so its slats face the camera
		local open = rnd(0.25, 0.55)
		local hinge = F * C(x + s * (w / 2 + 0.3), y + h / 2, 0.65) * A(0, s * -open, 0)
		local m = hinge * C(s * sw / 2, 0, 0)
		if detail >= 2 then
			for _, e in { -1, 1 } do
				P(V(0.24, h, 0.2), m * C(e * (sw / 2 - 0.12), 0, 0), color, M.Wood)
				P(V(sw - 0.4, 0.3, 0.2), m * C(0, e * (h / 2 - 0.15), 0), color, M.Wood)
			end
			P(V(sw - 0.4, 0.26, 0.2), m, color, M.Wood)
			P(V(sw - 0.4, h - 0.4, 0.05), m, color:Lerp(Color3.new(), 0.5), M.Wood)
			local n = math.floor((h - 0.6) / 0.55)
			for i = 1, n do
				P(V(sw - 0.45, 0.4, 0.07), m * C(0, -h / 2 + 0.3 + (i - 0.5) * (h - 0.6) / n, 0) * A(0.6, 0, 0), color:Lerp(Color3.new(1, 1, 1), 0.08), M.Wood).CastShadow = false
			end
		else
			local p = P(V(sw, h, 0.18), m, color, M.WoodPlanks)
			P(V(sw - 0.5, h - 0.6, 0.24), m, color:Lerp(Color3.new(), 0.25), M.Wood)
			p.CastShadow = true
		end
	end
end

local function flowerBox(F, x, y, w, out, red) -- hangs on a sill or rail at height y
	P(V(w, 0.75, 0.9), F * C(x, y, out), CLAY, M.Slate)
	bush(F * C(x, y + 0.05, out + 0.1), w * 1.12, 1.7, 1.9)
	for i = 1, math.ceil(w / 1.3) do
		local px = x - w / 2 + (i - 0.5) * w / math.ceil(w / 1.3)
		if red then
			card(F * C(px, y + 0.7, out + 0.35) * A(0, rnd(-0.9, 0.9), 0), 1.9, 1.9, i % 2 == 0 and IMG.red1 or IMG.red2)
		else
			card(F * C(px, y - 0.3, out + 0.55) * A(rnd(-0.15, 0.15), rnd(-1, 1), rnd(-0.3, 0.3)), 2, 2.1, i % 2 == 0 and IMG.boug1 or IMG.boug2)
		end
	end
end

local function window(F, x, y, w, h, o) -- o: arched, shutter colour, grille, box ("red"/"pink"), detail, french
	surround(F, x, y, w, h, o.arched, not o.french)
	local g = panel(F, x, y, w, h, o.arched, GLASS, M.SmoothPlastic)
	g.Reflectance = 0.12
	local top = o.arched and h - w / 2 or h
	local wood = rgb(92, 58, 36)
	P(V(0.22, h - 0.1, 0.2), F * C(x, y + h / 2, 0.15), wood, M.Wood)
	for _, k in (h > 5 and { 0.33, 0.66 } or { 0.5 }) do P(V(w, 0.2, 0.2), F * C(x, y + top * k, 0.15), wood, M.Wood) end
	for _, s in { -1, 1 } do P(V(0.25, top, 0.24), F * C(x + s * (w / 2 - 0.12), y + top / 2, 0.15), wood, M.Wood) end
	if o.shutter then shutters(F, x, y, w, top, o.shutter, o.detail) end
	if o.grille then
		local gz, gh = 1.15, h - 0.1
		if o.detail >= 2 then
			for i = 0, 6 do rod((F * C(x - w / 2 + i * w / 6, y, gz)).Position, (F * C(x - w / 2 + i * w / 6, y + gh + 0.25, gz)).Position, 0.12) end
			for _, k in { 0.02, 0.5, 0.98 } do
				P(V(w + 0.15, 0.14, 0.14), F * C(x, y + gh * k, gz), IRON, M.Metal)
				for _, s in { -1, 1 } do P(V(0.12, 0.12, gz), F * C(x + s * w / 2, y + gh * k, gz / 2), IRON, M.Metal) end
			end
		end
		card(F * C(x, y + gh / 2, gz + 0.1), w, gh, IMG.grille, Color3.new(0.25, 0.25, 0.25))
	end
	if o.box then flowerBox(F, x, y - 0.1, w + 0.8, 1.25, o.box == "red") end
end

local function balcony(F, x, y, w, detail, flowers, shutter, d)
	d = d or 3
	window(F, x, y + 0.1, 3.4, 7, { french = true, shutter = shutter, detail = detail })
	P(V(w + 0.5, 0.35, d + 0.25), F * C(x, y - 0.1, d / 2 + 0.1), STONE, M.Limestone)
	P(V(w, 0.45, d), F * C(x, y - 0.5, d / 2), STONE, M.Limestone)
	P(V(w - 0.5, 0.3, d - 0.4), F * C(x, y - 0.85, d / 2 - 0.2), STONE2, M.Limestone)
	for _, s in { -1, 1 } do -- stepped scroll brackets
		local bx = x + s * (w / 2 - 1)
		P(V(0.8, 0.8, d * 0.77), F * C(bx, y - 1.4, d * 0.385), STONE, M.Limestone)
		P(V(0.85, 1, 1), F * C(bx, y - 1.75, d * 0.58), STONE, M.Limestone, "Cylinder")
		P(V(0.8, 1, 1.2), F * C(bx, y - 2.2, 0.6), STONE, M.Limestone)
		P(V(0.85, 0.9, 0.9), F * C(bx, y - 2.7, 0.5), STONE2, M.Limestone, "Cylinder")
	end
	local rh, hw = 3.1, w / 2
	local corners = { V(x - hw, 0, 0.3), V(x - hw, 0, d), V(x + hw, 0, d), V(x + hw, 0, 0.3) }
	for i = 1, 3 do
		local a, b = corners[i], corners[i + 1]
		for _, yy in { 0.35, rh - 0.35, rh } do
			bar((F * C(a.X, y + yy, a.Z)).Position, (F * C(b.X, y + yy, b.Z)).Position, yy == rh and 0.24 or 0.13)
		end
		local n = math.floor((b - a).Magnitude / (detail >= 2 and 0.55 or 0.9))
		for k = 0, n - 1 do
			local p = a:Lerp(b, k / n)
			P(V(0.12, rh, 0.12), F * C(p.X, y + rh / 2, p.Z), IRON, M.SmoothPlastic)
			if detail >= 2 and k % 2 == 0 then P(V(0.1, 0.42, 0.42), F * C(p.X, y + rh - 0.95, p.Z), IRON, M.SmoothPlastic, "Ball") end
		end
	end
	if flowers then
		flowerBox(F, x - hw * 0.45, y + rh - 0.7, hw * 0.95, d + 0.55, flowers == "red")
		flowerBox(F, x + hw * 0.52, y + rh - 0.7, hw * 0.85, d + 0.55, flowers ~= "red")
	end
end

local function climber(F, x, y0, y1, spread) -- bougainvillea up the wall, thicker at the top
	rod((F * C(x, 0, 0.4)).Position, (F * C(x + 0.5, y1 * 0.6, 0.4)).Position, 0.35, rgb(96, 66, 44), M.Wood)
	local n = math.floor((y1 - y0) / 0.8)
	for i = 1, n do
		local u = i / n
		local sp = spread * (0.35 + 0.65 * u)
		local px, py = x + rnd(-sp, sp), y0 + (y1 - y0) * u
		if i % 2 == 0 then bush(F * C(px, py - 1, 0.6) * A(0.5, 0, rnd(-0.4, 0.4)), 3, 2.2, 1.8, i % 4 == 0) end
		for _ = 1, 2 do
			local s = rnd(2, 3)
			card(F * C(px + rnd(-1, 1), py + rnd(-0.6, 0.6), rnd(0.7, 1.8)) * A(rnd(-0.3, 0.3), rnd(-1.3, 1.3), rnd(-0.6, 0.6)), s, s, R:NextInteger(0, 1) == 0 and IMG.boug1 or IMG.boug2)
		end
	end
end

local function lantern(F, x, y)
	local function at(a, b, c) return (F * C(x + a, y + b, c)).Position end
	P(V(0.35, 1.3, 0.15), F * C(x, y, 0.08), IRON, M.Metal)
	bar(at(0, 0.4, 0), at(0, 0.9, 1.5), 0.14)
	bar(at(0, -0.4, 0), at(0, 0.75, 1.1), 0.1)
	P(V(0.16, 0.4, 0.16), F * C(x, y + 0.7, 1.5), IRON, M.Metal)
	P(V(0.35, 1, 1), F * C(x, y + 0.45, 1.5) * A(0, 0, PI / 2), IRON, M.Metal, "Cylinder")
	P(V(0.18, 1.25, 1.25), F * C(x, y + 0.25, 1.5) * A(0, 0, PI / 2), IRON, M.Metal, "Cylinder")
	local glass = P(V(0.7, 1.1, 0.7), F * C(x, y - 0.35, 1.5), rgb(255, 240, 205), M.SmoothPlastic)
	glass:AddTag("TownGlow") -- night look: set Material to Neon and enable every light tagged TownLight
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Enabled, l.Parent = rgb(255, 190, 110), 18, 2, false, glass
	l:AddTag("TownLight")
	for _, a in { -1, 1 } do for _, b in { -1, 1 } do P(V(0.1, 1.15, 0.1), F * C(x + a * 0.38, y - 0.35, 1.5 + b * 0.38), IRON) end end
	P(V(0.85, 0.16, 0.85), F * C(x, y - 0.95, 1.5), IRON, M.Metal)
end

local function hangSign(F, x, y, text, color, reach)
	bar((F * C(x, y + 1.5, 0)).Position, (F * C(x, y + 1.5, reach + 0.3)).Position, 0.2)
	bar((F * C(x, y + 2.8, 0)).Position, (F * C(x, y + 1.5, reach * 0.7)).Position, 0.12)
	P(V(0.2, 0.45, 0.45), F * C(x, y + 1.5, reach + 0.4), IRON, M.Metal, "Ball")
	local w = 4.4
	for _, k in { 0.25, 0.75 } do P(V(0.08, 0.5, 0.08), F * C(x, y + 1.25, reach - w + w * k), IRON) end
	P(V(0.25, 2.1, w + 0.3), F * C(x, y, reach - w / 2), rgb(222, 178, 92), M.Wood)
	local b = P(V(0.34, 1.8, w), F * C(x, y, reach - w / 2), color, M.Wood)
	label(b, "Left", text, rgb(255, 240, 205))
	label(b, "Right", text, rgb(255, 240, 205))
end

local function awning(F, x, y, w, c1, c2)
	local n = math.floor(w / 0.9)
	for i = 1, n do
		local px, c = x - w / 2 + (i - 0.5) * w / n, i % 2 == 0 and c1 or c2
		P(V(w / n, 0.12, 3.7), F * C(px, y - 0.7, 1.7) * A(0.42, 0, 0), c, M.Fabric)
		P(V(w / n, 0.75, 0.1), F * C(px, y - 1.8, 3.4), c, M.Fabric)
	end
end

local function pot(cf, s, tall)
	local glaze = R:NextInteger(1, 3) == 1 and rgb(44, 92, 158) or nil -- some pots are glazed blue
	for _, d in clone(TKit.Pot, cf, s * 0.5):GetDescendants() do -- its own green plant is hidden by the flowers
		if glaze and d:IsA("BasePart") and d.Color.R > d.Color.G * 1.2 then
			d.Color, d.Material = glaze, M.SmoothPlastic
			if d:IsA("PartOperation") then d.UsePartColor = true end
		end
	end
	bush(cf * C(0, s * 1.15, 0) * A(0, rnd(0, 6), 0), s * 2.5, s * 1.7, s * 2.5, tall)
end

---------------------------------------------------------------- a house
local function facade(side, z, setback) -- frame at street level, centred on z
	return C(side * (13 + (setback or 0)), 0, z) * A(0, side * -PI / 2, 0)
end

local function house(o)
	begin(o.name)
	local w, H, det = o.w, o.H or 10, o.detail
	local h = o.floors * H + (o.extra or 0)
	local F = o.frame or facade(o.side, o.z, o.setback)
	local toCam = o.side -- local x direction that points at the camera (+z)
	P(V(w, h, 14), F * C(0, h / 2, -7), o.color, M.Plaster)
	P(V(w, 2, 0.4), F * C(0, 1, 0), STONE2, M.Limestone)
	P(V(w, 0.2, 0.55), F * C(0, 2.1, 0), STONE, M.Limestone)
	for f = 1, o.floors - 1 do
		P(V(w, 0.45, 0.5), F * C(0, f * H, 0), STONE, M.Limestone)
		P(V(w, 0.2, 0.8), F * C(0, f * H + 0.3, 0), STONE, M.Limestone)
	end
	-- cornice, tiled eave, roof
	P(V(w, 0.5, 0.9), F * C(0, h - 0.8, 0), STONE, M.Limestone)
	P(V(w, 0.45, 2), F * C(0, h - 0.33, 0), STONE, M.Limestone)
	local slope = 0.32
	P(V(w, 0.5, 12), F * C(0, h + 1.35, -3.5) * A(slope, 0, 0), o.roof or CLAY, M.ClayRoofTiles)
	P(V(w, 0.5, 8), F * C(0, h + 1.98, -13) * A(-slope, 0, 0), o.roof or CLAY, M.ClayRoofTiles)
	P(V(w - 0.1, 2.9, 9.2), F * C(0, h + 1.45, -4.6) * A(0, PI, 0), o.color, M.Plaster, "Wedge")
	P(V(w - 0.1, 1.5, 4.8), F * C(0, h + 0.75, -11.6), o.color, M.Plaster)
	local n = math.floor(w / (det >= 1 and 0.95 or 1.9))
	for i = 1, n do
		local px = -w / 2 + (i - 0.5) * w / n
		P(V(3.4, w / n * 0.98, w / n * 0.98), F * C(px, h + 0.25, 1.4) * A(slope, 0, 0) * A(0, PI / 2, 0),
			(o.roof or CLAY):Lerp(rgb(226, 142, 92), rnd(0, 0.7)), M.Slate, "Cylinder")
		if det >= 1 and o.hollow ~= false then -- dark core so the tile ends look hollow from below
			P(V(0.1, w / n * 0.66, w / n * 0.66), F * C(px, h + 0.25, 1.4) * A(slope, 0, 0) * C(0, 0, 1.68) * A(0, PI / 2, 0), rgb(72, 38, 26), M.SmoothPlastic, "Cylinder")
		end
	end
	if det >= 1 then
		for _, s in o.quoins and { -1, 1 } or {} do -- corner stones
			for i = 0, math.floor((h - 4) / 1.5) do
				local long = i % 2 == 0
				P(V(long and 1.5 or 0.95, 1.42, 0.24), F * C(s * (w / 2 - (long and 0.75 or 0.47)), 3 + i * 1.5, 0), i % 3 == 0 and STONE2 or STONE, M.Limestone)
			end
		end
		if o.chimney then
			P(V(2, 5, 2), F * C(w * 0.2, h + 4, -5), o.color, M.Plaster)
			P(V(2.5, 0.5, 2.5), F * C(w * 0.2, h + 6.6, -5), CLAY, M.Slate)
		end
		o.build(F, H, det, toCam)
	end
	flush()
end

---------------------------------------------------------------- ground
begin("Ground")
local road = P(V(26, 2, 176), C(0, -1, -44), rgb(214, 196, 160), M.Limestone)
road.Name, road.CanCollide = "Street", true
local tex = Instance.new("Texture")
tex.Face, tex.Texture, tex.StudsPerTileU, tex.StudsPerTileV, tex.Color3 = "Top", IMG.pave, 5, 5, Color3.new(1.2, 1.02, 0.76)
tex.Parent = road
P(V(600, 1, 500), C(0, -2.2, -120), rgb(196, 176, 130), M.Sandstone).CastShadow = false
for _, s in { -1, 1 } do -- drain line and kerb stones at the foot of the houses
	for i = 0, 53 do
		P(V(1.5, 0.3, 2.94), C(s * 12.4, 0.02, 30 - 1.5 - i * 3), i % 3 == 0 and STONE2 or STONE, M.Limestone)
	end
end
flush()

---------------------------------------------------------------- houses
local GREENS, BLUES, TEAL, BROWN = rgb(40, 92, 62), rgb(38, 82, 152), rgb(46, 118, 120), rgb(112, 66, 40)
local TERRA, OCHRE, CREAM = rgb(206, 98, 58), rgb(232, 168, 72), rgb(240, 222, 186)
local PINK, BLUE, CORAL = rgb(222, 140, 128), rgb(138, 180, 210), rgb(226, 120, 88)
local WOOD = rgb(124, 72, 42)

-- houses beside and behind the camera, for reverse shots
local function plan(F, H, d)
	door(F, 2.9, 3.4, 7.6, true, WOOD)
	window(F, -3.2, 3, 3, 4.6, { grille = true, detail = d })
	balcony(F, 0, H + 0.6, 8, d, "red", GREENS)
end

for i, b in { { -17, 3, OCHRE }, { 0, 2, CORAL }, { 17, 3, CREAM } } do -- row that closes the street behind the camera
	house { name = "Back" .. i, side = 1, frame = C(b[1], 0, 37) * A(0, PI, 0), w = 17, floors = b[2], extra = i, color = b[3], detail = 1, build = plan }
end

-- left side, near to far
house { name = "L1", side = -1, z = 20, w = 20, floors = 3, color = CREAM, detail = 1, build = plan }
house { name = "L2", side = -1, z = 3.5, w = 13, floors = 2, extra = 1, color = BLUE, detail = 1, build = function(F, H, d)
	door(F, 2.5, 3.6, 7.6, false, WOOD)
	window(F, -3, 3.4, 3, 4.4, { grille = true, detail = d })
	balcony(F, 0, H + 0.6, 8, d, "pink", GREENS)
end }
house { name = "L3_Barber", side = -1, z = -10, w = 14, floors = 3, color = TERRA, detail = 2, quoins = true, chimney = true, build = function(F, H, d)
	window(F, -3.6, 2.6, 3.8, 5.4, { arched = true, detail = d })
	door(F, 1.9, 3.5, 7.4, false, rgb(96, 52, 32))
	lantern(F, -0.6, 6.4)
	hangSign(F, 4.9, 9, "BARBER", rgb(30, 52, 92), 5.5)
	balcony(F, -1.6, H + 0.6, 8.6, d, "red", GREENS)
	window(F, 4.9, H + 2.6, 2.2, 4.6, { shutter = nil, grille = true, detail = d })
	window(F, -3.4, 2 * H + 2.6, 2.7, 4.8, { shutter = GREENS, box = "pink", detail = d })
	window(F, 3.2, 2 * H + 2.6, 2.7, 4.8, { shutter = GREENS, box = "red", detail = d })
	-- barber pole
	local B = F * C(4.9, 3.4, 0.9)
	P(V(3, 0.75, 0.75), B * A(0, 0, PI / 2), rgb(245, 245, 245), M.SmoothPlastic, "Cylinder")
	for i = 0, 4 do P(V(0.24, 0.8, 0.8), B * C(0, -1.2 + i * 0.6, 0) * A(0, 0, PI / 2 + 0.45), i % 2 == 0 and rgb(208, 40, 40) or rgb(36, 74, 170), M.SmoothPlastic, "Cylinder") end
	for _, s in { -1, 1 } do P(V(1, 1, 1), B * C(0, s * 1.7, 0), rgb(214, 176, 90), M.Metal, "Ball") end
end }
house { name = "L4", side = -1, z = -23, w = 12, floors = 2, extra = 2, setback = 0.5, color = BLUE, detail = 2, build = function(F, H, d)
	door(F, -2.9, 3.4, 7.6, true, rgb(44, 78, 128))
	window(F, 2.6, 3, 2.6, 4.6, { grille = true, detail = d })
	lantern(F, -0.3, 6.6)
	-- the mayor waves from here: floor at y = 10, standing spot x = -9.4, z = -26
	balcony(F, 2.6, 9.925, 6.5, d, nil, BLUES, 6)
	flowerBox(F, 0.75, 12.3, 1.8, 6.5)
	flowerBox(F, 5.25, 12.3, 1.3, 6.5)
	window(F, -3.3, H + 2.6, 2.4, 4.6, { shutter = BLUES, box = "pink", detail = d })
	climber(F, 5.3, 3, H * 2, 1.8)
end }
house { name = "L5_Bakery", side = -1, z = -36, w = 14, floors = 3, extra = 1, color = OCHRE, detail = 2, chimney = true, build = function(F, H, d)
	window(F, -2.8, 2.2, 5.4, 5, { detail = d })
	door(F, 3.8, 3.2, 7.4, false, WOOD)
	awning(F, -2.8, 9.2, 7.6, rgb(198, 62, 48), rgb(250, 240, 220))
	hangSign(F, -0.6, 11.6, "BAKERY", rgb(120, 60, 32), 6.2)
	window(F, -3.6, H + 2.8, 2.8, 4.8, { shutter = BROWN, box = "red", detail = d })
	balcony(F, 3.5, H + 0.6, 6, d, "red", BROWN)
	window(F, -3.6, 2 * H + 2.6, 2.8, 4.8, { shutter = BROWN, detail = d })
	window(F, 3.4, 2 * H + 2.6, 2.8, 4.8, { shutter = BROWN, box = "pink", detail = d })
end }
house { name = "L6", side = -1, z = -49, w = 12, floors = 3, setback = 0.4, color = PINK, detail = 1, quoins = true, build = function(F, H, d)
	door(F, -2.8, 3.4, 7.6, true, rgb(70, 92, 66))
	window(F, 3, 3, 3, 4.4, { grille = true, detail = d })
	lantern(F, 0.2, 7)
	balcony(F, -1, H + 0.6, 7.5, d, "pink", GREENS)
	window(F, -3, 2 * H + 2.6, 2.6, 4.6, { shutter = GREENS, box = "red", detail = d })
	window(F, 3, 2 * H + 2.6, 2.6, 4.6, { shutter = GREENS, detail = d })
end }

-- right side, near to far
house { name = "R1", side = 1, z = 19, w = 22, floors = 3, color = OCHRE, detail = 1, build = plan }
house { name = "R2", side = 1, z = 1, w = 14, floors = 2, extra = 2, color = PINK, detail = 1, build = plan }
house { name = "R3", side = 1, z = -12, w = 12, floors = 3, color = CREAM, detail = 1, quoins = true, build = function(F, H, d)
	door(F, 2.6, 3.4, 7.6, true, WOOD)
	window(F, -2.8, 3, 3, 4.6, { grille = true, detail = d })
	balcony(F, -0.5, H + 0.6, 8, d, "red", BLUES)
	window(F, -3, 2 * H + 2.6, 2.6, 4.6, { shutter = BLUES, box = "pink", detail = d })
end }
house { name = "R4_Fish", side = 1, z = -25, w = 14, floors = 2, extra = 2, color = BLUE, detail = 2, chimney = true, build = function(F, H, d)
	window(F, 1.9, 2.2, 6, 5, { detail = d })
	door(F, -4.4, 3, 7.4, false, rgb(44, 78, 128))
	awning(F, 1.9, 9.2, 8, rgb(40, 96, 168), rgb(250, 246, 236))
	hangSign(F, 2.75, 12, "FISH", rgb(24, 84, 120), 6.6)
	balcony(F, -2, H + 0.6, 8, d, "pink", rgb(236, 232, 220))
	window(F, 4.8, H + 2.8, 2.4, 4.6, { shutter = BLUES, box = "red", detail = d })
	-- crates of fish on ice
	for i = 0, 2 do
		local B = F * C(-2.4 + i * 2.1, 1.9, 2.1) * A(0.35, 0, 0)
		P(V(2, 0.7, 2.6), B, rgb(150, 104, 62), M.WoodPlanks)
		P(V(1.8, 0.2, 2.4), B * C(0, 0.35, 0), rgb(226, 242, 250), M.Ice)
		for k = 0, 3 do
			local fish = B * C(-0.66 + k * 0.44, 0.6, rnd(-0.2, 0.2)) * A(0, rnd(-0.25, 0.25), 0)
			local c = (i == 1 and rgb(240, 132, 104) or rgb(150, 176, 200)):Lerp(rgb(90, 110, 130), rnd(0, 0.3))
			local b = Instance.new("SpecialMesh")
			b.MeshType = Enum.MeshType.Sphere
			b.Parent = P(V(0.46, 0.42, 1.5), fish, c)
			P(V(0.08, 0.55, 0.4), fish * C(0, 0, 0.8) * A(0, PI, 0), c, M.SmoothPlastic, "Wedge")
			P(V(0.37, 0.07, 0.07), fish * C(0, 0.06, -0.52), rgb(20, 20, 24)) -- eyes
		end
		P(V(1.7, 1.5, 1.8), F * C(-2.4 + i * 2.1, 0.75, 1.8), rgb(128, 86, 52), M.WoodPlanks)
	end
end }
house { name = "R5", side = 1, z = -38, w = 12, floors = 3, extra = 1, setback = 0.4, color = TERRA, detail = 2, build = function(F, H, d)
	door(F, 2.8, 3.4, 7.6, true, rgb(96, 52, 32))
	window(F, -2.9, 3, 3, 4.6, { grille = true, detail = d })
	lantern(F, -0.2, 7)
	balcony(F, 1, H + 0.6, 8, d, "red", GREENS)
	window(F, 3, 2 * H + 2.6, 2.7, 4.8, { shutter = GREENS, box = "pink", detail = d })
	window(F, -3, 2 * H + 2.6, 2.7, 4.8, { shutter = GREENS, detail = d })
	climber(F, -5.2, 4, H * 2, 1.6)
end }

-- the far rows repeat one plan in changing colours, sizes and heights
local far = {
	{ -1, -61.5, 13, 2, 2, CREAM, BLUES }, { -1, -75, 14, 3, 0, TERRA, GREENS }, { -1, -88, 12, 3, 2, BLUE, BLUES }, { -1, -101, 14, 2, 3, OCHRE, BROWN },
	{ 1, -50.5, 13, 2, 3, OCHRE, BROWN }, { 1, -63.5, 13, 3, 0, PINK, GREENS }, { 1, -76.5, 13, 2, 2, CREAM, BLUES }, { 1, -89.5, 13, 3, 1, CORAL, TEAL }, { 1, -102, 12, 2, 2, BLUE, BLUES },
}
for i, f in far do
	house { name = (f[1] < 0 and "L" or "R") .. "far" .. i, side = f[1], z = f[2], w = f[3], floors = f[4], extra = f[5], color = f[6], detail = 1, hollow = f[2] > -70, setback = (i % 2) * 0.4, build = function(F, H, d, toCam)
		local near = f[2] > -70
		door(F, -toCam * 2.9, 3.4, 7.6, i % 2 == 0, i % 3 == 0 and rgb(44, 78, 128) or WOOD)
		window(F, toCam * 2.9, 3, 3, 4.6, { grille = near, shutter = not near and f[7] or nil, detail = d })
		if near or i % 2 == 0 then balcony(F, 0, H + 0.6, 8, d, i % 2 == 0 and "red" or "pink", f[7]) else
			for _, s in { -1, 1 } do window(F, s * 3, H + 2.6, 2.6, 4.6, { shutter = f[7], box = "pink", detail = d }) end
		end
		if f[4] == 3 then for _, s in { -1, 1 } do window(F, s * 3, 2 * H + 2.6, 2.6, 4.6, { shutter = f[7], detail = d }) end end
	end }
end

---------------------------------------------------------------- bell tower and church front that close the street
begin("BellTower")
do
	local T = C(2, 0, -124) -- local +z faces the camera
	local WALL, BLUETILE, GOLD = rgb(236, 190, 116), rgb(34, 84, 168), rgb(236, 186, 74)
	P(V(40, 25, 10), C(0, 12.5, -119), rgb(244, 204, 150), M.Plaster)
	local G = C(0, 0, -114)
	P(V(40, 0.9, 1.4), G * C(0, 24.4, 0), STONE, M.Limestone)
	P(V(40, 0.6, 2), G * C(0, 25.1, 0), STONE, M.Limestone)
	P(V(40, 0.6, 1.1), G * C(0, 13.5, 0), STONE, M.Limestone)
	panel(G, 0, 0, 8, 11.5, true, rgb(74, 46, 32), M.WoodPlanks)
	surround(G, 0, 0, 8, 11.5, true)
	for _, x in { -8.5, 8.5 } do window(G, x, 4, 3, 5.5, { arched = true, detail = 1 }) end
	for _, x in { -9, -3, 3, 9 } do window(G, x, 16, 2.6, 5.5, { arched = true, detail = 1 }) end
	local w = 13
	P(V(w, 48, w), T * C(0, 24, 0), WALL, M.Plaster)
	local fz = w / 2
	for _, y in { 26, 36, 47.6 } do
		P(V(w + 1, 0.8, w + 1), T * C(0, y, 0), STONE, M.Limestone)
		P(V(w + 1.8, 0.4, w + 1.8), T * C(0, y + 0.6, 0), STONE, M.Limestone)
	end
	for _, s in { -1, 1 } do
		for i = 0, 14 do P(V(i % 2 == 0 and 2 or 1.3, 1.4, 0.4), T * C(s * (w / 2 - (i % 2 == 0 and 1 or 0.65)), 26 + i * 1.5, fz), STONE, M.Limestone) end
	end
	window(T * C(0, 0, fz), 0, 28.5, 2.6, 5, { arched = true, detail = 1 })
	-- blue clock with gold rays
	local K = T * C(0, 41.9, fz)
	P(V(0.5, 8.6, 8.6), K * A(0, PI / 2, 0), STONE, M.Limestone, "Cylinder")
	P(V(0.7, 7.4, 7.4), K * A(0, PI / 2, 0), BLUETILE, M.SmoothPlastic, "Cylinder")
	for i = 0, 11 do P(V(0.35, 1, 0.2), K * A(0, 0, i * PI / 6) * C(0, 3, 0.4), GOLD, M.SmoothPlastic) end
	P(V(0.4, 2.8, 0.2), K * A(0, 0, -0.6) * C(0, 1.2, 0.55), GOLD, M.SmoothPlastic)
	P(V(0.4, 2, 0.2), K * A(0, 0, 1.2) * C(0, 0.8, 0.5), GOLD, M.SmoothPlastic)
	-- open belfry: four corner piers, an arch of blocks on each visible side, one bell
	for _, a in { -1, 1 } do for _, b in { -1, 1 } do P(V(3, 12, 3), T * C(a * 4.6, 54, b * 4.6), WALL, M.Plaster) end end
	for _, f in { T * C(0, 0, 6.1), T * C(-6.1, 0, 0) * A(0, -PI / 2, 0), T * C(6.1, 0, 0) * A(0, PI / 2, 0) } do
		for i = 1, 7 do
			local a = (i - 0.5) / 7 * PI
			P(V(1.9, 1, 0.9), f * C(math.cos(a) * 3.5, 55 + math.sin(a) * 3.5, 0) * A(0, 0, a - PI / 2), STONE, M.Limestone)
		end
		P(V(6.4, 1.6, 0.6), f * C(0, 59.3, -0.2), WALL, M.Plaster)
		P(V(6.4, 1.2, 0.4), f * C(0, 48.9, 0), STONE, M.Limestone)
	end
	P(V(3, 3.4, 3.4), T * C(0, 54, 0) * A(0, 0, PI / 2), rgb(176, 128, 58), M.Metal, "Cylinder")
	P(V(3.4, 3.4, 3.4), T * C(0, 55.4, 0), rgb(176, 128, 58), M.Metal, "Ball")
	P(V(w + 1.2, 0.9, w + 1.2), T * C(0, 60.5, 0), STONE, M.Limestone)
	P(V(w + 2.2, 0.5, w + 2.2), T * C(0, 61.2, 0), STONE, M.Limestone)
	P(V(3, 11, 11), T * C(0, 62.9, 0) * A(0, 0, PI / 2), WALL, M.Plaster, "Cylinder")
	P(V(0.6, 11.8, 11.8), T * C(0, 64.4, 0) * A(0, 0, PI / 2), STONE, M.Limestone, "Cylinder")
	P(V(11, 11, 11), T * C(0, 65, 0), BLUETILE, M.CeramicTiles, "Ball")
	for i = 0, 3 do P(V(0.3, 11.2, 11.2), T * C(0, 65, 0) * A(0, i * PI / 4, 0), GOLD, M.SmoothPlastic, "Cylinder") end
	for _, a in { -1, 1 } do P(V(1.6, 3, 1.6), T * C(a * 5.8, 62.9, 5.8), STONE, M.Limestone); P(V(1.7, 1.7, 1.7), T * C(a * 5.8, 64.8, 5.8), BLUETILE, M.SmoothPlastic, "Ball") end
	P(V(0.4, 4, 0.4), T * C(0, 72, 0), GOLD, M.Metal)
	P(V(1.3, 1.3, 1.3), T * C(0, 71.2, 0), GOLD, M.Metal, "Ball")
	for i = 0, 3 do P(V(0.25, 2.6, 0.25), T * C(0, 74, 0) * A(0, 0, i * PI / 4), GOLD, M.Metal) end
end
flush()

begin("Backdrop") -- plain houses stepping uphill behind the rooftops
for i, b in { { -17, -140, 20, 38, PINK }, { 22, -142, 22, 42, CREAM }, { -34, -128, 18, 36, OCHRE }, { 38, -126, 18, 34, TERRA }, { -38, -80, 16, 36, CREAM }, { 38, -70, 18, 35, OCHRE }, { -36, -50, 16, 37, BLUE },
	{ -37, -18, 18, 25, CREAM }, { -38, -104, 20, 30, PINK }, { 37, -20, 18, 27, CREAM }, { 38, -46, 18, 30, PINK }, { 37, -98, 20, 31, BLUE },
	{ -58, -35, 20, 33, TERRA }, { -58, -66, 20, 42, OCHRE }, { -56, -96, 20, 38, CREAM }, { 58, -34, 20, 36, OCHRE }, { 58, -60, 20, 43, CREAM }, { 58, -88, 20, 39, TERRA },
	{ -58, -122, 20, 44, BLUE }, { 58, -116, 20, 45, PINK } } do
	P(V(b[3], b[4], 16), C(b[1], b[4] / 2, b[2]), b[5], M.Plaster)
	P(V(b[3] + 2, 0.6, 11), C(b[1], b[4] + 1.5, b[2] + 4.5) * A(0.34, 0, 0), CLAY, M.ClayRoofTiles)
	P(V(b[3] + 2, 0.6, 11), C(b[1], b[4] + 1.5, b[2] - 4.5) * A(-0.34, 0, 0), CLAY, M.ClayRoofTiles)
	for _, s in { -1, 1 } do P(V(2.4, 4, 0.3), C(b[1] + s * b[3] / 4, b[4] - 5, b[2] + 8), GLASS) end
end
flush()

---------------------------------------------------------------- props
begin("Props")
local function tree(x, z, s, yaw)
	local cf = C(x, 0, z)
	P(V(3.4, 2.5, 3.4), cf * C(0, 1.25, 0), rgb(246, 242, 232), M.Plaster) -- white planter with tile pictures
	P(V(3.8, 0.4, 3.8), cf * C(0, 2.6, 0), STONE, M.Limestone)
	for _, r in { 0, PI / 2, -PI / 2 } do card(cf * A(0, r, 0) * C(0, 1.53, 1.74), 2.9, 2.1, IMG.azulejo) end
	P(V(3, 0.3, 3), cf * C(0, 2.75, 0), rgb(84, 58, 40), M.Ground)
	for _, d in clone(Kit.OrangeTree, cf * C(0, 2.7, 0) * A(0, yaw, 0), s):GetDescendants() do
		if d.Name == "Leaves" then d.Color = rgb(74, 128, 44):Lerp(rgb(122, 164, 60), rnd(0, 1)) end
	end
end
local function lamp(x, z) clone(TKit.Lamp3, C(x, 0, z), 0.62) end
local function bench(x, z, side) clone(Kit.Bench, C(x, 0, z) * A(0, side * -PI / 2, 0), 0.7) end
local function car(x, z, yaw, paint)
	local s = 0.85
	local m = clone(Kit.Car, C(x, 0.7, z) * A(0, yaw, 0), s)
	local axle = C(x, 1.15, z) * A(0, yaw, 0)
	for _, sx in { -1, 1 } do for _, az in { -4.75, 4.1 } do -- the store model has no wheels
		P(V(0.8, 2.3, 2.3), axle * C(sx * 2.75 * s, 0, az * s), rgb(24, 24, 26), M.Rubber, "Cylinder")
		P(V(0.86, 1.35, 1.35), axle * C(sx * 2.75 * s, 0, az * s), rgb(206, 208, 212), M.Metal, "Cylinder")
	end end
	for _, d in m:GetDescendants() do
		if d:IsA("Decal") and d.Texture:find("10308111544") then d:Destroy() -- maker's logo
		elseif d.Name:find("badge") or d.Name:find("_Plane") or d.Name:find("dash") then d:Destroy()
		elseif d:IsA("BasePart") and d.Name == "paint" then d.Color = paint end
	end
end
tree(-10.4, -33.5, 0.28, 0.5)
tree(10.3, -41, 0.3, 2)
tree(-10.3, -58, 0.32, 4)
lamp(-9.8, -19.6)
lamp(9.8, -32)
lamp(-9.8, -43.2)
lamp(9.8, -57)
lamp(-9.8, -81.5)
bench(-11.2, -16.4, -1)
bench(11, -47, 1)
car(-9, -68, 0.05, rgb(206, 60, 44))
car(9.2, -72, PI, rgb(120, 190, 200))
for _, p in { { -11.4, -4.5, 0.9 }, { -11.6, -2.4, 0.65 }, { -11.3, 0.4, 1, true }, { -10, -23.6, 0.7 }, { 11.4, -13.2, 0.8 }, { 11.4, -3, 1, true }, { 9.7, -35.2, 0.7 }, { -11.4, -6.6, 0.85 }, { -11.2, -21.6, 1.1, true }, { -11, -30, 1 }, { -11.2, -42, 1.1, true }, { -11.2, -51, 0.9 }, { -11.2, -63, 1 },
	{ 11.2, -17, 1, true }, { 11, -29.4, 0.9 }, { 11.2, -36.2, 1.1, true }, { 11.2, -44, 0.8 }, { 11.2, -54, 1, true }, { 11.2, -66, 0.9 } } do
	pot(C(p[1], 0, p[2]), p[3], p[4])
end
flush()

begin("Bunting")
local FLAGS = { rgb(214, 40, 38), rgb(40, 92, 200), rgb(250, 248, 240), rgb(250, 190, 40) }
local function bunting(z1, y1, z2, y2, sag, size)
	local a, b = V(-12.6, y1, z1), V(12.6, y2, z2)
	local n = math.floor((b - a).Magnitude / (size * 1.12))
	local function at(u) return a:Lerp(b, u) - V(0, sag * 4 * u * (1 - u), 0) end
	for i = 0, n - 1 do
		local p, q = at(i / n), at((i + 1) / n)
		bar(p, q, 0.08, rgb(50, 44, 40)).CastShadow = false
		local f = CFrame.lookAt((p + q) / 2, q) * A(0, 0, rnd(-0.25, 0.25)) * C(0, -size * 0.62, 0)
		local c = FLAGS[i % 4 + 1]
		for _, r in { 0, PI } do
			P(V(0.06, size * 1.2, size / 2), f * A(0, r, 0) * C(0, 0, -size / 4) * A(0, 0, PI), c, M.Fabric, "Wedge").CastShadow = true
		end
	end
end
bunting(-14, 19, -17, 20.5, 3.6, 1.5)
bunting(-25, 21, -22, 18, 4, 1.5)
bunting(-34, 18, -37, 22, 4, 1.5)
bunting(-48, 22, -44, 19, 4, 1.5)
bunting(-60, 18, -63, 21, 4, 1.6)
bunting(-80, 21, -77, 18, 4, 1.7)
bunting(-98, 18, -98, 20, 4, 1.8)
flush()

---------------------------------------------------------------- self-check
local n = 0
for _, d in Town:GetDescendants() do
	if d:IsA("BasePart") then
		n += 1
		assert(d.Anchored, "loose part " .. d:GetFullName())
		local c, s = d.CFrame, d.Size / 2
		local hx = math.abs(c.RightVector.X) * s.X + math.abs(c.UpVector.X) * s.Y + math.abs(c.LookVector.X) * s.Z
		local hy = math.abs(c.RightVector.Y) * s.X + math.abs(c.UpVector.Y) * s.Y + math.abs(c.LookVector.Y) * s.Z
		local hz = math.abs(c.RightVector.Z) * s.X + math.abs(c.UpVector.Z) * s.Y + math.abs(c.LookVector.Z) * s.Z
		if d.Name ~= "Street" and c.Y > 0 and c.Y - hy < 7.8 and math.abs(c.X) - hx < 7 and c.Z - hz < 15 and c.Z + hz > -20 then
			error(("blocks the actors: %s at %s size %s"):format(d:GetFullName(), tostring(c.Position), tostring(d.Size)))
		end
	elseif d:IsA("LuaSourceContainer") then
		error("script left in " .. d:GetFullName())
	end
end
assert(n <= 6000, "too many parts: " .. n)
return "Town parts: " .. n
