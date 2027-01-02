-- Builds episode 101's people in ServerStorage.Cast: anime faces and hair on blocky bodies whose elbows and knees bend.
-- Same rules as cast.luau: models pivot on HumanoidRootPart, face -Z, and face.luau switches the expressions in model.Faces.
-- Joints are Motor6Ds with R15 names (RightShoulder, RightElbow, RightKnee, Neck, Waist ...); pose them by turning C0.
local ONLY = nil -- { Nell = true } builds only those names
local Players = game:GetService("Players")
local rgb, V3, CF = Color3.fromRGB, Vector3.new, CFrame.new
local INK, WHITE = rgb(38, 24, 32), rgb(255, 255, 255)

---------------------------------------------------------------- drawing
-- Units: 800 per stud, origin at the centre of the head, y down. Everything gets the next ZIndex, so later is always on top.
local PX, PLATE = 800, 1.25
local z = 0
local function at(x, y) return UDim2.fromOffset(PLATE * PX / 2 + x, PLATE * PX / 2 + y) end
local function oval(g, x, y, w, h, color, clear, pos)
	z += 1
	local f = Instance.new("Frame")
	f.AnchorPoint, f.Position, f.Size = Vector2.new(0.5, 0.5), pos or at(x, y), UDim2.fromOffset(w, h)
	f.BackgroundColor3, f.BackgroundTransparency, f.BorderSizePixel, f.ZIndex = color, clear or 0, 0, z
	local c = Instance.new("UICorner")
	c.CornerRadius, c.Parent = UDim.new(1, 0), f
	f.Parent = g
	return f
end
-- Curve through the control point's pull, with round ends. o = clip frame's corner, when drawing inside one.
local function stroke(g, x0, y0, cx, cy, x1, y1, thick, color, o)
	z += 1
	local p, k = Instance.new("Path2D"), 2 / 3
	local function pos(x, y) return if o then UDim2.fromOffset(x - o.X, y - o.Y) else at(x, y) end
	p.Thickness, p.Color3, p.ZIndex = thick, color or INK, z
	p:SetControlPoints({
		Path2DControlPoint.new(pos(x0, y0), UDim2.new(), UDim2.fromOffset((cx - x0) * k, (cy - y0) * k)),
		Path2DControlPoint.new(pos(x1, y1), UDim2.fromOffset((cx - x1) * k, (cy - y1) * k), UDim2.new()),
	})
	p.Parent = g
	oval(g, 0, 0, thick, thick, color or INK, 0, pos(x0, y0))
	oval(g, 0, 0, thick, thick, color or INK, 0, pos(x1, y1))
end
-- A line that starts thick and ends in a point.
local function taper(g, x0, y0, cx, cy, x1, y1, thick, color)
	local function on(t) return (1 - t) ^ 2 * x0 + 2 * t * (1 - t) * cx + t * t * x1, (1 - t) ^ 2 * y0 + 2 * t * (1 - t) * cy + t * t * y1 end
	for i = 0, 6 do
		local ax, ay = on(i / 7)
		local bx, by = on((i + 1) / 7)
		stroke(g, ax, ay, (ax + bx) / 2, (ay + by) / 2, bx, by, math.max(3, thick * (1 - i / 7)), color)
	end
end
local function soft(g, x, y, w, h, color, strength) -- a blurred spot
	for i = 1, 6 do oval(g, x, y, w * (1 - i * 0.13), h * (1 - i * 0.13), color, 1 - strength / 6) end
end
local function fade(f, top, mid, bottom)
	local u = Instance.new("UIGradient")
	u.Rotation = 90
	u.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, top), ColorSequenceKeypoint.new(0.5, mid), ColorSequenceKeypoint.new(1, bottom) })
	u.Parent = f
	f.BackgroundColor3 = WHITE
end

---------------------------------------------------------------- faces
local EX, EY, EW, EH = 176, 10, 150, 180 -- eye centre, iris width and height
-- The iris, cut like a gem: dark rim, bright middle, light lines and a small pupil. Drawn inside a clip frame so a lid can cover it.
local function gem(g, o, cx, cy, k, c, dull)
	local w, h = EW * k, EH * k
	local function put(dx, dy, ww, hh, color, clear) return oval(g, 0, 0, ww, hh, color, clear, UDim2.fromOffset(cx + dx - o.X, cy + dy - o.Y)) end
	local dark, light = c:Lerp(rgb(20, 10, 24), 0.72), c:Lerp(WHITE, 0.55)
	put(0, 0, w, h, dark)
	fade(put(0, 2, w - 16, h - 16, WHITE), c:Lerp(rgb(20, 10, 24), 0.5), c, if dull then c else light)
	if dull then
		put(0, 2, w * 0.34, h * 0.36, dark)
		return
	end
	for i = 0, 11 do -- the cuts of the gem
		local a = math.rad(i * 30 + 15)
		local r0, r1 = 0.2, if i % 2 == 0 then 0.43 else 0.36
		local sx, sy = math.sin(a), math.cos(a)
		stroke(g, cx + sx * w * r0, cy + sy * h * r0, cx + sx * w * 0.3, cy + sy * h * 0.3, cx + sx * w * r1, cy + sy * h * r1, if i % 2 == 0 then 6 else 4, if sy < -0.3 then c:Lerp(dark, 0.45) else c:Lerp(WHITE, 0.75), o)
	end
	local ring = put(0, 4, w * 0.46, h * 0.46, light)
	fade(ring, c, light, c:Lerp(WHITE, 0.8))
	put(0, 2, w * 0.3, h * 0.32, dark)
	put(0, h * 0.3, w * 0.5, h * 0.2, WHITE, 0.55) -- light pooled at the bottom
	put(-w * 0.2, -h * 0.2, w * 0.27, h * 0.25, WHITE)
	put(w * 0.22, h * 0.2, w * 0.13, h * 0.12, WHITE)
end

-- kind: open, half, wide, aside, down, shut, happy
local function eye(g, s, kind, c, dull, girl)
	local x, y = s * EX, EY
	local half = EW * 0.66
	if kind == "shut" or kind == "happy" then
		local up = if kind == "happy" then -1 else 1
		local yy = y + (if up == 1 then 34 else 30)
		stroke(g, x - half, yy, x, yy + up * 74, x + half, yy, 19)
		taper(g, x + s * half, yy, x + s * (half + 18), yy - 4, x + s * (half + 36), yy - 20, 16)
		if girl then taper(g, x + s * half * 0.72, yy + up * 22, x + s * (half * 0.9), yy + up * 34, x + s * (half + 12), yy + 30, 12) end
		return
	end
	local k = if kind == "wide" then 0.86 else 1
	local top = if kind == "half" then y - EH * 0.16 elseif kind == "wide" then y - EH * 0.62 else y - EH * 0.45
	local bottom = y + EH * 0.52
	local o = Vector2.new(x - half, top)
	-- white of the eye and the iris, cut off flat by the lid
	z += 1
	local clip = Instance.new("Frame")
	clip.BackgroundTransparency, clip.ClipsDescendants, clip.Position, clip.Size = 1, true, at(o.X, o.Y), UDim2.fromOffset(half * 2, bottom - top + 8)
	clip.Parent = g
	oval(clip, 0, 0, half * 1.94, EH * (if kind == "wide" then 1.24 else 1.1), rgb(250, 246, 250), 0, UDim2.fromOffset(half, y - o.Y))
	gem(clip, o, x + (if kind == "aside" then 30 else 0), y + (if kind == "down" then 20 else 0), k, c, dull)
	oval(clip, 0, 0, half * 1.5, 60, rgb(70, 50, 80), 0.62, UDim2.fromOffset(half, if kind == "half" then 4 else 20)) -- the lid's shadow
	-- upper lash: a thick arch, a wing at the outer corner and a few points
	local arch = if kind == "half" then 12 else 40
	local low = top + (if kind == "half" then 10 else 34)
	for i = 0, 2 do stroke(g, x - s * half, low + 6 - i * 3, x, low - arch - 10 - i * 7, x + s * half, low - i * 4, 17) end
	taper(g, x + s * (half - 8), low - 2, x + s * (half + 22), low + 2, x + s * (half + 44), low - 26, 24)
	taper(g, x + s * (half - 2), low + 4, x + s * (half + 12), low + 22, x + s * (half + 32), low + 20, 17)
	if girl then
		taper(g, x + s * half * 0.66, low - arch * 0.5 - 12, x + s * half * 0.86, low - arch - 12, x + s * (half + 10), low - arch - 26, 15)
		taper(g, x - s * half * 0.9, low, x - s * (half + 2), low + 8, x - s * (half + 14), low + 4, 11)
	end
	stroke(g, x - s * half * 0.6, low - arch - 26, x, low - arch - 42, x + s * half * 0.7, low - arch - 26, 5, rgb(150, 92, 92)) -- fold of the lid
	-- lower lash: one thin line and two flicks
	stroke(g, x - s * half * 0.3, bottom - 2, x + s * half * 0.3, bottom + 10, x + s * half * 0.84, bottom - 26, 7, rgb(92, 52, 60))
	if girl then for i = 0, 1 do taper(g, x + s * half * (0.5 + i * 0.26), bottom - 4 - i * 14, x + s * half * (0.56 + i * 0.28), bottom + 6 - i * 12, x + s * half * (0.64 + i * 0.3), bottom + 12 - i * 14, 8, rgb(92, 52, 60)) end end
end

-- {innerY, outerY, arch}; lower number = higher
local function brows(g, b, color)
	for _, s in { -1, 1 } do
		local y = EY - 176
		taper(g, s * (EX - 74), y + b[1], s * EX, y + (b[1] + b[2]) / 2 - b[3] * 2, s * (EX + 84), y + b[2], 13, color)
	end
end

local MY, LIP = 196, rgb(96, 44, 52)
local function mouth(g, m)
	local kind, a, b = m[1], m[2], m[3]
	if kind == "line" then -- a = half width, b = sag (positive smiles)
		stroke(g, -a, MY - b / 2, 0, MY + b * 1.4, a, MY - b / 2, 11, LIP)
	elseif kind == "wave" then -- pressed together, not sure what to say
		stroke(g, -a, MY + 6, -a * 0.5, MY - b, 0, MY, 11, LIP)
		stroke(g, 0, MY, a * 0.5, MY + b, a, MY - 6, 11, LIP)
	elseif kind == "open" then -- a = half width, b = height
		oval(g, 0, MY + b * 0.2, a * 2 + 16, b + 16, LIP)
		oval(g, 0, MY + b * 0.2, a * 2, b, rgb(150, 44, 58))
		oval(g, 0, MY + b * 0.42, a * 1.2, b * 0.46, rgb(240, 128, 130))
	elseif kind == "laugh" then -- the lower half of an oval, flat on top
		z += 1
		local clip = Instance.new("Frame")
		clip.BackgroundTransparency, clip.ClipsDescendants, clip.Position, clip.Size = 1, true, at(-a - 12, MY - 24), UDim2.fromOffset(a * 2 + 24, b + 12)
		clip.Parent = g
		local mid = function(y) return UDim2.fromOffset(a + 12, y) end
		oval(clip, 0, 0, a * 2 + 16, b * 2 + 16, LIP, 0, mid(0))
		oval(clip, 0, 0, a * 2, b * 2, rgb(150, 44, 58), 0, mid(0))
		oval(clip, 0, 0, a * 1.5, b * 0.34, WHITE, 0, mid(4))
		oval(clip, 0, 0, a * 1.3, b * 0.9, rgb(240, 128, 130), 0, mid(b * 0.98))
		stroke(g, -a - 4, MY - 22, 0, MY - 18, a + 4, MY - 22, 11, LIP)
	end
end

-- expression = { eyes, brows, mouth, talking mouth, blush 0-1, tears }
local TALK = { "open", 34, 50 }
local FACES = {
	neutral = { "open", { 4, 6, 10 }, { "line", 44, 8 }, TALK, 0.35 },
	smile = { "open", { -4, 4, 16 }, { "line", 62, 34 }, { "laugh", 52, 56 }, 0.6 },
	happy = { "happy", { -16, -2, 20 }, { "laugh", 78, 84 }, { "laugh", 84, 100 }, 0.85 },
	shy = { "aside", { -20, 14, 6 }, { "wave", 46, 16 }, { "open", 24, 30 }, 1 },
	shocked = { "wide", { -42, -30, 20 }, { "open", 26, 44 }, { "open", 38, 74 }, 0.3 },
	sad = { "half", { -28, 26, 2 }, { "line", 46, -28 }, { "open", 30, 38 }, 0.3 },
	worried = { "open", { -32, 20, 0 }, { "wave", 44, -14 }, { "open", 30, 42 }, 0.3 },
	tear = { "half", { -32, 24, 2 }, { "line", 50, 26 }, { "open", 34, 44 }, 0.8, true },
	bored = { "half", { 14, 12, 2 }, { "line", 40, -4 }, { "open", 24, 26 }, 0 },
	sleepy = { "shut", { 2, 12, 8 }, { "open", 15, 16 }, { "open", 24, 26 }, 0.5 },
	proud = { "shut", { -18, -2, 18 }, { "line", 66, 40 }, { "laugh", 52, 56 }, 0.6 },
}

local function addPlate(head, name, depth)
	local p = Instance.new("Part")
	p.Name, p.Size, p.Transparency = name, V3(PLATE, PLATE, 0.02), 1
	p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Massless = false, false, false, false, true
	p.CFrame = head.CFrame * CF(0, 0, -depth)
	local w = Instance.new("Weld")
	w.Part0, w.Part1, w.C0, w.Parent = head, p, CF(0, 0, -depth), p
	p.Parent = head.Parent
	return p
end

local function drawFaces(m, o)
	for _, d in m.Head:GetChildren() do if d:IsA("Decal") or d:IsA("FaceControls") or d:IsA("SurfaceAppearance") then d:Destroy() end end
	m.Head.TextureID = "" -- the plain head has a mouth printed on it
	local plate = addPlate(m.Head, "FacePlate", o.faceDepth or 0.6)
	local folder = Instance.new("Folder")
	folder.Name, folder.Parent = "Faces", m
	local function draw(name, f, kind, mth, iris, dull)
		z = 0
		local g = Instance.new("SurfaceGui")
		g.Name, g.Face, g.Adornee, g.Enabled = name, Enum.NormalId.Front, plate, name == o.faces[1]
		g.SizingMode, g.CanvasSize, g.LightInfluence, g.ZIndexBehavior = Enum.SurfaceGuiSizingMode.FixedSize, Vector2.new(PLATE * PX, PLATE * PX), 1, Enum.ZIndexBehavior.Global
		for _, s in { -1, 1 } do
			if f[5] > 0 then soft(g, s * 268, 120, 190, 104, rgb(255, 104, 112), f[5] * 0.8) end
			if not dull then soft(g, s * 282, 96, 74, 34, WHITE, 0.55) end -- shine on the cheek
			if f[5] >= 0.85 then for i = -1, 1 do stroke(g, s * 268 + i * 26 - 7, 134, s * 268 + i * 26, 124, s * 268 + i * 26 + 7, 112, 5, rgb(232, 92, 104)) end end
			eye(g, s, kind, iris, dull, o.girl)
			if f[6] then -- a tear on the lower lid
				oval(g, s * (EX + 30), EY + 104, 42, 54, rgb(96, 168, 226))
				oval(g, s * (EX + 30), EY + 103, 32, 44, rgb(190, 230, 255))
				oval(g, s * (EX + 30) - 6, EY + 94, 11, 16, WHITE)
			end
		end
		brows(g, f[2], o.browColor)
		mouth(g, mth)
		g.Parent = folder
	end
	for _, name in o.faces do
		local base = name:gsub("_grey", "")
		local f, dull = assert(FACES[base], base), base ~= name
		local iris = if dull then rgb(122, 124, 134) else o.iris
		draw(name, f, f[1], f[3], iris, dull)
		draw(name .. "_talk", f, f[1], f[4], iris, dull)
		draw(name .. "_blink", f, "shut", f[3], iris, dull)
	end
end

---------------------------------------------------------------- bodies
-- The loaded body comes with physics joints; swap them for Motor6Ds, which a script can pose frame by frame.
local function motors(m)
	for _, c in m:GetDescendants() do
		if c:IsA("AnimationConstraint") and c.Attachment0 and c.Attachment1 then
			local j = Instance.new("Motor6D")
			j.Name, j.Part0, j.Part1, j.C0, j.C1 = c.Name, c.Attachment0.Parent, c.Attachment1.Parent, c.Attachment0.CFrame, c.Attachment1.CFrame
			j.Parent = j.Part1
		end
	end
	for _, c in m:GetDescendants() do if c:IsA("Constraint") then c:Destroy() end end
end

local function add(limb, size, cf, color, name)
	local p = Instance.new("Part")
	p.Name, p.Size, p.Color, p.Material = name, size, color, Enum.Material.SmoothPlastic
	p.CanCollide, p.CanQuery, p.CanTouch, p.Massless, p.CFrame = false, false, false, true, limb.CFrame * cf
	local w = Instance.new("Weld")
	w.Part0, w.Part1, w.C0, w.Parent = limb, p, cf, p
	p.Parent = limb.Parent
	return p
end

local function worn(m, name) -- an accessory by the start of its shop name
	for _, a in m:GetChildren() do if a:IsA("Accessory") and a.Name:sub(1, #name) == name then return a.Handle end end
	error(m.Name .. " has no " .. name)
end
-- Moves and resizes something worn on the head: through its attachment, as the Humanoid rebuilds the weld from it when the model is cloned.
local function fit(m, name, move, scale)
	local h = worn(m, name)
	local att, w = h:FindFirstChildWhichIsA("Attachment"), h:FindFirstChild("AccessoryWeld")
	local k = scale or V3(1, 1, 1)
	h.Size *= k
	att.CFrame = CF(att.Position * k - move) * att.CFrame.Rotation
	w.C0 = att.CFrame
	h.CFrame = m.Head.CFrame * w.C1 * att.CFrame:Inverse()
end

---------------------------------------------------------------- people
local A = Enum.AccessoryType -- the shop files all this hair under Face, and asking for it as Hair loads nothing
local CAST = {
	Nell = {
		skin = rgb(250, 212, 190), torso = rgb(246, 240, 236), arms = rgb(250, 212, 190), legs = rgb(66, 72, 104),
		wear = { { 14328514042, A.Face }, { 16725683374, A.Face }, { 17181169052, A.Face } }, -- a messy wolf cut: long neck, short shaggy top, fringe
		layers = { { 9513953041, A.Sweater }, { 72785022159294, A.Pants } },
		girl = true, iris = rgb(46, 186, 158), browColor = rgb(92, 58, 46),
		faces = { "neutral", "smile", "happy", "shy", "shocked", "sad", "worried", "tear", "sleepy" },
		extra = function(m)
			m.LowerTorso.Color = rgb(66, 72, 104)
			fit(m, "16", V3(0, 0, 0), V3(1.03, 1.02, 1))
			fit(m, "Accessory (a)", V3(0.2, 0.12, 0), V3(1.06, 1.06, 1.12)) -- this mesh is turned a quarter: X is front to back, Z is side to side
			fit(m, "Accessory (bg)", V3(0, 0.07, -0.02), V3(1.04, 1, 1.04))
		end,
	},
	Tavi = {
		skin = rgb(236, 190, 150), torso = rgb(250, 250, 250), arms = rgb(236, 190, 150), legs = rgb(236, 190, 150),
		wear = { { 15597960489, A.Face }, { 13521825246, A.Face } },
		layers = { { 85063193912913, A.Shirt }, { 12633248161, A.Shorts } },
		iris = rgb(206, 128, 44), browColor = rgb(34, 28, 32),
		faces = { "bored_grey", "neutral_grey", "sad_grey", "shocked_grey", "neutral", "smile", "happy", "shy", "shocked", "sad", "worried", "tear", "sleepy", "proud" },
		extra = function(m) 
			worn(m, "Accessory (1)"):FindFirstChildWhichIsA("SurfaceAppearance").Color = rgb(255, 128, 104) -- the shirt is white
			fit(m, "Accessory (Meshes/Messy Hair", V3(0, 0.33, 0.03), V3(0.95, 0.95, 0.95))
			fit(m, "MeshPartAccessory", V3(0, 0.12, -0.02), V3(1.12, 1.08, 1))
		 end,
	},
}

local function build(name, o)
	local d = Instance.new("HumanoidDescription")
	for _, k in { "HeadColor", "LeftArmColor", "RightArmColor", "LeftLegColor", "RightLegColor" } do
		d[k] = (k:find("Arm") and o.arms) or (k:find("Leg") and o.legs) or o.skin
	end
	d.TorsoColor = o.torso
	local list = {}
	for _, w in o.wear do table.insert(list, { AssetId = w[1], AccessoryType = w[2], IsLayered = false }) end
	for i, w in o.layers do table.insert(list, { AssetId = w[1], AccessoryType = w[2], IsLayered = true, Order = i }) end
	d:SetAccessories(list, true)
	local m = Players:CreateHumanoidModelFromDescriptionAsync(d, Enum.HumanoidRigType.R15)
	local got = {}
	for _, a in m:GetChildren() do if a:IsA("Accessory") then table.insert(got, a) end end
	assert(#got == #list, `{#got} of {#list} accessories loaded, run again`)
	for _, x in m:GetDescendants() do if x:IsA("LuaSourceContainer") then x:Destroy() end end
	m.Name, m.PrimaryPart = name, m.HumanoidRootPart
	m.HumanoidRootPart.Anchored = true
	m.Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	m.Humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	m.Humanoid.EvaluateStateMachine = false
	motors(m)
	drawFaces(m, o)
	if o.extra then o.extra(m) end
	return m
end

local folder = game.ServerStorage:FindFirstChild("Cast") or Instance.new("Folder")
folder.Name, folder.Parent = "Cast", game.ServerStorage
local log, left = {}, 0
for name, o in CAST do
	if ONLY and not ONLY[name] then continue end
	left += 1
	task.spawn(function()
		local ok, m = pcall(build, name, o)
		if ok then
			while folder:FindFirstChild(name) do folder[name]:Destroy() end
			m.Parent = folder
		end
		local ids = {}
		if ok then for _, a in m:GetChildren() do if a:IsA("Accessory") then table.insert(ids, `{a.Name} {a.Handle.ClassName}{if a.Handle:FindFirstChildWhichIsA("SurfaceAppearance") then "+SA" else ""}`) end end end
		table.insert(log, name .. ": " .. (if ok then "ok " .. table.concat(ids, ", ") else "FAILED " .. tostring(m)))
		left -= 1
	end)
end
local t = os.clock()
while left > 0 and os.clock() - t < 60 do task.wait(0.2) end
return table.concat(log, "\n") .. (if left > 0 then `\nSTILL RUNNING: {left}` else "")
