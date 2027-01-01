-- Builds the story's characters as R6 models in ServerStorage.Cast. Faces are drawn here, switched by face.luau.
-- Models pivot on HumanoidRootPart: PivotTo(CFrame.new(x, 3, z)) puts the feet at y = 0. They face -Z.
local ONLY = nil -- { Clara = true } builds only those names; Part 1's people are approved, so set it in a scratch copy before running this
local Players = game:GetService("Players")
local rgb = Color3.fromRGB
local INK = rgb(22, 18, 20)

---------------------------------------------------------------- faces
-- Units: 800 per stud, origin at the centre of the head, y down. Brow = {innerY, outerY, arch}; lower number = higher.
local PX = 800
local PLATE = 1.25

local function at(x, y)
	return UDim2.fromOffset(PLATE * PX / 2 + x, PLATE * PX / 2 + y)
end

local function blob(parent, x, y, w, h, color, radius, pos)
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = pos or at(x, y)
	f.Size = UDim2.fromOffset(w, h)
	f.BackgroundColor3 = color
	f.BorderSizePixel = 0
	local c = Instance.new("UICorner")
	c.CornerRadius = radius or UDim.new(0.5, 0)
	c.Parent = f
	f.Parent = parent
	return f
end

local function oval(parent, x, y, w, h, color)
	return blob(parent, x, y, w, h, color, UDim.new(1, 0))
end

-- Curve from (x0,y0) to (x1,y1) pulled towards (cx,cy), with round ends.
local function stroke(parent, x0, y0, cx, cy, x1, y1, thick, color)
	local p = Instance.new("Path2D")
	p.Thickness = thick
	p.Color3 = color or INK
	local k = 2 / 3
	p:SetControlPoints({
		Path2DControlPoint.new(at(x0, y0), UDim2.new(), UDim2.fromOffset((cx - x0) * k, (cy - y0) * k)),
		Path2DControlPoint.new(at(x1, y1), UDim2.fromOffset((cx - x1) * k, (cy - y1) * k), UDim2.new()),
	})
	p.Parent = parent
	oval(parent, x0, y0, thick, thick, color or INK)
	oval(parent, x1, y1, thick, thick, color or INK)
end

local WHITE = rgb(255, 255, 255)
-- An open eye. With an iris colour it is big and shiny, like the Seamstress's; red also gives it her needle pupil.
local function ball(parent, pos, w, h, iris, red)
	local function put(dx, dy, ww, hh, color)
		return blob(parent, 0, 0, ww, hh, color, UDim.new(1, 0), pos + UDim2.fromOffset(dx, dy))
	end
	put(0, 0, w, h, INK)
	if not iris then return end
	local grad = Instance.new("UIGradient")
	grad.Rotation = 90
	grad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, iris:Lerp(INK, 0.75)), ColorSequenceKeypoint.new(0.5, iris), ColorSequenceKeypoint.new(1, iris:Lerp(WHITE, if red then 0.12 else 0.4)) })
	grad.Parent = put(0, 0, w - 16, h - 16, WHITE)
	if red then put(0, 4, w * 0.18, h - 24, INK) else put(0, 2, w * 0.46, h * 0.5, INK) end
	put(w * 0.2, -h * 0.2, w * 0.26, h * 0.22, WHITE)
	put(-w * 0.2, h * 0.24, w * 0.12, h * 0.1, rgb(255, 236, 220))
end

-- red = true draws only the character's left eye (+x here), as the Seamstress's; skip = true leaves that eye out.
local function eyes(g, kind, o, red, skip)
	local w, h = o.eyeW or 68, o.eyeH or 108
	if red then w, h = w * 1.35, h * 1.15 end
	local iris = if red then rgb(232, 12, 28) else o.iris
	local y = o.eyeY or -145
	local r = if iris then w / 2 + 2 else 42 -- half width of a closed eye
	for _, s in { -1, 1 } do
		if (red and s == -1) or (skip and s == 1) then continue end
		local x = s * (o.eyeX or 98) + (if kind == "aside" then 34 else 0)
		local lid = if kind == "half" then y - (if iris then h * 0.2 else 8) else y - h / 2
		if red then
			for _, grow in { 130, 84, 40 } do oval(g, x, (lid + y + h / 2) / 2, w + grow, y + h / 2 - lid + grow, rgb(255, 20, 30)).BackgroundTransparency = 0.86 end
		end
		if kind == "shut" then
			stroke(g, x - r, y + 12, x, y + 34, x + r, y + 12, 15)
		elseif kind == "happy" then
			stroke(g, x - r, y + 24, x, y - 42, x + r, y + 24, 17)
		elseif kind == "wide" then
			local k = if iris then 1.22 else 1.5
			local e = oval(g, x, y, w * k, h * (if iris then 1.22 else 1.35), WHITE)
			local u = Instance.new("UIStroke")
			u.Thickness, u.Color, u.Parent = 11, INK, e
			if iris then ball(g, at(x, y), w * 0.72, h * 0.72, iris, red) else oval(g, x, y, w * 0.55, h * 0.5, INK) end
		elseif kind == "half" then
			-- a clipped oval: the lid is the straight top edge
			local half = math.max(60, w / 2 + 6)
			local clip = Instance.new("Frame")
			clip.BackgroundTransparency = 1
			clip.ClipsDescendants = true
			clip.Position = at(x - half, lid)
			clip.Size = UDim2.fromOffset(half * 2, math.max(100, h))
			clip.Parent = g
			ball(clip, UDim2.fromOffset(half, y - lid), w, h, iris, red)
			local e = if iris then w / 2 else 48
			stroke(g, x - e, lid, x, lid - 4, x + e, lid, 13)
		else
			ball(g, at(x, y), w, h, iris, red)
		end
		if o.lash and iris then -- thick lash line and two flicks
			local top = if kind == "shut" then y + 12 elseif kind == "happy" then y + 22 elseif kind == "wide" then y - h * 0.5 else lid
			if kind ~= "shut" and kind ~= "happy" and kind ~= "half" then stroke(g, x - w / 2, top + 30, x, top - 30, x + w / 2, top + 30, 15) end
			local out = if kind == "half" or kind == "shut" or kind == "happy" then top else top + 28
			for i = 0, 1 do stroke(g, x + s * (w / 2 - i * 14), out - i * 22, x + s * (w / 2 + 16 - i * 10), out - 6 - i * 24, x + s * (w / 2 + 30 - i * 12), out - 24 - i * 28, 10) end
		elseif o.lash and kind ~= "shut" and kind ~= "happy" then
			local top = if kind == "wide" then y - 46 else y - 28
			local out = if kind == "wide" then 48 else 26
			stroke(g, x + s * out, top, x + s * (out + 20), top - 4, x + s * (out + 32), top - 22, 11)
		end
	end
end

local function brows(g, b, o)
	local x, y = (o.eyeX or 98) - 98, -252 + (o.browDy or 0)
	for _, s in { -1, 1 } do
		stroke(g, s * (x + 52), y + b[1], s * (x + 105), y + (b[1] + b[2]) / 2 - b[3], s * (x + 158), y + b[2], o.brow or 18, o.browColor)
	end
end

local MOUTH_Y = 175
local THREAD = rgb(170, 8, 28)
local function mouth(g, m, o)
	local kind, a, b = m[1], m[2], m[3]
	local y = MOUTH_Y + (o.mouthDy or 0)
	if o.stitched then -- sewn shut, talking or not
		kind, a, b, o = "line", 140, -20, { lip = THREAD }
		for i = -3, 3 do stroke(g, i * 38 - 6, y - 36 + i * i, i * 38, y, i * 38 + 6, y + 34 + i * i, 14, THREAD) end
	end
	if kind == "line" then -- a = half width, b = sag (positive smiles)
		stroke(g, -a, y - b / 2, 0, y + b * 1.5, a, y - b / 2, 18, o.lip)
	elseif kind == "smirk" then
		stroke(g, -a, y + 10, a * 0.3, y + 30, a, y - b, 18)
	elseif kind == "grin" then -- clenched teeth, as in the printed classic faces
		local f = blob(g, 0, y, a * 2, b, rgb(255, 255, 255), UDim.new(0.34, 0))
		local u = Instance.new("UIStroke")
		u.Thickness, u.Color, u.Parent = 13, INK, f
		stroke(g, -a + 4, y, 0, y + 6, a - 4, y, 9)
	elseif kind == "beam" then -- toothy smile: the lower half of an oval
		local clip = Instance.new("Frame")
		clip.BackgroundTransparency = 1
		clip.ClipsDescendants = true
		clip.Position = at(-a - 20, y - b / 2)
		clip.Size = UDim2.fromOffset(a * 2 + 40, b + 20)
		clip.Parent = g
		local f = blob(clip, 0, 0, a * 2, b * 2, rgb(255, 255, 255), UDim.new(1, 0), UDim2.fromOffset(a + 20, 0))
		local u = Instance.new("UIStroke")
		u.Thickness, u.Color, u.Parent = 13, INK, f
		stroke(g, -a - 6, y - b / 2, 0, y - b / 2, a + 6, y - b / 2, 13)
		stroke(g, -a * 0.86, y - b * 0.06, 0, y + b * 0.06, a * 0.86, y - b * 0.06, 8)
	elseif kind == "open" then -- a = half width, b = height
		local f = blob(g, 0, y, a * 2, b, rgb(96, 26, 32), UDim.new(0.5, 0))
		f.ClipsDescendants = true
		local u = Instance.new("UIStroke")
		u.Thickness, u.Color, u.Parent = 13, INK, f
		blob(f, 0, 0, a * 1.1, b * 0.5, rgb(214, 92, 92), UDim.new(1, 0), UDim2.new(0.5, 0, 1, 0))
	end
end

-- expression = { eyes, brows, mouth, talking mouth }
local TALK = { "open", 62, 82 }
local FACES = {
	flat = { "dot", { 0, 0, 6 }, { "line", 62, 0 }, TALK },
	worried = { "dot", { -26, 18, -4 }, { "line", 58, -26 }, TALK },
	angry = { "dot", { 44, -18, 0 }, { "line", 66, -34 }, { "open", 74, 92 } },
	shocked = { "wide", { -52, -36, 20 }, { "open", 42, 96 }, { "open", 58, 124 } },
	sad = { "half", { -30, 30, 0 }, { "line", 52, -36 }, { "open", 50, 64 } },
	talking = { "dot", { -8, -4, 12 }, TALK, { "open", 50, 46 } },
	neutral = { "dot", { 0, 0, 10 }, { "line", 62, 14 }, TALK },
	grin = { "dot", { -14, -18, 34 }, { "beam", 104, 84 }, { "open", 88, 100 } },
	cold = { "half", { 34, 30, 0 }, { "line", 54, -6 }, { "open", 54, 52 } },
	furious = { "dot", { 62, -24, 0 }, { "grin", 84, 84 }, { "open", 88, 120 } },
	sly = { "half", { 30, -34, 14 }, { "smirk", 70, 34 }, { "open", 60, 56 } },
	tired = { "half", { -6, 18, 4 }, { "line", 48, -12 }, { "open", 50, 60 } },
	guarded = { "aside", { -14, 12, 0 }, { "line", 38, -8 }, { "open", 42, 50 } },
	smile = { "dot", { -10, -4, 18 }, { "line", 84, 46 }, { "open", 74, 88 } },
	numb = { "wide", { -34, -22, 12 }, { "line", 30, 0 }, TALK },
	tear = { "half", { -34, 26, 0 }, { "line", 52, -36 }, { "open", 50, 64 } },
	happy = { "happy", { -24, -10, 20 }, { "line", 92, 56 }, { "open", 84, 104 } },
}

-- Invisible sheet welded just in front of a body part, to hold a SurfaceGui.
local function addPlate(part, name, w, h, offset)
	local plate = Instance.new("Part")
	plate.Name = name
	plate.Size = Vector3.new(w, h, 0.02)
	plate.Transparency = 1
	plate.CanCollide, plate.CanQuery, plate.CanTouch, plate.CastShadow, plate.Massless = false, false, false, false, true
	plate.CFrame = part.CFrame * offset
	local weld = Instance.new("WeldConstraint")
	weld.Part0, weld.Part1, weld.Parent = part, plate, plate
	plate.Parent = part.Parent
	return plate
end

local function drawFaces(model, o)
	local head = model.Head
	head.face:Destroy()
	local plate = addPlate(head, "FacePlate", PLATE, PLATE, CFrame.new(0, 0, -0.62))
	local folder = Instance.new("Folder")
	folder.Name = "Faces"
	folder.Parent = model
	local function sheet(name)
		local g = Instance.new("SurfaceGui")
		g.Name = name
		g.Face = Enum.NormalId.Front
		g.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		g.CanvasSize = Vector2.new(PLATE * PX, PLATE * PX)
		g.LightInfluence = 1
		g.Enabled = name == o.faces[1]
		g.Adornee = plate
		g.Parent = folder
		return g
	end
	local function draw(name, eye, brow, mth)
		local red = name:find("_red") and eye ~= "shut"
		local g = sheet(name)
		if o.under then o.under(g, name) end -- freckles, cake, shadows: below the features
		eyes(g, eye, o, false, red)
		brows(g, brow, o)
		mouth(g, mth, o)
		if o.over then o.over(g, name) end -- glasses, tears
		if red then -- the glowing eye needs its own sheet; face.luau shows every sheet with the chosen name
			local glow = sheet(name)
			glow.LightInfluence, glow.Brightness, glow.ZOffset = 0, 1.7, 1
			eyes(glow, eye, o, true)
		end
	end
	for _, name in o.faces do
		local f = FACES[(name:gsub("_red", ""))]
		draw(name, f[1], f[2], f[3])
		draw(name .. "_talk", f[1], f[2], f[4])
		draw(name .. "_blink", "shut", f[2], f[3])
	end
end

---------------------------------------------------------------- printed clothing extras
-- Draws flat shapes straight onto a body part, 200 px per stud, so they move with the limb.
local function paint(part, back, draw)
	local w, h, z = part.Size.X - 0.04, part.Size.Y - 0.04, part.Size.Z / 2 + 0.015
	local plate = addPlate(part, part.Name .. " Paint", w, h, CFrame.Angles(0, if back then math.pi else 0, 0) * CFrame.new(0, 0, -z))
	local g = Instance.new("SurfaceGui")
	g.Face = Enum.NormalId.Front
	g.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	g.CanvasSize = Vector2.new(w * 200, h * 200)
	g.LightInfluence = 1
	g.ClipsDescendants = true
	draw(function(x, y, sx, sy, color, rot, round)
		local f = blob(g, 0, 0, sx, sy, color, UDim.new(round or 0, 0), UDim2.fromOffset(x, y))
		f.Rotation = rot or 0
		return f
	end)
	-- Studio's Edit view does not draw a SurfaceGui that has no Path2D in it, so hide a 1 px one on the first shape.
	local first = g:FindFirstChildWhichIsA("Frame")
	local p = Instance.new("Path2D")
	p.Thickness, p.Color3 = 1, first.BackgroundColor3
	p:SetControlPoints({ Path2DControlPoint.new(first.Position), Path2DControlPoint.new(first.Position + UDim2.fromOffset(2, 0)) })
	p.Parent = g
	g.Parent = plate
end

local function apronSkirt(m, color, trim, len)
	for _, leg in { m["Left Leg"], m["Right Leg"] } do
		paint(leg, false, function(rect)
			rect(100, len / 2, 200, len, color)
			rect(100, len - 9, 200, 6, trim)
		end)
	end
end

-- Wider, deeper torso for the big men, or a slim one with slimmer legs; the joints move to match.
local function widen(m, w, d)
	local torso = m.Torso
	torso.Size = Vector3.new(w, 2, d)
	for _, j in { "Right Shoulder", "Left Shoulder", "Right Hip", "Left Hip" } do
		local c = torso[j].C0
		local x = if not j:find("Hip") then w / 2 elseif w < 2 then w / 4 + 0.5 else w / 2 - 0.2
		torso[j].C0 = CFrame.new(math.sign(c.X) * x, c.Y, 0) * c.Rotation
	end
	if w < 2 then
		for _, leg in { m["Left Leg"], m["Right Leg"] } do leg.Size = Vector3.new(w / 2, 2, d) end
	end
end

-- Moves an accessory on the head: the attachment, not only the weld, as the Humanoid rebuilds the weld from it when the model is cloned.
local function shift(m, handle, move)
	local att = handle:FindFirstChildWhichIsA("Attachment")
	att.CFrame = CFrame.new(-move) * att.CFrame
	handle.AccessoryWeld.C0 = att.CFrame
	handle.CFrame = m.Head.CFrame * handle.AccessoryWeld.C1 * att.CFrame:Inverse()
end

local function sash(m)
	local purple, edge, gold = rgb(104, 44, 148), rgb(232, 190, 84), rgb(240, 196, 76)
	local w = m.Torso.Size.X
	local function band(dir)
		return function(rect)
			local cx, rot = w * 100, dir * 48
			rect(cx, 200, 900, 104, edge, rot)
			rect(cx, 200, 900, 86, purple, rot)
			if dir == 1 then
				rect(cx, 200, 92, 92, gold, 0, 0.5)
				rect(cx, 200, 64, 64, rgb(196, 140, 40), 0, 0.5)
				rect(cx, 200, 30, 30, gold, 45)
			end
		end
	end
	paint(m.Torso, false, band(1))
	paint(m.Torso, true, band(-1))
end

---------------------------------------------------------------- solid clothing
-- A part welded to a body part; cf is measured from that part's centre.
local function add(limb, size, cf, color, name, parent)
	local p = Instance.new("Part")
	p.Name, p.Size, p.Color, p.Material = name or "Trim", size, color, Enum.Material.SmoothPlastic
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = false, false, false, true
	p.CFrame = limb.CFrame * cf
	local w = Instance.new("Weld")
	w.Part0, w.Part1, w.C0, w.Parent = limb, p, cf, p
	p.Parent = parent or limb.Parent
	return p
end
local function egg(limb, size, cf, color, name, parent)
	local p = add(limb, size, cf, color, name, parent)
	local m = Instance.new("SpecialMesh")
	m.MeshType, m.Parent = Enum.MeshType.Sphere, p
	return p
end
-- Sleeve, cuff, shoe or hand: a box round a limb from `top` to `bottom` studs below the limb's top.
local function shell(limb, top, bottom, color, grow, name, parent)
	return add(limb, Vector3.new(limb.Size.X + grow, bottom - top, limb.Size.Z + grow), CFrame.new(0, limb.Size.Y / 2 - (top + bottom) / 2, 0), color, name, parent)
end
local function both(m, kind, f)
	f(m["Left " .. kind], -1)
	f(m["Right " .. kind], 1)
end
-- Flat triangle out of two wedges, in the limb's own space.
local function tri(limb, a, b, c, thick, color, name, parent)
	local ab, ac, bc = b - a, c - a, c - b
	if ab:Dot(ab) > ac:Dot(ac) and ab:Dot(ab) > bc:Dot(bc) then a, c = c, a
	elseif ac:Dot(ac) > bc:Dot(bc) then a, b = b, a end
	ab, ac, bc = b - a, c - a, c - b
	local right = ac:Cross(ab).Unit
	local up, back = bc:Cross(right).Unit, bc.Unit
	local out = {}
	for i, e in { ab, ac } do
		local s = if i == 1 then 1 else -1
		local p = add(limb, Vector3.one, CFrame.fromMatrix((a + a + e) / 2, right * s, up, back * s), color, name, parent)
		local w = Instance.new("WedgePart")
		w.Name, w.Size, w.Color, w.Material = p.Name, Vector3.new(thick, math.abs(ab:Dot(up)), math.abs(e:Dot(back))), color, p.Material
		w.CanCollide, w.CanQuery, w.CanTouch, w.Massless, w.CFrame = false, false, false, true, p.CFrame
		p.Weld.Part1 = w
		p.Weld.Parent = w
		w.Parent = p.Parent
		p:Destroy()
		out[i] = w
	end
	return out
end
-- Cloth hung between rings { y, half width, half depth, squareness, pleat }. from/to in degrees, 0 = front; n panels.
local function drape(limb, rings, n, from, to, colors, name, parent)
	local function point(r, i)
		local a = math.rad(from + (to - from) * i / n)
		local sx, cz, k = math.sin(a), math.cos(a), 1 + (if i % 2 == 0 then r[5] else -r[5])
		return Vector3.new(math.sign(sx) * math.abs(sx) ^ r[4] * r[2] * k, r[1], -math.sign(cz) * math.abs(cz) ^ r[4] * r[3] * k)
	end
	for j = 2, #rings do
		for i = 1, n do
			local a, b, c, d = point(rings[j - 1], i - 1), point(rings[j - 1], i), point(rings[j], i), point(rings[j], i - 1)
			local color, id = colors[i % #colors + 1], name .. (j - 1)
			tri(limb, a, b, c, 0.05, color, id, parent)
			tri(limb, a, c, d, 0.05, color, id, parent)
		end
	end
end

-- A row of red stitches from a to b on a limb's surface; n = direction out of the surface.
local function stitches(limb, a, b, n, name)
	local d = b - a
	local cf = CFrame.fromMatrix(Vector3.zero, d.Unit, n:Cross(d.Unit), n)
	add(limb, Vector3.new(d.Magnitude, 0.045, 0.03), cf + (a + b) / 2, THREAD, name)
	local count = math.max(2, math.floor(d.Magnitude / 0.2))
	for i = 1, count do
		add(limb, Vector3.new(0.045, 0.2, 0.035), (cf + a:Lerp(b, (i - 0.5) / count)) * CFrame.Angles(0, 0, 0.35), THREAD, name)
	end
end
-- The same all the way round a limb, `y` studs below its top.
local function seam(limb, y, name)
	local x, h, z = limb.Size.X / 2 + 0.03, limb.Size.Y / 2 - y, limb.Size.Z / 2 + 0.03
	local V = Vector3.new
	stitches(limb, V(-x, h, -z), V(x, h, -z), V(0, 0, -1), name)
	stitches(limb, V(x, h, z), V(-x, h, z), V(0, 0, 1), name)
	stitches(limb, V(-x, h, z), V(-x, h, -z), V(-1, 0, 0), name)
	stitches(limb, V(x, h, -z), V(x, h, z), V(1, 0, 0), name)
end

---------------------------------------------------------------- cracks
-- Folder Cracks with sheets 1, 2 and 3, all off. Each level holds the one before, so show exactly one at a time.
-- Paths are on the face canvas. The character's own left is +x.
local function cracks(m, o)
	local X, Y, H = o.eyeX or 98, o.eyeY or -145, o.eyeH or 108
	local low, lid, top = Y + H / 2, Y - H / 2, o.fringe or -430 -- bottom and top of the eye, edge of the hair
	-- keep everything on the flat of the face and below the fringe
	local function fit(x, y)
		local side = if o.fringe then 225 else 300
		return math.clamp(x, -side, side), if y < lid then lid - (lid - y) / (lid + 470) * (lid - top) else y
	end
	local LEVELS = {
		{ { 17, X + 14, low + 14, X - 12, low + 62, X + 24, low + 104, X - 4, low + 156, X + 16, low + 206 }, { 9, X + 24, low + 104, X + 66, low + 128 } },
		{
			if o.fringe then { 20, X + 48, -470, X + 12, -300, X + 40, lid - 14 } else { 20, X + 70, -470, X + 26, -400, X + 66, -330, X + 18, lid - 52, X + 44, lid - 16 },
			{ 14, X + 16, low + 206, X - 30, low + 262, X + 8, low + 320, X - 20, 385 },
			{ 13, X + 66, -330, X + 150, -290, X + 176, -230, X + 236, -214 },
			{ 13, X - 12, low + 62, X - 74, low + 50, X - 108, low + 92 },
			{ 13, X + 66, low + 128, X + 120, low + 112, X + 156, low + 158, X + 216, low + 150 },
			{ 10, X + 120, low + 112, X + 150, low + 62 },
			{ 10, X - 30, low + 262, X - 84, low + 250 },
		},
		{
			{ 20, X + 26, -400, -20, -350, -64, -392, -150, -330, -190, -262, -290, -250 },
			{ 15, -64, -392, -84, -470 },
			{ 15, -20, -350, 10, -250, -22, -160, 14, -60, -14, 20 },
			{ 18, -X - 10, low + 14, -X + 20, low + 70, -X - 34, low + 122, -X + 4, low + 190, -X - 40, low + 262, -X - 4, low + 320, -X - 30, 385 },
			{ 13, -X - 34, low + 122, -X - 104, low + 104, -X - 150, low + 150, -X - 220, low + 136 },
			{ 12, -X + 20, low + 70, -14, 20 },
			{ 12, -X - 40, low + 262, -X - 120, low + 276, -X - 160, low + 330 },
			{ 11, 30, 300, 4, 350, 30, 385 },
			{ 11, 4, 350, -60, 372 },
		},
	}
	-- where blood runs: x, top, length, width
	local BLOOD = {
		{ X - 30, low + 2, 330, 30 }, { X + 34, low + 6, 200, 24 }, { X + 66, low + 128, 190, 22 }, { X + 62, -330, 120, 20 }, { X + 176, -232, 210, 22 },
		{ X - 74, low + 50, 120, 18 }, { -X + 24, low + 2, 250, 28 }, { -X - 34, low + 8, 370, 26 }, { -X - 104, low + 104, 160, 20 }, { -150, -330, 90, 18 }, { -12, 20, 90, 16 }, { 4, 350, 80, 18 },
	}
	local GOLD, GAP = rgb(232, 172, 58), rgb(40, 6, 14)
	local plate = addPlate(m.Head, "CrackPlate", PLATE, PLATE, CFrame.new(0, 0, -0.63))
	local folder = Instance.new("Folder")
	folder.Name, folder.Parent = "Cracks", m
	for level = 1, 3 do
		local g = Instance.new("SurfaceGui")
		g.Name, g.Face, g.Adornee, g.Enabled = tostring(level), Enum.NormalId.Front, plate, false
		g.SizingMode, g.CanvasSize, g.LightInfluence = Enum.SurfaceGuiSizingMode.FixedSize, Vector2.new(PLATE * PX, PLATE * PX), 1
		if level == 3 then
			for _, b in BLOOD do
				local x, y = fit(b[1], b[2])
				local w = b[4]
				local len = math.min(b[3], 375 - y) -- stop at the chin
				stroke(g, x, y, x, y + len / 2, x, y + len, w, rgb(122, 4, 16))
				oval(g, x, y + len, w * 1.5, w * 2, rgb(122, 4, 16))
				oval(g, x - w * 0.25, y + len, w * 0.35, w * 0.7, rgb(206, 40, 50))
			end
		end
		for pass = 1, 2 do -- gold edge, then the dark gap
			for l = 1, level do
				for _, c in LEVELS[l] do
					if o.fringe and c[3] < lid and c[#c] < lid - 60 then continue end -- forehead branches have no room there
					local n = (#c - 1) / 2
					for i = 1, n - 1 do
						local w = c[1] * (1 - 0.55 * (i - 1) / n) * (if level == 3 then 1.2 else 1)
						local x0, y0 = fit(c[i * 2], c[i * 2 + 1])
						local x1, y1 = fit(c[i * 2 + 2], c[i * 2 + 3])
						if x0 == x1 then continue end -- both ends were under the hair
						stroke(g, x0, y0, (x0 + x1) / 2, (y0 + y1) / 2, x1, y1, if pass == 1 then w + 18 else w, if pass == 1 then GOLD else GAP)
					end
				end
			end
		end
		for _, x in g:GetChildren() do -- blood, then gold, then the gap, whatever order Studio draws lines and dots in
			local c = if x:IsA("Path2D") then x.Color3 else x.BackgroundColor3
			x.ZIndex = if c == GOLD then 2 elseif c == GAP then 3 else 1
		end
		g.Parent = folder
	end
end

---------------------------------------------------------------- characters
local TOWN = { "neutral", "happy", "shocked" }
local CAST = {
	Juno = {
		skin = rgb(255, 201, 152), torso = rgb(214, 158, 14), shirtTint = rgb(255, 205, 255),
		Shirt = 3122161273, Pants = 16095067598, HairAccessory = "111413244981070", move = Vector3.new(0, 0.23, 0), hairScale = Vector3.new(1.03, 0.74, 1.1),
		lash = true, eyeW = 74, eyeH = 116,
		faces = { "flat", "worried", "angry", "shocked", "sad", "talking" },
	},
	Mayor = {
		skin = rgb(255, 200, 160), Shirt = 92967243554255, Pants = 114039879096400, FaceAccessory = "78123628176588", move = Vector3.new(0, 0.1, 0),
		brow = 24, mouthDy = 62, faces = { "grin", "cold", "furious", "sly", "talking" },
		extra = function(m) widen(m, 2.5, 1.5) sash(m) end,
	},
	Mom = {
		skin = rgb(255, 210, 172), Shirt = 14788609561, Pants = 85720712185422, HairAccessory = "139448640121982", move = Vector3.new(0, 0.19, 0.03), hairTint = Vector3.new(0.6, 0.58, 0.55),
		lash = true, browColor = rgb(92, 42, 26), faces = { "tired", "guarded", "sad", "talking" },
		extra = function(m) 
			apronSkirt(m, rgb(0, 136, 226), rgb(225, 238, 248), 190)
			paint(m.Torso, false, function(rect) -- flour
				for _, s in { { 120, 250, 60, 34, 20 }, { 168, 286, 26, 18, 0 }, { 262, 318, 70, 30, -24 }, { 300, 262, 20, 16, 0 }, { 226, 190, 18, 14, 0 } } do
					rect(s[1], s[2], s[3], s[4], rgb(250, 248, 242), s[5], 0.5).BackgroundTransparency = 0.25
				end
			end)
		end,
	},
	Dad = {
		skin = rgb(244, 194, 150), Shirt = 117607472280681, Pants = 85720712185422, HairAccessory = "12827668239",
		NeckAccessory = "119694632032293", brow = 20, faces = TOWN,
		extra = function(m)
			for _, x in m:GetDescendants() do
				if x:IsA("Attachment") and x.Name == "NeckAttachment" and x.Parent.Name == "Handle" then
					x.Parent:FindFirstChildWhichIsA("SpecialMesh").VertexColor = Vector3.new(0.92, 0.72, 0.5)
				end
			end
		end,
	},
	Barber = {
		skin = rgb(255, 205, 168), Shirt = 7019607574, Pants = 7019616782, HairAccessory = "136563949678515",
		FaceAccessory = "13674549370", brow = 20, mouthDy = 40, faces = TOWN,
	},
	Fishmonger = {
		skin = rgb(238, 178, 138), Shirt = 5318191953, Pants = 136511046622093, HatAccessory = "110050567314495",
		FaceAccessory = "106723475551438", brow = 24, browColor = rgb(70, 46, 32), faces = TOWN,
		extra = function(m) widen(m, 2.4, 1.3) apronSkirt(m, rgb(214, 212, 198), rgb(150, 150, 140), 210) end,
	},
	TownA = { -- grandmother in lilac
		skin = rgb(255, 214, 184), Shirt = 6258389026, Pants = 6232418886, HairAccessory = "134988931540034", move = Vector3.new(0, 0.12, 0.02),
		FaceAccessory = "13794874676", browColor = rgb(150, 146, 146), faces = TOWN,
	},
	TownB = { -- young man, curls, sailor stripes
		skin = rgb(176, 118, 78), Shirt = 5063584165, Pants = 139573724057527, HairAccessory = "93594235279324", move = Vector3.new(0, 0.12, 0.02), faces = TOWN,
	},
	TownC = { -- blonde woman in red
		skin = rgb(255, 212, 176), Shirt = 88364003157332, Pants = 13188099605, HairAccessory = "7870359249",
		lash = true, browColor = rgb(150, 104, 50), faces = TOWN,
	},
	TownD = { -- man in a flat cap and argyle vest
		skin = rgb(122, 78, 52), Shirt = 11380030651, Pants = 6100825538, HatAccessory = "121482141020900",
		move = Vector3.new(0, 0.1, 0.03), brow = 22, faces = TOWN,
	},
}

---------------------------------------------------------------- Part 2
local CREAM, RED, DARK = rgb(246, 234, 208), rgb(206, 22, 40), rgb(52, 34, 30)
local V3, CF = Vector3.new, CFrame.new

local function shoes(m, color, top)
	both(m, "Leg", function(leg)
		shell(leg, top, 2.01, color, 0.05, "Shoe")
		add(leg, V3(leg.Size.X + 0.04, 0.3, 0.2), CF(0, -0.85, -leg.Size.Z / 2 - 0.1), color, "Shoe")
	end)
end
local function hands(m, skin, top)
	both(m, "Arm", function(arm) shell(arm, top, 2.01, skin, 0.03, "Hand") end)
end

local function claraMarks(g)
	for _, s in { -1, 1 } do
		oval(g, s * 205, 62, 130, 74, rgb(240, 120, 110)).BackgroundTransparency = 0.72
		for _, f in { { 140, 42, 13 }, { 176, 66, 15 }, { 212, 38, 12 }, { 236, 72, 13 }, { 196, 96, 11 } } do
			oval(g, s * f[1], f[2], f[3], f[3], rgb(186, 112, 78))
		end
	end
	oval(g, -18, 30, 11, 11, rgb(186, 112, 78))
	oval(g, 22, 44, 12, 12, rgb(186, 112, 78))
end

-- Clara is the Seamstress before she broke: same hair and skin.
CAST.Clara = {
	skin = rgb(252, 214, 194), torso = CREAM, legs = CREAM, HairAccessory = "99110745489855", hairTint = V3(0.56, 0.35, 0.21), move = V3(0, 0.3, 0.02), hairScale = V3(1.06, 1, 1.06),
	lash = true, iris = rgb(150, 84, 40), eyeW = 130, eyeH = 168, eyeX = 126, eyeY = -50, browDy = 78, mouthDy = 20, browColor = rgb(96, 54, 34), brow = 16,
	under = claraMarks, cracks = true, fringe = -225,
	faces = { "neutral", "smile", "happy", "shocked", "sad", "worried", "tired", "talking" },
	extra = function(m)
		local torso, skirt = m.Torso, rgb(150, 84, 62)
		both(m, "Arm", function(arm)
			shell(arm, -0.02, 1.5, CREAM, 0.06, "Sleeve")
			shell(arm, 1.42, 1.58, RED, 0.1, "Cuff")
		end)
		paint(torso, false, function(rect)
			rect(196, 196, 44, 392, rgb(252, 244, 226))
			for _, x in { 174, 218 } do rect(x, 196, 4, 392, rgb(214, 196, 164)) end
			for y = 130, 330, 50 do rect(196, y, 18, 18, RED, 0, 0.5) end
			for _, s in { -1, 1 } do rect(196 + s * 62, 22, 130, 62, rgb(255, 250, 238), s * -14, 0.4) end
		end)
		shell(torso, 1.72, 2.02, skirt, 0.08, "Waist")
		both(m, "Leg", function(leg) -- the skirt moves with her legs, so she can kneel
			shell(leg, -0.01, 0.75, skirt, 0.08, "Skirt")
			shell(leg, 0.7, 1.4, skirt, 0.2, "Skirt")
			shell(leg, 1.28, 1.34, CREAM, 0.22, "SkirtTrim")
		end)
		shoes(m, DARK, 1.6)
		-- ribbon bow
		local z = -0.62
		for _, s in { -1, 1 } do
			tri(torso, V3(0, 0.78, z), V3(s * 0.44, 1.0, z), V3(s * 0.44, 0.58, z), 0.1, RED, "Ribbon")
			tri(torso, V3(0, 0.78, z), V3(s * 0.1, 0.2, z), V3(s * 0.32, 0.26, z), 0.05, RED, "Ribbon")
		end
		egg(torso, V3(0.22, 0.24, 0.2), CF(0, 0.78, z - 0.02), rgb(168, 12, 30), "Ribbon")
		-- tape measure round her neck
		local yellow = rgb(250, 208, 62)
		for _, t in { { -0.66, 1.5 }, { 0.66, 1.2 } } do
			local x, len = t[1], t[2]
			add(torso, V3(0.24, len, 0.05), CF(x, 1.03 - len / 2, -0.535), yellow, "Tape")
			add(torso, V3(0.24, 0.05, 1.1), CF(x, 1.02, 0), yellow, "Tape")
			add(torso, V3(0.26, 0.08, 0.07), CF(x, 1.03 - len, -0.54), rgb(190, 196, 206), "Tape")
			for i = 1, len / 0.12 - 1 do
				local w = if i % 4 == 0 then 0.15 else 0.08
				add(torso, V3(w, 0.022, 0.02), CF(x - 0.12 + w / 2, 1.0 - i * 0.12, -0.555), INK, "Tape")
			end
		end
		add(torso, V3(1.56, 0.24, 0.05), CF(0, 0.9, 0.53), yellow, "Tape")
	end,
}

CAST.ClaraBride = table.clone(CAST.Clara)
CAST.ClaraBride.torso, CAST.ClaraBride.legs = nil, rgb(250, 248, 246)
CAST.ClaraBride.faces = { "neutral", "smile", "happy", "shocked", "sad", "worried", "tired", "talking", "numb" }
CAST.ClaraBride.extra = function(m)
	local torso, white, shade = m.Torso, rgb(252, 251, 250), rgb(232, 230, 236)
	local dress = Instance.new("Folder") -- all plain coloured parts: set Color on each to turn the dress red
	dress.Name, dress.Parent = "Dress", m
	shell(torso, 0.42, 1.75, white, 0.1, "Bodice", dress)
	both(m, "Arm", function(arm, s)
		egg(arm, V3(1.3, 0.95, 1.3), CF(0, 0.72, 0), white, "Puff", dress)
		shell(arm, 1.05, 1.12, shade, 0.08, "Cuff", dress)
		shell(arm, 1.1, 1.75, white, 0.05, "Glove", dress)
		add(torso, V3(0.5, 0.64, 1.12), CF(s * 0.77, 0.72, 0), white, "Strap", dress)
	end)
	for i = -4, 4 do egg(torso, V3(0.26, 0.2, 0.14), CF(i * 0.13, 0.6 - 0.006 * i * i, -0.55), shade, "Lace", dress) end
	for i = 0, 3 do egg(torso, V3(0.09, 0.09, 0.07), CF(0, 0.38 - i * 0.24, -0.56), shade, "Button", dress) end
	shell(torso, 1.42, 1.66, shade, 0.16, "Sash", dress)
	drape(torso, { { -0.55, 1.14, 0.66, 0.4, 0 }, { -1.25, 1.5, 1.05, 0.7, 0.03 }, { -2.05, 1.85, 1.5, 0.9, 0.05 }, { -2.97, 2.25, 1.95, 1, 0.06 } }, 24, 0, 360, { white, shade }, "Skirt", dress)
	for _, p in dress:GetChildren() do p:SetAttribute("Dress", true) end

	-- The veil hangs from one weld: destroy Veil.Crown.VeilWeld and it comes away whole.
	local veil = Instance.new("Model")
	veil.Name, veil.Parent = "Veil", m
	local crown = add(m.Head, V3(0.2, 0.2, 0.2), CF(0, 0.6, 0.3), white, "Crown", veil)
	crown.Transparency, crown.Weld.Name, veil.PrimaryPart = 1, "VeilWeld", crown
	drape(crown, { { 0.36, 0.62, 0.3, 1, 0 }, { -0.2, 0.9, 0.72, 1, 0.02 }, { -1.5, 1.25, 1.0, 1, 0.05 }, { -2.9, 1.6, 1.7, 1, 0.06 } }, 12, 90, 270, { white }, "Tulle", veil)
	for _, p in veil:GetChildren() do if p ~= crown then p.Transparency, p.CastShadow = 0.45, false end end
	for i = -4, 4 do
		local a = math.rad(i * 21)
		local at3 = CF(math.sin(a) * 0.74, 0.62 - math.abs(i) * 0.03, -0.1 - math.cos(a) * 0.56)
		local size = if i % 2 == 0 then 0.32 else 0.18
		egg(crown, V3(size, size * 0.85, size), at3, if i % 2 == 0 then white else rgb(250, 222, 214), "Flower", veil)
	end
end

CAST.Edmund = { -- the mayor at 25: his moustache, a thinner suit and all his hair
	skin = rgb(255, 200, 160), torso = rgb(232, 215, 180), arms = rgb(232, 215, 180), legs = rgb(232, 215, 180),
	HairAccessory = "62234425", hairTint = V3(0.42, 0.3, 0.3), FaceAccessory = "78123628176588",
	brow = 20, browColor = rgb(44, 28, 22), mouthDy = 62, faces = { "neutral", "happy", "sly", "shocked", "furious", "cold", "talking" },
	extra = function(m)
		for _, a in m:GetChildren() do
			if a:IsA("Accessory") and not a.Handle:FindFirstChild("HairAttachment") then
				shift(m, a.Handle, V3(0, 0.1, 0))
				a.Handle:FindFirstChildWhichIsA("SpecialMesh").TextureId = "" -- the picture is black, which no tint can lighten
				a.Handle.Color = rgb(74, 42, 28)
			end
		end
		widen(m, 1.8, 0.92)
		local suit, lapel, line = rgb(232, 215, 180), rgb(242, 228, 198), rgb(190, 168, 128)
		paint(m.Torso, false, function(rect) -- 352 wide
			rect(176, 90, 150, 200, rgb(255, 254, 250))
			rect(176, 110, 34, 190, rgb(150, 24, 34))
			rect(176, 24, 44, 36, rgb(176, 32, 42), 0, 0.3)
			for _, s in { -1, 1 } do
				rect(176 + s * 130, 90, 120, 330, suit, s * 22)
				rect(176 + s * 76, 92, 46, 236, line, s * 22)
				rect(176 + s * 79, 90, 42, 232, lapel, s * 22)
				rect(176 + s * 150, 220, 64, 400, suit)
			end
			rect(176, 300, 352, 196, suit)
			rect(184, 300, 4, 196, line)
			for _, y in { 232, 290 } do for _, x in { 146, 212 } do rect(x, y, 20, 20, rgb(150, 112, 62), 0, 0.5) end end
			rect(284, 150, 56, 8, line)
			rect(284, 138, 44, 20, rgb(176, 32, 42), -8)
			for _, x in { 62, 290 } do rect(x, 312, 78, 20, line) rect(x, 309, 78, 18, lapel) end
		end)
		paint(m.Torso, true, function(rect) rect(176, 196, 4, 392, line) end)
		both(m, "Arm", function(arm) shell(arm, 1.52, 1.64, rgb(255, 254, 250), 0.04, "Cuff") end)
		hands(m, rgb(255, 200, 160), 1.62)
		shoes(m, rgb(92, 52, 32), 1.72)
	end,
}

CAST.Boy = {
	skin = rgb(255, 208, 168), torso = rgb(238, 226, 200), legs = rgb(58, 104, 176), HairAccessory = "88463720645691", hairTint = V3(1.5, 1.25, 1.1), move = V3(0, 0.14, 0.03), hairScale = V3(0.82, 0.96, 0.92), scale = 0.7,
	iris = rgb(122, 78, 42), eyeW = 112, eyeH = 138, eyeX = 112, eyeY = -62, browDy = 84, mouthDy = 14, browColor = rgb(112, 68, 30), faces = { "neutral", "happy", "sad", "shocked", "worried", "talking" },
	under = function(g)
		local choc, cream = rgb(104, 58, 34), rgb(255, 236, 226)
		for _, c in { { -225, 60, 150, 96, cream }, { -285, 104, 84, 64, choc }, { -190, 116, 90, 60, rgb(244, 150, 170) }, { 232, 84, 140, 84, choc }, { 190, 128, 84, 64, cream }, { 286, 44, 70, 54, rgb(244, 150, 170) },
			{ 30, 20, 60, 44, cream }, { -120, 236, 110, 60, choc }, { 70, 262, 130, 62, cream }, { 150, 226, 56, 44, choc }, { -40, 282, 50, 36, rgb(244, 150, 170) }, { -262, 190, 30, 26, cream }, { 268, 186, 32, 26, choc } } do
			oval(g, c[1], c[2], c[3], c[4], c[5])
		end
	end,
	extra = function(m)
		local blue, dark = rgb(58, 104, 176), rgb(36, 68, 124)
		both(m, "Arm", function(arm)
			shell(arm, -0.02, 0.8, rgb(238, 226, 200), 0.06, "Sleeve")
			shell(arm, 0.22, 0.4, RED, 0.08, "Sleeve")
			shell(arm, 0.58, 0.8, RED, 0.08, "Sleeve")
		end)
		for i, back in { false, true } do
			paint(m.Torso, back, function(rect)
				for y = 30, 200, 76 do rect(196, y, 392, 36, RED) end
				for _, x in { 86, 306 } do rect(x, 80, 48, 180, blue) end
				rect(196, 250, 268, 220, blue, 0, 0.08)
				rect(196, 350, 392, 130, blue)
				if back then return end
				rect(196, 232, 132, 92, dark, 0, 0.1)
				rect(196, 230, 122, 82, rgb(74, 122, 196), 0, 0.1)
				for _, x in { 86, 306 } do rect(x, 156, 34, 34, rgb(240, 200, 90), 0, 0.5) end
				for _, c in { { 150, 190, 46, 26 }, { 236, 262, 30, 22 }, { 262, 176, 20, 16 } } do rect(c[1], c[2], c[3], c[4], rgb(255, 236, 226), 12, 0.5) end
			end)
		end
		both(m, "Leg", function(leg) shell(leg, 1.42, 1.6, dark, 0.05, "Turnup") end)
		shoes(m, rgb(112, 62, 38), 1.66)
	end,
}

CAST.Baker = {
	skin = rgb(250, 190, 152), torso = rgb(146, 186, 206), legs = rgb(92, 78, 72), brow = 22, browColor = rgb(104, 62, 36), mouthDy = 10,
	faces = { "neutral", "happy", "shocked", "sly", "talking" },
	under = function(g)
		for _, s in { -1, 1 } do oval(g, s * 215, 60, 160, 120, rgb(236, 96, 84)).BackgroundTransparency = 0.5 end
	end,
	extra = function(m)
		local white = rgb(250, 248, 242)
		widen(m, 2.6, 1.7)
		both(m, "Arm", function(arm) shell(arm, -0.02, 0.95, rgb(146, 186, 206), 0.06, "Sleeve") shell(arm, 0.85, 1.05, rgb(176, 208, 222), 0.12, "Sleeve") end)
		paint(m.Torso, false, function(rect)
			for _, x in { 120, 392 } do rect(x, 60, 36, 130, white) end
			rect(256, 250, 330, 320, white, 0, 0.08)
			rect(256, 330, 512, 150, white)
		end)
		egg(m.Torso, V3(2.3, 1.9, 1.5), CF(0, -0.3, -0.62), white, "Belly")
		apronSkirt(m, white, rgb(210, 204, 190), 220)
		egg(m.Torso, V3(1.3, 0.34, 1.3), CF(0, 1.02, -0.05), RED, "Neckerchief")
		shoes(m, DARK, 1.7)
		local band = add(m.Head, V3(0.5, 1.32, 1.32), CF(0, 0.72, 0) * CFrame.Angles(0, 0, math.pi / 2), white, "Hat")
		band.Shape = Enum.PartType.Cylinder
		egg(m.Head, V3(1.5, 0.95, 1.5), CF(0, 1.3, 0), white, "Hat")
		for i = 1, 6 do
			local a = i * math.pi / 3
			egg(m.Head, V3(0.95, 0.85, 0.95), CF(math.sin(a) * 0.5, 1.22, math.cos(a) * 0.5), white, "Hat")
		end
	end,
}

CAST.Doctor = {
	skin = rgb(214, 160, 122), torso = rgb(246, 248, 250), arms = rgb(246, 248, 250), legs = rgb(70, 78, 96), HairAccessory = "376548738", hairTint = V3(0.6, 0.75, 0.95),
	eyeW = 56, eyeH = 86, browColor = rgb(70, 62, 62), faces = { "neutral", "happy", "shocked", "sly", "talking" },
	over = function(g)
		local gold = rgb(150, 112, 44)
		for _, s in { -1, 1 } do
			local lens = oval(g, s * 112, -132, 182, 182, WHITE)
			lens.BackgroundTransparency = 0.86
			local u = Instance.new("UIStroke")
			u.Thickness, u.Color, u.Parent = 14, gold, lens
			stroke(g, s * 206, -140, s * 300, -150, s * 400, -150, 14, gold)
		end
		stroke(g, -20, -140, 0, -160, 20, -140, 14, gold)
	end,
	extra = function(m)
		widen(m, 1.7, 0.85)
		local white, line = rgb(246, 248, 250), rgb(196, 204, 214)
		paint(m.Torso, false, function(rect) -- 332 wide
			rect(166, 90, 120, 200, rgb(168, 200, 222))
			rect(166, 110, 30, 190, rgb(34, 86, 74))
			for _, s in { -1, 1 } do
				rect(166 + s * 122, 90, 120, 330, white, s * 20)
				rect(166 + s * 69, 92, 44, 230, line, s * 20)
				rect(166 + s * 73, 90, 42, 226, white, s * 20)
				rect(166 + s * 140, 220, 60, 400, white)
			end
			rect(166, 300, 332, 190, white)
			rect(166, 300, 4, 190, line)
			for _, y in { 236, 290, 344 } do rect(186, y, 16, 16, rgb(120, 130, 144), 0, 0.5) end
			rect(262, 166, 70, 5, line)
			for i, c in { rgb(200, 30, 40), rgb(40, 70, 170) } do rect(238 + i * 16, 152, 8, 34, c) end
		end)
		both(m, "Leg", function(leg) shell(leg, -0.02, 1.25, white, 0.08, "Coat") end)
		hands(m, rgb(214, 160, 122), 1.62)
		shoes(m, INK, 1.75)
		local mirror = add(m.Head, V3(0.07, 0.46, 0.46), CF(0, 0.6, -0.84) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(0, 0, 0.2), rgb(206, 216, 228), "HeadMirror")
		mirror.Shape, mirror.Material, mirror.Reflectance = Enum.PartType.Cylinder, Enum.Material.Metal, 0.3
	end,
}

CAST.DadStitched = table.clone(CAST.Dad)
for k, v in {
	skin = rgb(176, 184, 180), shirtTint = rgb(176, 180, 186), pantsTint = rgb(170, 174, 182), stitched = true, iris = rgb(104, 72, 44), eyeW = 84, eyeH = 116, eyeX = 106,
	faces = { "neutral", "sad", "tear" },
	under = function(g)
		for _, s in { -1, 1 } do oval(g, s * 106, -112, 168, 150, rgb(104, 104, 124)).BackgroundTransparency = 0.6 end
	end,
	over = function(g, name)
		if not name:find("tear") then return end
		for _, c in { { 12, rgb(44, 92, 140) }, { 0, rgb(126, 196, 244) } } do -- outline, then water
			stroke(g, 120, -70, 128, -10, 124, 60, 22 + c[1], c[2])
			oval(g, 124, 84, 52 + c[1], 68 + c[1], c[2])
		end
		oval(g, 114, 78, 14, 24, WHITE)
	end,
	extra = function(m)
		CAST.Dad.extra(m)
		local torso, head = m.Torso, m.Head
		both(m, "Arm", function(arm, s)
			seam(arm, 0.12, "SeamShoulder")
			seam(arm, 1.55, "SeamWrist")
		end)
		stitches(torso, V3(-0.92, -0.45, -0.53), V3(0.92, 0.1, -0.53), V3(0, 0, -1), "SeamChest")
		for i = 0, 7 do -- round the jaw, above the scarf
			local a, b = i * math.pi / 4, (i + 1) * math.pi / 4
			local p, q = V3(math.sin(a), 0, -math.cos(a)) * 0.61 - V3(0, 0.44, 0), V3(math.sin(b), 0, -math.cos(b)) * 0.61 - V3(0, 0.44, 0)
			stitches(head, p, q, ((p + q) * V3(1, 0, 1)).Unit, "SeamNeck")
		end
		for _, p in { { torso, 0.52, -0.5, rgb(112, 92, 72) }, { m["Left Leg"], 0.05, 0.15, rgb(96, 88, 104) }, { m["Right Arm"], 0.05, 0.05, rgb(128, 108, 84) } } do
			local limb, x, y, c = p[1], p[2], p[3], p[4]
			local z, r = -limb.Size.Z / 2 - 0.02, 0.27
			add(limb, V3(r * 2, r * 2, 0.03), CF(x, y, z), c, "Patch")
			for i = 0, 3 do
				local t = CFrame.Angles(0, 0, i * math.pi / 2)
				for _, k in { -0.16, 0, 0.16 } do add(limb, V3(0.04, 0.15, 0.03), CF(x, y, z - 0.015) * t * CF(k, r, 0), THREAD, "Patch") end
			end
		end
	end,
} do CAST.DadStitched[k] = v end

CAST.JunoNext = table.clone(CAST.Juno) -- Juno exactly, with cracks and the Seamstress's eye
CAST.JunoNext.cracks = true
CAST.JunoNext.faces = { "flat", "worried", "angry", "shocked", "sad", "talking", "flat_red", "sad_red" }

local function build(name, o)
	local d = Instance.new("HumanoidDescription")
	for _, k in { "Shirt", "Pants", "GraphicTShirt", "HairAccessory", "HatAccessory", "FaceAccessory", "NeckAccessory", "WaistAccessory" } do
		if o[k] then d[k] = o[k] end
	end
	for _, k in { "HeadColor", "LeftArmColor", "RightArmColor", "LeftLegColor", "RightLegColor" } do
		d[k] = (k:find("Arm") and o.arms) or (k:find("Leg") and o.legs) or o.skin
	end
	d.TorsoColor = o.torso or o.skin
	local m = Players:CreateHumanoidModelFromDescriptionAsync(d, Enum.HumanoidRigType.R6)
	local want, got = 0, 0
	for k in o do if k:find("Accessory$") then want += 1 end end
	for _, a in m:GetChildren() do if a:IsA("Accessory") then got += 1 end end
	assert(got == want, `{got} of {want} accessories loaded, run again`)
	for _, x in m:GetDescendants() do
		if x:IsA("LuaSourceContainer") then x:Destroy() end
	end
	m.Name = name
	m.PrimaryPart = m.HumanoidRootPart
	m.HumanoidRootPart.Anchored = true
	m.Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	m.Humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	if o.shirtTint then m.Shirt.Color3 = o.shirtTint end
	if o.pantsTint then m.Pants.Color3 = o.pantsTint end
	-- move and hairTint apply to the hair or hat, or to the only accessory if there is neither
	local handle
	for _, a in m:GetChildren() do
		if not a:IsA("Accessory") then continue end
		local w = a.Handle.AccessoryWeld -- welds don't solve in ServerStorage: put each piece in place, or it stays studs away until cloned into the workspace
		a.Handle.CFrame = w.Part1.CFrame * w.C1 * w.C0:Inverse()
		if (not handle or a.Handle:FindFirstChild("HairAttachment") or a.Handle:FindFirstChild("HatAttachment")) then
			handle = a.Handle
		end
	end
	if o.move then shift(m, handle, o.move) end
	if o.hairScale then handle:FindFirstChildWhichIsA("SpecialMesh").Scale *= o.hairScale end -- keeps the locks out of the chest
	if o.hairTint then handle:FindFirstChildWhichIsA("SpecialMesh").VertexColor = o.hairTint end
	drawFaces(m, o)
	if o.extra then o.extra(m) end
	if o.cracks then cracks(m, o) end
	m:ScaleTo(o.scale or 1)
	m:PivotTo(CFrame.new(0, 3 * (o.scale or 1), 0))
	assert(m:GetExtentsSize().Magnitude < 12, `{name} has a stray part: {m:GetExtentsSize()}`)
	return m
end

local folder = game.ServerStorage:FindFirstChild("Cast")
if not folder then
	folder = Instance.new("Folder")
	folder.Name = "Cast"
	folder.Parent = game.ServerStorage
end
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
		table.insert(log, name .. ": " .. (if ok then "ok" else "FAILED " .. tostring(m)))
		left -= 1
	end)
end
local t = os.clock()
while left > 0 and os.clock() - t < 90 do task.wait(0.2) end
table.sort(log)
return table.concat(log, "\n") .. (if left > 0 then `\nSTILL RUNNING: {left}` else "")
