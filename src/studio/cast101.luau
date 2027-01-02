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
-- place() moves and scales whatever is drawn next around the point cx, cy (smaller eyes, a lower mouth); place() without numbers ends it.
local K, MX, MY0 = 1, 0, 0
local function place(cx, cy, dx, dy, k)
	K = k or 1
	MX, MY0 = (cx or 0) * (1 - K) + (dx or 0), (cy or 0) * (1 - K) + (dy or 0)
end
local function at(x, y) return UDim2.fromOffset(PLATE * PX / 2 + x * K + MX, PLATE * PX / 2 + y * K + MY0) end
local function oval(g, x, y, w, h, color, clear, pos) -- pos = place inside a clip frame
	z += 1
	local f = Instance.new("Frame")
	f.AnchorPoint, f.Position, f.Size = Vector2.new(0.5, 0.5), if pos then UDim2.fromOffset(pos.X.Offset * K, pos.Y.Offset * K) else at(x, y), UDim2.fromOffset(w * K, h * K)
	f.BackgroundColor3, f.BackgroundTransparency, f.BorderSizePixel, f.ZIndex = color, clear or 0, 0, z
	local c = Instance.new("UICorner")
	c.CornerRadius, c.Parent = UDim.new(1, 0), f
	f.Parent = g
	return f
end
-- Curve through the control point's pull, with round ends. o = clip frame's corner, when drawing inside one.
local function stroke(g, x0, y0, cx, cy, x1, y1, thick, color, o)
	z += 1
	local p, k = Instance.new("Path2D"), 2 / 3 * K
	local function inside(x, y) return if o then UDim2.fromOffset(x - o.X, y - o.Y) else nil end
	local function pos(x, y) return if o then UDim2.fromOffset((x - o.X) * K, (y - o.Y) * K) else at(x, y) end
	p.Thickness, p.Color3, p.ZIndex = thick * K, color or INK, z
	p:SetControlPoints({
		Path2DControlPoint.new(pos(x0, y0), UDim2.new(), UDim2.fromOffset((cx - x0) * k, (cy - y0) * k)),
		Path2DControlPoint.new(pos(x1, y1), UDim2.fromOffset((cx - x1) * k, (cy - y1) * k), UDim2.new()),
	})
	p.Parent = g
	oval(g, x0, y0, thick, thick, color or INK, 0, inside(x0, y0))
	oval(g, x1, y1, thick, thick, color or INK, 0, inside(x1, y1))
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

-- kind: open, half, wide, aside, down, shut, happy; plain = no wing of lashes
local function eye(g, s, kind, c, dull, girl, plain)
	local x, y = s * EX, EY
	local half = EW * 0.66
	if kind == "shut" or kind == "happy" then
		local up = if kind == "happy" then -1 else 1
		local yy = y + (if up == 1 then 34 else 30)
		stroke(g, x - half, yy, x, yy + up * 74, x + half, yy, 19)
		if not plain then taper(g, x + s * half, yy, x + s * (half + 18), yy - 4, x + s * (half + 36), yy - 20, 16) end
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
	clip.BackgroundTransparency, clip.ClipsDescendants, clip.Position, clip.Size = 1, true, at(o.X, o.Y), UDim2.fromOffset(half * 2 * K, (bottom - top + 8) * K)
	clip.Parent = g
	oval(clip, 0, 0, half * 1.94, EH * (if kind == "wide" then 1.24 else 1.1), rgb(250, 246, 250), 0, UDim2.fromOffset(half, y - o.Y))
	gem(clip, o, x + (if kind == "aside" then 30 else 0), y + (if kind == "down" then 20 else 0), k, c, dull)
	oval(clip, 0, 0, half * 1.5, 60, rgb(70, 50, 80), 0.62, UDim2.fromOffset(half, if kind == "half" then 4 else 20)) -- the lid's shadow
	-- upper lash: a thick arch, a wing at the outer corner and a few points
	local arch = if kind == "half" then 12 else 40
	local low = top + (if kind == "half" then 10 else 34)
	for i = 0, 2 do stroke(g, x - s * half, low + 6 - i * 3, x, low - arch - 10 - i * 7, x + s * half, low - i * 4, 17) end
	if not plain then
		taper(g, x + s * (half - 8), low - 2, x + s * (half + 22), low + 2, x + s * (half + 44), low - 26, 24)
		taper(g, x + s * (half - 2), low + 4, x + s * (half + 12), low + 22, x + s * (half + 32), low + 20, 17)
	end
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
local function brows(g, b, color, thick)
	for _, s in { -1, 1 } do
		local y = EY - 176
		taper(g, s * (EX - 74), y + b[1], s * EX, y + (b[1] + b[2]) / 2 - b[3] * 2, s * (EX + 84), y + b[2], thick or 13, color)
	end
end

-- The lines of age: 1 = under and beside the eyes, 2 = also on the forehead, 3 = also beside the mouth. k = size of the eyes.
local function wrinkles(g, age, k, eyeY, browY, mouthY, color)
	for _, s in { -1, 1 } do
		local x, y = s * EX, EY + eyeY
		stroke(g, x - s * 58 * k, y + 116 * k + 10, x + s * 6, y + 146 * k + 14, x + s * 66 * k, y + 104 * k + 10, 6, color)
		for i = -1, 1 do taper(g, x + s * (150 * k + 14), y + 14 + i * 20, x + s * (150 * k + 34), y + 16 + i * 30, x + s * (150 * k + 60), y + 12 + i * 44, 8, color) end
		if age > 2 then taper(g, s * 92, 104 + mouthY * 0.5, s * 142, 130 + mouthY * 0.6, s * 150, 218 + mouthY, 9, color) end
	end
	if age > 1 then for i = 0, 1 do stroke(g, -130 + i * 26, -242 + browY - i * 32, 0, -256 + browY - i * 32, 130 - i * 26, -242 + browY - i * 32, 6, color) end end
end

local function drop(g, x, y, k) -- sweat
	taper(g, x, y, x, y - 24 * k, x + 4 * k, y - 52 * k, 30 * k, rgb(96, 168, 226))
	oval(g, x, y, 42 * k, 50 * k, rgb(96, 168, 226))
	oval(g, x, y, 31 * k, 39 * k, rgb(190, 230, 255))
	oval(g, x - 6 * k, y - 8 * k, 10 * k, 14 * k, WHITE)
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

-- expression = { eyes, brows, mouth, talking mouth, blush 0-1, tears, sweat }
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
	stern = { "half", { 34, -16, 4 }, { "line", 50, -20 }, { "open", 34, 40 }, 0 },
	soft = { "half", { -16, 12, 14 }, { "line", 54, 26 }, { "open", 30, 34 }, 0.6 },
	sweating = { "wide", { -30, 14, 2 }, { "wave", 52, -16 }, { "open", 32, 40 }, 0.3, false, true },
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

-- Of o, only these change the drawing, and Nell and Tavi have none of them: eyeSize, eyeX, eyeY, plain, tired (half shut when others are open),
-- browThick, browY, mouthY, age (see wrinkles), blush (how much of it).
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
		local k, eyeY, browY, mouthY = o.eyeSize or 1, o.eyeY or 0, o.browY or 0, o.mouthY or 0
		if o.age then wrinkles(g, o.age, k, eyeY, browY, mouthY, o.skin:Lerp(rgb(112, 52, 44), 0.42)) end
		for _, s in { -1, 1 } do
			if f[5] > 0 then soft(g, s * 268, 120, 190, 104, rgb(255, 104, 112), f[5] * 0.8 * (o.blush or 1)) end
			if not dull then soft(g, s * 282, 96, 74, 34, WHITE, 0.55) end -- shine on the cheek
			if f[5] >= 0.85 and not o.age then for i = -1, 1 do stroke(g, s * 268 + i * 26 - 7, 134, s * 268 + i * 26, 124, s * 268 + i * 26 + 7, 112, 5, rgb(232, 92, 104)) end end
			place(s * EX, EY, s * (o.eyeX or 0), eyeY, k)
			eye(g, s, if o.tired and kind == "open" then "half" else kind, iris, dull, o.girl, o.plain)
			if f[6] then -- a tear on the lower lid
				oval(g, s * (EX + 30), EY + 104, 42, 54, rgb(96, 168, 226))
				oval(g, s * (EX + 30), EY + 103, 32, 44, rgb(190, 230, 255))
				oval(g, s * (EX + 30) - 6, EY + 94, 11, 16, WHITE)
			end
			place()
		end
		place(0, 0, 0, browY)
		brows(g, f[2], o.browColor, o.browThick)
		place(0, 0, 0, mouthY)
		mouth(g, mth)
		place()
		if f[7] then drop(g, -322, 168, 1) drop(g, 338, 40, 0.8) drop(g, 300, 214, 0.7) end
		g.Parent = folder
	end
	for _, name in o.faces do
		local base = name:gsub("_grey", "")
		local f, dull = assert(FACES[base], base), base ~= name
		local iris = if dull then rgb(122, 124, 134) else o.iris
		draw(name, f, f[1], f[3], iris, dull)
		draw(name .. "_talk", f, f[1], f[4], iris, dull)
		draw(name .. "_blink", f, "shut", f[3], iris, dull)
		task.wait() -- thousands of pieces each; let Studio breathe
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

-- Studio paints each limb, and the whole torso, in one colour, so trousers reach the jumper with a part round the hips.
local function waistband(m, color)
	local s = m.LowerTorso.Size
	add(m.LowerTorso, V3(s.X + 0.02, s.Y + 0.12, s.Z + 0.02), CF(0, 0.05, 0), color, "Waistband")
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
local function tint(m, name, color) worn(m, name):FindFirstChildWhichIsA("SurfaceAppearance").Color = color end -- works on white things
local function plain(m, name, color) -- one colour instead of its picture
	local h = worn(m, name)
	local look = h:FindFirstChildWhichIsA("SurfaceAppearance")
	if look then look:Destroy() end
	h.TextureID, h.Color, h.Material = "", color, Enum.Material.SmoothPlastic
end
-- Turns something worn on the head into a plain piece of another limb, such as a hat that hangs on the back.
local function hang(m, name, limb, cf, scale)
	local h, a = worn(m, name), worn(m, name).Parent
	h.AccessoryWeld:Destroy()
	h.OriginalSize:Destroy() -- with it, the Humanoid undoes a new size in the world (so scale in fit() only shifts things a little)
	h.Name, h.Size, h.CFrame = name, h.Size * (scale or 1), limb.CFrame * cf
	local w = Instance.new("Weld")
	w.Part0, w.Part1, w.C0, w.Parent = limb, h, cf, h
	h.Parent = m
	a:Destroy()
	return h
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
			waistband(m, rgb(66, 72, 104))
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

local ELDER = { "neutral", "smile", "happy", "shocked", "worried", "stern", "proud", "soft" }
local EXTRA = { "neutral", "smile", "happy", "shocked", "sweating" }
local WHITEISH = rgb(246, 240, 232)
CAST.Father101 = {
	build = { 0.93, 1.22, 1.2 }, -- height, width, depth
	skin = rgb(226, 172, 132), torso = rgb(36, 52, 110), arms = rgb(226, 172, 132), legs = rgb(122, 104, 82), shoes = rgb(74, 56, 48),
	wear = { { 75585791051000, A.Hair }, { 131393381149939, A.Face } },
	layers = { { 17306373809, A.TShirt }, { 119211450077021, A.Jacket } },
	iris = rgb(150, 98, 52), browColor = rgb(112, 108, 112), browThick = 44, browY = 34,
	eyeSize = 0.68, eyeX = -8, tired = true, plain = true, mouthY = 82, age = 2, blush = 0.5, bare = true,
	faces = ELDER,
	extra = function(m) fit(m, "Accessory (Father Jean", V3(0, -0.2, 0.05), V3(1.2, 1.25, 1.2)) end, -- this mesh looks the other way
}
CAST.Mother101 = {
	build = { 1.1, 0.86, 0.9 },
	skin = rgb(238, 190, 154), torso = WHITEISH, arms = rgb(238, 190, 154), legs = rgb(104, 158, 196), shoes = rgb(150, 104, 72),
	wear = { { 103925609081132, A.Hair }, { 93134151271890, A.Hat } },
	layers = { { 9511964807, A.DressSkirt }, { 9097194640, A.Jacket } },
	girl = true, iris = rgb(112, 132, 76), browColor = rgb(122, 112, 112), browThick = 15, browY = 22,
	eyeSize = 0.8, eyeX = -4, mouthY = 24, age = 1, blush = 0.7, bare = true,
	faces = ELDER,
	extra = function(m)
		tint(m, "Flower Cardigan", rgb(214, 232, 206))
		plain(m, "FBXImport", rgb(104, 158, 196))
		hang(m, "Accessory (ChapeuPalha", m.UpperTorso, CF(0, 0.1, 0.66) * CFrame.Angles(math.rad(98), 0, 0), 1)
	end,
}
CAST.Teacher101 = {
	skin = rgb(246, 206, 178), torso = WHITEISH, arms = rgb(246, 206, 178), legs = rgb(112, 76, 58), shoes = rgb(60, 44, 44),
	wear = { { 5680319449, A.Hair }, { 16811597073, A.Face } },
	layers = { { 9511964807, A.DressSkirt }, { 9130866293, A.Jacket } },
	girl = true, iris = rgb(98, 82, 132), browColor = rgb(104, 72, 50), browThick = 15, browY = 16, eyeSize = 0.84, mouthY = 14, age = 1, blush = 0.7, bare = true,
	faces = { "neutral", "smile", "happy", "shocked", "sweating", "stern", "proud" },
	extra = function(m)
		fit(m, "Accessory (Meshes/glasses", V3(-0.1, 0.05, 0), V3(0.9, 0.9, 0.9)) -- turned a quarter
		plain(m, "FBXImport", rgb(112, 76, 58))
	end,
}
-- Students, people at the bus stop, people who clap.
local function extra(n, o)
	o.arms, o.torso, o.faces = o.skin, o.torso or WHITEISH, EXTRA
	o.eyeSize, o.browY, o.mouthY, o.blush, o.bare = o.eyeSize or 0.86, o.browY or 20, o.mouthY or 14, o.blush or 0.6, true
	CAST["Extra" .. n] = o
end
extra(1, { -- young man, big curls, yellow hoodie
	skin = rgb(122, 78, 54), legs = rgb(58, 70, 104), shoes = WHITEISH, iris = rgb(140, 86, 44), browColor = rgb(30, 24, 26), browThick = 20, plain = true,
	wear = { { 15740881438, A.Hair } }, layers = { { 13000314377, A.Sweater } },
})
extra(2, { -- woman, 30s, blonde bob, red turtleneck
	skin = rgb(250, 216, 194), legs = rgb(214, 200, 176), shoes = rgb(96, 58, 48), iris = rgb(72, 128, 196), browColor = rgb(176, 136, 88), girl = true,
	wear = { { 16825388278, A.Hair } }, layers = { { 16202701868, A.Sweater } },
})
extra(3, { -- old man, white ring of hair, brown cardigan
	skin = rgb(238, 196, 166), legs = rgb(96, 92, 100), shoes = rgb(70, 52, 46), iris = rgb(98, 124, 150), browColor = rgb(164, 158, 160), browThick = 36, browY = 34,
	eyeSize = 0.66, eyeX = -8, mouthY = 40, plain = true, tired = true, age = 3, build = { 0.95, 1, 1 },
	wear = { { 7611004838, A.Hair } }, layers = { { 9047336073, A.Jacket } },
	extra = function(m) tint(m, "CreamC", rgb(206, 160, 116)) end,
})
extra(4, { -- young woman, long black braids, denim jacket
	skin = rgb(166, 112, 78), legs = rgb(222, 166, 62), shoes = rgb(70, 48, 44), iris = rgb(120, 74, 44), browColor = rgb(30, 24, 26), girl = true,
	wear = { { 109032379729912, A.Hair } }, layers = { { 8516609675, A.Jacket } },
})
extra(5, { -- man, 30s, short brown waves, green jumper
	skin = rgb(244, 204, 172), legs = rgb(112, 92, 76), shoes = rgb(62, 50, 48), iris = rgb(84, 140, 104), browColor = rgb(78, 48, 36), browThick = 22, plain = true,
	build = { 1.05, 1, 1 },
	wear = { { 116251891347481, A.Hair } }, layers = { { 139777699969341, A.Sweater } },
	extra = function(m) -- made for a smaller head: the back of this one came through it
		local hair = "Accessory (normalregency"
		local w = worn(m, hair).AccessoryWeld
		hang(m, hair, m.Head, CF(0, 0.03, 0.07) * w.C1 * w.C0:Inverse(), V3(1.1, 1.04, 1.22))
	end,
})
extra(6, { -- woman, 60s, ash grey bob, blue cardigan, long denim skirt with boots
	skin = rgb(240, 200, 176), legs = rgb(240, 200, 176), iris = rgb(110, 96, 150), browColor = rgb(132, 116, 112), girl = true,
	eyeSize = 0.76, mouthY = 24, age = 1, build = { 0.94, 1.05, 1.05 },
	wear = { { 83844137395450, A.Hair } }, layers = { { 80240602853400, A.DressSkirt }, { 9097228887, A.Jacket } },
	extra = function(m) fit(m, "Accessory (railinq", V3(0, 0.02, -0.03), V3(1.03, 1.02, 1.06)) end,
})
extra(7, { -- man, 40s, very short hair, glasses, argyle vest
	skin = rgb(202, 148, 108), legs = rgb(72, 70, 84), shoes = rgb(48, 40, 44), iris = rgb(96, 70, 56), browColor = rgb(44, 32, 32), browThick = 26, plain = true, age = 1,
	eyeSize = 0.76, browY = 28,
	wear = { { 4472153409, A.Hair } }, layers = { { 16202732049, A.Sweater }, { 9512168823, A.Sweater } },
})
extra(8, { -- young woman, ginger, pink argyle vest
	skin = rgb(252, 220, 200), legs = rgb(84, 96, 138), shoes = rgb(232, 224, 216), iris = rgb(84, 160, 110), browColor = rgb(170, 88, 52), girl = true,
	wear = { { 140287728323279, A.Hair } }, layers = { { 16214794124, A.Shirt }, { 9342628435, A.Sweater } },
	extra = function(m) fit(m, "Accessory (Swirly", V3(0, 0.02, -0.05), V3(1.05, 1.02, 1.08)) end,
})

-- Nell again with one thing changed.
local function nell(name, wear, extraFn, faces)
	local o = table.clone(CAST.Nell)
	o.wear, o.extra, o.bare = wear, extraFn, name ~= "NellWinter"
	o.faces = faces or o.faces
	CAST[name] = o
end
local NECK, TOP, FRINGE = CAST.Nell.wear[1], CAST.Nell.wear[2], CAST.Nell.wear[3]
nell("NellTowel", { { 113601411226442, A.Hat } }, function(m)
	waistband(m, CAST.Nell.legs)
	fit(m, "Accessory (towel", V3(0, 0.05, 0), V3(1.02, 1.05, 1.02))
end, { "neutral", "smile", "happy", "shy", "shocked" })
nell("NellFringe", { NECK, TOP, { 81663202728233, A.Hat } }, function(m)
	waistband(m, CAST.Nell.legs)
	fit(m, "16", V3(0, 0, -0.1), V3(1.05, 1.02, 0.96)) -- both moved back until their own fringe is inside the head
	fit(m, "Accessory (a)", V3(0.26, 0.24, 0), V3(1, 1.06, 1.12))
	local turn = m.Head.CFrame:ToObjectSpace(worn(m, "Accessory (Short Chop").CFrame).Rotation
	hang(m, "Accessory (Short Chop", m.Head, CF(0, 0.43, -0.59) * CFrame.Angles(0, 0, math.rad(13)) * turn, V3(1.5, 1.15, 1.5))
end, { "neutral", "smile", "happy", "shy", "shocked", "sad", "worried" })
nell("NellWinter", { NECK, TOP, FRINGE, { 8091936595, A.Neck }, { 98989254340993, A.Hat } }, function(m)
	CAST.Nell.extra(m)
end)

local function build(name, o)
	local d = Instance.new("HumanoidDescription")
	for _, k in { "HeadColor", "LeftArmColor", "RightArmColor", "LeftLegColor", "RightLegColor" } do
		d[k] = (k:find("Arm") and o.arms) or (k:find("Leg") and o.legs) or o.skin
	end
	d.TorsoColor = o.torso
	if o.build then d.HeightScale, d.WidthScale, d.DepthScale = table.unpack(o.build) end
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
	if o.bare then -- the usual head has two eyes pressed into its forehead, which only a fringe hides; the classic one has the same shape and is smooth
		local size = m.Head.Size
		m.Head:ApplyMesh(game:GetService("AssetService"):CreateMeshPartAsync(Content.fromUri("rbxasset://avatar/heads/head.mesh")))
		m.Head.Size = size
	end
	if o.shoes then
		waistband(m, o.legs)
		for _, f in { m.LeftFoot, m.RightFoot } do add(f, f.Size + V3(0.05, 0.1, 0.16), CF(0, 0.05, -0.055), o.shoes, "Shoe") end
	end
	drawFaces(m, o)
	if o.extra then o.extra(m) end
	if o.build then -- in the world the Humanoid stretches every added part once more, the face too
		for _, p in m:GetChildren() do
			if p:IsA("BasePart") and not p:FindFirstChild("OriginalSize") then p.Size /= V3(o.build[2], o.build[1], o.build[3]) end
		end
	end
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
