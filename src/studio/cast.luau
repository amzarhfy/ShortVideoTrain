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
		kind, a, b, o = "line", 96, -20, { lip = THREAD }
		for i = -3, 3 do stroke(g, i * 27 - 4, y - 24 - i * i, i * 27, y - 1, i * 27 + 4, y + 22 - i * i, 11, THREAD) end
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

-- Wider, deeper torso for the big men; the joints move out to match.
local function widen(m, w, d)
	local torso = m.Torso
	torso.Size = Vector3.new(w, 2, d)
	for _, j in { "Right Shoulder", "Left Shoulder", "Right Hip", "Left Hip" } do
		local c = torso[j].C0
		local x = if j:find("Hip") then w / 2 - 0.2 else w / 2
		torso[j].C0 = CFrame.new(math.sign(c.X) * x, c.Y, 0) * c.Rotation
	end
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

local function build(name, o)
	local d = Instance.new("HumanoidDescription")
	for _, k in { "Shirt", "Pants", "GraphicTShirt", "HairAccessory", "HatAccessory", "FaceAccessory", "NeckAccessory", "WaistAccessory" } do
		if o[k] then d[k] = o[k] end
	end
	for _, k in { "HeadColor", "LeftArmColor", "RightArmColor", "LeftLegColor", "RightLegColor" } do
		d[k] = o.skin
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
	-- move and hairTint apply to the hair or hat, or to the only accessory if there is neither
	local handle
	for _, a in m:GetChildren() do
		if a:IsA("Accessory") and (not handle or a.Handle:FindFirstChild("HairAttachment") or a.Handle:FindFirstChild("HatAttachment")) then
			handle = a.Handle
		end
	end
	assert(handle, "no accessory loaded")
	if o.move then -- move the attachment, not only the weld: the Humanoid rebuilds the weld from it when the model is cloned
		local att = handle:FindFirstChildWhichIsA("Attachment")
		att.CFrame = CFrame.new(-o.move) * att.CFrame
		handle.AccessoryWeld.C0 = att.CFrame
		handle.CFrame = m.Head.CFrame * handle.AccessoryWeld.C1 * att.CFrame:Inverse()
	end
	if o.hairScale then handle:FindFirstChildWhichIsA("SpecialMesh").Scale *= o.hairScale end -- keeps the locks out of the chest
	if o.hairTint then handle:FindFirstChildWhichIsA("SpecialMesh").VertexColor = o.hairTint end
	drawFaces(m, o)
	if o.extra then o.extra(m) end
	m:PivotTo(CFrame.new(0, 3, 0))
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
