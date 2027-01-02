-- ModuleScript ReplicatedStorage.Stage for episode 101: people whose elbows and knees bend, and hands that reach real things.
-- Everything is a function of time alone, so a still in Edit equals the same frame in Play.
--
-- A shot in scene101.luau. Times are story seconds: write them for a shot of `len` seconds, and the stage stretches them to the
-- real length once the voices exist. Only the mouths follow real time.
-- scene[n] = {
--   look = "cosy", len = 2.6, sets = { "101_NellRoom" },
--   tone = { sat = -1, contrast = 0, bright = 0, tint = Color3 }          or function(t) returning that; extra colour, on top of the look
--   lamp = 1, lampColor = Color3                                          the soft light beside the camera (0 = none)
--   rim = 1                                                               strength of the blue light behind Tavi's hair; always there in cosy and starry
--   cam = { { 0, from, look, fov, roll }, { 1.2, from, look, fov }, { 1.4, from, look, fov, cut = true } }, shake = 1
--         the camera arrives at each entry at its time; cut = jumps there; ease = "linear" | "in" | "out" | "smooth" (usual)
--   actors = { {
--     who = "Nell", at = { x, y, z, turn },        feet on the floor at y; turn 0 faces +Z, positive turns to +X
--     seat = 1.5,                                  height above y of what they sit or lie on (sit and lie poses)
--     pose = "idle", face = "smile", look = nil,   how they start
--     keys = { { t, pose = "think", dur = 0.45, face = "shy", look = X }, ... }
--         pose: a name below or a table like those; part = { RS = {..} } changes only those joints and keeps the rest
--         look: a Vector3, "cam", { turn, nod } in degrees, a function(t) returning a Vector3, or false (straight ahead)
--         seat = 0: another height to sit or lie on from now on
--         soft = true: an even, calm change instead of the small wind-up and overshoot
--     moves = { { t0, t1, { x, y, z, turn }, gait = "walk" | "run" | "tiptoe" | "slide", hop = 2, ease = ... }, ... }
--         without a turn, a walking person turns where they go. hop = height of the jump
--     hold = { R = "PhoneN101" } or { R = { "PhoneN101", from = 0, to = 1.2, grip = CFrame } }    a prop in the right or left hand;
--         the usual grip suits phones, spoons, umbrellas and everything that stands on a level hand
--     reach = { { "R", t0, t1, target }, ... }     hand goes to a Vector3 or function(t, api) -> Vector3; `over` = seconds to get there
--     act = { { "type", t0, t1, size, speed }, ... }   small repeated movements, see ACTS
--     talk = true                                  the mouth follows the voice
--     hide = { t0, t1 }                            not there between these times
--   } },
--   fx = function(folder, models, api) ... return function(t) ... end end
-- }
-- api: screen(part, name, options) draws on a phone (phone101.luau) and fx(kind, options) makes an effect (skies101.luau); both return step(t).
--   set(name) the set standing in the world; prop(name) a copy of a prop, anchored, in `folder`; held(i, "R") the prop actor i holds;
--   hand(i, "R") and head(i) CFrames now; ease(t, a, b) 0 to 1; spring(t, a, dur); lerp(a, b, u);
--   move(thing, CFrame), turn(thing, pivot CFrame, angles CFrame), show(thing, yes), home(thing): changes to a set that are undone by
--   themselves when the next shot starts. Any other change to a set (Color, Enabled, Text, its own Moves) is taken back too. So change a set ONLY inside
--   function(t), never while setting up: what is done there is gone before the first picture.
local RS, SS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")
local rad, sin, cos, clamp, noise, pi = math.rad, math.sin, math.cos, math.clamp, math.noise, math.pi
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles

-- Degrees. RS LS shoulders {forward, outward, twist}; RE LE elbow bend; RW LW wrists; RH LH hips {forward, outward, twist}; RK LK knee bend;
-- N neck {nod down, turn to own left, tilt}; W waist {lean forward, turn, tilt}; B whole body {pitch forward, turn, roll}.
-- y: higher or lower in studs (feet stay on the floor when they stand); base: "sit" or "lie" on `seat`; f: a step forward.
local SIT = { { 88, 4 }, { 88, 4 } }
local POSES = {
	idle = { RS = { 3, 5 }, LS = { 3, 5 }, RE = 12, LE = 12 },
	droop = { RS = { 6, 2 }, LS = { 6, 2 }, RE = 8, LE = 8, N = { 20 }, W = { 10 } },
	proud = { RS = { -12, 16 }, LS = { -12, 16 }, RE = 20, LE = 20, N = { -10 }, W = { -6 } },
	hips = { RS = { -18, 46, 30 }, LS = { -18, 46, -30 }, RE = 96, LE = 96 },
	phone = { RS = { 34, -4 }, RE = 104, LS = { 6, 5 }, LE = 18, N = { 14 } },           -- reads a phone in the right hand
	phone2 = { RS = { 38, -12 }, RE = 96, LS = { 38, -12 }, LE = 96, N = { 16 } },        -- both hands round it
	show = { RS = { 84, 2 }, RE = 20, LS = { 4, 6 }, LE = 14, N = { 2 } },                -- holds it out, for a video call
	ear = { RS = { 62, 34, 20 }, RE = 138, LS = { 4, 6 }, LE = 16, N = { 0, 0, -10 } },   -- phone at the ear
	wave = { RS = { 20, 112 }, RE = 48, LS = { 4, 6 }, LE = 14, N = { 0, 0, -6 } },
	wave2 = { LS = { 20, 112 }, LE = 48, RS = { 84, 2 }, RE = 24, N = { 0, 0, 6 } },      -- waves with the left, phone in the right
	type = { RS = { 44, -14 }, RE = 88, LS = { 36, -12 }, LE = 84, N = { 20 }, W = { 4 } },
	knuckles = { RS = { 72, -30 }, RE = 74, LS = { 72, -30 }, LE = 74, W = { -6 }, N = { -4 } },
	throw = { RS = { 120, 30 }, RE = 20, LS = { -10, 20 }, LE = 20, W = { -4, -16 } },
	gasp = { RS = { 60, -14 }, RE = 130, LS = { 60, -14 }, LE = 130, W = { -8 }, N = { -6 }, f = -0.3 },
	shy = { RS = { 30, -14 }, RE = 112, LS = { 30, -14 }, LE = 112, N = { 12, 14, 6 }, W = { 4 } },
	cheek = { RS = { 52, -12 }, RE = 138, LS = { 4, 5 }, LE = 14, N = { 6, 0, 8 } },
	glasses = { RS = { 66, -16 }, RE = 132, LS = { 4, 5 }, LE = 14, N = { 4 } },          -- pushes up his glasses
	wipe = { RS = { 74, -20 }, RE = 130, LS = { 4, 5 }, LE = 14, N = { 18 } },
	heart = { RS = { 40, -34 }, RE = 112, LS = { -4, 6 }, LE = 12, N = { -6 }, W = { -4 } }, -- hand on the heart
	up = { RS = { 168, 8 }, RE = 10, LS = { 168, 8 }, LE = 10, N = { -16 }, W = { -4 } },  -- both arms in the air
	holdup = { RS = { 150, 6 }, RE = 12, LS = { 4, 8 }, LE = 14, N = { -14 } },
	shrug = { RS = { 20, 24 }, RE = 92, LS = { 20, 24 }, LE = 92, N = { 4, 0, 12 } },
	point = { RS = { 90, 0 }, RE = 4, LS = { -4, 8 }, LE = 12, f = 0.3 },
	clap = { RS = { 62, -18 }, RE = 62, LS = { 62, -18 }, LE = 62 },
	cross = { RS = { 46, -30 }, RE = 104, LS = { 46, -30 }, LE = 104, N = { 2 } },
	lean_in = { RS = { 40, -6 }, RE = 90, LS = { -14, 10 }, LE = 20, W = { 26 }, N = { -12 } },
	scream = { RS = { 70, 20 }, RE = 140, LS = { 70, 20 }, LE = 140, W = { -10 }, N = { -16 } },
	laugh = { RS = { 34, -26 }, RE = 100, LS = { 34, -26 }, LE = 100, W = { 18 }, N = { -14 } },
	umbrella = { RS = { 62, 2 }, RE = 74, LS = { 4, 6 }, LE = 14 },
	crouch = { RS = { 40, 0 }, RE = 50, LS = { 40, 0 }, LE = 50, W = { 16 }, N = { 4 }, y = -0.9 },
	fall = { RS = { 120, 50 }, RE = 30, LS = { 120, 50 }, LE = 30, RH = { 50, 8 }, LH = { 30, 8 }, RK = 40, LK = 60, W = { -10 } },
	dive = { RS = { 170, 4 }, RE = 8, LS = { 170, 4 }, LE = 8, RH = { -10 }, LH = { -16 }, RK = 20, LK = 34, B = { 74 }, N = { -30 } },
	-- sitting (on `seat`)
	sit = { base = "sit", RH = SIT[1], LH = SIT[2], RK = 88, LK = 88, RS = { 26, 2 }, LS = { 26, 2 }, RE = 50, LE = 50 },
	sit_desk = { base = "sit", RH = SIT[1], LH = SIT[2], RK = 88, LK = 88, RS = { 54, -6 }, LS = { 54, -6 }, RE = 50, LE = 50, W = { 10 }, N = { 16 } },
	sit_phone = { base = "sit", RH = SIT[1], LH = SIT[2], RK = 88, LK = 88, RS = { 40, -8 }, RE = 96, LS = { 24, 2 }, LE = 54, N = { 16 } },
	sit_show = { base = "sit", RH = SIT[1], LH = SIT[2], RK = 88, LK = 88, RS = { 80, 0 }, RE = 28, LS = { 24, 2 }, LE = 54, N = { 2 } },
	sit_floor = { base = "sit", RH = { 86, 8 }, LH = { 86, 8 }, RK = 6, LK = 6, RS = { 40, -8 }, RE = 96, LS = { 10, 10 }, LE = 20, N = { 14 }, W = { -4 } }, -- legs stretched out, back against a wall
	sit_knees = { base = "sit", RH = { 128, 4 }, LH = { 128, 4 }, RK = 118, LK = 118, RS = { 62, -8 }, RE = 70, LS = { 62, -8 }, LE = 70, N = { 12 } }, -- knees pulled up
	sit_eat = { base = "sit", RH = SIT[1], LH = SIT[2], RK = 88, LK = 88, RS = { 50, -12 }, RE = 104, LS = { 40, -6 }, LE = 70, W = { 12 }, N = { 12 } },
	-- lying (on `seat`), head away from where they face
	lie = { base = "lie", B = { -90 }, RS = { 4, 10 }, LS = { 4, 10 }, RE = 14, LE = 14 },
	lie_phone = { base = "lie", B = { -90 }, RS = { 76, -10 }, RE = 50, LS = { 76, -10 }, LE = 50, N = { 10 }, RK = 40, RH = { 30 } },
	lie_front = { base = "lie", B = { 90 }, RS = { 150, 10 }, RE = 50, LS = { 150, 10 }, LE = 50, N = { -50 }, RK = 60, LK = 30, W = { -16 } }, -- on the belly, on the elbows
	lie_sleep = { base = "lie", B = { -90 }, RS = { 20, 4 }, RE = 90, LS = { 6, 8 }, LE = 30, N = { 4, 26 } },
}
local JOINT = { RS = "RightShoulder", LS = "LeftShoulder", RE = "RightElbow", LE = "LeftElbow", RW = "RightWrist", LW = "LeftWrist", RH = "RightHip", LH = "LeftHip",
	RK = "RightKnee", LK = "LeftKnee", RA = "RightAnkle", LA = "LeftAnkle", N = "Neck", W = "Waist" }
local PARTS = { "RS", "LS", "RE", "LE", "RW", "LW", "RH", "LH", "RK", "LK", "RA", "LA", "N", "W", "B" }
local LAG = { N = -0.05, B = -0.02, W = 0, RS = 0.04, LS = 0.07, RE = 0.08, LE = 0.11, RW = 0.12, LW = 0.14 } -- the head leads, the hands follow

-- Small repeated movements: f(c, k, size, w): c = the joints now, k = seconds since it began, w = 0 to 1, fading in and out
local ACTS = {
	type = function(c, k, s, w) c.RE[1] += (math.max(0, sin(k * 15)) * 7 + noise(k * 3, 1) * 5) * s * w c.LE[1] += (math.max(0, sin(k * 13 + 2)) * 7) * s * w end,
	wave = function(c, k, s, w) c.RE[1] += 0 c.RS[2] += sin(k * 11) * 15 * s * w c.N[3] += sin(k * 5.5) * 3 * s * w end,
	wave_left = function(c, k, s, w) c.LS[2] += sin(k * 11) * 15 * s * w c.N[3] += sin(k * 5.5) * 3 * s * w end,
	clap = function(c, k, s, w) local a = math.abs(sin(k * 9)) * 24 * s * w c.RS[2] += a c.LS[2] += a end,
	laugh = function(c, k, s, w) local a = sin(k * 19) * 4 * s * w c.W[1] += a c.N[1] -= a * 1.4 c.RS[1] += a c.LS[1] += a end,
	sob = function(c, k, s, w) local a = math.max(0, sin(k * 8)) * 4 * s * w c.W[1] += a c.N[1] += a end,
	nod = function(c, k, s, w) c.N[1] += math.max(0, sin(k * 8)) * 13 * s * w end,
	no = function(c, k, s, w) c.N[2] += sin(k * 8) * 20 * s * w end,
	shiver = function(c, k, s, w) local a = sin(k * 44) * 2 * s * w c.W[3] += a c.N[3] -= a c.RS[2] += a c.LS[2] += a end,
	write = function(c, k, s, w) c.RE[1] += sin(k * 16) * 4 * s * w c.RS[3] += sin(k * 9) * 8 * s * w end,
	eat = function(c, k, s, w) local a = math.max(0, sin(k * 5)) c.RE[1] += a * 26 * s * w c.N[1] += a * 8 * s * w end,
	stir = function(c, k, s, w) c.RS[1] += sin(k * 6) * 7 * s * w c.RS[2] += cos(k * 6) * 7 * s * w end,
	kick = function(c, k, s, w) c.RK[1] += sin(k * 8) * 24 * s * w c.LK[1] -= sin(k * 8) * 24 * s * w end, -- legs, sitting or lying
	sway = function(c, k, s, w) c.W[3] += sin(k * 3.2) * 7 * s * w c.N[3] -= sin(k * 3.2) * 6 * s * w end,
	dance = function(c, k, s, w)
		local b = sin(k * 7)
		c.W[3] += b * 9 * s * w c.W[2] += sin(k * 3.5) * 16 * s * w c.N[3] -= b * 9 * s * w
		c.RS[1] += math.abs(b) * 20 * s * w c.LS[1] += math.abs(cos(k * 7)) * 20 * s * w
		c.RH[1] += math.max(0, b) * 30 * s * w c.RK[1] += math.max(0, b) * 50 * s * w
		c.LH[1] += math.max(0, -b) * 30 * s * w c.LK[1] += math.max(0, -b) * 50 * s * w
	end,
}
-- swing of the thighs, bend of the knees, studs for each step, lean, elbows, arm swing
local GAIT = { walk = { 25, 40, 1.9, 3, 22, 24 }, run = { 46, 88, 3.4, 13, 84, 44 }, tiptoe = { 17, 52, 1.1, 10, 66, 8 } }

-- the soft light beside the camera { brightness, color }
local KEYS = { cosy = { 0.5, Color3.fromRGB(255, 208, 170) }, starry = { 0.5, Color3.fromRGB(255, 212, 190) }, dusk = { 1.2, Color3.fromRGB(255, 200, 156) },
	seadusk = { 1.2, Color3.fromRGB(255, 200, 156) }, rain = { 0.35, Color3.fromRGB(255, 226, 206) }, day = { 0.25, Color3.fromRGB(255, 236, 214) }, office = { 0.35, Color3.fromRGB(255, 230, 204) } }

local Stage = {}
local shot, actors, folder, key, tone, shownSets
local pieces, touched = {}, {}

local function smooth(u)
	u = clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end
local EASE = { smooth = smooth, linear = function(u) return clamp(u, 0, 1) end, ["in"] = function(u) return clamp(u, 0, 1) ^ 2 end, out = function(u) return 1 - (1 - clamp(u, 0, 1)) ^ 2 end }
local function spring(u) -- quick, with a small overshoot, settled by u = 1
	if u <= 0 then return 0 elseif u >= 1 then return 1 end
	return 1 - math.exp(-6 * u) * cos(u * 7.5) * (1 - u)
end
local function swing(u) -- a small wind-up the other way, then the spring
	if u > -0.35 and u < 0 then return -0.1 * sin(pi * (u / 0.35 + 1)) end
	return spring(u)
end
local function store(name) return RS:FindFirstChild(name) or SS:FindFirstChild(name) end

---------------------------------------------------------------- changes to sets, undone at the next shot
local function pivot(x, cf) if x:IsA("Model") then x:PivotTo(cf) else x.CFrame = cf end end
local function remember(x)
	if not touched[x] then touched[x] = { cf = if x:IsA("PVInstance") then x:GetPivot() else nil, parent = x.Parent } end
	return touched[x]
end
local function restore()
	for x, o in touched do
		if x.Parent ~= o.parent then x.Parent = o.parent end
		if o.cf then x:PivotTo(o.cf) end
	end
	touched = {}
end
local homes = setmetatable({}, { __mode = "k" })
local api = { ease = function(t, a, b) return smooth((t - a) / (b - a)) end, spring = function(t, a, dur) return spring((t - a) / (dur or 0.5)) end,
	lerp = function(a, b, u) return if type(a) == "number" then a + (b - a) * u else a:Lerp(b, u) end }
function api.set(name) return pieces[name] end
function api.home(x)
	homes[x] = homes[x] or x:GetPivot()
	return homes[x]
end
function api.move(x, cf) api.home(x) remember(x) pivot(x, cf) end
function api.turn(x, hinge, angles) api.move(x, hinge * angles * hinge:ToObjectSpace(api.home(x))) end
function api.show(x, yes)
	local o = remember(x)
	local p = if yes then o.parent else nil
	if x.Parent ~= p then x.Parent = p end
end

---------------------------------------------------------------- setting up
local function setFace(model, name)
	if model:FindFirstChild("Faces") then require(RS.Face)(model, name) end
end
-- People wait under the ground: clothes taken out of the world need several frames to come back. For the same reason held props are not
-- put inside the person.
local function park()
	for _, a in actors do a.root.CFrame = CF(a.root.Position.X, -80, a.root.Position.Z) end
	if key then key.Position = V3(0, -80, 0) end
	for _, a in actors do if a.rim then a.rim.Position = V3(0, -80, 0) end end
	if shot.fx and shot.built then shot.built.fx.Parent = nil end
end
function Stage.clear()
	restore()
	local old = workspace:FindFirstChild("Actors")
	if old then old:Destroy() end
	actors = {}
end
-- A set is shared by many shots. Whatever a shot did to it (moved, hid, lit, recoloured, wrote on it) is taken back before the next one.
local SAVED = { BasePart = { "CFrame", "Size", "Color", "Material", "Transparency" }, Light = { "Enabled", "Brightness", "Color" }, SurfaceGui = { "Enabled" },
	GuiObject = { "Position", "Size", "Rotation", "Visible", "BackgroundTransparency", "BackgroundColor3" }, TextLabel = { "Text", "TextTransparency", "TextColor3" } }
local asBuilt = {}
local function remembered(set)
	local list = {}
	for _, d in set:GetDescendants() do
		for class, names in SAVED do
			if d:IsA(class) then
				local v = { d, names }
				for i, n in names do v[i + 2] = d[n] end
				table.insert(list, v)
			end
		end
		if d:IsA("Model") and not d.PrimaryPart then table.insert(list, { d, { "WorldPivot" }, d.WorldPivot }) end
	end
	return list
end
local function takeBack(set)
	for _, v in asBuilt[set] do
		for i, n in v[2] do if v[1][n] ~= v[i + 2] then v[1][n] = v[i + 2] end end
	end
	local m = set:FindFirstChild("Moves")
	if m then require(m).forget() end
end
local function showSets(s)
	local lib, out = store("Sets"), workspace:FindFirstChild("Sets") or Instance.new("Folder")
	out.Name, out.Parent = "Sets", workspace
	for _, m in out:GetChildren() do if not table.find(s.sets or {}, m.Name) then m.Parent = nil end end
	for _, n in s.sets or {} do
		pieces[n] = pieces[n] or assert(lib:FindFirstChild(n), "no set called " .. n):Clone()
		pieces[n].Parent = out
		if asBuilt[pieces[n]] then takeBack(pieces[n]) else asBuilt[pieces[n]] = remembered(pieces[n]) end
	end
end
local STAND = CF(0, 0, -0.52) * ANG(-pi / 2, 0, 0) -- things that stand on a level hand
local GRIP = { Potato101 = STAND, NoodleBowl101 = STAND, PiggyBank101 = STAND, Cushion101 = STAND }
local function giveProp(a, side, h)
	local name = if type(h) == "table" then h[1] else h
	local p = assert(store("Props"):FindFirstChild(name), "no prop called " .. name):Clone()
	local arm = a.model[if side == "R" then "RightHand" else "LeftHand"]
	local w = Instance.new("Weld")
	w.Part0, w.Part1, w.C0, w.Parent = arm, p.PrimaryPart, type(h) == "table" and h.grip or GRIP[name] or CF(0, -0.16, 0), p.PrimaryPart
	for _, d in p:GetDescendants() do if d:IsA("BasePart") then d.Anchored = false end end
	p.Parent = folder
	a.props[side] = { model = p, from = type(h) == "table" and h.from or -99, to = type(h) == "table" and h.to or 999 }
end
local function applyTone(t)
	local o = shot.tone
	if type(o) == "function" then o = o(t) end
	o = o or {}
	tone.Saturation, tone.Contrast, tone.Brightness, tone.TintColor = o.sat or 0, o.contrast or 0, o.bright or 0, o.tint or Color3.new(1, 1, 1)
end

function Stage.setup(s)
	if not s.len then s.len = s.length or 2 end
	local cam = workspace.CurrentCamera
	tone = cam:FindFirstChild("Tone") or Instance.new("ColorCorrectionEffect")
	tone.Name, tone.Parent = "Tone", cam
	if Stage.keep then
		if shot then park() else -- filming: the other episodes' places only cost time
			for _, n in { "Town", "Interiors", "Legend", "Shop", "Bridge", "Roof" } do if workspace:FindFirstChild(n) then workspace[n]:Destroy() end end
		end
		restore()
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
	showSets(s)
	folder = Instance.new("Folder")
	folder.Name, folder.Parent = "Actors", workspace
	local k = KEYS[s.look]
	key = nil
	if k and s.lamp ~= 0 then
		key = Instance.new("Part")
		key.Name, key.Anchored, key.CanCollide, key.CastShadow, key.Transparency, key.Size = "Key", true, false, false, 1, V3(0.2, 0.2, 0.2)
		local lamp = Instance.new("SpotLight")
		lamp.Brightness, lamp.Color, lamp.Angle, lamp.Range, lamp.Shadows, lamp.Parent = k[1] * (s.lamp or 1), s.lampColor or k[2], 100, 30, false, key
		key.Parent = folder
	end
	for i, spec in s.actors or {} do
		local model = assert(store("Cast"):FindFirstChild(spec.who), "nobody called " .. spec.who):Clone()
		local a = { spec = spec, model = model, root = model.HumanoidRootPart, joints = {}, seed = i * 17.3, props = {}, hand = {} }
		for id, name in JOINT do
			local j = model:FindFirstChild(name, true)
			a.joints[id] = { j = j, c0 = j.C0.Position, c1 = j.C1:Inverse(), rot = j.C0.Rotation }
		end
		local r = model:FindFirstChild("Root", true)
		a.hip = r.C0 * r.C1:Inverse()
		a.high = model.Humanoid.HipHeight + a.root.Size.Y / 2      -- root above the floor, standing
		a.up = -(a.hip * CF(a.joints.RH.c0)).Y                     -- hip joint below the root
		a.thigh = -(a.joints.RH.c1.Position.Y + a.joints.RK.c0.Y)  -- hip to knee, knee to ankle
		a.shin = -(a.joints.RK.c1.Position.Y + a.joints.RA.c0.Y)
		a.foot = a.high - a.up - a.thigh - a.shin                  -- ankle above the floor
		a.thick = model.RightUpperLeg.Size.Z / 2
		a.root.Anchored = true
		for side, h in spec.hold or {} do giveProp(a, side, h) end
		if spec.who == "Tavi" and (s.rim or s.look == "cosy" or s.look == "starry") then -- a light behind him, or his black hair is one dark shape at night
			a.rim = Instance.new("Part")
			a.rim.Name, a.rim.Anchored, a.rim.CanCollide, a.rim.CastShadow, a.rim.Transparency, a.rim.Size = "Rim", true, false, false, 1, V3(0.2, 0.2, 0.2)
			local lamp = Instance.new("SpotLight")
			lamp.Brightness, lamp.Color, lamp.Angle, lamp.Range, lamp.Shadows, lamp.Parent = 4.5 * (s.rim or 1), Color3.fromRGB(150, 176, 255), 75, 7, false, a.rim
			a.rim.Parent = folder
		end
		model.Parent = folder
		actors[i] = a
	end
	if s.fx then
		local f, models = Instance.new("Folder"), {}
		f.Name, f.Parent = "Fx", if Stage.keep then workspace else folder
		for i, a in actors do models[i] = a.model end
		s.fxFolder = f
		s.stepFx = s.fx(f, models, api)
		for _, n in s.sets or {} do takeBack(pieces[n]) end -- so that a still shows the same as the film, where the set-up runs only once
	end
	if Stage.keep then s.built = { actors = actors, folder = folder, key = key, fx = s.fxFolder } end
end
function api.prop(name)
	local p = assert(store("Props"):FindFirstChild(name), "no prop called " .. name):Clone()
	p.PrimaryPart.Anchored = true
	p.Parent = shot.fxFolder
	return p
end
-- Edit keeps the first version of a module it has required, so stills use a fresh copy
local fresh = {}
local function module(name)
	if game:GetService("RunService"):IsRunning() then return require(RS[name]) end
	if not fresh[name] then
		local c = RS[name]:Clone()
		c.Parent = RS
		fresh[name] = require(c)
		c:Destroy()
	end
	return fresh[name]
end
function api.screen(part, name, options)
	if part:IsDescendantOf(workspace.Sets) then -- a screen in a set is shared by shots, so each shot lays its own glass on it
		part = part:Clone()
		part:ClearAllChildren()
		part.CFrame *= CF(0, 0, 0.02)
		part.Parent = shot.fxFolder
	end
	return module("Screen101")(part, name, options) or function() end
end
function api.fx(kind, options, where) return module("FX101")[kind](where or shot.fxFolder, options) end
function api.held(i, side) return actors[i].props[side].model end
function api.hand(i, side) return actors[i].hand[side] end
function api.head(i) return actors[i].headCF end

---------------------------------------------------------------- moving
local function axes(id, p) -- a joint's turn, from its angles in degrees
	local side = (id:sub(1, 1) == "L") and -1 or 1
	local kind = id:sub(2, 2)
	if id == "N" or id == "W" then return ANG(0, rad(p[2]), 0) * ANG(rad(-p[1]), 0, rad(p[3])) end
	if kind == "E" then return ANG(rad(p[1]), 0, 0) end
	if kind == "K" then return ANG(rad(-p[1]), 0, 0) end
	if kind == "A" then return ANG(rad(p[1]), 0, 0) end
	return ANG(rad(p[1]), 0, 0) * ANG(0, 0, rad(p[2]) * side) * ANG(0, rad(p[3]), 0)
end
local function poseOf(x) return if type(x) == "table" then x else assert(POSES[x], "no pose called " .. tostring(x)) end
local function value(pose, id, c)
	local v = pose[id]
	if v == nil then return 0 end
	return if type(v) == "number" then (c == 1 and v or 0) else v[c] or 0
end
local function height(a, pose, seat) -- of the root above the actor's floor
	seat = seat or a.spec.seat or 1.5
	local h = if pose.base == "sit" then seat + a.thick + a.up elseif pose.base == "lie" then seat + 0.55 else a.high
	return h + (pose.y or 0)
end
local function aim(a, torso, at) -- turn and nod that make the head face a point
	local p = (torso * CF(a.joints.N.c0)):PointToObjectSpace(at) - V3(0, 0.55, 0)
	return clamp(math.deg(math.atan2(-p.X, -p.Z)), -75, 75), clamp(-math.deg(math.atan2(p.Y, math.sqrt(p.X ^ 2 + p.Z ^ 2))), -45, 50)
end

-- where the feet are at t, and how far along which gait
local function travel(a, t)
	local s = a.spec
	local x, y, z, yaw = s.at[1], s.at[2], s.at[3], s.at[4] or 0
	local gait, phase, weight, hop, lean = nil, 0, 0, 0, 0
	for _, m in s.moves or {} do
		if t < m[1] then break end
		local to, u = m[3], (EASE[m.ease or (m.gait and m.gait ~= "slide" and "linear" or "smooth")])((t - m[1]) / math.max(0.01, m[2] - m[1]))
		local dx, dz = to[1] - x, to[3] - z
		local far = math.sqrt(dx * dx + dz * dz)
		local turn = to[4] or (GAIT[m.gait] and far > 0.1 and math.deg(math.atan2(dx, dz))) or yaw
		local d = (turn - yaw + 180) % 360 - 180
		local quick = GAIT[m.gait] and not to[4]
		yaw += d * smooth(if quick then (t - m[1]) / 0.25 else u)
		hop = (m.hop or 0) * 4 * u * (1 - u)
		x, y, z = x + dx * u, y + (to[2] - y) * u, z + dz * u
		if GAIT[m.gait] then
			weight = smooth((t - m[1]) / 0.12) * smooth((m[2] - t) / 0.12)
			gait, phase = GAIT[m.gait], pi * far * u / (GAIT[m.gait][3] * (m.stride or 1))
		else
			weight = 0
		end
	end
	return V3(x, y + hop, z), yaw, gait, phase, weight, hop
end

-- bend of elbow and turn of shoulder that put the palm on a point, staying close to the pose's own arm
local function reachArm(a, side, torso, rot, target)
	local S, E = a.joints[side .. "S"], a.joints[side .. "E"]
	local W = a.joints[side .. "W"]
	local v1 = S.c1.Position + E.c0                                 -- shoulder to elbow
	local fore = -(E.c1.Position.Y + W.c0.Y + W.c1.Position.Y) + 0.1 -- elbow to palm
	local base = torso * CF(S.c0)
	local want = base:PointToObjectSpace(target)
	local d = math.max(want.Magnitude, 0.4)
	local function tip(b) return v1 + V3(0, -fore * cos(b), -fore * sin(b)) end
	local lo, hi = rad(2), rad(150) -- the palm gets closer as the elbow bends
	for _ = 1, 18 do
		local mid = (lo + hi) / 2
		if tip(mid).Magnitude > d then lo = mid else hi = mid end
	end
	local now, dir = (rot * tip(lo)).Unit, want.Unit
	local axis, angle = now:Cross(dir), math.acos(clamp(now:Dot(dir), -1, 1))
	return (if axis.Magnitude > 1e-4 then CFrame.fromAxisAngle(axis.Unit, angle) else CF()) * rot, math.deg(lo)
end

local function stepActor(a, t, real)
	local s = a.spec
	local k = t + a.seed
	local pos, yaw, gait, phase, going, hop = travel(a, t)
	-- poses, one after the other
	local cur, first = {}, poseOf(s.pose or "idle")
	for _, id in PARTS do cur[id] = { value(first, id, 1), value(first, id, 2), value(first, id, 3) } end
	local h, step = height(a, first), first.f or 0
	local stands = if first.base then 0 else 1
	for _, e in s.keys or {} do
		local p = e.pose and poseOf(e.pose) or e.part
		if p then
			local dur, wave = e.dur or 0.45, if e.soft then smooth else swing
			for _, id in PARTS do
				if e.pose or p[id] ~= nil then
					local u = wave((t - e[1] - (LAG[id] or 0)) / dur)
					for c = 1, 3 do cur[id][c] += (value(p, id, c) - cur[id][c]) * u end
				end
			end
			if e.pose or p.y then
				local u = smooth((t - e[1]) / dur)
				h += ((if e.pose then height(a, p, e.seat) else a.high + p.y) - h) * u
				stands += ((if p.base then 0 else 1) - stands) * u
			end
			step += ((p.f or 0) - step) * smooth((t - e[1]) / dur)
		end
	end
	-- walking
	if gait and going > 0 then
		local w, q = going, sin(phase)
		local lift = cos(phase)
		cur.RH[1] += gait[1] * q * w
		cur.LH[1] -= gait[1] * q * w
		cur.RK[1] += (6 + gait[2] * math.max(0, lift) ^ 1.5) * w
		cur.LK[1] += (6 + gait[2] * math.max(0, -lift) ^ 1.5) * w
		if not s.armsFree then
			local free = { R = not (s.hold and s.hold.R), L = not (s.hold and s.hold.L) }
			if free.R then cur.RS[1] -= gait[6] * q * w cur.RE[1] += (gait[5] - cur.RE[1]) * w end
			if free.L then cur.LS[1] += gait[6] * q * w cur.LE[1] += (gait[5] - cur.LE[1]) * w end
		end
		cur.W[1] += gait[4] * w
		cur.W[2] += q * 7 * w
		cur.N[1] -= gait[4] * 0.8 * w
		h -= (a.thigh + a.shin) * (1 - cos(rad(gait[1]) * q)) * 0.9 * w -- the foot on the ground stays on the ground
		if gait == GAIT.run then h += 0.28 * math.abs(lift) * w end
	end
	if hop > 0.05 then -- in the air the legs tuck up
		local w = math.min(1, hop)
		cur.RH[1] += 34 * w cur.LH[1] += 20 * w cur.RK[1] += 60 * w cur.LK[1] += 44 * w
	end
	-- life: breathing, weight shift, small head movements
	local calm = s.still and 0.3 or 1
	local breathe = sin(k * 2.1)
	cur.W[1] += breathe * 0.9
	cur.W[3] += sin(k * 0.9) * 1.1 * calm
	cur.RS[2] += breathe * 1.2
	cur.LS[2] += breathe * 1.2
	cur.N[1] += noise(k * 0.7, a.seed) * 5 * calm
	cur.N[2] += noise(k * 0.5, a.seed + 9) * 8 * calm
	for _, e in s.act or {} do
		if t > e[2] and t < e[3] then ACTS[e[1]](cur, (t - e[2]) * (e[5] or 1), e[4] or 1, smooth((t - e[2]) / 0.15) * smooth((e[3] - t) / 0.15)) end
	end
	local talking = s.talk and real >= (s.talkAt or 0) and real <= (s.talkEnd or 99)
	if talking then
		local beat = 0 -- a small nod on each word
		for _, iv in s.mouth or {} do
			local age = real - iv[1]
			if age > 0 and age < 0.4 then beat = math.max(beat, math.exp(-7 * age) * math.min(1, age / 0.05)) end
		end
		cur.N[1] += beat * 6 + sin(k * 5.3) * 1.5
		cur.N[3] += sin(k * 4.1) * 2.5
		cur.W[1] += beat * 1.5
	end
	-- body
	local root = CF(pos + V3(0, h, 0)) * ANG(0, rad(180 + yaw), 0) * CF(0, 0, -step) * ANG(0, rad(cur.B[2]), 0) * ANG(rad(-cur.B[1]), 0, rad(cur.B[3]))
	a.root.CFrame = root
	-- standing lower than usual: bend the knees so that the feet stay where they are
	local low = a.high - h
	if stands > 0.01 and low > 0.02 and going < 0.5 and hop < 0.05 and math.abs(cur.B[1]) < 30 then
		local reach = clamp(a.high - a.up - a.foot - low, 0.5, a.thigh + a.shin - 0.001)
		local A = math.acos(clamp((a.thigh ^ 2 + reach ^ 2 - a.shin ^ 2) / (2 * a.thigh * reach), -1, 1))
		local K = pi - math.acos(clamp((a.thigh ^ 2 + a.shin ^ 2 - reach ^ 2) / (2 * a.thigh * a.shin), -1, 1))
		local w = stands * (1 - going)
		for _, side in { "R", "L" } do
			cur[side .. "H"][1] += math.deg(A) * w
			cur[side .. "K"][1] += math.deg(K) * w
			cur[side .. "A"][1] += math.deg(K - A) * w
		end
	end
	local function set(id, r)
		local j = a.joints[id]
		j.j.C0 = CF(j.c0) * r * j.rot
		return CF(j.c0) * r * j.rot * j.c1
	end
	local torso = root * a.hip * set("W", axes("W", cur.W))
	a.torso = torso
	-- where the head looks
	local function angles(l)
		if type(l) == "function" then l = l(t) end
		if l == "cam" then l = a.eye or nil end
		if typeof(l) == "Vector3" then return aim(a, torso, l) end
		if type(l) == "table" then return l[1], l[2] end
		return nil
	end
	local turn, nod, hold = 0, 0, 0
	local function glance(l, u)
		local y, n = angles(l)
		turn += ((y or 0) - turn) * u
		nod += ((n or 0) - nod) * u
		hold += ((if y then 1 else 0) - hold) * u
	end
	if s.look then glance(s.look, 1) end
	for _, e in s.keys or {} do if e.look ~= nil then glance(e.look, smooth((t - e[1]) / 0.28)) end end
	cur.N[2] = cur.N[2] * (1 - hold * 0.6) + turn
	cur.N[1] = cur.N[1] * (1 - hold * 0.8) + nod
	a.headCF = torso * set("N", axes("N", cur.N))
	for _, id in { "RH", "LH", "RK", "LK", "RA", "LA" } do set(id, axes(id, cur[id])) end
	for _, side in { "R", "L" } do
		local rot, bend = axes(side .. "S", cur[side .. "S"]), cur[side .. "E"][1]
		for _, r in s.reach or {} do
			if r[1] == side then
				local over = r.over or 0.3
				local u = smooth((t - r[2] + over) / over) * (1 - smooth((t - (r[3] or 999)) / over))
				if u > 0 then
					local to = r[4]
					if type(to) == "function" then to = to(t, api) end
					local R, b = reachArm(a, side, torso, rot, to)
					rot, bend = rot:Lerp(R, u), bend + (b - bend) * u
				end
			end
		end
		local arm = torso * set(side .. "S", rot) * set(side .. "E", ANG(rad(clamp(bend, 0, 155)), 0, 0))
		a.hand[side] = arm * set(side .. "W", axes(side .. "W", cur[side .. "W"])) * CF(0, -0.1, 0)
	end
	for _, p in a.props do
		local there = t >= p.from and t < p.to
		if (p.model.Parent ~= nil) ~= there then p.model.Parent = if there then folder else nil end
	end
	-- face
	local face, since = s.face or "neutral", -9
	for _, e in s.keys or {} do if e.face and t >= e[1] then face, since = e.face, e[1] end end
	local open = false
	if talking then for _, iv in s.mouth or {} do if real >= iv[1] and real < iv[2] then open = true break end end end
	if s.mouthing then open = sin(k * 13) > 0 end -- talks without a sound
	if open then face ..= "_talk" elseif (t > 0.08 and t - since < 0.07) or (k * 0.31) % 1 < 0.04 then face ..= "_blink" end -- a blink also hides the change of face
	if face ~= a.face then
		a.face = face
		setFace(a.model, face)
	end
	if s.hide then
		local away = t >= s.hide[1] and t < (s.hide[2] or 999)
		if away then a.root.CFrame = CF(pos.X, -80, pos.Z) end
	end
end

local function camera(t)
	local c, n = shot.cam, 1
	while c[n + 1] and (t >= c[n + 1][1]) do n += 1 end
	local A, B = c[n], c[n + 1]
	local from, look, fov, roll = A[2], A[3], A[4] or 40, A[5] or 0
	if B and not B.cut then
		local u = EASE[B.ease or "smooth"]((t - A[1]) / math.max(0.01, B[1] - A[1]))
		from, look, fov, roll = from:Lerp(B[2], u), look:Lerp(B[3], u), fov + ((B[4] or fov) - fov) * u, roll + ((B[5] or 0) - roll) * u
	end
	local s = (shot.shake or 1) * 0.0045 * (from - look).Magnitude * math.tan(rad(fov / 2)) / 0.36 -- a hand-held camera, the same on screen at any distance
	from += V3(noise(t * 0.9, 1), noise(t * 0.8, 2), 0) * s
	look += V3(noise(t * 1.1, 3), noise(t, 4), 0) * s
	return from, look, fov, roll
end

function Stage.step(real)
	local t = real * shot.len / (shot.length or shot.len)
	applyTone(t)
	local from, look, fov, roll = camera(t)
	for _, a in actors do
		a.eye = from
		stepActor(a, t, real)
	end
	if shot.stepFx then shot.stepFx(t) end
	for _, a in actors do
		if a.rim then
			local h = a.headCF.Position + V3(0, 0.5, 0)
			local back = CFrame.lookAt(h, V3(from.X, h.Y, from.Z))
			a.rim.CFrame = CFrame.lookAt((back * CF(1.2, 2.4, 2.2)).Position, h)
		end
	end
	if key then key.CFrame = CFrame.lookAt((CFrame.lookAt(from, look) * CF(-2.5, 2, 0)).Position, look) end
	return CFrame.lookAt(from, look) * ANG(0, 0, rad(roll)), fov
end
Stage.POSES = POSES
return Stage
