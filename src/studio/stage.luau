-- ModuleScript ReplicatedStorage.Stage. Every pose is a function of time alone, so a still in Edit equals the same frame in Play.
-- Stage.setup(shot) places the actors; Stage.step(t) poses everything t seconds in and returns the camera CFrame and FOV.
local RS = game:GetService("ReplicatedStorage")
local rad, sin, cos, clamp, noise = math.rad, math.sin, math.cos, math.clamp, math.noise
local V3 = Vector3.new

-- Degrees. Arms and legs: {forward, outward, twist}. N (head) and T (torso): {nod down, turn to own left, tilt}. y: body height offset.
-- f: studs stepped forward (or back) while moving into the pose.
local POSES = {
	idle = { RA = { 2, 5 }, LA = { 2, 5 } },
	proud = { RA = { -8, 24 }, LA = { -8, 24 }, N = { -8 }, T = { -4 } },
	hips = { RA = { 18, 42, 60 }, LA = { 18, 42, -60 }, N = { -4 } },
	shrug = { RA = { 48, 34 }, LA = { 48, 34 }, N = { 4, 0, 12 } },
	open = { RA = { 62, 62 }, LA = { 62, 62 }, N = { -10 }, T = { -6 } },
	point = { RA = { 92, 2 }, LA = { -6, 8 }, N = { 2 }, T = { 4, 12 }, f = 0.3 },
	present = { RA = { 78, 14 }, LA = { 4, 10 }, N = { 6, -8 }, T = { 6 } },
	holdup = { RA = { 155, 12 }, LA = { 6, 8 }, N = { -14, -10 } },
	wave = { RA = { 8, 128 }, LA = { -6, 14 }, N = { -6 } },
	snip = { RA = { 84, 26 }, LA = { 70, -6 }, N = { 10 } },
	behind = { RA = { -38, -6 }, LA = { -38, -6 }, T = { 10 }, N = { -6 } },
	lean = { RA = { -20, 8 }, LA = { 10, 10 }, T = { 22 }, N = { -14 } },
	knead = { RA = { 62, -6 }, LA = { 62, -6 }, T = { 14 }, N = { 20 } },
	clutch = { RA = { 78, -24 }, LA = { 78, -24 }, N = { 18 } },
	gasp = { RA = { 118, -16 }, LA = { 118, -16 }, T = { -8 }, N = { -6 }, f = -0.3 },
	lookup = { RA = { -6, 10 }, LA = { -6, 10 }, N = { -32 }, T = { -6 } },
	lookaway = { RA = { 4, 4 }, LA = { 40, -18 }, N = { 14, 52 }, T = { 4, 10 } },
	sulk = { RA = { 8, 2 }, LA = { 8, 2 }, N = { 10 }, T = { 6 } },
	yank = { RA = { 88, 4 }, LA = { -24, 14 }, T = { 8, 20 }, N = { 0, -14 }, f = 0.3 },
	step_back = { RA = { 44, 26 }, LA = { 44, 26 }, T = { -12 }, RL = { -18 }, LL = { 12 }, N = { -4 }, f = -0.5 },
	sew = { RA = { 68, -18 }, LA = { 62, -14 }, N = { 22 }, T = { 4 } },
	hold = { RA = { 62, 2 }, LA = { 62, 2 } },
	reach = { RA = { 92, 2 }, LA = { 2, 8 }, T = { 6 }, N = { 2 }, f = 0.3 },
	charm = { RA = { 104, -6 }, LA = { -40, -8 }, N = { 4 } }, -- one hand to her face, the other behind his back
	palms = { RA = { 82, -4 }, LA = { 82, -4 }, N = { 26 }, T = { 2 } },
	cheek = { LA = { 146, -24 }, RA = { 6, 6 }, N = { 8, -6, 8 } },
	plead = { RA = { 84, 12 }, LA = { 84, 12 }, T = { 10 }, N = { -6 }, f = 0.4 },
	sit = { RL = { 88, 3 }, LL = { 88, 3 }, RA = { 34, 6 }, LA = { 34, 6 }, N = { 6 } },
	cradle = { RA = { 66, 16 }, LA = { 66, 16 }, RL = { 88 }, LL = { -4 }, T = { 8 }, N = { 26 }, y = -1 },
	kneel = { RA = { 72, -10 }, LA = { 72, -10 }, RL = { 88 }, LL = { -4 }, T = { 6 }, N = { 8 }, y = -1 },
}
local LIMBS = { "RA", "LA", "RL", "LL", "N", "T" }
local JOINT = { RA = "Right Shoulder", LA = "Left Shoulder", RL = "Right Hip", LL = "Left Hip", N = "Neck", T = "RootJoint" }

local PLUMB = { Glass = true, Scarf = true, Strings = true } -- held props that hang straight down whatever the arm does

local Stage = {}
local shot, actors, folder, key
local pieces = {}
-- evening looks: a warm lamp beside the camera so faces stay readable { brightness, color }
local KEYS = { dusk = { 1.6, Color3.fromRGB(255, 196, 146) }, gloom = { 2.2, Color3.fromRGB(255, 170, 128) }, storm = { 1, Color3.fromRGB(255, 190, 170) },
	midnight = { 0.28, Color3.fromRGB(255, 190, 150) }, starry = { 0.4, Color3.fromRGB(255, 206, 190) } }

local function spring(u) -- quick move with a small overshoot, settling by u = 1
	if u <= 0 then return 0 elseif u >= 1 then return 1 end
	return 1 - math.exp(-6 * u) * cos(u * 7.5) * (1 - u)
end

-- pose change: a small wind-up the other way, then the spring. Limbs start at slightly different times, as a body does.
local WINDUP, LAG = 0.35, { N = -0.04, T = 0, RL = 0, LL = 0, RA = 0.05, LA = 0.07 }
local function swing(u)
	if u > -WINDUP and u < 0 then return -0.12 * sin(math.pi * (u / WINDUP + 1)) end
	return spring(u)
end

local function smooth(u)
	u = clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end

-- A prop standing on its own in a shot: {prop, CFrame, CFrame it slides to, when}.
local function setDressing(t)
	for _, d in shot.dressing or {} do
		if d.model then
			d.model:PivotTo(d[3] and d[2]:Lerp(d[3], smooth((t - (d[4] or 0)) / 0.5)) or d[2])
		end
	end
end

local function setFace(model, name)
	if model:FindFirstChild("Faces") and RS:FindFirstChild("Face") then require(RS.Face)(model, name) end
end

local function newBalloon(scale)
	local b = Instance.new("Part")
	b.Name, b.Size, b.Color = "Balloon", V3(1.5, 1.8, 1.5) * scale, Color3.fromRGB(214, 22, 30)
	b.Material, b.Reflectance, b.Anchored, b.CanCollide = Enum.Material.SmoothPlastic, 0.06, true, false
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = b
	local knot = Instance.new("Part")
	knot.Name, knot.Shape, knot.Size, knot.Color = "Knot", Enum.PartType.Ball, V3(0.22, 0.22, 0.22) * scale, Color3.fromRGB(160, 12, 20)
	knot.Anchored, knot.CanCollide = true, false
	knot.Parent = b
	local top, bottom = Instance.new("Attachment"), Instance.new("Attachment")
	top.Parent, bottom.Name, bottom.Parent = knot, "Hold", workspace.Terrain
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1, beam.Width0, beam.Width1 = bottom, top, 0.035, 0.035
	beam.Color, beam.LightInfluence, beam.FaceCamera, beam.Segments = ColorSequence.new(Color3.fromRGB(172, 160, 150)), 1, true, 16
	beam.Transparency = NumberSequence.new(0)
	beam.CurveSize0, beam.CurveSize1 = 0, 0
	beam.Parent = b
	b.Parent = folder
	return { part = b, mesh = mesh, knot = knot, hold = bottom, scale = scale }
end

-- Filming sets Stage.keep: every shot's actors are built once and wait under the ground, so hair and clothes are already loaded at each cut.
local function park()
	for _, a in actors do
		a.root.CFrame = CFrame.new(a.root.Position.X, -60, a.root.Position.Z)
		for _, b in a.balloons do
			b.part.Position, b.knot.Position, b.hold.WorldPosition = V3(0, -60, 0), V3(0, -60, 0), V3(0, -60, 0)
		end
	end
	for _, d in shot.dressing or {} do d.model:PivotTo(CFrame.new(0, -60, 0)) end
	if shot.fx then shot.built.fx.Parent = nil end
	if key then key.Position = V3(0, -60, 0) end
end

function Stage.clear()
	for _, a in actors or {} do
		for _, b in a.balloons do b.hold:Destroy() end
	end
	local old = workspace:FindFirstChild("Actors")
	if old then old:Destroy() end
	actors = {}
end

-- shot.sets names set pieces from ServerStorage.Sets that stand in the world only during the shots that ask for them.
local function showSets(s)
	local store = RS:FindFirstChild("Sets") or game:GetService("ServerStorage"):FindFirstChild("Sets")
	local out = workspace:FindFirstChild("Sets") or Instance.new("Folder")
	out.Name, out.Parent = "Sets", workspace
	for _, m in out:GetChildren() do
		if not table.find(s.sets or {}, m.Name) then m.Parent = nil end
	end
	for _, n in s.sets or {} do
		pieces[n] = pieces[n] or store[n]:Clone()
		pieces[n].Parent = out
	end
end

function Stage.setup(s)
	if Stage.keep then
		if shot then park() end
		shot = s
		if s.built then
			actors, folder, key = s.built.actors, s.built.folder, s.built.key
			if s.fx then s.built.fx.Parent = workspace end
			showSets(s)
			return
		end
		actors = {}
	else
		Stage.clear()
	end
	shot = s
	folder = Instance.new("Folder")
	folder.Name, folder.Parent = "Actors", workspace
	key = nil
	if KEYS[s.look] then
		key = Instance.new("Part")
		key.Name, key.Anchored, key.CanCollide, key.CastShadow, key.Transparency, key.Size = "Key", true, false, false, 1, V3(0.2, 0.2, 0.2)
		local lamp = Instance.new("SpotLight")
		lamp.Brightness, lamp.Color, lamp.Angle, lamp.Range, lamp.Shadows, lamp.Parent = KEYS[s.look][1] * (s.lamp or 1), KEYS[s.look][2], 100, 26, false, key
		key.Parent = folder
	end
	for _, d in s.dressing or {} do
		d.model = (RS:FindFirstChild("Props") or game:GetService("ServerStorage").Props)[d[1]]:Clone()
		d.model.PrimaryPart.Anchored = true
		d.model.Parent = folder
	end
	for i, spec in s.actors or {} do
		local cast = RS:FindFirstChild("Cast") or game:GetService("ServerStorage"):FindFirstChild("Cast")
		local model = (cast and cast:FindFirstChild(spec.who) or RS.StandIn):Clone() -- plain stand-in until the character exists
		local root = model:FindFirstChild("HumanoidRootPart")
		local a = { spec = spec, model = model, root = root, joints = {}, seed = i * 17.3, balloons = {}, face = nil }
		for key, name in JOINT do
			local j = model:FindFirstChild(name, true)
			if j then a.joints[key] = { j = j, pos = j.C0.Position, rot = j.C0.Rotation } end
		end
		root.Anchored = true
		local props = RS:FindFirstChild("Props") or game:GetService("ServerStorage"):FindFirstChild("Props")
		if spec.prop then
			local p = props[spec.prop]:Clone()
			local w = Instance.new("Weld")
			w.Part0, w.Part1, w.Parent = model["Right Arm"], p.PrimaryPart, p.PrimaryPart
			w.C0 = CFrame.new(0, -1.05, 0) * (spec.grip or CFrame.new())
			if PLUMB[spec.prop] then a.plumb = w end
			p.Parent = model
		end
		model.Parent = folder
		for n = 1, spec.balloons or 0 do a.balloons[n] = newBalloon((spec.big or 1) * (0.85 + 0.3 * (n * 0.618 % 1))) end
		actors[i] = a
	end
	showSets(s)
	-- shot.fx(folder, models) builds what is special to this shot and returns step(t); models are the actors in order
	if s.fx then
		local f, models = Instance.new("Folder"), {}
		f.Name, f.Parent = "Fx", if Stage.keep then workspace else folder
		for i, a in actors do models[i] = a.model end
		s.stepFx, s.fxFolder = s.fx(f, models), f
	end
	if Stage.keep then s.built = { actors = actors, folder = folder, key = key, fx = s.fxFolder } end
end

local ZERO = { 0, 0, 0 }
local function channel(pose, key, c)
	return ((POSES[pose] or POSES.idle)[key] or ZERO)[c] or 0
end

local function stepActor(a, t)
	local s = a.spec
	-- position and walk
	local at, to = s.at, s.to
	local x, z, yaw = at[1], at[2], at[3] or 0
	local baseY = s.y or 0
	local walk = 0
	if to then
		local len = s.walk or shot.length or 2
		local u = clamp(t / len, 0, 1)
		x, z = x + (to[1] - x) * u, z + (to[2] - z) * u
		walk = (u < 1) and 1 or 0
	end
	if s.turn then yaw += (s.turn - yaw) * smooth((t - (s.turnAt or 0.3)) / 0.35) end
	-- blend between up to two poses
	local A, B = s.pose or "idle", s.pose2
	local since = t - (s.when or 0.4)
	local u = B and swing(since / 0.45) or 0
	local cur = {}
	for _, key in LIMBS do
		cur[key] = {}
		for c = 1, 3 do
			local v = channel(A, key, c)
			if B then v += (channel(B, key, c) - v) * swing((since - LAG[key]) / 0.45) end
			cur[key][c] = v
		end
	end
	local y = (POSES[A] and POSES[A].y or 0) * (1 - u) + (B and POSES[B] and POSES[B].y or 0) * u
	-- life: breathing, weight shift, small head movement
	local k = t + a.seed
	local breathe = sin(k * 2.1)
	cur.T[1] += breathe * 0.8
	cur.T[3] += sin(k * 0.9) * 1.1
	cur.RA[2] += breathe * 1.4
	cur.LA[2] += breathe * 1.4
	cur.N[1] += noise(k * 0.7, a.seed) * 6
	cur.N[2] += noise(k * 0.5, a.seed + 9) * 10
	if walk > 0 then
		local w = sin(k * (s.pace or 9)) * 34
		cur.RL[1] += w
		cur.LL[1] -= w
		cur.RA[1] -= w * 0.8
		cur.LA[1] += w * 0.8
		cur.T[1] += 3
		y += math.abs(cos(k * (s.pace or 9))) * 0.14
	end
	local talking = s.talk and t >= (s.talkAt or 0) and t <= (s.talkEnd or 99)
	if talking then
		local beat = 0 -- a nod on each word as the mouth opens
		for _, iv in s.mouth or {} do
			local age = t - iv[1]
			if age > 0 and age < 0.4 then beat = math.max(beat, math.exp(-7 * age) * math.min(1, age / 0.05)) end
		end
		cur.N[1] += beat * 7 + sin(k * 5.3) * 2
		cur.T[1] += beat * 2
		cur.RA[1] += beat * 5
		cur.N[3] += sin(k * 4.1) * 3
		cur.RA[1] += sin(k * 5) * 5
		cur.LA[1] += sin(k * 4.3 + 1) * 4
	end
	if s.act == "snip" then cur.RA[1] += math.abs(sin(k * 11)) * 10 end
	if s.act == "knead" then
		local w = sin(k * 5)
		cur.RA[1] += w * 10
		cur.LA[1] -= w * 10
		cur.T[1] += math.abs(w) * 3
	end
	if s.act == "wave" then cur.RA[2] += sin(k * 9) * 16 end
	if s.look then cur.N[2] += s.look end
	-- joints: turn in the torso's own axes about the joint
	for key, j in a.joints do
		local p = cur[key]
		local side = (key == "LA" or key == "LL") and -1 or 1
		local r
		if key == "N" or key == "T" then
			r = CFrame.Angles(0, rad(p[2]), 0) * CFrame.Angles(rad(-p[1]), 0, rad(p[3]))
		else
			r = CFrame.Angles(rad(p[1]), 0, 0) * CFrame.Angles(0, 0, rad(p[2]) * side) * CFrame.Angles(0, rad(p[3]), 0)
		end
		j.j.C0 = CFrame.new(j.pos) * r * j.rot
	end
	if a.plumb then a.plumb.C0 = CFrame.new(0, -1.05, 0) * CFrame.Angles(rad(-cur.RA[1]), 0, 0) end
	local step = B and ((POSES[B] or ZERO).f or 0) * u or 0
	a.root.CFrame = CFrame.new(x, baseY + 3 + y, z) * CFrame.Angles(0, rad(180 + yaw), 0) * CFrame.new(0, 0, -step)
	-- face
	local face, open = s.face, false
	if s.face2 and t >= (s.faceAt or s.when or 0.4) then face = s.face2 end
	if talking and s.mouth then
		for _, iv in s.mouth do
			if t >= iv[1] and t < iv[2] then open = true break end
		end
	end
	if face then -- each expression has a _talk and a _blink version
		if open then face ..= "_talk" elseif (k * 0.31) % 1 < 0.04 then face ..= "_blink" end
	end
	if face and face ~= a.face then
		a.face = face
		setFace(a.model, face)
	end
	-- balloons: sunflower spread above the head, each swaying on its own
	local head = V3(x, baseY + 5 + y, z)
	for n, b in a.balloons do
		local born = (n == #a.balloons and s.balloonAt) or -9
		local g = clamp((t - born) / 0.55, 0, 1)
		local grow = spring(g)
		local ang, r = n * 2.39996, 0.75 * math.sqrt(n - 1) * (s.spread or 1)
		local rise = (s.height or 3.2) + 0.55 * math.sqrt(n - 1) + (n * 0.37 % 1) * 0.9
		local sway = V3(noise(k * 0.45, n, 1), noise(k * 0.5, n, 2) * 0.5, noise(k * 0.4, n, 3)) * 0.7
		local pos = head + V3(cos(ang) * r + (s.offset or 0), 0.3 + rise * (0.25 + 0.75 * smooth(g)), sin(ang) * r - 0.9) + sway
		if s.leave and t > s.leave then pos += V3(0, (t - s.leave) ^ 1.5 * 4, -(t - s.leave) * 3) end
		b.part.CFrame = CFrame.new(pos) * CFrame.Angles(sway.Z * 0.25, n, -sway.X * 0.25)
		b.mesh.Scale = V3(1, 1, 1) * math.max(0.02, grow)
		b.knot.Position = pos - V3(0, 0.95 * b.scale * grow, 0)
		b.hold.WorldPosition = s.leave and t > s.leave and b.knot.Position - V3(0.2, 2.2, 0) or head - V3(0, 0.35, 0.3)
		b.part.Transparency = t < born and 1 or 0
		b.knot.Transparency = b.part.Transparency
		b.part.Beam.Enabled = t >= born
	end
end

function Stage.step(t)
	setDressing(t)
	for _, a in actors do stepActor(a, t) end
	if shot.stepFx then shot.stepFx(t) end
	local c = shot.cam
	local u = smooth(t / (shot.length or 2))
	local eye, look = c.from:Lerp(c.to or c.from, u), c.look:Lerp(c.lookTo or c.look, u)
	local s = (c.shake or 1) * 0.02
	eye += V3(noise(t * 0.9, 1), noise(t * 0.8, 2), 0) * s * 3
	look += V3(noise(t * 1.1, 3), noise(t, 4), 0) * s * 2
	if key then key.CFrame = CFrame.lookAt((CFrame.lookAt(eye, look) * CFrame.new(-3, 2, 0)).Position, look) end
	return CFrame.lookAt(eye, look) * CFrame.Angles(0, 0, rad(c.roll or 0)), (c.fov or 40) + ((c.fovTo or c.fov or 40) - (c.fov or 40)) * u
end

return Stage
