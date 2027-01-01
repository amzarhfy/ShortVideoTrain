-- Builds the Seamstress, our villain, as ServerStorage.Cast.Seamstress (R6). Rerunning replaces her.
-- All positions are in HumanoidRootPart space at rest: y = 0 is the waist-high centre, feet at -3, front is -Z,
-- and her left hand is -X (right side of the picture when she faces the camera).
local V, CF, rgb = Vector3.new, CFrame.new, Color3.fromRGB
local M = Enum.Material

local CRIMSON, WINE, DEEP = rgb(158, 14, 36), rgb(92, 8, 24), rgb(52, 6, 18)
local RED, IVORY, SHADE = rgb(214, 24, 44), rgb(244, 232, 208), rgb(214, 192, 158)
local GOLD, STEEL, DARK = rgb(232, 172, 58), rgb(214, 222, 236), rgb(26, 20, 32)
local HAIR, SKIN, PORCELAIN = rgb(226, 226, 238), rgb(252, 214, 194), rgb(252, 250, 248)

-- Base body -------------------------------------------------------------------------------------------------
local desc = Instance.new("HumanoidDescription")
desc.Shirt = 15244506963 -- crimson Victorian coat
desc.Pants = 92277829010545 -- plain black trousers
desc.HairAccessory = "99110745489855" -- white double buns with curls
desc.WaistAccessory = "139403894606004" -- white tailcoat skirt, tinted below
desc.NeckAccessory = "92367243711531" -- ivory jabot with ruby
desc.ShouldersAccessory = "85242782777477" -- red cushion with gold fringe (left arm only, copied below)
for _, k in { "HeadColor", "TorsoColor", "LeftArmColor", "RightArmColor", "LeftLegColor", "RightLegColor" } do
	desc[k] = if k == "HeadColor" then SKIN else DARK
end
local model = game:GetService("Players"):CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R6)
model.Name = "Seamstress"
for _, d in model:GetDescendants() do
	if d:IsA("LuaSourceContainer") then d:Destroy() end
end
local root, torso, head = model.HumanoidRootPart, model.Torso, model.Head
local armL, armR, legL, legR = model["Left Arm"], model["Right Arm"], model["Left Leg"], model["Right Leg"]
model.PrimaryPart = root
local REST = { [torso] = V(0, 0, 0), [head] = V(0, 1.5, 0), [armL] = V(-1.5, 0, 0), [armR] = V(1.5, 0, 0), [legL] = V(-0.5, -2, 0), [legR] = V(0.5, -2, 0) }

for limb, at in REST do limb.CFrame = root.CFrame * CF(at) end -- joints don't solve outside the workspace

-- Helpers ---------------------------------------------------------------------------------------------------
local group -- folder that new parts go into
local function section(name)
	group = Instance.new("Folder")
	group.Name = name
	group.Parent = model
end
local function attach(limb, p, cf)
	p.Anchored, p.Massless, p.CanCollide, p.CanTouch, p.CanQuery = false, true, false, false, false
	p.CFrame = root.CFrame * cf
	local w = Instance.new("Weld")
	w.Part0, w.Part1, w.C0 = limb, p, CF(-REST[limb]) * cf
	w.Parent = p
	p.Parent = group
	return p
end
local function part(limb, size, cf, color, mat, shape)
	local p = Instance.new("Part")
	p.Shape = shape or Enum.PartType.Block
	p.Size, p.Color, p.Material = size, color, mat or M.SmoothPlastic
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if mat == M.Metal then p.Reflectance = 0.12 end
	return attach(limb, p, if typeof(cf) == "Vector3" then CF(cf) else cf)
end
local function mesh(p, kind, id)
	local m = Instance.new("SpecialMesh")
	m.MeshType = kind
	if id then m.MeshId = id end
	m.Parent = p
	return m
end
local function egg(limb, size, cf, color, mat)
	local p = part(limb, size, cf, color, mat)
	mesh(p, Enum.MeshType.Sphere)
	return p
end
local function rod(limb, a, b, thick, color, mat)
	local d = b - a
	local cf = CFrame.lookAt((a + b) / 2, b, if math.abs(d.Unit.Y) > 0.99 then V(1, 0, 0) else V(0, 1, 0))
	return part(limb, V(d.Magnitude, thick, thick), cf * CFrame.Angles(0, math.pi / 2, 0), color, mat, Enum.PartType.Cylinder)
end
local function disc(limb, pos, height, width, color, mat) -- upright cylinder
	return part(limb, V(height, width, width), CF(pos) * CFrame.Angles(0, 0, math.pi / 2), color, mat, Enum.PartType.Cylinder)
end
local function curve(a, b, c, n, ease)
	local pts = {}
	for i = 0, n do
		local t = 1 - (1 - i / n) ^ (ease or 1)
		pts[i + 1] = a * (1 - t) ^ 2 + b * (2 * t * (1 - t)) + c * t ^ 2
	end
	return pts
end
local function rods(limb, pts, thick, color, mat)
	for i = 2, #pts do
		local d = (pts[i] - pts[i - 1]).Unit * thick * 0.2 -- small overlap hides the gaps on the outside of a bend
		rod(limb, pts[i - 1] - d, pts[i] + d, thick, color, mat)
	end
end
local function tri(limb, a, b, c, thick, color, mat) -- flat triangle out of two wedges
	local ab, ac, bc = b - a, c - a, c - b
	if ab:Dot(ab) > ac:Dot(ac) and ab:Dot(ab) > bc:Dot(bc) then a, c = c, a
	elseif ac:Dot(ac) > bc:Dot(bc) then a, b = b, a end
	ab, ac, bc = b - a, c - a, c - b
	local right = ac:Cross(ab).Unit
	local up, back = bc:Cross(right).Unit, bc.Unit
	local h = math.abs(ab:Dot(up))
	for i, e in { ab, ac } do
		local w = Instance.new("WedgePart")
		w.Size, w.Color, w.Material = V(thick, h, math.abs(e:Dot(back))), color, mat or M.SmoothPlastic
		local s = if i == 1 then 1 else -1
		attach(limb, w, CFrame.fromMatrix((a + a + e) / 2, right * s, up, back * s))
	end
end
local function quad(limb, a, b, c, d, thick, color, mat)
	tri(limb, a, b, c, thick, color, mat)
	tri(limb, a, c, d, thick, color, mat)
end
local function csg(op, a, others) -- Studio needs the first operand inside the DataModel
	a.Parent = game.ServerStorage
	local ok, u = pcall(a[op], a, others)
	a:Destroy()
	assert(ok, u)
	return u
end
-- An invisible part on its own Motor6D, so the animator can move what hangs from it. Add parts to it like to a limb.
local function joint(name, limb, pos)
	local p = part(limb, V(0.2, 0.2, 0.2), pos, DARK)
	p.Name, p.Transparency, REST[p] = name, 1, pos
	p.Weld:Destroy()
	local m = Instance.new("Motor6D")
	m.Name, m.Part0, m.Part1, m.C0 = name, limb, p, CF(pos - REST[limb])
	m.Parent = p
	return p
end
local SKULL = V(0, 1.62, 0) -- the visible head sits a little high so the collar doesn't swallow the chin

-- Catalog pieces: tint, resize, move --------------------------------------------------------------------------
for _, a in model:GetChildren() do
	if not a:IsA("Accessory") then continue end
	local handle = a.Handle
	local m, w = handle:FindFirstChildWhichIsA("SpecialMesh"), handle:FindFirstChildWhichIsA("Weld", true)
	handle.Massless, handle.CanCollide = true, false
	local limb = if w.Part0 == handle then w.Part1 else w.Part0
	local onLimb = if w.Part0 == handle then w.C1 * w.C0:Inverse() else w.C0 * w.C1:Inverse()
	handle.CFrame = limb.CFrame * onLimb
	local function nudge(offset, scale)
		m.Scale *= scale
		m.Offset += offset
	end
	if a.AccessoryType == Enum.AccessoryType.Hair then
		a.Name = "Hair"
		m.VertexColor = V(0.96, 0.93, 0.95)
		nudge(V(0, 0.36, 0.04), V(1.16, 1.06, 1.14))
	elseif a.AccessoryType == Enum.AccessoryType.Waist then
		a.Name = "CoatSkirt"
		m.VertexColor = V(0.42, 0.025, 0.07)
	elseif a.AccessoryType == Enum.AccessoryType.Neck then
		a.Name = "Jabot"
		nudge(V(0, 0.04, -0.06), V(0.8, 0.75, 1))
	elseif a.AccessoryType == Enum.AccessoryType.Shoulder then
		a.Name = "CushionL"
		group = model
		local copy = handle:Clone()
		copy:ClearAllChildren()
		m:Clone().Parent = copy
		copy.Name = "CushionR"
		attach(armR, copy, CF(REST[armR]) * CFrame.Angles(0, math.pi, 0) * onLimb)
	end
end

-- Head: flat-fronted rounded block, so the printed face sits flush ------------------------------------------------
section("HeadShape")
local function roundBox(w, h, d, r) -- solid rounded box centred on the origin, parented nowhere
	local bits = {}
	local function bit(size, cf, shape)
		local p = Instance.new("Part")
		p.Shape, p.Size, p.CFrame, p.Anchored = shape or Enum.PartType.Block, size, cf, true
		table.insert(bits, p)
	end
	bit(V(w, h - 2 * r, d - 2 * r), CF())
	bit(V(w - 2 * r, h, d - 2 * r), CF())
	bit(V(w - 2 * r, h - 2 * r, d), CF())
	local x, y, z, t = w / 2 - r, h / 2 - r, d / 2 - r, 2 * r
	for _, i in { -1, 1 } do
		for _, j in { -1, 1 } do
			bit(V(2 * x, t, t), CF(0, i * y, j * z), Enum.PartType.Cylinder)
			bit(V(2 * y, t, t), CF(i * x, 0, j * z) * CFrame.Angles(0, 0, math.pi / 2), Enum.PartType.Cylinder)
			bit(V(2 * z, t, t), CF(i * x, j * y, 0) * CFrame.Angles(0, math.pi / 2, 0), Enum.PartType.Cylinder)
			for _, k in { -1, 1 } do bit(V(t, t, t), CF(i * x, j * y, k * z), Enum.PartType.Ball) end
		end
	end
	return csg("UnionAsync", table.remove(bits, 1), bits)
end
local function solid(size, cf)
	local p = Instance.new("Part")
	p.Size, p.CFrame, p.Anchored = size, cf, true
	return p
end
local function placeUnion(u, color, mat) -- unions are modelled around the head centre
	u.UsePartColor, u.Color, u.Material, u.SmoothingAngle = true, color, mat or M.SmoothPlastic, 40
	return attach(head, u, CF(SKULL) * u.CFrame)
end
head.Transparency = 1
for _, n in { "face", "Mesh" } do
	local d = head:FindFirstChild(n)
	if d then d:Destroy() end
end
placeUnion(roundBox(1.32, 1.24, 1.14, 0.22), SKIN).Name = "Skull"

-- Porcelain half-mask over her left eye, chipped, with gold-filled cracks
local regionCF = CF(-0.43, 0.17, -0.4) * CFrame.Angles(0, 0, math.rad(-9))
local region = solid(V(0.86, 1.14, 0.8), regionCF)
local chip = solid(V(0.3, 0.3, 1), CF(-0.1, -0.44, -0.5) * CFrame.Angles(0, 0, math.rad(35)))
local maskShape = csg("SubtractAsync", region, { chip })
local mask = csg("IntersectAsync", roundBox(1.39, 1.3, 1.21, 0.25), { maskShape })
placeUnion(mask, PORCELAIN).Name = "Mask"
local rimRegion = solid(V(0.93, 1.21, 0.84), regionCF)
local rimChip = solid(V(0.23, 0.23, 1), chip.CFrame)
local rim = csg("IntersectAsync", roundBox(1.37, 1.28, 1.19, 0.24), { csg("SubtractAsync", rimRegion, { rimChip }) })
placeUnion(rim, GOLD, M.Metal).Name = "MaskRim"
for _, crack in {
	{ V(-0.1, 0.26, 0), V(-0.17, 0.12, 0), V(-0.12, 0.02, 0) },
	{ V(-0.56, -0.2, 0), V(-0.44, -0.26, 0), V(-0.4, -0.38, 0) },
	{ V(-0.44, -0.26, 0), V(-0.34, -0.22, 0), V(-0.27, -0.26, 0) },
} do
	for i, p in crack do crack[i] = p + V(0, SKULL.Y, -0.605) end
	rods(head, crack, 0.018, GOLD, M.Metal)
end

-- Hair needles ------------------------------------------------------------------------------------------------
section("Needles")
for _, s in { -1, 1 } do
	for i, n in { { V(0.35, 2.2, -0.42), V(1.6, 3.25, -0.3) }, { V(1.45, 2.2, -0.3), V(0.78, 3.4, 0) } } do
		local a, b = n[1] * V(s, 1, 1), n[2] * V(s, 1, 1)
		rod(head, a, b, 0.06, STEEL, M.Metal)
		egg(head, V(0.27, 0.27, 0.27), b, if i == 1 then RED else GOLD, if i == 1 then M.SmoothPlastic else M.Metal)
		local d = (b - a).Unit
		rod(head, b - d * 0.17, b - d * 0.1, 0.2, GOLD, M.Metal)
	end
end

-- Braids over the shoulders, ending in red thread and a needle
section("Braids")
for _, s in { -1, 1 } do
	local pts = curve(V(s * 0.72, 2.55, 0.7), V(s * 1.05, 2.1, 1.85), V(s * 0.62, -1.75, 1.1), 29, 1.3)
	for i, p in pts do
		local w, k = 0.34 - 0.005 * i, if i % 2 == 0 then 1 else -1
		egg(torso, V(w * 0.85, 0.46, w), CF(p + V(k * 0.08, 0, 0)) * CFrame.Angles(0, 0, k * 0.65), HAIR)
	end
	local e = pts[#pts]
	disc(torso, e - V(0, 0.2, 0), 0.12, 0.2, RED, M.Fabric)
	egg(torso, V(0.2, 0.4, 0.2), e - V(0, 0.4, 0), HAIR)
end

-- Fan collar: pleated cone with a zigzag gold edge --------------------------------------------------------------
section("Collar")
do
	local N, SPAN = 16, math.rad(138)
	local low, high = {}, {}
	for i = 0, N do
		local a = -SPAN + 2 * SPAN * i / N
		local u = math.abs(a) / SPAN -- 0 at the back, 1 at the front edges
		local peak = i % 2 == 0
		local r = 1.35 + 0.55 * math.sin(math.min(u, 1) * math.pi * 0.72) + (if peak then 0.14 else 0)
		local top = 2.55 + 0.2 * math.sin(u * math.pi) - 1.05 * math.max(0, u - 0.62) / 0.38 - (if peak then 0 else 0.26)
		local dir = V(math.sin(a), 0, math.cos(a))
		low[i] = dir * V(0.82, 0, 0.66) + V(0, 0.95 - 0.1 * u, 0)
		high[i] = dir * V(r, 0, r * 0.8) + V(0, top, 0)
	end
	for i = 1, N do
		quad(torso, low[i - 1], low[i], high[i], high[i - 1], 0.05, if i % 2 == 0 then IVORY else SHADE)
		rod(torso, high[i - 1], high[i], 0.075, GOLD, M.Metal)
	end
	for i = 0, N, 2 do
		rod(torso, low[i], high[i], 0.045, GOLD, M.Metal)
		egg(torso, V(0.15, 0.15, 0.15), high[i], RED)
	end
end

-- Coat front: ivory laced panel, gold edges and scrolls ------------------------------------------------------------
section("CoatFront")
do
	local z = -0.53
	tri(torso, V(-0.42, 0.95, z), V(0.42, 0.95, z), V(0, -0.8, z), 0.05, IVORY)
	for _, s in { -1, 1 } do
		rod(torso, V(s * 0.44, 0.97, z - 0.02), V(s * 0.02, -0.8, z - 0.02), 0.07, GOLD, M.Metal)
		rods(torso, curve(V(s * 0.9, 0.8, z), V(s * 0.25, 0.1, z), V(s * 0.9, -0.65, z), 7), 0.045, GOLD, M.Metal)
	end
	for i = 0, 3 do
		local y = 0.3 - i * 0.24
		local w0, w1 = 0.42 * (y + 0.8) / 1.75 + 0.02, 0.42 * (y + 0.6) / 1.75 + 0.02
		for _, s in { -1, 1 } do
			rod(torso, V(s * w1, y + 0.2, z - 0.05), V(-s * w0, y, z - 0.05), 0.045, RED, M.Fabric)
			egg(torso, V(0.1, 0.1, 0.06), V(s * w1, y + 0.2, z - 0.06), GOLD, M.Metal)
		end
	end
end

-- Belt of thread spools -----------------------------------------------------------------------------------------
section("Belt")
part(torso, V(2.1, 0.3, 1.12), V(0, -0.86, 0), DARK, M.Leather)
for _, y in { -0.72, -1.0 } do part(torso, V(2.12, 0.04, 1.14), V(0, y, 0), GOLD, M.Metal) end
for _, x in { -0.81, -0.27, 0.27, 0.81 } do
	local c = V(x, -0.88, -0.68)
	disc(torso, c, 0.36, 0.25, RED, M.Fabric)
	for _, y in { -0.1, 0, 0.1 } do disc(torso, c + V(0, y, 0), 0.05, 0.28, CRIMSON, M.Fabric) end
	for _, y in { -0.2, 0.2 } do disc(torso, c + V(0, y, 0), 0.07, 0.36, GOLD, M.Metal) end
end

for i, x in { -0.81, -0.27, 0.27 } do -- loose thread looping from spool to spool
	rods(torso, curve(V(x, -1.02, -0.8), V(x + 0.27, -1.5 - i * 0.05, -0.86), V(x + 0.54, -1.02, -0.8), 7), 0.035, RED)
end
rods(torso, curve(V(0.81, -1.0, -0.8), V(1.1, -1.5, -0.9), V(0.86, -1.85, -0.84), 6), 0.035, RED)
rod(torso, V(0.86, -1.82, -0.84), V(0.8, -2.5, -0.84), 0.05, STEEL, M.Metal)

-- Corset lacing down the back
section("BackLacing")
for _, s in { -1, 1 } do
	rod(torso, V(s * 0.34, 0.85, 0.53), V(s * 0.2, -0.7, 0.53), 0.06, GOLD, M.Metal)
	rods(torso, curve(V(s * 0.95, 0.75, 0.52), V(s * 0.3, 0.1, 0.52), V(s * 0.95, -0.65, 0.52), 7), 0.045, GOLD, M.Metal)
	for i = 0, 4 do
		rod(torso, V(s * (0.33 - i * 0.027), 0.72 - i * 0.28, 0.55), V(-s * (0.305 - i * 0.027), 0.46 - i * 0.28, 0.55), 0.045, IVORY)
	end
end

-- Swallow tails with a hand-stitched edge --------------------------------------------------------------------------
section("Tails")
for _, s in { -1, 1 } do
	local function q(x, y, z) return V(s * x, y, z) end
	local a, b, c, d, tip = q(0.06, -0.9, 0.6), q(1.05, -0.9, 0.55), q(1.4, -1.9, 0.85), q(0.28, -1.9, 0.92), q(1.35, -2.95, 1.25)
	quad(torso, a, b, c, d, 0.07, rgb(104, 6, 20))
	tri(torso, d, c, tip, 0.07, rgb(104, 6, 20))
	for _, e in { { b, c }, { c, tip }, { tip, d }, { d, a } } do
		local n = math.floor((e[2] - e[1]).Magnitude / 0.26)
		for i = 0, n - 1 do
			rod(torso, e[1]:Lerp(e[2], (i + 0.15) / n), e[1]:Lerp(e[2], (i + 0.8) / n), 0.085, IVORY)
		end
	end
end

section("FrontFlaps")
for _, s in { -1, 1 } do
	local function q(x, y, z) return V(s * x, y, z) end
	local a, b, c, tip = q(0.5, -1.0, -0.66), q(1.1, -1.0, -0.62), q(1.52, -2.45, -0.8), q(1.0, -2.95, -0.88)
	quad(torso, a, b, c, tip, 0.06, rgb(104, 6, 20))
	rods(torso, { b, c, tip, a }, 0.07, GOLD, M.Metal)
	rods(torso, curve(q(0.86, -1.3, -0.72), q(1.5, -1.9, -0.8), q(1.0, -2.55, -0.88), 7), 0.04, GOLD, M.Metal)
	rods(torso, curve(q(0.86, -1.3, -0.72), q(0.7, -1.9, -0.8), q(1.16, -2.3, -0.84), 7), 0.04, GOLD, M.Metal)
	rods(torso, curve(q(0.3, -1.1, 0.7), q(1.3, -1.7, 0.92), q(1.15, -2.55, 1.16), 7), 0.05, GOLD, M.Metal)
	rods(torso, curve(q(0.9, -1.1, 0.68), q(0.4, -1.7, 0.95), q(1.15, -2.55, 1.16), 7), 0.05, GOLD, M.Metal)
end

-- Arms: pincushion domes, pins, cuffs, gloves -----------------------------------------------------------------------
for _, s in { -1, 1 } do
	local arm = if s < 0 then armL else armR
	section(if s < 0 then "ArmL" else "ArmR")
	egg(arm, V(0.92, 0.6, 0.98), V(s * 1.6, 1.14, 0), RED, M.Fabric)
	for i, p in { { 0.34, 0.5, -0.15 }, { 0.14, 0.72, -0.3 }, { 0.1, 0.8, 0.05 }, { 0.42, 0.42, 0.2 }, { 0.22, 0.62, 0.3 } } do
		local base = V(s * (1.6 + p[1] * 0.5), 1.3, p[3] * 0.7)
		local tip = V(s * (1.6 + p[1] * 1.5), 1.25 + p[2], p[3] * 1.4)
		rod(arm, base, tip, 0.035, STEEL, M.Metal)
		egg(arm, V(0.15, 0.15, 0.15), tip, if i % 2 == 0 then IVORY else GOLD, if i % 2 == 0 then nil else M.Metal)
	end
	for _, k in { -1, 1 } do -- gold scrollwork on the front, back and outside of the sleeve
		rods(arm, curve(V(s * 1.5, 0.62, k * 0.52), V(s * 2.0, 0.3, k * 0.52), V(s * 1.5, -0.1, k * 0.52), 6), 0.04, GOLD, M.Metal)
		rods(arm, curve(V(s * 1.5, 0.62, k * 0.52), V(s * 1.0, 0.3, k * 0.52), V(s * 1.5, -0.1, k * 0.52), 6), 0.04, GOLD, M.Metal)
		rods(arm, curve(V(s * 2.02, 0.62, 0), V(s * 2.02, 0.3, k * 0.5), V(s * 2.02, -0.1, 0), 6), 0.04, GOLD, M.Metal)
	end
	for _, c in { V(s * 1.5, 0.26, -0.51), V(s * 1.5, 0.26, 0.51), V(s * 2.01, 0.26, 0) } do -- ruby in each scroll
		egg(arm, V(0.17, 0.28, 0.17), c, RED)
		for _, y in { -0.2, 0.2 } do part(arm, V(0.07, 0.07, 0.07), c + V(0, y, 0), GOLD, M.Metal, Enum.PartType.Ball) end
	end
	part(arm, V(1.14, 0.28, 1.14), V(s * 1.5, -0.38, 0), IVORY)
	for _, y in { -0.22, -0.54 } do part(arm, V(1.17, 0.05, 1.17), V(s * 1.5, y, 0), GOLD, M.Metal) end
	for i = -2, 2 do -- running stitch round the cuff
		for _, k in { -1, 1 } do
			rod(arm, V(s * 1.5 + i * 0.22 - 0.05, -0.32, k * 0.575), V(s * 1.5 + i * 0.22 + 0.05, -0.44, k * 0.575), 0.04, RED)
			rod(arm, V(s * 1.5 + k * 0.575, -0.32, i * 0.22 - 0.05), V(s * 1.5 + k * 0.575, -0.44, i * 0.22 + 0.05), 0.04, RED)
		end
	end
	part(arm, V(1.07, 0.46, 1.07), V(s * 1.5, -0.78, 0), DARK, M.Leather)
	part(arm, V(1.09, 0.04, 1.09), V(s * 1.5, -0.94, 0), GOLD, M.Metal)
	for i = -1, 1 do
		part(arm, V(0.1, 0.1, 0.1), V(s * 1.5 + i * 0.28, -0.74, -0.54), GOLD, M.Metal, Enum.PartType.Ball)
	end
end

-- Legs: ivory laced boots ------------------------------------------------------------------------------------------
for _, s in { -1, 1 } do
	local leg = if s < 0 then legL else legR
	local x = s * 0.5
	section(if s < 0 then "BootL" else "BootR")
	part(leg, V(1.02, 1.1, 1.06), V(x * 1.03, -2.35, 0), IVORY)
	part(leg, V(0.05, 1.1, 0.02), V(s * 0.03, -2.35, -0.54), DARK)
	part(leg, V(1.05, 0.12, 1.3), V(x * 1.03, -2.94, -0.07), DARK)
	part(leg, V(0.94, 0.3, 0.22), V(x * 1.05, -2.74, -0.58), IVORY)
	part(leg, V(0.96, 0.05, 0.24), V(x * 1.05, -2.58, -0.58), GOLD, M.Metal)
	part(leg, V(1.05, 0.05, 1.1), V(x * 1.03, -2.86, 0), GOLD, M.Metal)
	part(leg, V(1.05, 0.1, 1.12), V(x * 1.03, -1.84, 0), GOLD, M.Metal)
	for i = 0, 2 do
		local y = -2.0 - i * 0.18
		for _, k in { -1, 1 } do rod(leg, V(x - k * 0.24, y, -0.56), V(x + k * 0.24, y - 0.16, -0.56), 0.05, CRIMSON, M.Fabric) end
	end
end

-- Giant shears in her left hand ---------------------------------------------------------------------------------------
section("Shears")
do
	local pivot = V(-1.72, -0.75, -0.82)
	local hub = CF(pivot) * CFrame.Angles(0, 0, math.rad(6))
	local grip = joint("ShearsGrip", armL, pivot) -- turns the whole weapon in her hand
	local snip = joint("ShearsSnip", grip, pivot) -- opens and closes one blade
	local function at(x, y, z) return hub * V(x, y, z or 0) end
	for _, s in { -1, 1 } do
		local blade, z = if s < 0 then grip else snip, s * 0.05
		local open = CFrame.Angles(0, 0, math.rad(-s * 8))
		local function b(x, y, dz) return hub * (open * V(s * x, y, z + (dz or 0))) end
		quad(blade, b(-0.16, -0.1), b(0.16, -0.1), b(0.2, 0.5), b(-0.06, 0.5), 0.08, STEEL, M.Metal)
		tri(blade, b(-0.06, 0.5), b(0.2, 0.5), b(-0.04, 3.5), 0.08, STEEL, M.Metal)
		rod(blade, b(0.02, 0.5, -0.05), b(-0.03, 3.2, -0.05), 0.03, rgb(130, 140, 160), M.Metal)
		tri(blade, b(-0.07, 0.45, -0.045), b(0.0, 0.45, -0.045), b(-0.045, 3.45, -0.045), 0.02, rgb(250, 252, 255))
		rod(blade, b(-0.17, -0.02), b(0.17, -0.02), 0.16, GOLD, M.Metal)
		rods(blade, curve(b(0, -0.05), b(-0.06, -0.35), b(-0.24, -0.5), 5), 0.15, GOLD, M.Metal)
		local ring = part(blade, V(0.72, 1.0, 0.2), hub * open * CF(-s * 0.42, -0.95, z) * CFrame.Angles(0, 0, math.rad(-s * 14)), rgb(222, 156, 40))
		mesh(ring, Enum.MeshType.FileMesh, "rbxassetid://3270017").Scale = V(0.72, 1.0, 1.4)
	end
	rod(grip, at(0, 0, -0.16), at(0, 0, 0.16), 0.28, GOLD, M.Metal)
	egg(grip, V(0.17, 0.17, 0.1), at(0, 0, -0.17), RED)
end

-- Three balloons of lies, tied to the belt at her right hip ----------------------------------------------------------------
section("Balloons")
local knotJoint = joint("BalloonSway", torso, V(1.08, -0.85, -0.3)) -- swings all three from the belt
for _, b in { { V(1.55, 4.1, 0.7), 1.15 }, { V(2.55, 3.15, 0.5), 1.25 }, { V(3.0, 1.7, 0.3), 1.05 } } do
	local c, d = b[1], b[2]
	local skin = egg(knotJoint, V(d, d * 1.2, d), c, rgb(206, 16, 36))
	skin.Reflectance = 0.06
	egg(knotJoint, V(0.15, 0.27, 0.05) * d, CF(c) * CFrame.Angles(math.rad(26), math.rad(-26), 0) * CF(0, 0, -0.515 * d) * CFrame.Angles(0, 0, 0.3), rgb(255, 170, 180))
	local knot = c - V(0, d * 0.62, 0)
	egg(knotJoint, V(0.16, 0.14, 0.16), knot, CRIMSON)
	rods(knotJoint, curve(V(1.08, -0.85, -0.3), V(1.5, 0.9, 0.9), knot, 8), 0.03, rgb(226, 70, 84), M.Fabric)
end

-- Face: one SurfaceGui per expression in `Faces`, exactly one enabled --------------------------------------------------------
group = model
local plate = part(head, V(1.24, 1.24, 0.02), SKULL - V(0, 0.1, 0.625), SKIN)
plate.Name, plate.Transparency, plate.CastShadow = "FacePlate", 1, false
local faces = Instance.new("Folder")
faces.Name = "Faces"
faces.Parent = model
local INK, THREAD = rgb(5, 0, 2), rgb(170, 8, 28)

local function box(parent, x, y, w, h, color, rot) -- pill centred on x, y; the canvas is 600 x 600
	local f = Instance.new("Frame")
	f.AnchorPoint, f.Position, f.Size = Vector2.new(0.5, 0.5), UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
	f.BackgroundColor3, f.BorderSizePixel, f.Rotation = color, 0, rot or 0
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0.5, 0)
	c.Parent = f
	f.Parent = parent
	return f
end
local function line(g, x1, y1, x2, y2, w, color)
	local dx, dy = x2 - x1, y2 - y1
	return box(g, (x1 + x2) / 2, (y1 + y2) / 2, math.sqrt(dx * dx + dy * dy) + w, w, color, math.deg(math.atan2(dy, dx)))
end
local function arc(g, x1, y1, cx, cy, x2, y2, w, color, stitch) -- quadratic curve, optionally crossed by stitches
	local n, px, py = 14, x1, y1
	for i = 1, n do
		local t = i / n
		local x = (1 - t) ^ 2 * x1 + 2 * t * (1 - t) * cx + t * t * x2
		local y = (1 - t) ^ 2 * y1 + 2 * t * (1 - t) * cy + t * t * y2
		line(g, px, py, x, y, w, color)
		if stitch and i % 2 == 0 and i < n then
			local d = Vector2.new(-(y - py), x - px).Unit * stitch
			line(g, x - d.X, y - d.Y, x + d.X, y + d.Y, w * 0.75, color)
		end
		px, py = x, y
	end
end
local function clip(g, x, y, w, h) -- window with its top left corner at x, y
	local f = Instance.new("Frame")
	f.Position, f.Size, f.BackgroundTransparency, f.ClipsDescendants = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h), 1, true
	f.Parent = g
	return f
end
-- Glowing eye with a needle for a pupil. `lid` hides that much of the top.
local function eye(g, s, lid, scale, tilt, look)
	local x, y, w, h = 300 + s * 124, 300, 142 * scale, 176 * scale
	local top = y - h / 2 + lid
	for _, grow in { 84, 54, 26 } do -- red glow on the skin around the eye
		box(g, x, y + lid / 2, w + grow, h - lid + grow, rgb(255, 20, 30)).BackgroundTransparency = 0.86
	end
	local win = clip(g, x - 100, top, 200, 220)
	local function at(dx, dy, ww, hh, color) return box(win, 100 + dx, y - top + dy, ww, hh, color) end
	at(0, 0, w, h, INK)
	local iris = at(0, 0, w - 14, h - 14, Color3.new(1, 1, 1))
	local grad = Instance.new("UIGradient")
	grad.Rotation = 90
	grad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, rgb(70, 0, 10)), ColorSequenceKeypoint.new(0.45, rgb(205, 8, 22)), ColorSequenceKeypoint.new(1, rgb(255, 58, 44)) })
	grad.Parent = iris
	for _, a in { -58, -20, 20, 58 } do -- darker facets
		at(0, 0, 7, h - 30, rgb(120, 0, 14)).Rotation = a
	end
	at(0, h * 0.3, w * 0.5, h * 0.2, rgb(255, 150, 130)).BackgroundTransparency = 0.45
	local ring = at(0, 0, w - 46, h - 46, INK)
	ring.BackgroundTransparency = 1
	local stroke = Instance.new("UIStroke")
	stroke.Color, stroke.Thickness, stroke.Transparency = rgb(255, 120, 110), 3, 0.35
	stroke.Parent = ring
	look = look or 0
	at(look, 4, 15, h - 24, INK)
	at(look, -h * 0.28, 5, 20, rgb(255, 90, 80)) -- the needle's eye
	at(w * 0.24, -h * 0.2, 26, 32, Color3.new(1, 1, 1))
	at(-w * 0.24, h * 0.24, 12, 14, rgb(255, 210, 190))
	-- lash line, flicks and brow
	local o, lean = s * w / 2, s * tilt
	arc(g, x - w / 2 - 10, top + 16 - lean, x, top - 22, x + w / 2 + 10, top + 16 + lean, 15, INK)
	for i = 0, 2 do
		line(g, x + o * (1 - i * 0.28), top + 12 + s * 0 - i * 9, x + o * (1.42 - i * 0.25), top - 10 - i * 14, 8, INK)
	end
	return x, top
end
local function brow(g, s, inner, outer) line(g, 300 + s * 70, inner, 300 + s * 185, outer, 13, INK) end
local function openMouth(g, y, w, h, threads) -- flat-topped mouth with teeth, held by stitches
	local win = clip(g, 300 - w / 2 - 10, y, w + 20, h + 10)
	local function m(dy, ww, hh, color) return box(win, w / 2 + 10, dy, ww, hh, color) end
	m(0, w, 2 * h, THREAD)
	m(0, w - 18, 2 * h - 18, rgb(40, 0, 8))
	m(h * 0.68, w * 0.42, h * 0.38, rgb(200, 60, 70))
	local inner = clip(win, 19, 0, w - 18, h * 0.34)
	box(inner, (w - 18) / 2, 0, w - 18, 2 * h - 18, rgb(225, 215, 205))
	line(g, 300 - w / 2, y, 300 + w / 2, y, 12, THREAD)
	for i = 1, threads do
		local x = 300 - w / 2 + w * i / (threads + 1)
		line(g, x, y - 16, x, y + 20, 8, THREAD)
	end
end
local function cheekStitches(g, x, y, s) -- little cross where the thread is tied off
	line(g, 300 + s * x, y - 22, 300 + s * x, y + 22, 9, THREAD)
	line(g, 300 + s * (x + 20), y - 30, 300 + s * (x + 20), y + 4, 8, THREAD)
end

-- eye = { lid, scale, tilt } or "happy" (closed and smiling); brow = { inner end, outer end }, optional; talk = { top, width, height, threads }
local function smileMouth(g)
	arc(g, 165, 428, 300, 560, 435, 428, 12, THREAD, 17)
	for _, s in { -1, 1 } do cheekStitches(g, 138, 424, s) end
end
local EXPRESSIONS = {
	smile = { eye = { 8, 1, 0 }, mouth = smileMouth, talk = { 426, 190, 64, 4 } },
	delighted = { eye = "happy", brow = { 200, 212 }, talk = { 424, 190, 50, 4 }, mouth = function(g)
		openMouth(g, 424, 230, 70, 5)
		for _, s in { -1, 1 } do cheekStitches(g, 138, 422, s) end
	end },
	cold = { eye = { 58, 1, 0 }, brow = { 262, 256 }, talk = { 462, 110, 46, 3 }, mouth = function(g)
		arc(g, 215, 478, 300, 470, 385, 478, 12, THREAD, 15)
	end },
	angry = { eye = { 42, 1, -22 }, brow = { 286, 210 }, talk = { 430, 200, 64, 5 }, mouth = function(g)
		arc(g, 195, 482, 300, 395, 405, 482, 12, THREAD, 20)
	end },
	talking = { eye = { 14, 1, 0 }, talk = { 436, 90, 46, 2 }, mouth = function(g) openMouth(g, 430, 150, 62, 3) end },
	["wide-eyed"] = { eye = { 0, 1.16, 0 }, talk = { 436, 100, 64, 2 }, mouth = function(g)
		box(g, 300, 476, 66, 78, THREAD)
		box(g, 300, 476, 46, 58, rgb(40, 0, 8))
	end },
}
local function closedEye(g, s, bend) -- bend > 0 arches up (happy), < 0 sags (blink)
	local x = 300 + s * 124
	arc(g, x - 62, 325, x, 325 - bend, x + 62, 325, 20, INK)
	for i = 0, 1 do line(g, x + s * (58 - i * 20), 322 - bend * 0.15, x + s * (90 - i * 16), 306 - bend * 0.15 - i * 12, 8, INK) end
end
local function gui(name, e, shut, mouth)
	local g = Instance.new("SurfaceGui")
	g.Name, g.Adornee, g.Face = name, plate, Enum.NormalId.Front
	g.SizingMode, g.CanvasSize = Enum.SurfaceGuiSizingMode.FixedSize, Vector2.new(600, 600)
	g.LightInfluence, g.Brightness, g.Enabled = 0, 2.4, name == "smile"
	g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	mouth(g)
	for _, s in { -1, 1 } do
		if e.eye == "happy" then closedEye(g, s, 100) elseif shut then closedEye(g, s, -50) else eye(g, s, table.unpack(e.eye)) end
		if e.brow then brow(g, s, e.brow[1], e.brow[2]) end
	end
	g.Parent = faces
end
for name, e in EXPRESSIONS do -- face.luau expects X, X_talk and X_blink
	gui(name, e, false, e.mouth)
	gui(name .. "_talk", e, false, function(g) openMouth(g, table.unpack(e.talk)) end)
	gui(name .. "_blink", e, true, e.mouth)
end

-- Merge the plain parts of each section into one solid per limb, colour and material -------------------------------------------
for _, folder in model:GetChildren() do
	if not folder:IsA("Folder") or folder == faces then continue end
	group = folder
	local sets, limbs = {}, {}
	for _, p in folder:GetChildren() do
		if p:IsA("PartOperation") or p:FindFirstChildWhichIsA("SpecialMesh") or p:FindFirstChildWhichIsA("Motor6D") then continue end
		local limb = p.Weld.Part0
		local key = limb.Name .. p.Color:ToHex() .. p.Material.Name
		sets[key], limbs[key] = sets[key] or {}, limb
		table.insert(sets[key], p)
	end
	for key, set in sets do
		if #set < 2 then continue end
		local first = set[1]
		local color, mat, shine = first.Color, first.Material, first.Reflectance
		for _, p in set do p.Weld:Destroy() end
		local u = csg("UnionAsync", first, table.move(set, 2, #set, 1, {}))
		for i = 2, #set do set[i]:Destroy() end
		u.UsePartColor, u.Color, u.Material, u.Reflectance, u.SmoothingAngle = true, color, mat, shine, 40
		attach(limbs[key], u, root.CFrame:ToObjectSpace(u.CFrame))
	end
	task.wait()
end

-- Finish ------------------------------------------------------------------------------------------------------------------------
local hum = model.Humanoid
hum.DisplayDistanceType, hum.HealthDisplayType = Enum.HumanoidDisplayDistanceType.None, Enum.HumanoidHealthDisplayType.AlwaysOff
hum.NameDisplayDistance, hum.HealthDisplayDistance = 0, 0
for _, d in model:GetDescendants() do
	if d:IsA("BasePart") then d.Anchored = d == root end
end
local parts, motors = 0, 0
for _, d in model:GetDescendants() do
	assert(not d:IsA("LuaSourceContainer"), "script left in the model")
	if d:IsA("BasePart") then parts += 1 elseif d:IsA("Motor6D") then motors += 1 end
end
assert(motors == 9 and parts <= 400, ("motors=%d parts=%d"):format(motors, parts))

local cast = game.ServerStorage:FindFirstChild("Cast") or Instance.new("Folder")
cast.Name, cast.Parent = "Cast", game.ServerStorage
local old = cast:FindFirstChild("Seamstress")
if old then old:Destroy() end
model.Parent = cast
return ("Seamstress: %d parts, %d motors, %d faces"):format(parts, motors, #faces:GetChildren())
